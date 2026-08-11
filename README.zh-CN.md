# Forge - PRD 驱动的自动化开发系统

一个 Claude Code 插件，通过 AI 驱动的规格生成、自动化任务执行和分级质量审查，将产品需求文档（PRD）转化为生产就绪的代码。

## 特性

- **PRD 转规格**：从需求文档自动生成技术规格说明
- **AI 驱动开发**：通才实现 agent + 独立验收（Reviewer/安全/QA）——分工只剩「写」与「验」
- **选道执行**：仪式数量随项目规模伸缩（solo / standard / swarm）——小项目不为大流程付费
- **两档门禁**：默认合并门，高风险 diff 并行三门——永不为零，高风险永不降级
- **断点恢复**：跨会话从状态文件续跑，不依赖聊天历史
- **自学习闭环**：结构化经验可被检索，回流到后续 feature
- **变更管理**：支持需求变更并进行版本跟踪
- **单仓库模式**：统一的文档和代码结构

## 安装

Forge 是 skill-native 结构：全部能力都在标准 `SKILL.md` 体系里，任何支持原生 skill 发现的宿主都能用。Claude Code 与 Codex 开箱即用。

### Claude Code

```bash
# 克隆此仓库
git clone https://github.com/jaredchao/forge.git ~/.claude/plugins/forge

# 或通过 Claude Code 安装（发布后）
claude plugin install forge
```

### Codex

```bash
git clone https://github.com/jaredchao/forge.git
cd forge && ./install-codex.sh   # 一个 symlink 到 ~/.agents/skills/，重启 Codex 生效
```

详见 `codex/README.md`。Codex 中没有斜杠命令，用自然语言触发（「forge start」「forge run」等）。

## 快速开始

三步，三个命令。

### 1. 写下你的需求

把需求文档放进 `docs/prd/`：

```
your-project/
└── docs/
    └── prd/
        └── feature.md
```

### 2. 生成规格

```bash
cd your-project
/forge:start
```

`start` 会在需要时先初始化 `.claude/`，读 `docs/prd/`，在 `docs/specs/{N}.{feature-name}/` 下生成 `requirements.md` + `design.md` + `tasks.md`。已有规格时再跑会进入**变更模式**（版本化更新需求，保留已完成任务）。

### 3. 自动开发并跟踪

```bash
/forge:run        # 执行 N1–N8，自动从 RUN_STATE 续跑
/forge:status     # 只读：阶段、进度、当前任务、下一步
```

`run` 按 feature 规模选道（Solo/Standard/Swarm），派通才实现 agent 开发，在 feature 边界跑满配验收，直到所有 feature 完成。

## 工作流

```
需求（docs/prd/）
    ↓
[/forge:start] → 规格：requirements.md + design.md + tasks.md
    ↓
[/forge:run] → 自动开发（N1–N8）
    ↓
选道（每 feature 判一次，仪式数量随规模伸缩）：
  Solo（小 feature 默认）—— 通才实现 agent 两段派发连续做完全部切片
                            （首切片方向快审，中途零门禁零 QA）
  Standard —— 逐任务：实现 → 门禁 → 冒烟 QA → 落盘
  Swarm —— frontier 并行，各分支独立 worktree
    ↓
feature 退出边界（无条件必跑，唯一的满配验证点）：
  门禁 —— 默认合并门单段；diff 触及高风险信号则 Spec ‖ Reviewer ‖ 安全 三门并行
          规格外意见只能提议（High/Critical 安全发现除外）
  满配 QA —— 全量 TC + 旅程 + 可视化回归 + 验收产物落盘
  安全全量审查 —— 豁免的兑现点
    ↓
[/forge:status] 随时查看 → 生产就绪的代码
```

## 命令

Forge 对外只有 **3 个入口**，其余由 Controller 内部编排。

### `/forge:start` —— 把需求变成规格

把需求文档放进 `docs/prd/` 后运行。它自动判断该做什么：缺 `.claude/` 就初始化，生成规格（已有规格则进**变更模式**），大需求自动拆成多个 feature。

