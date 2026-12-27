# 星灵物语 · 风铃湾

**V1.9.0　逐星沙海与星铃竞技场**　原创 2D 像素精灵 RPG。跟着骆驼走进旧海，替杏姑送一封没有收件人姓名的信。或者约一个朋友，从全图鉴各选六位伙伴，打一场三局两胜的对决。

[试玩指南](docs/风铃湾V1.9试玩指南.md) · [验证记录](docs/风铃湾V1.9测试记录.md) · [出发之前](docs/出发之前.html) · [离线形态图鉴](docs/星灵形态图鉴.html) · [离线野外手册](docs/野外手册.html)

![逐星沙海标题画面](docs/screenshots/title19.png)

## 从这里开始

本地试玩请双击 `Play/Windbell-v19.exe`。也可以解压 `Play/Windbell-v1.9.0-Windows.zip`，打开其中的「出发之前.html」。三份 HTML 放在一起，断网时也能查图鉴、配队、做解谜练习。构建包只保存在本机。使用源码时请在 Godot 4.7.1 打开根目录的 `project.godot`，等待导入后按 F5。导出 Windows 版本需要匹配的导出模板。

- **和朋友对战**　在标题页按 P 或选「星铃竞技场」。建议从 3 对 3、均衡赛、单局和全图鉴开始。点「预设阵容」可直接试用一支战队。无需冒险进度。
- **第一次冒险**　新游戏从风铃湾出发。去村南的高草收服两位伙伴，到村东挑战暮星鸮。V 追踪「风铃归湾」，R 可以切换避敌。
- **去沙海**　拿到第一枚徽章后，在赤砂坡北口搭上驼队。也可以按 V 翻到第六页，追踪「写给慢行者的信」。到杏灯驿找杏姑，再调查小刷子旁的探方。
- **继续旧进度**　若还没有 V1.9 自动档，游戏依次尝试接续 V1.8、V1.7、V1.6、V1.5、V1.4 的记录。旧档只读，进度写入新版。F6 进入手动存档、近期留档和旧版档案。

## 星铃竞技场

| 大厅与配队 | 比赛与复盘 |
| --- | --- |
| ![竞技场大厅](docs/screenshots/league.png) | ![竞技场交锋](docs/screenshots/duel.png) |
| ![调整六人阵容](docs/screenshots/lineup.png) | ![阵容攻防分析](docs/screenshots/analysis.png) |

两人在同一台电脑上可以轮流操作，交接时会遮挡选择。两台电脑可在可信局域网里直连，房主选择规则后建立房间，另一方使用相同版本输入房主的 IPv4 地址。使用 TCP 7896，无需公网映射。单人可选三档难度、12 支预设队，或带同一队连续闯过四轮，争夺三座奖杯。

| 选择 | 玩法 |
| --- | --- |
| 队伍和场次 | 1 对 1、3 对 3、6 对 6、6 选 3，单局或三局制。提供四座场馆，可指定天气或关闭天气影响。 |
| 赛制 | 均衡赛按比例统一种族值总量。原力赛沿用冒险种族值与进化加成。幼体赛限定可进化家族的初始形态。全员 50 级，个体值统一。 |
| 选取范围 | 从全图鉴或随机的 18 个共享家族中独立选队。每方同一家族限一位，选装备与四招，至少保留一招零消耗攻击。 |
| 配队 | T 查看 12 种属性的攻防覆盖，R 锁定。阵容可存 12 份，支持用队码在离线手册与游戏之间传递。 |
| 对战 | 1 到 4 选招，Q 换人，L 看战报。主动换人优先，倒下时手选替补。三局制局间可以重选首发。 |
| 回放 | 「我的战绩」中可回看最近 12 场。左右逐步，空格暂停，Tab 换边，F 调速，Page Up 和 Page Down 切换局次。 |

**六选三**　在「出战位」切换到 6 选 3。锁定六人名单后，查看对方公开的形态与属性，按出场顺序暗选三位。先选的伙伴首发。每局可以重选三位，回放会还原各局出场名单。

