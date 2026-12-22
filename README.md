# 星灵物语 · 风铃湾

原创 2D 像素精灵 RPG。当前版本 **V1.2 风铃归湾**。主线覆盖 14 个地区，港口支线包含两层洞穴、两个室内场景和三个隐藏地点。113 个物种可学习 132 种招式，回声洞里有三种独有伙伴。

![跨区步行](docs/screenshots/prize12.png)

**V 旅途手记**　[查看任务界面](docs/screenshots/journal12.png)。点击一行，或用上下键选择后确认，即可追踪主线、雾灯、漂流邮袋和六条地区委托。战斗结算或对话结束后自动续走，任务推进后自动前往下一站。战败回村、手动移动或右键会停止导航。悬停任务预览奖励，完成后自动到账。任务进度与选择随存档保留。

**G [群岛航图](docs/screenshots/atlas12.png)**　滚轮或加减键缩放，拖动海面或用方向键平移。底部可导航至港口、海峡和两座岛。点击已开放地区步行，右键停止。M 仍可快速旅行。小地图上白点是自己，黄色是本区目标或下一处出口，点击可移动，N 切换显示。步行会优先绕开草丛，仍有机会遇敌。

缩放、平移、奖励提示时长与雾灯奖励在 `design/atlas.csv`，双岛与邮袋奖励在 `design/voyage.csv`。导航成本、集合点及队伍门槛在 `design/guidance.csv`，支线顺序、台词及奖励在 `design/trails.csv`。调整后重建数据库。场景连接与地标坐标由 `data/waypoints.json` 直接加载。

[鼠标寻路、背包与稀有度](docs/旅行指南.md) · [地区分布](docs/screenshots/travel10.png)

[出海、钓鱼、存档与鼠标操作](docs/双帆海峡.md)

[修灯铺](docs/screenshots/v8forge.png) · [航海馆](docs/screenshots/v8hall.png) · [潮灯港](docs/screenshots/v7town.png)

## 开始游戏

使用支持 SHA-256 仓库的 Git 克隆本项目，在 Godot 4.7.1 中导入根目录的 `project.godot`，等资源导入完成后按 F5 运行。游戏所需像素图、音乐和数据库都已纳入版本管理。

在 Windows 上导出时，安装与编辑器匹配的导出模板，选择已有的 Windows 预设。默认导出到 `Play/Windbell-v12.exe`。本地构建不随源码提交。

点击地面寻路，点击居民自动接近并交谈，右键停止。H 背包，Q 队伍，I 图鉴，B 商店。方向键或 WASD 移动，E 互动，空格确认，Esc 返回，L 查看手记，G 查看路网，M 快速旅行。前往风铃湾红顶杂货铺南边的栈道，按 E 开始港口支线。

[潮灯港手册](docs/潮灯港手册.md) · [探索手册](docs/探索手册.md) · [主线指南](docs/风铃归湾.md) · [数值设计手册](docs/开发手册.md)

| 精灵对战 | 回声洞 |
| --- | --- |
| ![对战](docs/screenshots/duel6.png) | ![回声洞](docs/screenshots/v7cave.png) |

## 工程结构

| 路径 | 用途 |
| --- | --- |
| `Main.tscn`、`game.gd` | 入口与游戏状态 |
| `systems/`、`view/` | 战斗、存档、剧情、地图逻辑和像素绘制 |
| `design/` | 物种、招式、学习关系等 CSV 源表及校验脚本 |
| `data/` | 编译后的数值库和地图 JSON |
| `assets/spirits/`、`music/` | 226 张游戏像素图与 4 首配乐 |
| `art-source/spirits/` | 原始精灵插画，Godot 跳过导入 |
| `tools/`、`tests/` | 配乐生成器与独立存档回归测试 |
| `docs/` | 操作指南、历史文档、离线图鉴与实机截图 |

## 修改与验证

修改源表后运行 `更新数据.cmd` 或执行 `godot --headless --path . --script design/build.gd`，将源表和更新后的 `data/balance.json` 一起提交。地图 JSON 单独维护。以下命令中的 `godot` 可替换为本机 Godot 控制台程序路径。

```powershell
godot --headless --path . --import
godot --headless --path . --script design/build.gd -- --check
godot --headless --path . --script tests/v4.gd
godot --headless --path . --script tests/story.gd
godot --headless --path . --script tests/realm.gd
godot --headless --path . --script tests/harbor.gd
godot --headless --path . --script tests/cave.gd
godot --headless --path . --script tests/ocean.gd
godot --headless --path . --script tests/interface.gd
godot --headless --path . --script tests/guide.gd
```

`tests/simulate.gd` 会重写平衡报告，单独运行。运行 `node tools/refresh-guides.cjs` 同步两本离线图鉴。旧版本手册仅供参考。运行存档位于 Godot 的 `user://`，V1.2 沿用 V0.9 的 `windbell9.json`，启动时兼容 V0.8 及更早版本的进度。

## 版本管理

保留 Godot 的 `.uid` 和 `.import` 元数据。缓存、导出程序、临时文件与本机历史归档由 Git 忽略。发布新版前更新导出预设和手册，回归通过后再提交并打版本标签。
