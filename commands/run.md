# /forge:run — 自动执行当前任务（入口 2/3）

读取 `${CLAUDE_PLUGIN_ROOT}/skills/forge-run/SKILL.md` 并严格按其执行；`$ARGUMENTS` 原样传入。

> 直读文件而非 Skill 工具调用：forge-run 标记了 `disable-model-invocation`（仅用户显式触发），本命令即该显式触发。