| 局间选将 | 换边复盘 |
| --- | --- |
| ![六选三](docs/screenshots/selection.png) | ![换边回看比赛](docs/screenshots/review.png) |

阵容、战绩与回放写入独立的 `windbell_league.json`，不消耗冒险道具。联机为可信网络内的朋友直连，未提供公网匹配、反作弊服务或断线续局。各端使用同一套规则重算回合，数据不一致时中止比赛。

## 逐星沙海

| 驼道与沿途见闻 | 发掘与复原 |
| --- | --- |
| ![杏灯驿](docs/screenshots/desert.png) | ![深层拓本](docs/screenshots/deep.png) |
| ![沙海路线](docs/screenshots/sandmap.png) | ![杏驿化石室](docs/screenshots/lab.png) |
| ![长夜台](docs/screenshots/ruin7.png) | ![复原银杏颈](docs/screenshots/revive.png) |

八处遗迹有两段可以自由选择先后顺序的路线。完成月牙泉和风雕堡的拓本后，带两枚徽章去铜铃集。再从琉火窑与白棘甸寻到星陨坑，登上长夜台。集齐浅层拓本后回杏灯驿交信。结局会改变八处旧地的回访见闻。

- **发掘**　16 幅数字填图，左键填格、右键标空，F 逐格提示，Z 撤销，Esc 保存离开。浅层拓本推动剧情，深层首通给材料和同行经验。
- **复原**　先完成当地浅层，再按 L 选遗迹、Q 追踪居民委托。等到对应昼夜或天气，取得遗存后在研究室复原八个古代家族。O 打开集印册，三条线路共 24 枚风物印。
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

- **星灵与招式**　409 个家族、786 个独立图鉴编号。本版新增 64 个野生家族和 8 个古代家族，144 个形态接续编号 643 至 786。全作有 264 招、8,420 条升级学习关系和 72 本技能书，新增「拦、砺、映、引」四种效果。最多携带 4 招，等级上限 50。
- **战斗与工坊**　Q 手选换人，H 指定用药对象，B 查看收服率，F 预览招式。地图上用 H、B、C 打开背包、商店和工坊。共有 156 种道具，含 20 种收服球，工坊有 80 张配方。Y 查看 16 位珍稀伙伴和 16 场神兽试炼。
- **旅行**　46 个地表区域、54 条旅行任务、65 项调查委托、45 位训练师。大陆外有候风邮路、云岭线、洄声水道和逐星沙海。V 追踪，J 查看委托与奖励。
- **控制**　点击地面、路牌、人物或小地图自动寻路。G 查航图，Tab 切线路，滚轮缩放，拖动平移。普通对话和遭遇结束后接续路线，右键取消。F11 切换全屏。
- **收藏和队伍**　I 查进化形态、招式和栖息地。只出现成年形态的家族可以通过育幼补齐。Q 再按 C 进入编队，最多 6 位同行，另有五份冒险常用阵容。
- **声音和画面**　41 首主题曲、7 种环境声、36 种提示和战斗音效。设置中 R 打开唱片架，C 切换四种标题风景。共有 52 幅冒险战斗背景和 4 幅竞技场背景。

## 工程结构

| 文件或目录 | 用途 |
| --- | --- |
| `Main.tscn`、`game.gd` | 入口、状态及输入分发 |
| `systems/` | 数据读取、战斗、任务、寻路、成长、商店和存档 |
| `view/` | 像素地形与角色绘制、场景预热、对战演出和界面 |
| `design/` | CSV 数值源表、编译器、平衡模拟报告和美术清单 |
| `data/` | 编译出的 `balance.json`、地图和导航连接 |
| `assets/spirits/`、`music/` | 786 张独立精灵 PNG 与 84 个声音文件 |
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
| 竞技场规则、场地、预设阵容和巡回杯赛 | `league.csv`、`grounds.csv`、`lineups.csv`、`cups.csv` |
| 风物馆线索、答案、赠礼与室内陈设 | `exhibits.csv`、`harbor.csv` |
| 精灵图像和野外观察 | `art_manifest.csv`、`naturalist.csv` |
| 场景音乐和音效 | `scores.csv`、`sounds.csv`、`soundscape.csv`、`mixer.csv` |

