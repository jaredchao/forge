---
name: forge-prd
description: Forge 规格生成（高级入口）。当用户要直接从需求文档生成 requirements/design/tasks 三件套、说「forge prd」或使用宿主命令 /forge:prd 时使用。日常入口是 forge-start，它会自动判断新建/变更并调用本流程。
---

# forge-prd — 需求文档 → 开发规格生成（高级入口）

> 日常请用统一入口 forge-start（它自动判断新建/变更并调用本流程）。

读取 `../forge-start/prd.md` 并严格按其执行（新建/变更模式判断以该文件为准）；用户输入原样传入。
