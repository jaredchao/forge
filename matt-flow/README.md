# matt-flow — 基于 mattpocock-skills 的开发编排

forge 的继任形态：流程经验保留，编排层缩到最小，全部执行用 mattpocock-skills。

三个文件：

- `README.md` — 本文件，流程图与入口对照
- `commands/run-tickets.md` — 无人值守循环命令，复制到 `~/.claude/commands/` 使用
- `agents-md-snippet.md` — 目标项目 AGENTS.md 的实现纪律模板段

一次性设置：`/setup-matt-pocock-skills` + 把 snippet 粘进目标项目 AGENTS.md。

## 总流程

```
  想法（PRD / 需求文档是它的原料）
   │
   ▼
  /grill-with-docs ── 磨利想法，沉淀 CONTEXT.md / ADR
   │
   ├─ 有"跑起来才能答"的问题 ──→ /handoff → /prototype → 带结论回
   ├─ 大而雾，一个会话装不下 ──→ /wayfinder 收敛决策 → /to-spec
   │
   ▼
  单会话能做完?
   ├─ 能 ──→ 同窗直接 /implement（tdd + code-review）→ agent-browser 走查 → 收工
   └─ 不能 → /to-spec → /to-tickets（纵向切片 + blocking edges）
              │      ↑ 到这里为止一口气，不 /clear 不 /compact
              ▼
        /run-tickets ── 无人值守循环（见下）
              │
              ▼
        边界验收：全量测试 + agent-browser 全入口走查 → 收工

外来件 → /triage → 硬 bug: /diagnosing-bugs ／ 需求: 并入 grill
保养 → /improve-codebase-architecture → 产出想法回到开头
扳手 → /wizard · /resolving-merge-conflicts · /research · /domain-modeling · /wait-what
```

## /run-tickets 内部

```
  启动 → 读 ticket，跳过已关闭（断点恢复）→ 按 blocking edges 排序
   │
   ▼
  ticket #1 → subagent /implement → 关闭 · 计时
   │
   ▼
  ★ 方向确认（档位：auto 自审不停 / 缺省 停一次 / step 每张停）
   │
  ┌─→ 下一张 → subagent /implement → 关闭 · 计时
  │      ├ 触及认证/支付 → review 加查越权与注入
  │      ├ 歧义 / 安全疑问 / 破坏性变更 → ⏸ 停下问人
  │      ▼
  └── 还有开着的? YES ─┘
         │ NO
         ▼
  边界验收 → 汇报（耗时 · 拦截 · 增强建议）
```

机制：上下文隔离靠 subagent-per-ticket，不靠人按 `/clear`。人只在 ★ 与 ⏸ 出现。

## 从 forge 带走的经验（各自的落点）

| 经验 | 落点 |
| ---- | ---- |
| 仪式随规模伸缩 | 主流程的"单会话能做完?"分岔 |
| 首切片方向检查 | run-tickets 的 ★ |
| 规格是唯一立法者 | /code-review Spec 轴 + "规格外只建议不实现" |
| 验收集中在边界 | 最后的边界验收步骤 |
| 写验分离 | /implement 写、/code-review 验 |
| 实现三纪律 | agents-md-snippet.md |
| bug 先建红色回路 | /diagnosing-bugs 原版 |
| 计时复盘 | timings.log |
```
