# 星灵物语 · 风铃湾

**V1.7.0**　原创 2D 像素精灵 RPG。穿过风铃湾南边的草丛，听沿途居民哼唱古铃的旋律，到潮灯港修好雾灯，再到双帆海峡点灯。取得第一枚徽章后，可以从潮灯港西渡口登船，带着失落的信件沿候风邮路走访八座岛。拿到第二枚徽章后，可以去古矿场东南站台，搭上驶往天河雪脊的列车。大陆的 14 片区域相连，港口、岛屿、车站、洞穴与室内都有各自的入口。

[出发之前](docs/出发之前.html) · [试玩指南](docs/风铃湾V1.7试玩指南.md) · [验证记录](docs/风铃湾V1.7测试记录.md) · [离线形态图鉴](docs/星灵形态图鉴.html) · [离线野外手册](docs/野外手册.html)

![云岭线第五站 · 浮云花圃](docs/screenshots/rail17.png)

## 从这里开始

本机提供 Windows 单文件和完整压缩包。可以解压 `Play/Windbell-v1.7.0-Windows.zip`，打开其中的「出发之前.html」查看图文说明和离线资料。直接玩请双击 `Play/Windbell-v17.exe`。本地构建不入版本库。标题页可以开始新游戏、继续自动档、读取手动档或调整设置。选择新伙伴会写入新版自动档，想保留进度可先在地图按 F6 另存。

从源码运行时，用 Godot 4.7.1 打开根目录的 `project.godot`，等待资源导入完毕后按 F5。导出 Windows 版本需要匹配的导出模板，项目已配置 Windows 预设，游戏资源内嵌在单个 EXE 中。

| 探索 | 对战 |
| --- | --- |
| ![云岭线地图](docs/screenshots/atlas17.png) | ![天河雪脊对战](docs/screenshots/battle17.png) |
| ![伙伴编队](docs/screenshots/box17.png) | ![神兽备战](docs/screenshots/prep17.png) |

## 本版重点

- **云岭线**　V 第四页追踪「春天的第一列车」。在八座车站沿线查访、对战、核实记录。首访乘车，再访可快速旅行。主线与邮路可以分开推进。
- **探索**　点击路面、居民、悬浮标记和小地图寻路。V 选择任务，G 查航图并可直接前往目标。对话和战斗结束后会继续引路。R 可切换避敌。
- **收集**　273 个家族、514 个独立图鉴编号。I 能查看相邻进化形态、技能和栖息地。只有成年形态出没的家族可以通过会馆育幼补齐。双岛归航后解锁寻踪笛。
- **战斗**　等级上限 50，最多 6 位同行伙伴。216 招、4,561 条升级学习关系和 48 本技能书，每位同时携带最多 4 招。开招前可查看招式效果、属性倍率、命中与预估伤害。可手选替补、用药对象和收服球。
- **队伍**　Q 再按 C 打开编队，可按属性、图鉴编号、收藏等查找伙伴。按 L 记录或调用五份常用阵容。训练师挑战对话和异闻页按 F 查看对手与首发匹配。
- **异闻**　16 位神兽和 16 位珍稀伙伴各有独立会合点。Y 预览时段、天气及见证人。神兽需要通过试炼，每场都有单独的周期机制。
- **进度**　36 条可追踪任务、39 项调查委托、29 位训练师。旧版进度可只读接续。自动档与三份手动档之外，读档和新游戏前最多保留三份历史进度。
- **邮路**　8 座岛和 8 间邮舍各有信灯、来信、居民与当地特产。100 种道具、40 张制作配方。高草按步判定遭遇，天候与引灵香气影响概率。
- **声音**　28 首主题曲、7 种环境声、36 种提示和战斗音效。设置中按 R 打开唱片架，按 C 切换标题主题。

## 工程结构

| 文件或目录 | 用途 |
| --- | --- |
| `Main.tscn`、`game.gd` | 入口、状态及输入分发 |
| `systems/` | 数据读取、战斗、任务、寻路、成长、商店和存档 |
| `view/` | 像素地形与角色绘制、场景预热、对战演出和界面 |
| `design/` | CSV 数值源表、编译器、平衡模拟报告和美术清单 |
| `data/` | 编译出的 `balance.json`、地图和导航连接 |
| `assets/spirits/`、`music/` | 514 张独立精灵 PNG 与 71 个声音文件 |
| `art-source/` | 原始美术素材，跳过导入 |
| `tools/`、`tests/` | 离线图鉴生成器、回归入口、游戏测试和诊断脚本 |
| `docs/` | 试玩与测试记录、离线手册、历史版本资料 |

