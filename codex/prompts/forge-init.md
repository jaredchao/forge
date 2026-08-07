# /forge-init — 初始化项目上下文

> 日常请用统一入口 `/forge-start`（它会在需要时自动初始化）；本命令是初始化的直接入口，语义同 Claude 版 `/forge:init`。

按顺序执行：

1. 读取 `~/.codex/forge/codex/HOST-ADAPTER.md`，本次执行中读到的**所有** Forge 流程文件都应用其映射规则（注意「项目上下文入口」节：生成 `CLAUDE.md` 的同时在项目根创建 `AGENTS.md` symlink）。
2. 读取 `~/.codex/forge/commands/init.md`，严格按其执行。`$ARGUMENTS` 原样作为该文件定义的 `$ARGUMENTS` 传入。
