magpie ARMv7 精简版（海纳思 Hinas / 玩客云）
============================================

出处：fork 自 https://github.com/yetone/magpie（作者 yetone，MIT License，Copyright (c) 2026 yetone）。
本分支 BHY963/magpie@armv7-core 仅增加 ARMv7 32 位兼容、无 GUI 精简与 Hinas 部署/更新支持。
详情见仓库根目录 ARMV7.md。

用途：模型路由中转（OpenAI Chat/Responses、Anthropic Messages、Gemini 协议互转 + 供应商/路由组/故障转移），纯 Web 管理，无桌面 GUI。

目录：/opt/magpie（落在根分区；数据盘 /dev/mmcblk0p1 为 SD 卡，易出坏块/CRC 错误，不建议放二进制）
start.sh / stop.sh / update.sh 均以脚本所在目录为 BASE，可整体移动到其它目录。
- magpie            ARMv7 静态二进制（GOOS=linux GOARCH=arm GOARM=7, CGO_ENABLED=0, -tags nogui,grpcnotrace）
- plugins.yml       精简插件配置模板（保留网关/路由/组/用量/脱敏；关闭资源库/会话/Artifacts/搜索/工具/遥测等）
- start.sh          启动脚本（更新渠道指向本仓库；不含固定 KEY）
- stop.sh           停止脚本
- update.sh         一键更新（从本仓库 Release 拉取 ARMv7 二进制并校验替换）
- update-feed.json  本仓库的 magpie 内置更新源
- config/ cache/ data/ state/ home/   运行期数据
- magpie.log        运行日志

访问入口：
- Web 管理：http://192.168.0.200:3430（也可经 ZeroTier http://192.168.192.191:3430）
- 模型网关：http://192.168.0.200:3425
  OpenAI 客户端：OPENAI_BASE_URL=http://192.168.0.200:3425/v1
  Anthropic 客户端：ANTHROPIC_BASE_URL=http://192.168.0.200:3425

访问鉴权：
- 仓库中不包含固定 Web key。部署时在本机 start.sh 中设置 export MAGPIE_WEB_KEY=<16+ 位字母数字>，
  或每次从 magpie.log 的 "on the network" 行取 ?k= 链接；设置后重启不再变化，浏览器记住 cookie。
  明文 HTTP，勿在公网裸奔。
- 模型网关需在 Web 中创建 key，客户端带 Authorization: Bearer <key> 调用。
- MAGPIE_ALLOW_IPS 限制来源为 192.168.0.0/16（含局域网与 ZeroTier）。
  若要从公网访问，请自行加鉴权/隧道，不要直接放开 0.0.0.0。

更新渠道（本仓库，不使用上游 usemagpie.ai / yetone/magpie-releases）：
- 一键更新：sh /opt/magpie/update.sh（默认经 gh-proxy.com 下载，可用 MAGPIE_UPDATE_MIRROR 覆盖）
- 内置更新：magpie update check / magpie update（读取 MAGPIE_UPDATE_FEED 指向的 update-feed.json）

操作：
  sh /opt/magpie/start.sh
  sh /opt/magpie/stop.sh
  sh /opt/magpie/update.sh
  tail -f /opt/magpie/magpie.log

未注册 systemd 自启，避免改动 Hinas 系统配置；确认稳定后可自行添加。