## 数值从哪里改

| 调整目标 | `design/` 下的源表 |
| --- | --- |
| 成长、进化、个体和种族 | `spirits.csv`、`stats.csv`、`growth.csv`、`potential.csv`、`training.csv` |
| 招式、升级学习、属性和天气加成 | `skills.csv`、`learn.csv`、`matrix.csv`、`climates.csv` |
| 伤害、能量、异常、首领和试炼 | `combat.csv`、`rules.csv`、`tactics.csv`、`campaign.csv`、`guardians.csv`、`trials.csv` |
| 物价、初始背包、收服球和战斗补给 | `items.csv`、`economy.csv`、`starting.csv`、`balls.csv`、`remedies.csv` |
| 遭遇、时钟、地貌和海域 | `zones.csv`、`encounters.csv`、`field.csv`、`biomes.csv`、`harbor.csv`、`caves.csv`、`ocean.csv` |
| 育幼、定向寻踪、异闻和见证人 | `nursery.csv`、`survey.csv`、`omens.csv`、`witnesses.csv` |
| 追踪、手记和奖励 | `itinerary.csv`、`trails.csv`、`quests.csv`、`errands.csv`、`voyage.csv`、`discoveries.csv` |
| 岛屿、信灯、工坊和驿单 | `isles.csv`、`lenses.csv`、`stations.csv`、`recipes.csv`、`signals.csv`、`mailrun.csv`、`salvage.csv`、`crew.csv` |
| 云岭线、车站、编队与存档 | `railway.csv`、`railstops.csv`、`navigation.csv` |
| 场景音乐和音效 | `scores.csv`、`sounds.csv`、`soundscape.csv`、`mixer.csv` |

源数据中的家族 ID 和玩家看到的形态编号用途不同。学招、分布和剧情引用家族 ID。形态编号由编译器按家族和进化次序生成，供图鉴收录。维护现有档案时应保持旧 ID 稳定，涉及重排时同时更新存档迁移与测试。

## 数据与开发

修改 CSV 后运行 `更新数据.cmd` 或编译器，再同步手册。地图与场景连接 JSON 独立维护，云岭线地图在 `data/rail.json`，跨区连接在 `data/waypoints.json`。游戏运行只需导出包或 Godot，Node.js 用于更新和检查离线手册。

```powershell
godot --headless --path . --script design/build.gd
godot --headless --path . --script design/build.gd -- --check
node tools/refresh-guides.cjs
node tools/test-guides.cjs
```

Windows 用户可一次运行 46 组游戏测试。将 `godot` 换成本机控制台版 Godot 的完整路径即可。第二条命令额外检查打包内容、离线手册、不同等级的对战和神兽试炼。

```powershell
./tools/check-game.ps1 -Godot godot
./tools/check-game.ps1 -Godot godot -Package Play/Windbell-v17.exe -WithGuides -Long
```

图形模式下还可用 `godot --path . --script tests/pointer.gd` 检查鼠标交互，用 `godot --path . --script tests/hitboxes.gd` 核对场景标记与小地图的目标位置。测试用独立临时存档，日志写入 `local-archive/`。需要主动更新平衡报告时运行 `godot --headless --path . --script tests/simulate.gd -- --write`。不带 `--write` 只检查结果。

历史资料包括[开发手册](docs/开发手册.md)、[潮灯港手册](docs/潮灯港手册.md)、[双帆海峡](docs/双帆海峡.md)和[主线指南](docs/风铃归湾.md)。旧版本快捷键和数值以当前试玩指南、游戏内提示及数据表为准。

## 资源和发布

新增像素原画及生成提示词在 [云岭线素材说明](art-source/rail/README.md)、[岛屿素材说明](art-source/isles/README.md)和 [场景素材说明](art-source/panoramas/README.md)。美术导入器放在 `tools/`。音频重建需要 Python、NumPy 和 SciPy。先运行 `python tools/compose.py` 和 `python tools/score.py`，再运行 `python tools/check-audio.py`。重新导入 Godot 资源后再导出。

`./tools/bundle.ps1 -Godot godot -Package Play/Windbell-v17.exe` 可生成包含单文件游戏、试玩指南、三份离线工具和许可文本的本地压缩包，打包后自动逐项核对文件内容。`tools/browser-guides.cjs` 提供额外的 Playwright 断网交互测试。
