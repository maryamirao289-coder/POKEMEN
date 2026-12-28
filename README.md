# 星灵物语 · 风铃湾

**V2.0.0　极光巡演与星铃排位赛**　原创 2D 像素精灵 RPG。北岸的末班船在雾里听见了第三声汽笛。带着伙伴寻找失落的乐谱，或在冰场挑选六位队员，和朋友打一场禁选赛。

[试玩指南](docs/风铃湾V2.0试玩指南.md) · [自建竞技场](server/README.md) · [验证记录](docs/风铃湾V2.0测试记录.md) · [出发之前](docs/出发之前.html) · [离线形态图鉴](docs/星灵形态图鉴.html) · [野外手册](docs/野外手册.html)

![极光巡演标题画面](docs/screenshots/title20.png)

## 从这里开始

- **本地试玩**　双击 `Play/Windbell-v20.exe`。分发给朋友时用 `Play/Windbell-v2.0.0-Windows.zip`，完整解压后运行游戏。三份 HTML 放在一起，断网也能查图鉴、配队和排练。构建包只保存在本机。
- **使用源码**　用 Godot 4.7.1 打开根目录的 `project.godot`，等待导入后按 F5。导出需要匹配的 Windows 模板。
- **直接对战**　标题页按 P。没有服务器时可选「排位演练」、同机双人、局域网直连或巡回杯赛。竞技场全图鉴开放，不消耗冒险道具。
- **第一次冒险**　到村南高草收服伙伴，再去村东挑战暮星鸮。V 追踪「风铃归湾」，R 切换避敌。取得第一枚徽章后，可从浅潮湾搭船去北岸，也可以从赤砂坡北口随驼队启程。
- **继续旧进度**　若没有 V2.0 自动档，游戏会从 V1.9 往前查找，最早支持 V1.4。旧版存档只读。F6 管理手动存档、近期留档和旧版档案。

## 星铃竞技场

| 公网大厅 | 北辰冰场 |
| --- | --- |
| ![自建服大厅](docs/screenshots/online.png) | ![联机对战](docs/screenshots/onlinebattle.png) |
| ![双方同时禁选](docs/screenshots/ban.png) | ![战术响铃](docs/screenshots/ring.png) |
| ![赛季排行](docs/screenshots/boardfull.png) | ![积分与回放](docs/screenshots/career.png) |

排行榜和赛季截图使用隔离的测试选手。每个自建服务器独立匹配和计分，游戏没有内置公共服。

### 邀请与排位

| 选择席位与服务器 | 已存地址 |
| --- | --- |
| ![选择主身份或本机二号](docs/screenshots/gate20.png) | ![使用示例地址的本机地址簿](docs/screenshots/hosts20.png) |

1. 标题页按 P、N，输入房主提供的域名。自己开服见[一键部署、同机试连与备份恢复](server/README.md)。使用独立 Linux x86-64 主机并配好 Docker、Compose、Buildx、域名和 80/443 端口后，在仓库根目录或解压后的 `windbell-server/` 里运行 `sh server/start.sh play.example.org`，将域名换成自己的。游戏通过 WSS 连接。换服时可在「已存地址」选择原来的服务器。列表按席位分开，选中后需要核对地址并确认。
2. 约战时选择「创建好友房」，把完整邀请发给朋友。对方在连接页粘贴，核对域名并确认。已在同服的玩家可输入六位房间码。双方准备后开始。好友房和快速对战不改变积分。
3. 排位使用 50 级均衡赛。各带六位，同时禁掉对方一位，再暗选三位。第一位首发。初始 1,200 分，五场定位后进入段位榜。匹配会逐渐放宽分差。榜单展示前 30 名，「我的赛季」显示个人名次和近 12 场积分变化。
4. 服务器裁定回合、胜负和积分。每方每场累计有 90 秒断线保护。网络恢复后自动尝试续战，重开游戏也可用原身份连接原服。服务重启会结束进行中的房间，已落盘的战绩保留。比赛中单方超时或认输判负。

### 配队和回合

| 配队工坊 | 训练方案 |
| --- | --- |
| ![六人配队](docs/screenshots/lineup20.png) | ![训练方案](docs/screenshots/training.png) |