源数据中的家族 ID 和玩家看到的形态编号用途不同。学招、分布和剧情引用家族 ID。形态编号由编译器按家族和进化次序生成，供图鉴收录。维护现有档案时应保持旧 ID 稳定，涉及重排时同时更新存档迁移与测试。

## 数据与开发

修改 CSV 后运行 `更新数据.cmd` 或编译器，再同步手册。地图与场景连接 JSON 独立维护，云岭线、水道、沙海和室内地图在 `data/rail.json`、`data/river.json`、`data/sand.json` 和 `data/harbor.json`，跨区连接在 `data/waypoints.json`。游戏运行只需导出包或 Godot，Node.js 用于更新和检查离线手册。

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
| [运行测试.cmd](运行测试.cmd) | 运行清理与发布保护测试、数值检查、55 组游戏回归、双进程对战、离线手册校验和查表对照。 |
| [发布游戏.cmd](发布游戏.cmd) | 导出独立 EXE，执行上述回归和成品启动、资源、存读档检查，核对 ZIP 的 7 个文件后更新 `Play/`。只做本地发布。 |

无须在发布前单独运行一遍测试。可在项目根目录用命令行加参数。找不到 Godot 时传入 `--godot "控制台程序完整路径"`，PowerShell 入口使用 `-Godot`。默认最多同时运行两组后台回归，低配置机器可用 `--jobs 1` 改为串行。图形检查需要可用桌面。

```powershell
.\运行测试.cmd --package Play/Windbell-v19.exe --long --graphics
.\发布游戏.cmd --long --graphics
./tools/check-game.ps1 -Package Play/Windbell-v19.exe -WithGuides -Long -Graphics
./tools/bundle.ps1 -Package Play/Windbell-v19.exe
python -B -X utf8 tools/release.py clean --dry-run
```

- `--long` 追加两条远航路线、三位初始伙伴从一枚徽章开始的水道和沙海旅程、同档走完主线与四条旅行线再集齐 24 枚风物印的连续游玩检查、大型存档、预设阵容循环赛、家族单挑模拟和高次数试炼。`--graphics` 追加鼠标交互、地图点击范围、竞技场和沙海场景检查。需要更新平衡报告时另行运行 `godot --headless --path . --script tests/simulate.gd -- --write`。
- `--upgrade-from` 指定本机可信的 V1.7 或 V1.8 EXE 或完整发布 ZIP。用旧程序生成隔离存档，再由当前源码或成品读取并比对。同步检查 V1.7 的 13 张或 V1.8 的 17 张表中的旧编号、名称或关联字段，并逐条核对旧版的升级学招关系。需要调整旧编号或重命名时，先确认迁移规则和测试预期。PowerShell 参数为 `-UpgradeFrom`。版本升级后可直接传入 `local-archive/versions/Windbell-v1.8.0-Windows.zip`，无需长期保留旧程序副本。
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

新增像素原画及生成提示词在[沙海与竞技场素材说明](art-source/sand/README.md)、[水道与风物馆素材说明](art-source/river/README.md)、[云岭线素材说明](art-source/rail/README.md)、[岛屿素材说明](art-source/isles/README.md)和 [场景素材说明](art-source/panoramas/README.md)。美术导入器放在 `tools/`。音频重建需要 Python、NumPy 和 SciPy。先运行 `python tools/compose.py` 和 `python tools/score.py`，再运行 `python tools/check-audio.py`。重新导入 Godot 资源后再导出。

`tools/browser-guides.cjs` 提供额外的 Playwright 断网交互测试。切图检查按图组复用 `local-archive/previews/` 下的预览文件。
