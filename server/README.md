# 风铃湾 V2.2.0 自建竞技场

每台服务器各有一套玩家身份、匹配队列和赛季榜。游戏没有预设公共服。房间码仅在创建它的服务器上有效。没有服务器时，可在标题页按 P，选择「排位演练」、同机双人或局域网。

## 在 Windows 同一台电脑试一场

1. 解压整个 Windows 试玩包，双击「本机开服.cmd」，等窗口出现本机地址。也可在源码目录双击 `server/local.cmd`，脚本会寻找已导出的 `Play/Windbell-v22.exe`。
2. 打开两个游戏窗口，分别按 P、N，选择「本机一号」和「本机二号」，再点「连接服务器」。两个席位的身份、战绩和阵容分开保存。二号席只用于回环地址。
3. 一号创建好友房，复制完整邀请。二号在同一服务器选「输入房间码」，点粘贴并确认。双方可以从「预设阵容」选择一支队，按 R 准备。
4. 结束比赛后，在开服窗口按回车停服。本机服务默认仅监听 `ws://127.0.0.1:7900/arena`。该地址和包含它的邀请只适合同一台电脑。

使用 Godot 4.7.1 在项目根目录运行 `godot --headless --path . -- --arena-server` 也能启动本机服。独立服务端目录请改用 `godot --headless --path . --script server/headless.gd`。本机榜单默认位于 Godot 用户资料目录的 `ladder` 子目录，也可以用 `WINDBELL_RANK_DIR` 指定绝对路径。

## 在 Linux 部署公网服

准备一台由你管理的 Linux x86-64 服务器，安装 Docker Engine、Compose 插件和 Buildx。为竞技场分配专用域名，将 DNS 指向这台服务器。仅发布 TCP 80 和 443。确认这两个端口没有被现有网站占用，防火墙与安全组允许访问。首次构建需要能访问 Docker Hub、Debian 软件源和 GitHub 发布资源。

推荐从匹配的 Windows ZIP 中只上传 `windbell-server/`，进入这个目录。也可在同版本源码仓库的根目录执行。解压后保留原有子目录结构。把下面的示例域名换成你的真实域名。

```sh
sh server/start.sh play.example.org
```

这条命令检查配置、构建服务端、启动容器并等待游戏服务就绪。首次下载的 Linux 版 Godot 会核对 SHA-256。镜像构建时还会试启动一次。无须上传 Windows EXE、玩家存档、客户端身份或美术素材。

- Caddy 负责域名证书及 WSS，证书申请可能晚于容器启动。启动日志出现 `Windbell arena ready` 后再检查边缘代理日志，最后让两台电脑分别从公网登录。用普通浏览器打开首页或直接打开 /arena 会得到 404，这是预期行为。
- 游戏端按 P、N，输入 `play.example.org` 或 `wss://play.example.org/arena`。两人进入同一台服务器后即可建房或匹配。完整邀请仅含协议标识、地址和六位房间码。粘贴后先核对域名，确认后才会连接。
- 容器内的 7900 只在内部网络使用。请勿对外映射它、直连局域网端口 7896 或 Docker 管理接口。只有在受控的私有代理网络中才应设置 `WINDBELL_BEHIND_PROXY=1`。局域网直连与公网服务互相独立。
- 同一域名下始终只运行一个写入赛季记录的竞技场实例。现有实现适合小规模自建活动。当前连接数限制为 160，属于准入上限，实际承载量取决于宿主机和网络。

## 日常管理

在首次运行命令的同一目录操作。以下命令均需使用同一域名。生产环境的部署文件、证书和卷应由管理员控制。

```sh
sh server/start.sh play.example.org check
sh server/start.sh play.example.org status
sh server/start.sh play.example.org logs
```

`check` 只检查配置和构建工具。查看日志时留意 `Ranked play paused`，这表示赛季账本无法安全读取或写入。好友房和快速对战仍可使用。修复卷权限或恢复最近完整备份后再启动，避免丢弃已有战绩。

更新、迁移或备份前先等玩家结束比赛。停服会清空进行中的房间、队列和未结算比赛。已结算排位存放在 `windbell_ratings` 卷的 `season-1.jsonl`，每条记录含同场双方和积分变化。Caddy 的证书与配置分别保存在 `windbell_tls` 和 `windbell_config`。保留这些卷，不要使用删除卷的清理命令。

