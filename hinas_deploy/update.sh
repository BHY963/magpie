#!/bin/sh
# Hinas ARMv7 一键更新：从 BHY963/magpie 的 Release 拉取最新 ARMv7 二进制并替换。
# 用法：sh /opt/magpie/update.sh [版本tag，默认最新]
# 可选：export MAGPIE_UPDATE_MIRROR=https://gh-proxy.com/  （下载慢时加 GitHub 代理）
set -e

BASE=$(cd "$(dirname "$0")" && pwd)
REPO=BHY963/magpie
ASSET=magpie-cli-linux-arm
MIRROR=${MAGPIE_UPDATE_MIRROR:-https://gh-proxy.com/}
API="https://api.github.com/repos/$REPO/releases"
TMP="$BASE/.update-tmp"
mkdir -p "$TMP"
trap 'rm -rf "$TMP"' EXIT

echo "checking $REPO releases ..."
if [ -n "$1" ]; then
  meta=$(curl -fsSL -H "Accept: application/vnd.github+json" "$API/tags/$1")
else
  meta=$(curl -fsSL -H "Accept: application/vnd.github+json" "$API?per_page=30" | python3 -c '
import json,sys
for r in json.load(sys.stdin):
    if any(a["name"] == "'"$ASSET"'" for a in r.get("assets", [])):
        print(json.dumps(r)); break
')
fi
[ -n "$meta" ] || { echo "no release found with asset $ASSET in $REPO"; exit 1; }
tag=$(printf '%s' "$meta" | python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"])')
url=$(printf '%s' "$meta" | python3 -c '
import json,sys
for a in json.load(sys.stdin)["assets"]:
    if a["name"] == "'"$ASSET"'": print(a["browser_download_url"]); break
')
sumurl=${url%/*}/SHA256SUMS
[ -n "$url" ] || { echo "release $tag has no $ASSET"; exit 1; }

echo "downloading $tag / $ASSET ..."
curl -fL --retry 3 -o "$TMP/$ASSET" "${MIRROR}${url}"
curl -fsSL --retry 3 -o "$TMP/SHA256SUMS" "${MIRROR}${sumurl}"

want=$(grep "  $ASSET\$\| \*$ASSET\$" "$TMP/SHA256SUMS" | awk '{print $1}')
[ -n "$want" ] || { echo "SHA256SUMS has no entry for $ASSET"; exit 1; }
got=$(sha256sum "$TMP/$ASSET" | awk '{print $1}')
[ "$want" = "$got" ] || { echo "checksum mismatch: want $want got $got"; exit 1; }
echo "checksum ok: $got"

# ARMv7 静态二进制校验（ELF32 / EM_ARM = 40）
python3 - "$TMP/$ASSET" <<'PY'
import struct,sys
with open(sys.argv[1],'rb') as f: h=f.read(20)
if len(h)<20 or h[:4]!=b'\x7fELF' or h[4]!=1 or struct.unpack('<H',h[18:20])[0]!=40:
    sys.exit('not an ELF32 ARM binary; refusing to replace')
PY
chmod +x "$TMP/$ASSET"

echo "stopping magpie ..."
sh "$BASE/stop.sh"
cp -p "$BASE/magpie" "$BASE/magpie.bak"
cp "$TMP/$ASSET" "$BASE/magpie"
echo "starting new binary ..."
sh "$BASE/start.sh"
sleep 2
if kill -0 "$(cat "$BASE/magpie.pid")" 2>/dev/null; then
  echo "updated to $tag; backup kept at $BASE/magpie.bak"
else
  echo "new binary failed to start; rolling back"
  sh "$BASE/stop.sh"
  cp -p "$BASE/magpie.bak" "$BASE/magpie"
  sh "$BASE/start.sh"
  exit 1
fi
