# /forge-run — Forge 自动执行当前任务（入口 2/3）

按顺序执行：

1. 读取 `~/.codex/forge/codex/HOST-ADAPTER.md`，本次执行中读到的**所有** Forge 流程文件（commands、节点、skill、prompt 模板）都应用其映射规则。
2. 读取 `~/.codex/forge/commands/run.md`，严格按其执行。`$ARGUMENTS` 原样作为该文件定义的 `$ARGUMENTS` 传入。
