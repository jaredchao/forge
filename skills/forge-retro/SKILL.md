---
name: forge-retro
description: Forge 迭代复盘。当一轮开发收尾后用户要复盘、说「forge retro / 复盘 / 总结这轮开发」或使用宿主命令 /forge:retro 时使用。只读分析 + 把经验写入 memory/ 与 LESSONS.md，不改业务代码。
---

# forge-retro — 迭代复盘

在 run 收尾后（`STATUS.phase = READY_TO_RELEASE`）执行。路径参数 = `PROJECT_DIR`，缺省 cwd。可选 `--feature` 限定范围。不要在 run 进行中跑（与 N5 的 Memory 写端冲突）。

## Step 1: 收集事实（单一事实源）

- `STATUS.md`、各 `tasks.md`（完成 / `[CHANGED]` / `[DROPPED]` 分布）、各 `requirements.md`（AC 状态）
- `security/*.md`、`review/*.md`（门禁意见与处置）、`RUN_STATE.md`（遗留 BLOCKED）
- `METRICS.jsonl`：相邻行 `ts` 之差 = stage 耗时。这是耗时的唯一数据源，禁止用 commit 间隔倒推
- Git log：返工次数、热点文件

## Step 2: 复盘维度

- 交付：计划 vs 实际、变更/废弃比例、预估偏差
- 耗时结构（按 METRICS 聚合）：实现/门禁/QA 占比；选道分布（小 feature 没走 solo = 白付仪式钱）；门禁两档分布（几乎全三门 = 信号判定有问题）；fix_rounds 占比；增强提议数量与采纳率（全拒 = 门浪费判断力，全收 = 规格太薄）
- 质量门：各门拦下什么、误报率、返工最多的环节
- 踩坑：阻塞点与根因
- 规格质量：哪些 `[CHANGED]` 源于拆解不到位

## Step 3: 沉淀（双落点，缺一不可）

1. **`memory/`（必写）**：每条经验一个结构化条目（格式见 N5 Memory 写端），`type: process`、`source: retro`，INDEX 追加索引行。N2 只检索 memory，只写 LESSONS 等于白写。相近条目更新并升 confidence，不新建。写入前脱敏。
2. **`LESSONS.md`（必写）**：追加人读摘要 `## {日期} — 复盘 / {范围}`，保留来龙去脉与取舍。
3. **改进建议**（输出给人，不落盘）：规格层 / 流程层 / 工程层。

## Step 4: 输出

```text
迭代复盘 — {范围}
交付: 计划 {n} / 实际 {n} | 变更 {n} | 废弃 {n}
耗时: 总 {n}h | 中位单元 {n}min（实现 {n}% · 门禁 {n}% · QA {n}%）
  选道: solo {n} / standard {n} / swarm {n} | 门禁: 合并门 {n} / 三门 {n}
  修复循环: {n} 轮占 {n}% | 提议: {n} 条采纳 {n}
质量门: {各门拦截} | Top 踩坑: {根因 → 改进}
沉淀 memory: {n} 条 | 建议: 规格 {n} / 流程 {n} / 工程 {n}
```

无 METRICS 时耗时段写「无计时数据」，不用倒推数据冒充实测。

## 约束

只读分析 + 写 `memory/`（含 INDEX）与 `LESSONS.md`。不改 tasks / requirements / RUN_STATE / STATUS / METRICS。建议供人审，不自动改流程文件。
