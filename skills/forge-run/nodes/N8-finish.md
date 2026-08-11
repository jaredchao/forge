# N8: 完成

所有 feature 的所有任务完成后执行。

## 1. 收尾前校验（红线）

全部满足才可进发布态，否则回对应节点处理：

- 所有 tasks 全 `[x]`（除显式 `[DROPPED]`）
- 无遗留 `stage: BLOCKED`
- 每个 feature 有一轮 FULL QA 记录（`acceptance/report.md` 且 `轮次: FULL`；无用户可达入口的 feature 退为 QA 报告含 FULL 结论）
- 每个 feature 有 feature 级安全全量审查报告，且「待边界重审」清单已清空
- 安全报告无未修复 High/Critical（红线 11）
- 无遗留 pending 门禁意见（扫 `review/*.md`）

缺 FULL 轮或缺边界安全审查 → 回 N6 补跑。「所有 task 都 [x]」不构成跳过理由。

## 2. 调用 forge-doc-syncer

- README 精炼更新（架构 + 业务 + 快速开始）
- specs CHANGELOG 按日期生成（含门面漂移建议段）
- 门面（`.claude/CLAUDE.md`、`rules/`、`AGENTS.md`）永不写入，漂移只检测、只建议
- 一致性修复范围仅限 README / CHANGELOG

## 3. 置发布态

- `STATUS.phase = READY_TO_RELEASE`，RUN_STATE 清 `IDLE`
- 生成 Release Candidate 摘要（STATUS.md 或 `RELEASE_NOTES.md`）：新增/变更 feature、关键决策、安全结论、`⚠️ MANUAL` 待人工项、**增强提议汇总（待用户拍板）**

## 4. 输出总结

```text
全部完成 — READY_TO_RELEASE
Features: {n}/{n} | 任务: {n}/{n}
满配 QA: {n}/{n} feature 有 FULL 记录
安全: {n} 份报告（含 {n} 份边界重审），无未修复 High/Critical
待人工 AC: {n} | 增强提议: {n}（待拍板）
本轮耗时: {总时长}（METRICS.jsonl，/forge:retro 可出结构）
下一步: 审查 RC 后发布；/forge:retro 复盘
```
