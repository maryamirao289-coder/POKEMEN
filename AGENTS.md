# 星灵物语开发约定

- 游戏更新完成后使用项目现有入口验证。需要更新本地试玩包时运行 `python -B -X utf8 tools/release.py bundle`，它已包含常规回归。仅做测试时运行 `python -B -X utf8 tools/release.py check --with-guides`。涉及图形交互或长流程时可加 `--graphics` 或 `--long`。
- 测试和导出的临时文件使用 `tools/build_space.py` 的 `workspace` 管理。不要为每轮更新另外复制整个项目、压缩源码或新建带时间戳的 QA 目录。确需保留的手工截图和记录与临时工作区分开。
- 清理只针对本次已知产物及脚本可核实归属的旧产物。遇到 `KEEP` 提示先核对原因。保留玩家存档、原始素材、历史归档、手工文件和独立项目 `Arena/`。
