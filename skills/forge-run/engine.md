# /forge:ai — 自动开发引擎

> 日常入口是 `/forge:run`。`/forge:ai` 是别名。各 `forge-*` skill 由本流程中途派发加载。

`$ARGUMENTS` = 项目仓库路径（`PROJECT_DIR`）。未提供路径时，`PROJECT_DIR` = cwd。

## 模式判断

按顺序判断 `$ARGUMENTS`：

1. 含 `--stage` → Stage 定点重入模式（可与 `--feature` 组合）
2. 以 `--feature` 开头 → Feature-scoped 模式
3. 其他 → 全量模式

## 流程图

到达每个节点时，读取 `nodes/` 下对应文件获取规则。

```text
  规格
   ▼
  N1 初始化 ── 扫描 features · 记录恢复基线
   ▼
┌► N2 进入 feature ── 恢复校验 → Memory 检索 → 选道
│    │
│    ├─ Solo 道 ──── N3 首切片 → 方向快审 → N3 剩余切片连续实现
│    │               （中途零门禁、零 QA）
│    ├─ Standard 道 ─┐
│    │  ┌► N3 实现 → N4 门禁 → N6 冒烟 QA → N5 落盘 ─┐
│    │  └──────────── 还有 task? YES ◄──────────────┘
│    └─ Swarm 道 ──── 同 Standard，frontier 并行（独立 worktree）
│    │
│    ▼
│  ★ feature 退出边界（必跑）
│    N4 门禁（全量 diff）→ N6 满配 QA + 安全全量审查 → N5 统一落盘
│    │
│    ▼
└─ 还有 feature? YES → /clear → N2
     │ NO
     ▼
  N8 收尾校验 → doc-syncer → READY_TO_RELEASE
```

## 全局红线

各节点与派发引用本节，不复述。

1. **单写入者**：状态文件只有 Controller 写。subagent 只回报，不落盘。
2. **PII 出站门**：内容出本机前必须脱敏（密钥/PII/内网址 → 占位）。无法脱敏 → 暂停。本地 subagent 互传不拦。
3. **打勾顺序**：`[x]` 由 N5 在 N6 之后打。顺序固定：`DONE` → `[x]` → `IDLE`。断点恢复依赖此序。
4. **至少一道正确性审查**。任何单元不得零审查通过。
5. **高风险禁降级**：diff 触及高风险信号必须开三门。
6. **安全覆盖不为零**：安全门省略时，Reviewer 门恢复 OWASP 检查。
7. **规格是唯一立法者**：规格外意见只可提议，不实现、不进 memory。例外：High/Critical 安全发现必修。
8. **每条意见必须有处置**（误报/冲突/琐碎/实质/提议）并落盘到门禁记录。
9. **琐碎的定义**：修完运行时行为完全不变。其余一律实质。
10. **边界满配必跑**：每个 feature 退出前跑一次 FULL QA + 安全全量审查。安全豁免在此兑现。
11. **High/Critical 未修复禁止收尾**。
12. **修复-复验最多 3 轮**。不过 → `BLOCKED`，升级用户。
13. **模型档**：实现与门禁用标准档。架构类实现可用最强档。fast 只给 PII 扫描。
14. **暂停条件**：业务逻辑歧义、不确定的安全问题、破坏性变更、环境阻塞。纯技术选型不暂停，选最优解执行。

## 状态文件（断点恢复的唯一事实源）

| 文件 | 粒度 | 内容 |
| ---- | ---- | ---- |
| `docs/specs/STATUS.md` | 全局 | phase、各 feature 进度、物料清单 |
| `docs/specs/{N}.{feature}/tasks.md` | 任务 | checkbox 生命周期 `[ ]/[x]/[CHANGED]/[DROPPED]` |
| `docs/specs/RUN_STATE.md` | 现场 | 活动单元 + stage + 恢复基线 |
| `docs/specs/METRICS.jsonl` | 计时 | stage 切换记录。只追加，不参与恢复 |
| `docs/specs/{N}.{feature}/review/*.md` | 门禁 | 各门结论 + 意见处置。N5 断言与 stage 重入的凭据 |

