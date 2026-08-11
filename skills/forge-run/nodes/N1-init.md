# N1: 初始化

1. 从 `$ARGUMENTS` 取 `PROJECT_DIR`。未提供 → cwd。验证存在且可访问。
2. 扫描 `{PROJECT_DIR}/docs/specs/` 下编号目录（`1.xxx/`、`2.xxx/`），按编号排列。每个 feature 目录须含 requirements.md、design.md、tasks.md。
3. 加载项目门面：`{PROJECT_DIR}/AGENTS.md`，无则 `.claude/CLAUDE.md`；加载 `.claude/rules/`。
4. 加载 `CONTEXT.md` 术语表与 `docs/adr/`（如存在）。运行期对两者只读，新术语/新决策走提议。
5. 感知 Memory：检查 `docs/specs/memory/INDEX.md` 是否存在。不加载 `LESSONS.md`（不参与检索）。
6. 加载 `STATUS.md`：不存在 → 按扫描结果创建（phase 取 READY_TO_RUN 或 IN_PROGRESS）。
7. 加载 `RUN_STATE.md`：不存在 → 创建 `stage: IDLE` 初始版；存在且有活动单元 → 交 N2 恢复校验。
8. 记录恢复基线到 RUN_STATE：`git_commit`、`git_worktree`、`git_dirty_files`（porcelain 文件清单）。基线是快照，不是 clean 断言。
9. `METRICS.jsonl` 不存在时不创建。首次追加时自然生成。
