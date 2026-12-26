#!/bin/sh
# 交叉编译 magpie ARMv7 无 GUI 版（适用于 Linux armhf / 玩客云海纳思 Hinas）
# 需要 Go 1.26.12+；完全静态，CGO_ENABLED=0，不依赖目标机 glibc/GTK/WebKit
# 用法：sh build_armv7.sh [版本号，如 0.1.5300；用于内置更新器的版本比较]
set -e
VER=${1:-}
LDFLAGS="-s -w"
if [ -n "$VER" ]; then
  LDFLAGS="$LDFLAGS -X main.version=$VER"
fi
CGO_ENABLED=0 GOOS=linux GOARCH=arm GOARM=7 \
  go build -tags "nogui,grpcnotrace" -trimpath -ldflags "$LDFLAGS" \
  -o magpie-armv7 .
echo "built: magpie-armv7"
