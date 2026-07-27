# /forge:run — 自动执行当前任务（入口 2/3）

`$ARGUMENTS` — 项目路径（记为 `PROJECT_DIR`）；未提供则取当前工作目录（cwd）。可带 `--feature {N}.{feature-name}` 或 `--stage {implement|verify|review|qa}`。

从 `RUN_STATE.md` 续跑当前任务，跑完一个继续下一个，直到全部 feature 完成。全程自动推进，无需用户逐步确认。

**按 `${CLAUDE_PLUGIN_ROOT}/commands/ai.md` 的流程图逐节点执行**——N1–N8、恢复校验、分级门禁、Router、单写入者、并行 worktree 前置、暂停规则、以及 `--feature` / `--stage` 的语义全部以该文件为准。

完成后置 `STATUS.phase = READY_TO_RELEASE`，提示用 `/forge:status` 查看、`/forge:retro` 复盘。