```sh
sh server/start.sh play.example.org stop
# 换用一个不存在的备份文件名。仅在上一条命令成功且已停服后执行。
( set -C; sh server/start.sh play.example.org backup > season-backup.tar.gz )
tar tzf season-backup.tar.gz
sh server/start.sh play.example.org verify < season-backup.tar.gz
sh server/start.sh play.example.org
```

将备份保存在私有位置。核对文件名和 `Verified season` 提示里的场次、人数。校验会从压缩包中只读出当前赛季的文件，复算所有对局的积分变化，检查是否有残缺或重复记录。它无法证明备份来自某个特定管理员，请只使用自己的可信备份。校验使用容器内的临时目录，默认可用空间约 64 MiB。

### 将积分迁移到新服务器

在新服务器上用同一版本构建一次，暂不开放给玩家。迁移前先私下备份原始数据。要接续同一批玩家的设备身份，请沿用原域名和端口。以下命令只会导入当前赛季。非空账本、异常文件、未停服和校验失败都会阻止导入。

```sh
sh server/start.sh play.example.org stop
sh server/start.sh play.example.org restore < season-backup.tar.gz
sh server/start.sh play.example.org
```

服务进程以 UID/GID 10001 运行。重启后核对日志、排行榜和已知选手的积分。如果原服已有非空的损坏文件，保留原卷以便排查，在空白的新实例上恢复。不要手工删行、合并多个服务器的记录，或在同一赛季内更改初始分、保护分与 Elo 参数。

## 身份、规则与中断

- 登录时客户端为每个规范化地址独立生成设备身份。服务器按身份摘要识别玩家，展示短编号与图鉴头像。服务端不依赖客户端提交的胜负、伤害或积分。自建服的管理员仍控制服务器，请只连接你信任的域名。
- Windows 用户资料目录通常是 `%APPDATA%\Godot\app_userdata\星灵物语 · 风铃湾\`。游戏首次保存新服务器的身份时会尝试同时写入备用文件。关闭游戏后可私下备份 `windbell_online.json` 及其 .bak。文件包含可用来登录的凭据，不要发给别人，也不要放到仓库或服务器。更换电脑需要一并迁移身份，只有短编号或房间码无法找回积分。二号席使用 `windbell_local2_online.json`。换服时在「已存地址」查看当前席位在各服的选手编号。星号标记上次使用的地址。浏览地址簿不会发起连接，选择后要再次确认。
- 第一赛季初始 1200 分，5 场后定段。匹配逐步放宽分差。双方先各禁一位，再从剩下的伙伴中暗选三位，按顺序出场。好友房与快速对战不计分。排位主动认输、单方操作超时、单方断线超时会判负。双方同时超时则取消计分。
- 「赛季排行」每页展示 6 名选手，最多展示前 30 名。「我的赛季」会显示个人名次、最高积分、连胜、最近 12 场的积分变化、结果与回合数。标有「回看」的场次可在当前设备复盘。服务端不保存回放文件。
- 网络中断时保留对局，每方每场累计 90 秒。用同一身份连接原服可回场。同一身份在新窗口登录会接管旧连接。匹配队列断线后需要重新排队。服务重启后只能恢复已保存的赛季记录。房间和当前对局只保存在内存中。
- 排位没有实名验证或跨服账号系统。当前规则包括指令校验、阶段锁定、限速与重复对手冷却，无法阻止所有多账号行为。向陌生人开放前，管理员应准备主机流量防护、监测和备份。
- 客户端与服务端需使用同版数据。修改数值后要一起构建与更新，旧版本会在握手时收到提示。参数来源为 `design/relay.csv`、`design/ladder_rules.csv`、`design/divisions.csv`、`design/league.csv`、`design/styles.csv` 和 `design/cadence.csv`。发布包从编译后的 `data/balance.json` 读取。

## 运维参考

域名验证和反向代理行为见 [Caddy 自动 HTTPS](https://caddyserver.com/docs/automatic-https) 与 [Caddy 反向代理](https://caddyserver.com/docs/caddyfile/directives/reverse_proxy)。容器启动与卷的管理见 [Docker Compose up](https://docs.docker.com/reference/cli/docker/compose/up/) 和 [Docker 数据卷](https://docs.docker.com/engine/storage/volumes/)。协议与服务运行方式可参阅 [Godot WebSocketPeer](https://docs.godotengine.org/en/stable/classes/class_websocketpeer.html) 和 [Godot 专用服务器](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_dedicated_servers.html)。