| 选择 | 玩法 |
| --- | --- |
| 赛制 | 单局或三局制，1 对 1、3 对 3、6 对 6 或 6 选 3。六座场馆，可指定天气或关闭天气加成。好友房六选三可开启禁选。 |
| 数值 | 均衡赛按比例统一种族值总量。原力赛沿用冒险种族值与进化加成。幼体赛只用可进化家族的初始形态。十种训练方案可在属性间转移点数。 |
| 阵容 | 全图鉴或随机的 18 个共享家族，同一家族限一位。自选装备和四招，保留一招零消耗攻击。T 看十二种属性的攻防覆盖，R 准备。可存 12 份阵容，用队码与离线图鉴互通。 |
| 回合 | 1–4 选招，Q 换人，L 看战报。倒下时自选替补。K 响铃，全队每局一次，选蓄音回能、清音解异常或护送换人。 |
| 复盘 | 「我的战绩」可回看保留下来的正常完赛录像。左右逐步，空格播放，Tab 换边，F 调速，Page Up / Page Down 换局。 |
| 单人与本地 | 三档难度、16 支预设队、四座四轮杯赛。同机交接遮挡操作。可信局域网用相同版本按房主 IPv4 直连 TCP 7896。 |

**给老伙伴配招**　在配队页点「推荐四招」。按 1–4 比较定位、先制、控场与印记连携。新方案会列出换掉的技能、开局能用的招式和连招顺序。点一行查看效果，R 只给当前队员换招，Esc 保持原样。保存到阵容槽后可复制队码。

| 先制抢攻 | 印记连携 |
| --- | --- |
| ![比较原配招与先制方案](docs/screenshots/advice.png) | ![异属性触发印记](docs/screenshots/combo.png) |

**第一场练习赛**　按 P 选「排位演练」。点「自选陪练 → 练习队」，选北港和弦，按 R 设为陪练。点「开始配队 → 预设阵容 → 战术练习队」，选归湾接力，按 R 载入本队。再按 R 锁队。先试花冠灵鹿的启明闪，或者用潮汐灵獭的芦苇水幕为替补准备护盾。

| 练习队与打法 | 查看队员装备与四招 |
| --- | --- |
| ![初始伙伴练习队](docs/screenshots/lessons.png) | ![两岸雷鸣和极磁枪蜂的四招](docs/screenshots/lesson_member.png) |

均衡赛自由池的六人和六选三模式可以使用练习队。按 1–3 切换，点队员看招式，Esc 保留正在编辑的阵容。载入后仍可改招和训练。「出发之前」的竞技场页也能浏览和导入这三队。练习队与提示来自 [league_lessons.json](data/league_lessons.json)，使用游戏的标准队码，不影响对局规则。

**自选陪练**　在「配队工坊」「自由练习」或「排位演练」的规则页中，可以让电脑使用保存的阵容、朋友分享的队码，或在锁队时复制你的队伍。试过一局后，可以回工坊换招再试。共享候选池沿用随机抽取。

| 指定练习对手 | 排位结算 |
| --- | --- |
| ![自选陪练](docs/screenshots/sparready.png) | ![定位赛结算](docs/screenshots/ranked.png) |

V2.0 用 `windbell_league20.json` 保存本地阵容和战绩。可接续旧版阵容，已失效的旧规则录像会跳过。设备身份在 `windbell_online.json`，切勿把它当作邀请文件分享。好友房只需要房间码和服务器地址。

## 极光巡演

| 北岸渡口与演出 | 巡演路线与曲谱 |
| --- | --- |
| ![鸣汐埠](docs/screenshots/north.png) | ![北岸航图](docs/screenshots/northmap.png) |
| ![汽锤镇](docs/screenshots/port3.png) | ![钟声排练](docs/screenshots/concert.png) |
| ![鲸歌湾](docs/screenshots/port4.png) | ![自由编曲](docs/screenshots/compose.png) |

**从一声汽笛开始**　在浅潮湾北侧乘船，或按 V 翻到第七页跟随巡演。鸣汐埠首演后，去弓松林和晶穹洞，顺序自选。两枚徽章后前往汽锤镇，再经鲸歌湾抵达极光剧场。终演有两种选择。谢幕后，去六处留声机听听各地的回信。

**把空拍留给谁**　上下选声部，左右平移，让每列数字之和等于目标。空格试听，F 提示，Z 撤销，Enter 登台。首演与返场各六首，解谜无需音感。室内谱台还能写自己的三声部八拍小曲，每地保存一首。