```bash
/forge:start                       # 在当前项目目录运行
/forge:start "增加微信登录"          # 已有规格时自动识别为变更
```

### `/forge:run` —— 自动开发

执行 N1–N8 流水线，从 `RUN_STATE.md` 续跑当前任务并自动推进到下一个，直到全部完成。

```bash
/forge:run
/forge:run --feature 1.user-auth   # 高级：限定单个 feature
/forge:run --stage review          # 高级：定点重入某个阶段
```

### `/forge:status` —— 查看进度

纯只读。汇报整体阶段、各 feature 进度、当前活动任务与 stage、安全发现、建议的下一步——全部来自状态文件。

```bash
/forge:status
```

### 内部 / 高级命令

以上 3 个入口会自动编排它们，只在需要精细控制时单独运行：`/forge:init`（仅初始化项目上下文）、`/forge:prd`（生成规格 / `--change`）、`/forge:ai`（N1–N8 引擎，`/forge:run` 调用它）、`/forge:retro`（迭代复盘）。

## 角色与技能：分工只剩「写」与「验」

**实现侧只有一个角色**——通才实现 agent（`forge-implementer/dispatch-prompt.md`）。任务是纵向切片，天然横跨前后端与数据库；模型是通才，工种 persona 不提供任何增益（实测中"后端工程师"照样在写 React）。原五个工种的知识**降格为按需加载的领域清单**：

- **forge-platform-engineer**（清单）：项目初始化与工程基建——骨架、构建系统、Docker、CI/CD、env
- **forge-frontend-engineer**（清单）：Web UI——技术栈识别、组件复用、页面真跑验证
- **forge-backend-engineer**（清单）：服务端 API——分层、认证接线、数据访问
- **forge-database-engineer**（清单）：数据建模、migration 纪律、查询
- **forge-contract-engineer**（清单）：智能合约（EVM/Solana/Move）

**验证侧保持独立**（写的人不能自己验——验收质量的来源是独立性，不是工种）：

- **forge-code-reviewer**：门禁 Reviewer（审查 / 复验 / 仲裁三模式）
- **forge-security-engineer**：一等安全关卡——代码级审计（OWASP），高风险 diff 时与另两道门并行；规格外发现按严重度分流（High/Critical 必修，其余提议）
- **forge-qa-engineer**：边界满配验收（全量 TC + 旅程 + 可视化回归 + 验收产物）
- **forge-doc-syncer**：文档同步（门面只读检测）

按需调用的辅助 skill：**forge-spec-writer**（规格生成）、**forge-test-runner**（独立测试脚手架，不在 N1–N8 流程内）、**forge-security**（METATRON 部署目标渗透，需显式授权）。

派发方式是 **role-by-prompt**：Controller 把角色的 `dispatch-prompt.md` 全文注入为 subagent 角色指令——不依赖宿主的具名 agent 注册表，Claude Code 的 Agent 工具与 Codex 的 spawn_agent 通用。subagent 对状态文件只读——只有 Controller 写 specs/状态（单写入者规则）。

## 架构

### 目录结构

```
your-project/
├── docs/
│   ├── prd/                    # 输入：需求文档
│   │   └── feature-spec.md
│   └── specs/                  # 输出：生成的规格
│       ├── 1.user-auth/
│       │   ├── requirements.md # 需求模型（用户故事、BR、GWT 验收标准、边界）
│       │   ├── design.md       # 技术设计
│       │   ├── tasks.md        # 任务拆解（Blocked-by + 需求关联）
│       │   └── test-plan.md    # 从需求派生的 TC 清单（黑盒，先于代码固定）
│       ├── 2.payment/
│       ├── STATUS.md           # 全局看板（单写入者）
│       ├── RUN_STATE.md        # 运行态现场（单写入者；恢复点）
│       ├── METRICS.jsonl       # 各 stage 耗时（单写入者；只追加）
│       ├── memory/             # 可检索经验：INDEX.md + 每条一文件
│       ├── security/           # 各 feature 的安全报告
│       └── LESSONS.md          # 人读的滚动摘要
├── AGENTS.md                   # 一行指针，指向 .claude/CLAUDE.md（只维护一份）
├── CONTEXT.md                  # 领域术语表（规范名 + _Avoid_ 禁用词）
├── docs/adr/                   # 架构决策档案（每条 1-3 句）
├── .claude/
│   ├── CLAUDE.md               # 项目上下文（唯一正本）
│   └── rules/                  # 编码规范
└── src/                        # 你的代码
```

