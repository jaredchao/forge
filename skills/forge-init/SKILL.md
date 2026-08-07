---
name: forge-init
description: Forge 项目上下文初始化（高级入口）。当用户只想初始化项目上下文（.claude/ 门面与 rules/、根目录 AGENTS.md symlink）、说「forge init」或使用宿主命令 /forge:init 时使用。日常入口是 forge-start，它会在需要时自动调用本步。
---

# forge-init — 项目上下文初始化（高级入口）

> 日常请用统一入口 forge-start（它会在需要时自动初始化）。单独运行仅用于只初始化项目上下文。

读取 `../forge-start/init.md` 并严格按其执行；用户输入原样传入。