**沿路收集**　L 查节目单和六份乐友委托，处理风中回信、深夜观鲸、录音与返场。O 打开集印册，六处新场馆各有一件藏品和一枚风物印。新家族分布、稀有度及学招见离线图鉴。

## 逐星沙海

| 驼道与沿途见闻 | 发掘与复原 |
| --- | --- |
| ![杏灯驿](docs/screenshots/desert.png) | ![深层拓本](docs/screenshots/deep.png) |
| ![沙海路线](docs/screenshots/sandmap.png) | ![杏驿化石室](docs/screenshots/lab.png) |
| ![长夜台](docs/screenshots/ruin7.png) | ![复原银杏颈](docs/screenshots/revive.png) |

八处遗迹有两段可以自由选择先后顺序的路线。完成月牙泉和风雕堡的拓本后，带两枚徽章去铜铃集。再从琉火窑与白棘甸寻到星陨坑，登上长夜台。集齐浅层拓本后回杏灯驿交信。结局会改变八处旧地的回访见闻。

- **发掘**　16 幅数字填图，左键填格、右键标空，F 逐格提示，Z 撤销，Esc 保存离开。浅层拓本推动剧情，深层首通给材料和同行经验。
- **复原**　先完成当地浅层，再按 L 选遗迹、Q 追踪居民委托。等到对应昼夜或天气，取得遗存后在研究室复原八个古代家族。O 打开集印册，四条线路共 30 枚风物印。
- **备战**　挑战训练师前按 F 查看对手与选择首发。通关后，符合条件的训练师会提供 R 切换进阶难度的选项。

<details>
<summary>查看八个古代家族的图鉴编号、进化等级和调查条件</summary>

| 遗迹与时机 | 初始形态 | 进化形态 | 进化等级 | 属性 |
| --- | --- | --- | ---: | --- |
| 杏灯驿 · 夜晚 | ![银杏颈](assets/spirits/402_A_银杏颈.png) 771 银杏颈 | ![云冠长颈龙](assets/spirits/402_B_云冠长颈龙.png) 772 云冠长颈龙 | 28 | 草 / 岩 |
| 月牙泉 · 雾 | ![涡纹螺](assets/spirits/403_A_涡纹螺.png) 773 涡纹螺 | ![远洋菊石](assets/spirits/403_B_远洋菊石.png) 774 远洋菊石 | 28 | 水 / 岩 |
| 风雕堡 · 风 | ![火翎翼](assets/spirits/404_A_火翎翼.png) 775 火翎翼 | ![蜃楼翼龙](assets/spirits/404_B_蜃楼翼龙.png) 776 蜃楼翼龙 | 30 | 火 / 风 |
| 铜铃集 · 白天 | ![甲锤仔](assets/spirits/405_A_甲锤仔.png) 777 甲锤仔 | ![重铸甲龙](assets/spirits/405_B_重铸甲龙.png) 778 重铸甲龙 | 30 | 钢 / 草 |
| 琉火窑 · 夜晚 | ![烬牙仔](assets/spirits/406_A_烬牙仔.png) 779 烬牙仔 | ![赤脊暴龙](assets/spirits/406_B_赤脊暴龙.png) 780 赤脊暴龙 | 32 | 火 / 影 |
| 白棘甸 · 雪 | ![卷鼻象](assets/spirits/407_A_卷鼻象.png) 781 卷鼻象 | ![霜原猛犸](assets/spirits/407_B_霜原猛犸.png) 782 霜原猛犸 | 32 | 冰 / 水 |
| 星陨坑 · 雾 | ![紫鳍虫](assets/spirits/408_A_紫鳍虫.png) 783 紫鳍虫 | ![镰须奇虾](assets/spirits/408_B_镰须奇虾.png) 784 镰须奇虾 | 34 | 毒 / 水 |
| 长夜台 · 夜晚 | ![三星角](assets/spirits/409_A_三星角.png) 785 三星角 | ![天轮角龙](assets/spirits/409_B_天轮角龙.png) 786 天轮角龙 | 34 | 星 / 钢 |

</details>

## 冒险一览

