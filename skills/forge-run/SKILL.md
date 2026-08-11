---
name: forge-run
description: Forge 自动开发入口。仅在用户明确说出「forge run / 继续 forge 开发 / 开始自动开发」或使用宿主命令 /forge:run 时使用——这是长时间无人值守的开发流程，不要因为任务看起来相关就自行触发。从 RUN_STATE.md 续跑当前任务，逐 feature 走 N1-N8 完整流程直到全部完成。
disable-model-invocation: true
---

# forge-run — 自动执行当前任务（入口 2/3）

用户输入中的路径参数记为 `PROJECT_DIR`；未提供则取当前工作目录（cwd）。可带 `--feature {N}.{feature-name}` 或 `--stage {implement|review|qa|security}`（`verify` 为 `review` 的向后兼容别名）。

从 `RUN_STATE.md` 续跑当前任务，跑完一个继续下一个，直到全部 feature 完成。全程自动推进，无需用户逐步确认。

**按本目录 `engine.md` 的流程图逐节点执行**——N1–N8、恢复校验、选道（solo/standard/swarm）、两档门禁、立法权过滤、单写入者、并行 worktree 前置、暂停规则、以及 `--feature` / `--stage` 的语义全部以该文件为准（节点细则在本目录 `nodes/` 下，按需读取）。

完成后置 `STATUS.phase = READY_TO_RELEASE`，提示用 forge-status 查看、forge-retro 复盘。

## 命名与派发说明（宿主中立）

- 流程文档中的 `/forge:xxx` 指对应入口：有斜杠命令的宿主用命令触发，没有的宿主由用户自然语言触发对应 skill（forge-run / forge-start / forge-status / forge-retro）。
- 「派发 subagent」= 用宿主的隔离上下文 agent 机制（如 Claude Code 的 Agent 工具、Codex 的 spawn_agent）创建子 agent，把指定的角色指令文件（实现 = `forge-implementer/dispatch-prompt.md`，验证 = reviewer/security/qa 各自的 `dispatch-prompt.md`）与上下文拼成其完整 prompt。子 agent 不继承主会话历史。
- 宿主的并发上限与本流程的并行上限（Swarm ≤3–4）取更严格者。
