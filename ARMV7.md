# ARMv7 精简版（海纳思 Hinas / 玩客云）

> **出处**：本分支 `BHY963/magpie@armv7-core` fork 自上游 [yetone/magpie](https://github.com/yetone/magpie)（作者 yetone，[MIT License](LICENSE)，Copyright (c) 2026 yetone）。以下为仅针对 32 位 ARMv7 / Hinas 的增量改动；上游代码、文档与许可均保留。

针对 32 位 ARMv7（armhf，如玩客云刷 Hinas：Ubuntu 20.04.6，990 MB 内存）的**模型路由中转**构建。

## 改动

1. 32 位整数兼容修复（8 个文件，语义等价，不影响 64 位）：
   - `internal/redact/known.go`、`internal/redact/sent_file.go`：`math.MaxUint32` 与 `int` 比较改为 `uint64` 比较
   - `internal/proc/peak_linux.go`：`int64(ru.Maxrss) << 10`
   - `internal/pii/rulefile_linux.go`、`internal/usage/log_change_linux.go`：`time.Unix(int64(stat.Ctim.Sec), int64(stat.Ctim.Nsec))`
   - `internal/sessions/codex_titles.go`、`internal/usage/remote_kept.go`、`internal/agent/pidesktop.go`：大常量比较转为 `int64` 中转
2. 构建脚本 `build_armv7.sh`：交叉编译 ARMv7 静态二进制，并注入 `main.version` 供内置更新器比较版本。

## 功能精简（无需改业务代码）

- `-tags nogui`：不编译 Wails/GTK/WebKit 桌面窗口，保留 `magpie web` 的浏览器管理界面与网关。
- `gatewaymode`：Hinas 上无本地 Agent，自动进入网关模式，Web UI 只显示网关/供应商/路由相关页面。
- `plugins.yml`（`preset: essentials` 并显式关闭）：`library`（资源库/Artifacts）、`sessions`、`otel`、`skydive`、`warmups`、`search`、`tools`、`budget`；保留 `gateway`、`middleware`、`rotation`、`routing`、`groups`、`usage`（用量）、`redact`（脱敏）。
- **仓库中不含固定 Web key**：`start.sh` 不设置 `MAGPIE_WEB_KEY`，部署时由本机自行设置（16+ 位字母数字），否则每次重启从 `magpie.log` 的 `?k=` 取用。

## 构建与发布

```sh
sh build_armv7.sh 0.1.5300
# 产物 magpie-armv7：ELF32 ARM EABI5 静态二进制，约 130 MB
```

发布到本仓库 Release 时，资产名必须为 `magpie-cli-linux-arm`（magpie 在 linux/arm 无 GUI 构建下的更新资产名），并附 `SHA256SUMS`（格式 `<sha256>  magpie-cli-linux-arm`）。同时更新 `hinas_deploy/update-feed.json` 中的 `version`、`notes`、`size`、`sha256` 与下载 URL。

## 更新渠道（本仓库，不使用上游）

- `start.sh` 设置 `MAGPIE_UPDATE_FEED=https://gh-proxy.com/https://raw.githubusercontent.com/BHY963/magpie/armv7-core/hinas_deploy/update-feed.json`（代理仅用于国内访问，源仍为本仓库；可直连 raw.githubusercontent.com 时去掉前缀），使 magpie 内置更新检查只询问本仓库；设置该变量后不再要求上游 ed25519 签名，改由 feed 中的 SHA-256 校验下载文件。
- 一键更新脚本 `hinas_deploy/update.sh`：从本仓库 Release 拉取 `magpie-cli-linux-arm` 与 `SHA256SUMS`，校验 SHA-256 与 ELF32 ARM 架构，备份旧二进制、替换并重启，失败自动回滚；默认经 `https://gh-proxy.com/` 下载，可用 `MAGPIE_UPDATE_MIRROR` 覆盖。

## Hinas 部署（根分区，避开 SD 卡数据盘）

把 `magpie-armv7`（改名为 `magpie`）、`hinas_deploy/{plugins.yml,start.sh,stop.sh,README.txt,update.sh,update-feed.json}` 放到 `/opt/magpie/`：

```sh
sh /opt/magpie/start.sh
sh /opt/magpie/update.sh     # 后续更新
```

`start.sh` / `stop.sh` / `update.sh` 的 `BASE` 均自动取脚本所在目录，可整体移动到其它目录。数据盘 `/dev/mmcblk0p1` 是 SD 卡，实测出现 `bad block bitmap checksum` / `Filesystem failed CRC` 后大文件写入返回全 `0xFF`，因此不放二进制，避免系统数据盘故障连带损坏程序。

- Web 管理：`http://192.168.0.200:3430`（ZeroTier：`http://192.168.192.191:3430`），首次打开带 `magpie.log` 中的 `?k=` 或本机固定的 `MAGPIE_WEB_KEY`
- 模型网关：`http://192.168.0.200:3425`
- 来源白名单 `MAGPIE_ALLOW_IPS=192.168.0.0/16,127.0.0.1/32`（覆盖局域网与 ZeroTier）
- 实测常驻 RSS 约 75–105 MB，软内存上限 256 MiB（magpie 自动按 MemTotal 的 1/4 设定）
- 所有配置与数据写在 `/opt/magpie/{config,cache,data,state,home}`，不修改 Hinas 系统服务或 nginx 配置；未注册 systemd 自启。