- **图鉴**　457 个家族、882 个独立形态。本版新增 48 个家族，编号 787 至 882。I 按家族查进化、招式和栖息地。育幼可补齐野外只出现成年形态的家族。Y 查 16 位珍稀伙伴和 16 场神兽试炼。
- **招式**　288 招、9,660 条升级学习关系、84 本技能书。新效果有耗尽能量时增强的「拍」、能力提升时增强的「振」、触发印记获得护盾的「合」和慢速回复的「休」。最多携带 4 招，等级上限 50。
- **装备与道具**　184 种道具，包括 22 种收服球。工坊有 102 张配方。地图上按 H、B、C 打开背包、商店和工坊。战斗中按 Q 换人，H 用药，B 查收服率，F 预览招式。
- **旅行**　52 个地表区域、61 条旅行任务、75 项委托、51 位训练师。大陆外有候风邮路、云岭线、洄声水道、逐星沙海和极光巡演。V 追踪，J 查看委托与奖励。Q 再按 C 编队，最多 6 位同行，另有五份冒险常用阵容。
- **控制**　点击地面、路牌、人物或小地图自动寻路。G 看航图，Tab 切线路，滚轮缩放，拖动平移。普通对话和遭遇结束后接续路线，右键取消。F11 切换全屏。
- **声音和画面**　49 首主题曲、7 种环境声、36 种提示和战斗音效。设置中 R 打开唱片架，C 切换五种标题风景。共有 58 幅冒险战斗背景和 6 幅竞技场背景。

## 工程结构

| 文件或目录 | 用途 |
| --- | --- |
| `Main.tscn`、`game.gd` | 入口、状态及输入分发 |
| `systems/` | 数据读取、战斗、任务、寻路、成长、商店和存档 |
| `systems/online/`、`server/` | 网络客户端、服务器、比赛裁定、赛季记录与部署配置 |
| `view/` | 像素地形与角色绘制、场景预热、对战演出和界面 |
| `design/` | CSV 数值源表、编译器、平衡模拟报告和美术清单 |
| `data/` | 编译出的 `balance.json`、地图和导航连接 |
| `assets/spirits/`、`music/` | 882 张独立精灵 PNG 与 92 个声音文件 |
| `art-source/` | 原始美术素材，跳过导入 |
| `tools/`、`tests/` | 离线图鉴生成器、回归入口、游戏测试和诊断脚本 |
| `docs/` | 试玩与测试记录、离线手册、历史版本资料 |

## 数值从哪里改

| 调整目标 | `design/` 下的源表 |
| --- | --- |
| 成长、进化、个体和种族 | `spirits.csv`、`stats.csv`、`growth.csv`、`potential.csv`、`training.csv` |
| 招式、升级学习、属性和天气加成 | `skills.csv`、`learn.csv`、`matrix.csv`、`climates.csv`、`technique.csv` |
| 伤害、能量、异常、首领和试炼 | `combat.csv`、`rules.csv`、`tactics.csv`、`campaign.csv`、`guardians.csv`、`trials.csv` |
| 物价、初始背包、收服球和战斗补给 | `items.csv`、`economy.csv`、`starting.csv`、`balls.csv`、`remedies.csv` |
| 遭遇、时钟、地貌和海域 | `zones.csv`、`encounters.csv`、`field.csv`、`biomes.csv`、`harbor.csv`、`caves.csv`、`ocean.csv` |
| 育幼、定向寻踪、异闻和见证人 | `nursery.csv`、`survey.csv`、`omens.csv`、`witnesses.csv` |
| 追踪、手记和奖励 | `itinerary.csv`、`trails.csv`、`quests.csv`、`errands.csv`、`voyage.csv`、`discoveries.csv` |
| 岛屿、信灯、工坊和驿单 | `isles.csv`、`lenses.csv`、`stations.csv`、`recipes.csv`、`signals.csv`、`mailrun.csv`、`salvage.csv`、`crew.csv` |
| 云岭线、车站、编队与存档 | `railway.csv`、`railstops.csv`、`navigation.csv` |
| 水道、支流前置条件、调水、河岸委托与昼夜垂钓 | `waterway.csv`、`fishways.csv`、`river_jobs.csv`、`river_crew.csv`、`fisheries.csv` |
| 沙海驼道、路线条件、拓本、复原与回访 | `caravan.csv`、`ruins.csv`、`strata.csv`、`relics.csv`、`echoes.csv`、`sand_crew.csv` |
| 巡演路线、人物、委托、谱面与音色 | `tour.csv`、`venues.csv`、`tour_crew.csv`、`credits.csv`、`charts.csv`、`notes.csv` |
| 竞技场规则、场地、预设阵容、训练、响铃与杯赛 | `league.csv`、`grounds.csv`、`lineups.csv`、`styles.csv`、`cadence.csv`、`cups.csv` |
| 连接、重连、队列、计分、赛季与段位 | `relay.csv`、`ladder_rules.csv`、`divisions.csv` |
| 风物馆线索、答案、赠礼与室内陈设 | `exhibits.csv`、`harbor.csv` |
| 精灵图像和野外观察 | `art_manifest.csv`、`naturalist.csv` |
| 场景音乐和音效 | `scores.csv`、`sounds.csv`、`soundscape.csv`、`mixer.csv` |

