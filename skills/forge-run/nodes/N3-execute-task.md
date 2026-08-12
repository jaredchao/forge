# N3: 派发实现

为当前单元派发一个通用实现 agent。派发单位由道决定：

| 道 | 单元 | 次数 |
| -- | ---- | ---- |
| Solo | 第一段 = S1；第二段 = 剩余全部切片 | 全 feature 共 2 |
| Standard | 单个 task | 每 task 1 |
| Swarm | frontier 内每 task 一个分支 | 每批 ≤3-4 并行 |

开始标记：`Task {单元}: {描述} ~{预估} ｜ lane: {道}`

## 实现角色

只有一个通用实现角色。派发 prompt = `../../forge-implementer/dispatch-prompt.md` 全文 + 任务上下文包。实现 agent 按单元触及的层自行加载领域清单：

| 触及 | 清单 |
| ---- | ---- |
| 服务端 API / 业务逻辑 | `../../forge-backend-engineer/SKILL.md` |
| Web UI | `../../forge-frontend-engineer/SKILL.md` |
| 数据库 schema / 迁移 | `../../forge-database-engineer/SKILL.md` |
| 初始化 / 构建 / CI / Docker | `../../forge-platform-engineer/SKILL.md` |
| 智能合约 | `../../forge-contract-engineer/SKILL.md` |

模型档见全局红线第 13 条。

## 派发前：写 RUN_STATE

更新活动单元：`feature`、`lane`、`task`（Solo 填 `S1` 或 `S2-Sn`）、`stage: IMPLEMENTING`、`updated`。追加 METRICS 行。

Swarm 额外：派发前把全部并行 task 与各自 worktree 路径写入 `parallel` 列表。顺序固定：先写 RUN_STATE，再建 worktree，再派发。分支阶段推进时更新该分支的 `stage`。收口合并后清空 `parallel`。

## 任务上下文包（装配一次，全程复用）

Controller 读过的直接传，没读过的让 subagent 自己读。N4、N6、bugfix 复用本包，只追加各自增量（N4 加 diff；N6 加 QA_MODE 与服务现场；bugfix 加症状与复现线索）。

包内容：

- 单元完整文本（tasks.md 逐字，含 `Blocked-by` 与 `关联`）
- 关联的 AC/BR 原文与 test-plan 对应 TC
- 场景上下文（feature 位置、依赖、架构背景）+ 代码项目路径
- design.md 相关模块摘要
- N2 注入的 Memory 命中
- Solo 第二段追加：S1 架构结论 + 方向快审意见

subagent 自己加载：项目门面与 `.claude/rules/`、`CONTEXT.md` 与 `docs/adr/`、领域清单、既有代码约定。

## 处理回报状态

- **DONE** → Solo S1：方向快审（见 N2）；其余：进 N4（Solo 道在边界统一进）。
- **DONE_WITH_CONCERNS** → 涉及正确性或范围：先解决；仅观察性：记录后继续。
- **NEEDS_CONTEXT** → 补充信息后重派。
- **BLOCKED** → 依次尝试：补上下文重派 → 换最强模型重派 → 拆小重派 → 均无效置 `stage: BLOCKED` 升级用户。

禁止：忽略 escalation；同一模型无变化重试。