### 审查流程

门禁只有两档，在**验的时刻**按本轮 diff 判定：

| 档 | 条件 | 门禁 |
| ---- | ---- | ---- |
| **合并门**（默认） | diff 未触及高风险信号 | 单段：质量 + 规格核对 + OWASP 顺带，深度随 diff 体量自适应 |
| **三门** | diff 触及高风险信号（认证机制变更、对象级授权判定、匿名端点、支付、合约、新增攻击面、敏感数据新增路径、破坏性迁移） | **并行**：Spec 合规 ‖ Reviewer 质量 ‖ 安全审计，读同一份 diff 快照同时派发 |

**规格是唯一立法者**：门禁意见先过立法权过滤——规格里有依据的照常修；规格外的增强（限流、锁超时这类）只能进「增强提议」由用户拍板，**唯一例外是 High/Critical 安全发现**（生产底线，规格漏写也必修）。这条规则的来源是实测教训：门禁立法 + 实现者复制 + 记忆检索会让规格外的控制自我强化复利。

修复走**汇总后一次派发**：所有门的意见合并去重，琐碎项（运行时行为完全不变）由 Controller 直接改，其余一次性交给实现 agent；修完只把意见清单发回**提出意见的那道门**复验，不整轮重审。

两条不变量在任何档都成立：**至少一道正确性审查不可为零**，**高风险变更永不降级**。门之间意见冲突时由独立 Reviewer 仲裁该次冲突——但它不因此成为 Spec / QA / 安全的唯一放行权。

### 断点恢复（`RUN_STATE.md`）

Forge 在 `docs/specs/RUN_STATE.md` 中跟踪每个 task 的阶段生命周期（`IMPLEMENTING → REVIEWING → QA → DONE → IDLE`）。配合 `tasks.md` 的 checkbox 与记录的 Git 基线（commit + 工作树文件快照），重跑 `/forge:run` 可以**中段续跑**——断在门禁阶段就从门禁接上，而不是重做整个 task——并在继续前校验现场没有被改动过。恢复过程完全不依赖聊天历史。

checkbox 是提交点：task 只有在审查、QA、AC 回写**全部完成之后**才会被标 `[x]`，所以「跳过已 `[x]` 的 task」永远不会等于跳过某道质量门。若基线显示有预期外的改动，Forge 会置 `BLOCKED` 并给出精确恢复指令，而不是猜着往下跑。

`RUN_STATE.md`、`STATUS.md`、`METRICS.jsonl`、`tasks.md`、`requirements.md`、`memory/`、`LESSONS.md` 遵守**单写入者**规则：只有 Controller 写。subagent 只回报结果、从不碰状态文件，因此并行作业不会破坏恢复点。

每次 stage 切换还会往 `docs/specs/METRICS.jsonl` 追加一行计时记录（只追加、不读回），`/forge:retro` 据此回答「时间到底花在实现、门禁还是 QA 上」——不靠 commit 间隔倒推。

### 自学习闭环（`memory/`）

经验是结构化、可检索的，而不只是追加的流水账。任务完成后 Controller 把踩坑、决策、可复用封装写入 `docs/specs/memory/{slug}.md`（带 `type`/`tags` frontmatter）并登记进 `INDEX.md`。后续 feature 启动时按关键词检索该索引，注入命中度最高的若干条（≤5）——这一轮学到的，下一轮读得到。命中已知高危踩坑会参与选道与开门判定。门禁的规格外提议不进 memory——未被采纳的增强不是经验。

### 选道（执行形态随规模伸缩）

