#!/bin/sh
# 交叉编译 magpie ARMv7 无 GUI 版（适用于 Linux armhf / 玩客云海纳思 Hinas）
# 需要 Go 1.26.12+；完全静态，CGO_ENABLED=0，不依赖目标机 glibc/GTK/WebKit
set -e
CGO_ENABLED=0 GOOS=linux GOARCH=arm GOARM=7 \
  go build -tags "nogui,grpcnotrace" -trimpath -ldflags "-s -w" \
  -o magpie-armv7 .
echo "built: magpie-armv7"