外加 `requirements.md`（AC 状态）、`security/{N}.{feature}.md`（安全报告）、`memory/`（结构化经验 + INDEX）。

### STATUS.md 结构

```markdown
# STATUS
## 阶段
- phase: PLANNING | READY_TO_RUN | IN_PROGRESS | READY_TO_RELEASE
- updated: {ISO 时间}
## Feature 进度
| Feature | done/total | 状态 |
## 当前活动
- 见 RUN_STATE.md
## 物料清单
- 各 feature 的 requirements/design/tasks/test-plan 是否齐备
```

### stage 生命周期

| 节点 | stage |
| ---- | ----- |
| N3 派发前 | `IMPLEMENTING` |
| N4 进入 | `REVIEWING`（门禁 + 修复复验共用） |
| N6 触发 | `QA` |
| N5 落盘 | `DONE` → 打 `[x]` → `IDLE` |
| 任意节点阻塞 | `BLOCKED`（附 reason + recovery） |

旧现场兼容：`VERIFYING` 按 `REVIEWING` 处理。

### RUN_STATE.md 结构

```markdown
# RUN_STATE（单写入者：仅 Controller）
## 恢复基线（N1 记录 / N5 刷新 / N2 校验）
- git_commit: {HEAD 短哈希}
- git_worktree: clean | dirty
- git_dirty_files:            # dirty 时必填。旧字段名 dirty_files 兼容读取
  - {path}
## 活动任务
- feature: {N}.{feature-name}
- lane: solo | standard | swarm     # 旧字段 route: single/serial→standard, swarm→swarm
- task: {T-编号 | S1 | S2-S6 | boundary}
- stage: IMPLEMENTING | REVIEWING | QA | BLOCKED | DONE | IDLE
- slice: {已完成切片清单}            # 仅 solo
- parallel:                         # 仅 swarm，收口后清空
  - task: {T-编号}
    worktree: {绝对路径}
    stage: {该分支的进度}
- updated: {ISO 时间}
## 阻塞（stage=BLOCKED 时填）
- reason: / - recovery:
```

### METRICS.jsonl

Controller 每次切换 stage 追加一行 JSON。只追加，不读回。字段：
`ts, feature, task, stage, lane, gate(合并门|三门), qa_mode, agents, fix_rounds, proposals`。
相邻两行 `ts` 之差 = 上一 stage 耗时。`/forge:retro` 据此复盘。

## Learning Loop

- 读端：N2 检索 `memory/INDEX.md`，注入 top-K。
- 写端：N5 写单任务经验；`/forge:retro` 写跨任务规律（`type: process`）。
- 门禁的规格外提议不进 memory。

## Feature-scoped 模式

`/forge:ai --feature {N}.{feature-name} [{PROJECT_DIR}]`

1. feature 标识与 `docs/specs/` 目录名严格匹配。不存在 → exit 非零，不改任何文件。
2. 只读取、只执行该 feature。不扫描其他 feature。
3. 全部任务已完成 → exit 0，输出 no-op 消息。
4. N1–N8 其余规则不变，范围限于该 feature。

## Stage 定点重入模式

`/forge:ai --stage {implement|review|qa|security} [--feature {N}.{name}] [{PROJECT_DIR}]`

| --stage | 入口 | RUN_STATE stage |
| ------- | ---- | --------------- |
| `implement` | N3 重新派发实现 | IMPLEMENTING |
| `review` | N4 重新派发门（`verify` 为兼容别名） | REVIEWING |
| `qa` | N6 重新触发 QA | QA |
| `security` | N4 只重派安全门 | REVIEWING |

规则：

1. N1 照常初始化。先做 N2 现场校验，冲突 → BLOCKED。
2. 定位目标：有 `--feature` 取该 feature 的活动单元，无活动取第一个未完成 task；无 `--feature` 取 RUN_STATE 全局活动单元。找不到 → exit 非零。
3. **`qa` / `security` 前置**：目标必须已有针对当前 diff 的门禁记录（`review/` 下存在且无 pending）。没有 → 入口自动下调为 `review`。
4. 从入口节点执行。通过后照常沿 N4 → N6 → N5 继续，质量门不变。
