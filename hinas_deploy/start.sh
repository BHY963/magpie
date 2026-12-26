#!/bin/sh
# Hinas ARMv7 模型路由中转启动脚本
# 默认安装到根分区 /opt/magpie（数据盘 SD 卡易故障；可按需改成其它目录）
BASE=$(cd "$(dirname "$0")" && pwd)
export HOME="$BASE/home"
export XDG_CONFIG_HOME="$BASE/config"
export XDG_CACHE_HOME="$BASE/cache"
export XDG_DATA_HOME="$BASE/data"
export XDG_STATE_HOME="$BASE/state"
export MAGPIE_ADDR=0.0.0.0:3425
export MAGPIE_ALLOW_IPS=192.168.0.0/16,127.0.0.1/32
# 更新渠道指向本仓库的 ARMv7 发布源（不使用上游 usemagpie.ai / yetone/magpie-releases）
# 若网络可直连 raw.githubusercontent.com，可去掉 https://gh-proxy.com/ 前缀
export MAGPIE_UPDATE_FEED=https://gh-proxy.com/https://raw.githubusercontent.com/BHY963/magpie/armv7-core/hinas_deploy/update-feed.json
# Web 管理访问 key 不在仓库中固定：在本机部署前按需 export MAGPIE_WEB_KEY=<16+ 位字母数字>，
# 或每次从 magpie.log 的 ?k= 取用；未设置时每次重启都会变化。
export MAGPIE_NO_ACCOUNTS=1
export DO_NOT_TRACK=1
mkdir -p "$HOME" "$XDG_CONFIG_HOME/magpie" "$XDG_CACHE_HOME" "$XDG_DATA_HOME" "$XDG_STATE_HOME"
if [ ! -f "$BASE/data/plugins.yml" ]; then
  cp "$BASE/plugins.yml" "$BASE/data/plugins.yml"
fi
cd "$BASE" || exit 1
nohup "$BASE/magpie" web --lan --no-open --gateway </dev/null >> "$BASE/magpie.log" 2>&1 &
echo $! > "$BASE/magpie.pid"
echo "started pid=$(cat "$BASE/magpie.pid")"
