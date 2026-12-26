#!/bin/sh
# Hinas ARMv7 模型路由中转启动脚本
# 所有配置与数据均落在数据盘 /mnt/mmcblk0p1/magpie，不写根分区
BASE=/mnt/mmcblk0p1/magpie
export HOME="$BASE/home"
export XDG_CONFIG_HOME="$BASE/config"
export XDG_CACHE_HOME="$BASE/cache"
export XDG_DATA_HOME="$BASE/data"
export XDG_STATE_HOME="$BASE/state"
export MAGPIE_ADDR=0.0.0.0:3425
export MAGPIE_ALLOW_IPS=192.168.0.0/16,127.0.0.1/32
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
