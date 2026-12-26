# 星灵物语 · 风铃湾

**V1.8.0　洄声水道**　原创 2D 像素精灵 RPG。昨夜，水车停了，一群银白色的小鱼还在轮底逆流游动。搭上月影湖的乌篷船，沿稻田和芦苇荡向上游走，在入冬之前把八座鱼梯重新接通。

[出发之前](docs/出发之前.html) · [试玩指南](docs/风铃湾V1.8试玩指南.md) · [验证记录](docs/风铃湾V1.8测试记录.md) · [离线形态图鉴](docs/星灵形态图鉴.html) · [离线野外手册](docs/野外手册.html)

![洄声水道 · 水磨晨景](docs/screenshots/title18.png)

## 从这里开始

本地试玩请双击 `Play/Windbell-v18.exe`。也可以解压 `Play/Windbell-v1.8.0-Windows.zip`，打开其中的「出发之前.html」查看图文说明和离线资料。构建包只保存在本机。源代码从 Godot 4.7.1 打开根目录的 `project.godot`，等待资源导入后按 F5。导出 Windows 版本需要匹配的导出模板。

1. **新旅程**　标题页选择新游戏。在风铃湾南边的高草里收服两位伙伴，去村东挑战暮星鸮。V 打开旅行任务，跟随「风铃归湾」。高草按步判定遭遇，R 可以切换避敌。
2. **洄声水道**　取得一枚徽章后从月影湖上船，或按 V 翻到第五页追踪「逆流的月牙」。先走稻浪圩、灯芯荡两条支流。去焙泉坊前需取得第二枚徽章。开闸后有鱼碑、钓台与宝箱，L 的河岸钓记可以直达昼夜钓点。
3. **风物集印**　按 O，或从 L 手记顶部点「集印册」。在水道和云岭线的十六间小馆调查展品、翻阅笔记、辨认来访星灵。每一枚印记都附有一段往事。J 查看调查委托与奖励。
4. **旧版接续**　若没有 V1.8 自动档，游戏会依次检查 V1.7、V1.6、V1.5、V1.4 的旧记录。旧文件只读，进度写入新版。F6 进入三份手动存档、近期留档和旧版档案。游玩前可先另存一个手动档。

| 洄声水道 | 沿途玩法 |
| --- | --- |
| ![焙泉坊](docs/screenshots/river18.png) | ![双月闸](docs/screenshots/lock18.png) |
| ![两次分岔的水道航图](docs/screenshots/atlas18.png) | ![蓝冰瀑钓鱼](docs/screenshots/bite18.png) |
| ![洄音水磨](docs/screenshots/gallery18.png) | ![认出小访客](docs/screenshots/quiz18.png) |
| ![风物集印册](docs/screenshots/album18.png) | ![河岸钓记](docs/screenshots/fishing18.png) |
| ![道具速查](docs/screenshots/finder18.png) | ![溯星源对战](docs/screenshots/battle18.png) |

## 本版内容

- **星灵和招式**　337 个家族共 642 个独立图鉴编号。本版新增 64 个家族、128 个形态，接续编号 515 至 642。全作有 240 招、6,387 条升级学习关系和 60 本技能书。新增「溯、截、沐、洄」四种效果。每位伙伴同时携带最多 4 招，等级上限 50。
- **战斗**　Q 手选换人，H 指定用药对象，B 查看收服球。按 F 看招式效果、命中和预估伤害。16 种收服道具会依据时段、环境、属性和战况获得不同加成。Y 查看 16 位珍稀伙伴和 16 场神兽试炼。
- **道具和工坊**　128 种道具、60 张配方。按 H、B 或 C 进入相应菜单，按 F 打开速查，按 T 过滤。背包里按 T 找适用伙伴，工坊里按 T 追踪配方和份数。点材料会指引前往产地或打开商店。
- **旅行**　38 个地表区域、45 条旅行任务、54 项调查委托、37 位训练师。大陆的 14 片区域相连，另外有港口、洞穴、室内、8 座邮岛、8 座车站和 8 片水域。从潮灯港西渡口走候风邮路，在古矿场东南站台乘云岭线列车。
- **控制**　点击地面、路牌、人物或小地图自动寻路。G 查航图，Tab 换线路，滚轮缩放，拖动平移。V 点击目标出发，普通对话和战斗结束后接续路线，右键取消。F11 切换全屏。
- **收藏和队伍**　I 查相邻进化形态、技能和栖息地。只出现成年形态的家族可以通过育幼补齐。Q 再按 C 进入仓库与编队，支持按属性、图鉴编号、收藏筛选，以及五份常用阵容。最多 6 位同行。
- **声音和画面**　33 首主题曲、7 种环境声、36 种提示和战斗音效。设置中 R 打开唱片架，C 切换三种标题风景。野外战斗有 44 幅像素场景，馆内窗景和河钓会使用所在地区的画面。

## 工程结构

| 文件或目录 | 用途 |
| --- | --- |
| `Main.tscn`、`game.gd` | 入口、状态及输入分发 |
| `systems/` | 数据读取、战斗、任务、寻路、成长、商店和存档 |
| `view/` | 像素地形与角色绘制、场景预热、对战演出和界面 |
| `design/` | CSV 数值源表、编译器、平衡模拟报告和美术清单 |
| `data/` | 编译出的 `balance.json`、地图和导航连接 |
| `assets/spirits/`、`music/` | 642 张独立精灵 PNG 与 76 个声音文件 |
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
| 风物馆线索、答案、赠礼与室内陈设 | `exhibits.csv`、`harbor.csv` |
| 精灵图像和野外观察 | `art_manifest.csv`、`naturalist.csv` |
| 场景音乐和音效 | `scores.csv`、`sounds.csv`、`soundscape.csv`、`mixer.csv` |

