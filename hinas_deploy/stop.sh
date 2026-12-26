#!/bin/sh
BASE=$(cd "$(dirname "$0")" && pwd)
if [ -f "$BASE/magpie.pid" ]; then
  PID=$(cat "$BASE/magpie.pid")
  kill "$PID" 2>/dev/null && echo "stopped pid=$PID" || echo "pid=$PID not running"
  rm -f "$BASE/magpie.pid"
else
  pkill -f "$BASE/magpie web" 2>/dev/null && echo "stopped by pattern" || echo "not running"
fi
