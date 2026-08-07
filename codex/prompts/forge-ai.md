# /forge-ai — Forge 自动开发（内部引擎/高级入口）

> 日常请用 `/forge-run`；本命令是 N1–N8 引擎的直接入口，语义同 Claude 版 `/forge:ai`。

按顺序执行：

1. 读取 `~/.codex/forge/codex/HOST-ADAPTER.md`，本次执行中读到的**所有** Forge 流程文件（含 `commands/forge-ai-nodes/` 各节点、skill、prompt 模板）都应用其映射规则。
2. 读取 `~/.codex/forge/commands/ai.md`，严格按其流程图逐节点执行。`$ARGUMENTS` 原样作为该文件定义的 `$ARGUMENTS` 传入（含 `--feature` / `--stage`）。