源数据中的家族 ID 和玩家看到的形态编号用途不同。学招、分布和剧情引用家族 ID。形态编号由编译器按家族和进化次序生成，供图鉴收录。维护现有档案时应保持旧 ID 稳定，涉及重排时同时更新存档迁移与测试。

## 数据与开发

修改 CSV 后运行 `更新数据.cmd` 或编译器，再同步手册。地图与场景连接 JSON 独立维护，云岭线、水道和室内地图在 `data/rail.json`、`data/river.json` 和 `data/harbor.json`，跨区连接在 `data/waypoints.json`。游戏运行只需导出包或 Godot，Node.js 用于更新和检查离线手册。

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
| [运行测试.cmd](运行测试.cmd) | 运行清理与发布保护测试、数值检查、51 组游戏回归、离线手册校验和查表对照。 |
| [发布游戏.cmd](发布游戏.cmd) | 导出独立 EXE，执行上述回归和成品启动、资源、存读档检查，核对 ZIP 的 7 个文件后更新 `Play/`。只做本地发布。 |

无须在发布前单独运行一遍测试。可在项目根目录用命令行加参数。找不到 Godot 时传入 `--godot "控制台程序完整路径"`，PowerShell 入口使用 `-Godot`。默认最多同时运行两组后台回归，低配置机器可用 `--jobs 1` 改为串行。图形检查需要可用桌面。

```powershell
.\运行测试.cmd --package Play/Windbell-v18.exe --long --graphics
.\发布游戏.cmd --long --graphics
./tools/check-game.ps1 -Package Play/Windbell-v18.exe -WithGuides -Long -Graphics
./tools/bundle.ps1 -Package Play/Windbell-v18.exe
python -B -X utf8 tools/release.py clean --dry-run
```

- `--long` 追加两条远航路线、三位初始伙伴从一枚徽章开始的水道旅程、同档走完主线与三条旅行线再集齐风物印的连续游玩检查、大型存档、对战模拟和高次数试炼。`--graphics` 追加鼠标交互和地图点击范围检查。需要更新平衡报告时另行运行 `godot --headless --path . --script tests/simulate.gd -- --write`。
- `--upgrade-from` 指定本机可信的 V1.7 EXE 或完整发布 ZIP。用旧程序生成隔离存档，再由当前源码或成品读取并比对。同步检查 13 张表中的旧编号、名称或关联字段，并逐条核对旧版的升级学招关系。需要调整旧编号或重命名时，先确认迁移规则和测试预期。PowerShell 参数为 `-UpgradeFrom`。版本升级后可直接传入 `local-archive/versions/Windbell-v1.7.0-Windows.zip`，无需长期保留旧程序副本。
- `--package` 指定已有 EXE。用于打包时只读该输入，跳过重新导出。快速复核可加 `--skip-game-checks`，仍校验数据库、手册时效、成品和压缩包。正式发布建议使用默认流程。
- `--keep-logs` 在本次报告中加入完整控制台输出。PowerShell 对应 `-KeepLogs`、`-SkipGameChecks` 和 `-Jobs`。仅测试清理及发布保护可运行 `python -B -X utf8 tests/test_release.py`。

### 清理与保留规则

| 文件 | 处理方式 |
| --- | --- |
| 临时导出、测试存档、日志和手册对照文件 | 每次使用独立的 `tests/.runs/wb-…/`。正常完成、报错、可捕获的中断均会清理。强行关机后，下次运行会回收已满 24 小时、标记有效、未被占用的工作区。 |
| 当前游戏与 ZIP | `Play/` 保留可直接玩的 EXE 和可分发的完整 ZIP。逐项比对文件名与 SHA-256，内容相同时复用已有包。 |
| 上一个构建 | 同版本内容有变时，`local-archive/rollback/` 保留最近一份受管理的旧 ZIP。需要回退可将它解压至独立目录。升级版本时，旧版 ZIP 验证后存入 `local-archive/versions/`，只清理能从已归档 ZIP 恢复且内容未变的旧 EXE。 |
| 测试结果 | `local-archive/reports/` 中每种操作各保留最近的成功和失败报告。`last-release.json` 用于核对受管理文件，缺失或不匹配时会保守处理。 |
| 手工资料与异常文件 | 不按后缀或日期清扫整个项目。保留源文件、原画、玩家存档、历史归档和手工指定的截图等成果。遇到未知文件、链接或中断恢复副本时保留并提示。 |

`clean --dry-run` 只预览上表中可回收的临时工作区，去掉 `--dry-run` 即可立即执行同一规则。自动清理随这些脚本运行。直接从 Godot 编辑器导出或自行复制文件不触发清理。完整的发布步骤、测试报告和回退保障由上述入口提供。

历史资料包括[开发手册](docs/开发手册.md)、[潮灯港手册](docs/潮灯港手册.md)、[双帆海峡](docs/双帆海峡.md)和[主线指南](docs/风铃归湾.md)。旧版本快捷键和数值以当前试玩指南、游戏内提示及数据表为准。

## 资源工具

新增像素原画及生成提示词在 [水道与风物馆素材说明](art-source/river/README.md)、[云岭线素材说明](art-source/rail/README.md)、[岛屿素材说明](art-source/isles/README.md)和 [场景素材说明](art-source/panoramas/README.md)。美术导入器放在 `tools/`。音频重建需要 Python、NumPy 和 SciPy。先运行 `python tools/compose.py` 和 `python tools/score.py`，再运行 `python tools/check-audio.py`。重新导入 Godot 资源后再导出。

`tools/browser-guides.cjs` 提供额外的 Playwright 断网交互测试。切图检查按图组复用 `local-archive/previews/` 下的预览文件。
