# ARMv7 精简版（海纳思 Hinas / 玩客云）

针对 32 位 ARMv7（armhf，如玩客云刷 Hinas：Ubuntu 20.04.6，990 MB 内存）的**模型路由中转**构建。

## 改动

1. 32 位整数兼容修复（5 个文件，语义等价，不影响 64 位）：
   - `internal/redact/known.go`、`internal/redact/sent_file.go`：`math.MaxUint32` 与 `int` 比较改为 `uint64` 比较
   - `internal/proc/peak_linux.go`：`int64(ru.Maxrss) << 10`
   - `internal/pii/rulefile_linux.go`、`internal/usage/log_change_linux.go`：`time.Unix(int64(stat.Ctim.Sec), int64(stat.Ctim.Nsec))`
   - `internal/sessions/codex_titles.go`、`internal/usage/remote_kept.go`、`internal/agent/pidesktop.go`：大常量比较转为 `int64` 中转
2. 构建脚本 `build_armv7.sh`：`CGO_ENABLED=0 GOOS=linux GOARCH=arm GOARM=7 go build -tags nogui,grpcnotrace`

## 功能精简（无需改业务代码）

- `-tags nogui`：不编译 Wails/GTK/WebKit 桌面窗口，保留 `magpie web` 的浏览器管理界面与网关。
- `gatewaymode`：Hinas 上无本地 Agent，自动进入网关模式，Web UI 只显示网关/供应商/路由相关页面。
- `plugins.yml`（`preset: essentials` 并显式关闭）：`library`（资源库/Artifacts）、`sessions`（会话）、`usage`、`redact`（脱敏）、`otel`、`skydive`、`warmups`、`search`、`tools`、`budget`；保留 `gateway`、`middleware`、`rotation`、`routing`、`groups`。

## 构建

```sh
sh build_armv7.sh
# 产物 magpie-armv7：ELF32 ARM EABI5 静态二进制，约 130 MB
```

## Hinas 部署（数据盘，不占根分区）

把 `magpie-armv7`（改名为 `magpie`）、`hinas_deploy/plugins.yml`、`start.sh`、`stop.sh`、`README.txt` 放到 `/mnt/mmcblk0p1/magpie/`：

```sh
sh /mnt/mmcblk0p1/magpie/start.sh
```

- Web 管理：`http://192.168.0.200:3430`（ZeroTier：`http://192.168.192.191:3430`）
- 模型网关：`http://192.168.0.200:3425`
- 来源白名单 `MAGPIE_ALLOW_IPS=192.168.0.0/16,127.0.0.1/32`（覆盖局域网与 ZeroTier）
- 实测常驻 RSS 约 75–105 MB，软内存上限 256 MiB（magpie 自动按 MemTotal 的 1/4 设定）
- 所有配置与数据写在 `/mnt/mmcblk0p1/magpie/{config,cache,data,state,home}`，不修改 Hinas 系统服务或 nginx 配置；未注册 systemd 自启。
