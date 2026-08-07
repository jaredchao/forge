# /forge-status — 查看进度与下一步（入口 3/3，纯只读）

按顺序执行：

1. 读取 `~/.codex/forge/codex/HOST-ADAPTER.md`，本次执行中读到的**所有** Forge 流程文件都应用其映射规则。
2. 读取 `~/.codex/forge/commands/status.md`，严格按其执行（纯只读，不写任何文件）。`$ARGUMENTS` 原样作为该文件定义的 `$ARGUMENTS` 传入。
