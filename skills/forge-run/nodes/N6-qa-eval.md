# N6: QA 评估

在 N4 之后、N5 之前执行。不触发时直落 N5。进入时置 `stage: QA`，追加 METRICS 行。

安全专项的派发时机在 N4（与另两门并行）。触发条件、豁免、落盘规则见本文末段。

## QA 按道走

| 道 | 任务级 SMOKE | 边界 FULL |
| -- | ---- | ---- |
| Solo | 不存在。实现 agent 每切片自跑测试与真实自查 | 唯一验证点，必跑 |
| Standard / Swarm | 按下方触发规则逐单元判 | feature 退出前必跑 |

| 档 | 内容 | 典型耗时 |
| -- | ---- | ---- |
| SMOKE | 服务探活 + 单测/集成全绿 + 本单元关联 TC 子集 + 1 条 `[冒烟]` 真实链路 | 10-15 min |
| FULL | 全量 TC + 旅程 TC + 可视化回归 + 验收产物落盘 + 全量 AC 回写 + feature 级安全全量审查 | 30-45 min |

## SMOKE 触发（仅 Standard/Swarm 道）

触发判断：本单元的变更用户可感知、触库、或影响服务启动 → 触发；纯内部实现、纯文档/注释/类型定义 → 不触发。连续 5 个单元未触发过 → 强制触发。

边界 FULL 与本节无关，见下。

## 边界触发（FULL）

FULL 挂在 feature 退出边界：Controller 认定该 feature 无待执行任务、准备离开时（N7 feature 级 `/clear` 之前）。以 `QA_MODE: FULL`、范围 = 整个 feature 派发一轮。通过后才允许离开 feature。剩余任务全 `[DROPPED]` 时同样必跑。N8 收尾校验兜底。

触发格式：`触发 QA（SMOKE|FULL）— {原因}`

## 执行方式

派 QA subagent（`../../forge-qa-engineer/dispatch-prompt.md`），派发 prompt 必须声明 `QA_MODE: SMOKE | FULL`。在 N3 上下文包上追加：

1. QA_MODE 与本轮范围（SMOKE：关联 AC/BR/TC 清单；FULL：整个 feature）
2. requirements / design / tasks / test-plan 路径、触发原因
3. 服务现场：常驻栈状态、启动命令、健康端点、env
4. 验收产物目录 `acceptance/`（FULL 写入 report.md 与截图；SMOKE 不产出，证据走回报）

返回 `QA_RESULT: PASS | FAIL | BLOCKED | MANUAL_REQUIRED`。

### 服务现场常驻

- compose 栈与 dev server 跨单元常驻，QA 结束不拆栈。下轮先探活，活着即复用。
- migration 只跑增量。FULL 轮在干净库全量重放一次。
- 前端 build 只在前端有改动时跑。
- 探活失败 / 端口冲突 / 现场可疑 → 拆掉重建。

## PASS 硬条件（Controller 核对，缺任一项降级 FAIL）

**SMOKE**：

- 服务健康全绿（常驻探活即可）
- 单测 / 集成全绿
- 至少 1 条 `[冒烟]` 真实链路 TC 通过（无 mock，入口穿到落库）。0 条即 FAIL
- 关联 TC 子集已执行且非 MANUAL 项全过；无 test-plan 时退为关联 AC 每条有证据

**FULL**（含上述全部）：

- 每条 TC 已执行且非 MANUAL 项全过
- 每个用户可达入口至少被 1 条 E2E 或旅程 TC 覆盖且全绿
- 旅程 TC 全绿
- 验收产物已落盘，TC ↔ 证据可映射
- 全量 AC 汇总回写指令齐备
- feature 级安全全量审查已执行且无未修复 High/Critical

无用户可达入口的 feature：E2E 与截图不作硬条件。

## 结果处理

| 结果 | 后续 |
| ---- | ---- |
| PASS | 提取「AC 回写指令」透传 N5 → 继续。QA 报告的「测试缺口」非空 → 当场派实现 agent 补测（不重跑 QA），缺口写入门禁记录 |
| FAIL | 按 `../../forge-implementer/bugfix-prompt.md` 派修复（BUG-{id}，传症状与复现线索）→ bugfix diff 先回门（见下）→ scoped 复验，最多 3 轮。AC 按结算规则处理 |
| BLOCKED | QA subagent 先自诊断（env / 端口 / 依赖 / 启动命令），2 轮无果才升级用户。不把「启动服务器」踢给用户 |
| MANUAL_REQUIRED | 输出手动清单；PASS 部分透传 N5 打 `[x]`，MANUAL 部分标 `⚠️ MANUAL` |

### bugfix diff 回门

bugfix 回报 FIXED 后，先送 N4 scoped 审查（Reviewer，`模式: 复验`，范围 = bugfix diff），再做 QA 复验。bugfix 触及高风险信号区域 → 强制重派安全门。意见按 N4 处置，入门禁记录。

### scoped 复验

- 范围 = 失败的 TC + 1 条 `[冒烟]` TC。
- 修复触及共享模块 / 数据模型 / 认证链路 / 启动配置，或改动面超出缺陷范围 → 升级全量重跑。
- FULL 轮 FAIL 的复验同上，验收产物必须补齐（失败截图 + report.md 更新）。

### 结算：跨轮次合并 AC

复验通过后 Controller 合并两份报告出最终 AC 指令：首轮 PASS 沿用；失败项以复验为准；升级全量重跑时直接用重跑结论。FULL 硬条件的核对时点 = 合并之后。合并后按 PASS 分支透传 N5。

SMOKE 只回写本轮真实验证过的 AC，其余 NOT_VERIFIED 留给 FULL。

---

## 安全专项（forge-security-engineer）

派发时机在 N4 三门并行。本段定义触发、豁免、落盘。

### 必须触发

与 N4 高风险信号逐条一致（见 N4「高风险信号」清单）。纯前端文案、内部纯计算、仅类型定义 → 跳过，跳过时 Reviewer 恢复 OWASP（红线 6）。

### 复审豁免

同时满足三条 → 本轮省略安全门：

1. 同一安全区域已有本 feature 内的安全报告
2. 本次 diff 不含任何「必须触发」项
3. 上一轮该区域结论为 PASS（有未修复 High/Critical 不得豁免）

豁免时在 N4 输出记 `安全门豁免 — {区域} 已于 {单元} 审过`，并把该单元追加到安全报告的「待边界重审」清单。

### feature 边界重审（必跑）

边界 FULL 轮时，Controller 额外派安全门（与 QA 并行）：

- 范围 = feature 全量 diff，覆盖「待边界重审」清单全部单元，并检查累积效应
- 无论是否发生过豁免都跑
- 结论并入 `security/{N}.{feature}.md`，清空「待边界重审」
- 本轮 PASS 是 FULL 硬条件之一，也是 N8 校验对象

### 落盘与结果

Controller 把回报原样写入 `security/{N}.{feature}.md`。

| 结果 | 后续 |
| ---- | ---- |
| PASS | 记录路径，继续 |
| FINDINGS | High/Critical 必修 → **修复 diff 走完整回路**：合并门 scoped 审查（`模式: 复验`）→ 安全门 scoped 复验 → 修复触及已验 TC 的实现时，受影响 TC 由 QA scoped 复验重跑。最多 3 轮。未清零禁入 N8 |
| BLOCKED | subagent 自诊断，无果升级用户 |

安全修复不例外于「bugfix diff 回门」纪律：修复产生的新代码同样要过 Reviewer 与受影响 TC，只复验安全门会让修复引入的缺陷直进 N8。