Controller 对每个 feature 只判一次道，**道决定仪式数量**——小项目不再为大流程的结构付费：

- `solo` —— 小 feature 默认：单模块、切片 ≤8、无并行收益。通才实现 agent **两段派发连续做完全部切片**（首切片方向快审后其余免检），中途零门禁零 QA，全部验证集中在 feature 边界。全 feature 派发次数约 5-9 次（旧模式约 75-80 次）
- `standard` —— 多模块 / 强依赖：逐任务实现 → 门禁 → 冒烟 QA
- `swarm` —— frontier 上有 ≥2 个互不依赖任务：并行分支，各自独立 `git worktree`，Controller 收口合并

判不准从 solo 起步——首切片检查点会暴露误判，可升不可降。选定的道记录在 `RUN_STATE.md`；`solo` 逐切片记 checkpoint、`swarm` 逐分支记 worktree 与进度，中断后都能精确续跑。

### 出站脱敏门

任何内容离开本机之前——外部 API、Telegram 通知、Memory 对外写入——Forge 会扫描硬编码密钥、客户真实 PII、内网地址并替换为占位符。无法安全脱敏时暂停而不是发出去。本地 subagent 之间互传（含 Reviewer 派发）不拦截。

## 配置

### 项目上下文（`.claude/CLAUDE.md`）

定义你的技术栈、架构与约定：

```markdown
# Project: My App

## Tech Stack
- Frontend: React + TypeScript
- Backend: Node.js + Express
- Database: PostgreSQL

## Architecture
- Monorepo with pnpm workspaces
- REST API with OpenAPI specs
```

### 编码规范（`.claude/rules/`）

添加项目专属规则：
- `security.md` —— 安全要求
- `testing.md` —— 测试覆盖标准
- `style.md` —— 代码风格指南

## 示例

见 `examples/` 目录下的示例项目：
- `examples/simple-webapp/` —— 基础 Web 应用
- `examples/api-service/` —— REST API 服务
- `examples/monorepo/` —— 多包 monorepo

## 高级用法

### 变更管理

需求变更时：

```bash
/forge:prd --change 1.user-auth "增加 OAuth2 支持"
```

Forge 会：
- 带版本跟踪地更新 `requirements.md`
- 修改 `design.md` 中受影响的章节
- 在 `tasks.md` 中标记变更 / 废弃 / 新增的任务
- 保留已完成的任务

### 并行执行

无依赖的任务会派发给并行 subagent——但**前提是每个都在独立的 `git worktree` 中运行**，否则它们会互相踩工作树、污染 diff 归属。worktree 由 Controller 现场创建，项目无需预先配置。只有三条硬原因会降级为串行——不是 git 仓库、磁盘不足、宿主不支持并发派发 subagent——降级时会写明是哪一条。

### 上下文管理

- subagent 在任务间提供天然的上下文隔离
- Controller 在上下文用量达 80% 时执行 `/compact`
- feature 之间 `/clear` 重置上下文

## 故障排除

### "docs/prd/ not found"
运行 `/forge:start` 前，先把需求文档放进 `{PROJECT_DIR}/docs/prd/`。

### "No code repository detected"
确保项目中有 `package.json`、`Cargo.toml`、`go.mod` 或 `pyproject.toml`。

### 审查失败
查看审查输出以了解具体问题。Forge 会自动尝试修复。

## 贡献

欢迎贡献！请阅读 [CONTRIBUTING.md](CONTRIBUTING.md) 了解指南。

## 许可证

MIT 许可证 - 详见 [LICENSE](LICENSE)

## 支持

- 问题反馈：[GitHub Issues](https://github.com/jaredchao/forge/issues)
- 讨论交流：[GitHub Discussions](https://github.com/jaredchao/forge/discussions)

## 路线图

- [ ] 支持更多专业技能（移动端、DevOps、ML）
- [ ] 集成项目管理工具（Jira、Linear）
- [ ] 可视化进度仪表板
- [ ] 多语言 PRD 支持

---

使用 [Claude Code](https://claude.ai/code) 构建 | 面向 Claude 5 系列模型调优
