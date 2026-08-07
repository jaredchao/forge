# /forge-prd — 从需求文档生成规格三件套

> 日常请用统一入口 `/forge-start`；本命令是规格生成的直接入口，语义同 Claude 版 `/forge:prd`。

按顺序执行：

1. 读取 `~/.codex/forge/codex/HOST-ADAPTER.md`，本次执行中读到的**所有** Forge 流程文件都应用其映射规则。
2. 读取 `~/.codex/forge/commands/prd.md`，严格按其执行（新建/变更模式判断以该文件为准）。`$ARGUMENTS` 原样作为该文件定义的 `$ARGUMENTS` 传入。