源数据中的家族 ID 和玩家看到的形态编号用途不同。学招、分布和剧情引用家族 ID。形态编号由编译器按家族和进化次序生成，供图鉴收录。维护现有档案时应保持旧 ID 稳定，涉及重排时同时更新存档迁移与测试。

## 数据与开发

修改 CSV 后运行 `更新数据.cmd` 或编译器，再同步手册。地图与场景连接 JSON 独立维护，云岭线、水道、沙海、北岸和室内地图在 `data/rail.json`、`data/river.json`、`data/sand.json`、`data/tour.json` 和 `data/harbor.json`，跨区连接在 `data/waypoints.json`。游戏运行只需导出包或 Godot，Node.js 用于更新和检查离线手册。

```powershell
godot --headless --path . --script design/build.gd
godot --headless --path . --script design/build.gd -- --check
node tools/refresh-guides.cjs
node tools/test-guides.cjs
```

## 测试与打包

日常更新从项目根目录双击以下入口。开发机需要 Python 3.8 或以上版本、Godot 4.7.1 控制台程序，检查手册还需要 Node.js。打包需要对应的 Windows 导出模板。发布流程只用 Python 标准库。

| 入口 | 用途 |
| --- | --- |
| [更新数据.cmd](更新数据.cmd) | 校验并编译数值表。数据一致时保持文件不变。表格更新后仍需运行 `node tools/refresh-guides.cjs` 同步手册。 |
| [运行测试.cmd](运行测试.cmd) | 运行清理与发布保护测试、数值检查、60 组游戏回归、双进程局域网对战、服务端与两个独立客户端对战、客方进程重启续战、双方断线自动续战、本机双席位档案隔离、离线手册校验和查表对照。 |
| [发布游戏.cmd](发布游戏.cmd) | 导出独立 EXE，执行上述回归和成品启动、资源、存读档检查，核对 ZIP 的 30 个文件（含 21 个自建服文件）后更新 `Play/`。只做本地发布。 |

无须在发布前单独运行一遍测试。可在项目根目录用命令行加参数。找不到 Godot 时传入 `--godot "控制台程序完整路径"`，PowerShell 入口使用 `-Godot`。常规和长流程回归均遵守 `--jobs` 设置，默认最多同时运行两组。低配置机器可用 `--jobs 1` 改为串行。图形检查需要可用桌面。

```powershell
.\运行测试.cmd --package Play/Windbell-v20.exe --long --graphics
.\发布游戏.cmd --long --graphics
./tools/check-game.ps1 -Package Play/Windbell-v20.exe -WithGuides -Long -Graphics
./tools/bundle.ps1 -Package Play/Windbell-v20.exe
python -B -X utf8 tools/release.py clean --dry-run
```

