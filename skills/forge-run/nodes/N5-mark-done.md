# N5: 标记完成（统一落盘）

强制节点，在 N6 之后执行（未触发 QA 的单元从 N4 直落）。写入顺序：requirements AC → tasks checkbox → RUN_STATE。

## 步骤 0：前置断言

校验门禁记录存在、diff 基线相符、无 pending 意见。不通过 → 退回 N4，不得打 `[x]`。记录位置：单元轮 = `review/{T-编号}.md`；边界轮（任何道，`task: boundary`）= `review/boundary.md`。

## 步骤 1：回写 requirements.md 的 AC

仅在 N6 透传「AC 回写指令」时执行。逐条 Edit：

| 指令 | 改法 |
| ---- | ---- |
| PASS | `- [ ] [AC-NNN]` → `- [x] [AC-NNN]`，仅改 checkbox |
| MANUAL_REQUIRED | 保持 `- [ ]`，行尾追加 ` ⚠️ MANUAL: {原因}` |
| NOT_VERIFIED | 不动 |

指令附 `ACCEPTANCE_REPORT` 路径时，在验收标准段顶部写一行 `> 验收报告: {路径}`。

每条 Edit 的 `old_string` 必须含 AC 编号，写错行会匹配失败报错，无需整读回验。Edit 报错或编号不存在时才回读定位。禁止跳过 N6 猜测 AC 状态回写。

## 步骤 2：标 tasks.md 并清场（按道与轮次）

1. 置 `stage: DONE`。
2. Edit tasks.md：`- [ ]` → `- [x]`，仅改 checkbox。`old_string` 含 task 编号。
   - Standard 单元轮：标当前 task。
   - Swarm 分支完成：标该分支 task，并把 `parallel` 内该分支 `stage` 置 `DONE`。**不清 `parallel`、不清场**——其他分支还在飞。
   - Solo 边界轮：一次性标全部任务。
3. 清场（`stage: IDLE`、清 `task`、清 `parallel`，刷新恢复基线）的时机：
   - Standard：每单元轮完成后。
   - Swarm：**全部分支合并收口后**，单分支完成不清场。
   - Solo：边界轮完成后。
4. 刷新 STATUS.md 的 done/total 与状态。
5. 追加 METRICS `task_done`（或 `feature_done`）行，填 `fix_rounds`、`proposals`。

边界轮（`task: boundary`，任何道）：任务多已 `[x]` 时本步只做 AC 全量回写（步骤 1）、补标遗漏、清场与 `feature_done` 记录。

顺序固定 `DONE` → `[x]` → `IDLE`（红线 3）。每单元完成立即落盘，不批量。

## Memory 写端

有值得记录的内容（踩坑、架构决策、可复用封装、环境特殊处理）时，Controller 写入 `memory/{kebab-slug}.md` 并在 `INDEX.md` 追加一行 `- [{标题}]({slug}.md) — {钩子} | type:{类型} | tags:{...}`。

```markdown
---
title: / feature: / type: pitfall | decision | reusable | env | process
tags: [...] / scope: project / confidence: medium / date:
---
**问题/场景**： **解法/结论**： **复用方式**：（reusable 必填）
```

纪律：写入前脱敏（红线 2）；相近条目更新不新建；`type: process` 由 `/forge:retro` 写；门禁的规格外提议不写入。subagent 回报中的新术语 / ADR 候选也在此落 memory（标注 `建议: CONTEXT` 或 `建议: ADR`），供 N8 doc-syncer 汇集。

## 输出

```text
完成 {单元} — Feature {done}/{total} | 总体 {done_f}/{total_f}
N4 {档}: {结论} | QA: {SMOKE|FULL|未触发} {结果}
AC 回写: {n} [x] / {n} MANUAL / {n} 保持
用时 {分钟}（实现 {m} · 门禁 {m} · QA {m}）
```
