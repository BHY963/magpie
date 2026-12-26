magpie ARMv7 精简版（海纳思 Hinas / 玩客云）
============================================

用途：模型路由中转（OpenAI Chat/Responses、Anthropic Messages、Gemini 协议互转 + 供应商/路由组/故障转移），纯 Web 管理，无桌面 GUI。

目录：/mnt/mmcblk0p1/magpie（全部落在数据盘，不占根分区）
- magpie            ARMv7 静态二进制（GOOS=linux GOARCH=arm GOARM=7, CGO_ENABLED=0, -tags nogui,grpcnotrace）
- plugins.yml       精简插件配置模板（关闭资源库/会话/Artifacts/用量/脱敏/插件/搜索/工具/遥测等）
- start.sh          启动脚本
- stop.sh           停止脚本
- config/ cache/ data/ state/ home/   运行期数据
- magpie.log        运行日志

访问入口：
- Web 管理：http://192.168.0.200:3430（也可经 ZeroTier http://192.168.192.191:3430）
- 模型网关：http://192.168.0.200:3425
  OpenAI 客户端：OPENAI_BASE_URL=http://192.168.0.200:3425/v1
  Anthropic 客户端：ANTHROPIC_BASE_URL=http://192.168.0.200:3425

访问鉴权：
- Web 首次打开需带启动日志里的 ?k= 链接（magpie.log 中的 "on the network" 行），浏览器会记住 cookie；
  重启后 key 会变，可用 MAGPIE_WEB_KEY 固定。明文 HTTP，勿在公网裸奔。
- 模型网关需在 Web 中创建 key，客户端带 Authorization: Bearer <key> 调用。
- MAGPIE_ALLOW_IPS 限制来源为 192.168.0.0/16（含局域网与 ZeroTier 192.168.192.0/24）。
  若要从公网访问，请自行加鉴权/隧道，不要直接放开 0.0.0.0。

操作：
  sh /mnt/mmcblk0p1/magpie/start.sh
  sh /mnt/mmcblk0p1/magpie/stop.sh
  tail -f /mnt/mmcblk0p1/magpie/magpie.log

未注册 systemd 自启，避免改动 Hinas 系统配置；确认稳定后可自行添加。