- Windows 新导出的包还会在隔离目录实跑「本机开服.cmd」，检查启动、回车关服和控制台意外关闭。使用 `--graphics` 还会让导出的 EXE 用临时资料启动标题画面，检查 120 帧后退出时的声音资源和意外存档。使用 `--long` 会检查端口被占用和账本损坏时的提示，再在该服务上打好友、快速和排位三场，核对两端战报与赛季落盘。如果 7900 已占用，会在报告中注明跳过本机脚本，常规联机测试仍用系统分配的临时端口。
- `--long` 追加按 `relay.csv` 连接上限运行的回环并发对战、两条远航路线、三位初始伙伴从一枚徽章开始的水道、沙海和北岸旅程、同档走完主线与五条旅行线再集齐 30 枚风物印的连续游玩检查、大型存档、预设阵容循环赛、家族单挑模拟和高次数试炼。`--graphics` 追加鼠标交互、地图点击范围、竞技场、沙海与北岸巡演场景检查。需要更新平衡报告时另行运行 `godot --headless --path . --script tests/simulate.gd -- --write`。
- `--upgrade-from` 指定本机可信的 V1.7、V1.8 或 V1.9 EXE 或完整发布 ZIP。用旧程序生成隔离存档，再由当前源码或成品读取并比对。同步检查 V1.7 的 13 张、V1.8 的 17 张或 V1.9 的 21 张表中的旧编号、名称或关联字段，并逐条核对旧版的升级学招关系。需要调整旧编号或重命名时，先确认迁移规则和测试预期。PowerShell 参数为 `-UpgradeFrom`。版本升级后可直接传入 `local-archive/versions/Windbell-v1.9.0-Windows.zip`，无需长期保留旧程序副本。
- `--package` 指定已有 EXE。用于打包时只读该输入，跳过重新导出。快速复核可加 `--skip-game-checks`，仍校验数据库、手册时效、成品和压缩包。正式发布建议使用默认流程。
- `--keep-logs` 在本次报告中加入完整控制台输出。PowerShell 对应 `-KeepLogs`、`-SkipGameChecks` 和 `-Jobs`。仅测试清理及发布保护可运行 `python -B -X utf8 tests/test_release.py`。

### 清理与保留规则

| 文件 | 处理方式 |
| --- | --- |
| 临时导出、测试存档、日志和手册对照文件 | 每次使用独立的 `tests/.runs/wb-…/`。正常完成、报错、可捕获的中断均会清理。强行关机后，下次运行会回收已满 24 小时、标记有效、未被占用的工作区。 |
| 当前游戏与 ZIP | `Play/` 保留可直接玩的 EXE 和可分发的完整 ZIP。逐项比对文件名与 SHA-256，内容相同时复用已有包。导出前与发布前会比对游戏脚本、配置、素材与数值表，期间输入发生变化会停止替换。 |
| 上一个构建 | 同版本内容有变时，`local-archive/rollback/` 保留最近一份受管理的旧 ZIP。需要回退可将它解压至独立目录。升级版本时，旧版 ZIP 验证后存入 `local-archive/versions/`，只清理能从已归档 ZIP 恢复且内容未变的旧 EXE。 |
| 测试结果 | `local-archive/reports/` 中每种操作各保留最近的成功和失败报告。`last-release.json` 用于核对受管理文件，缺失或不匹配时会保守处理。 |
| 手工资料与异常文件 | 不按后缀或日期清扫整个项目。保留源文件、原画、玩家存档、历史归档和手工指定的截图等成果。遇到未知文件、链接或中断恢复副本时保留并提示。 |

`clean --dry-run` 只预览上表中可回收的临时工作区，去掉 `--dry-run` 即可立即执行同一规则。自动清理随这些脚本运行。直接从 Godot 编辑器导出或自行复制文件不触发清理。完整的发布步骤、测试报告和回退保障由上述入口提供。

历史资料包括[开发手册](docs/开发手册.md)、[潮灯港手册](docs/潮灯港手册.md)、[双帆海峡](docs/双帆海峡.md)和[主线指南](docs/风铃归湾.md)。旧版本快捷键和数值以当前试玩指南、游戏内提示及数据表为准。

## 资源工具

新增像素原画及生成提示词在[极光巡演与北辰杯素材说明](art-source/aurora/README.md)、[沙海与竞技场素材说明](art-source/sand/README.md)、[水道与风物馆素材说明](art-source/river/README.md)、[云岭线素材说明](art-source/rail/README.md)、[岛屿素材说明](art-source/isles/README.md)和 [场景素材说明](art-source/panoramas/README.md)。美术导入器放在 `tools/`。音频重建需要 Python、NumPy 和 SciPy。先运行 `python tools/compose.py` 和 `python tools/score.py`，再运行 `python tools/check-audio.py`。重新导入 Godot 资源后再导出。

`tools/browser-guides.cjs` 提供额外的 Playwright 断网交互测试。切图检查按图组复用 `local-archive/previews/` 下的预览文件。
