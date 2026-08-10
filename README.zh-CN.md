# Forge - PRD 驱动的自动化开发系统

一个 Claude Code 插件，通过 AI 驱动的规格生成、自动化任务执行和分级质量审查，将产品需求文档（PRD）转化为生产就绪的代码。

## 特性

- **PRD 转规格**：从需求文档自动生成技术规格说明
- **AI 驱动开发**：按工种派发专业 agent（平台/前端/后端/数据库/合约/QA/安全）
- **分级审查**：审查深度随「风险 × 体量」浮动——永不为零，高风险永不降级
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

`run` 会派发对应工种的 subagent，跑分级审查 + QA + 安全门，标记任务完成，直到所有 feature 实现完毕。

## 工作流

```
需求（docs/prd/）
    ↓
[/forge:start] → 规格：requirements.md + design.md + tasks.md
    ↓
[/forge:run] → 自动开发（N1–N8）
    ↓
每个 task（深度随风险 × 体量浮动）：
  1. 派发匹配的工种 subagent（平台/后端/…）
  2. 审查 —— Fast：仅独立 Reviewer · Standard/Full：Spec + Reviewer
  3. QA + 安全门（条件化：E2E 仅针对用户可达入口）
  4. 回写 AC → 标记完成 → 沉淀经验（RUN_STATE / STATUS / tasks）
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

## 工种与技能

- **forge-implementer**：通用兜底（无匹配工种时以 `general-purpose` 派发）
- **forge-platform-engineer**：项目初始化与工程基建，语言无关（Node/Java/Python/Go/Rust/.NET…）——项目骨架、多模块/workspace、构建与依赖系统、Docker、CI/CD、env 脚手架
- **forge-frontend-engineer**：React/Vue 等前端开发
- **forge-backend-engineer**：后端 / API 开发
- **forge-database-engineer**：数据建模、migration、查询优化
- **forge-contract-engineer**：智能合约开发（EVM/Solana/Move）
- **forge-qa-engineer**：测试与质量保证
- **forge-security-engineer**：一等安全关卡——代码级审计（OWASP）+ 可选动态扫描，由 N6 在高风险变更时触发
- **forge-doc-syncer**：文档同步

按需调用的辅助 skill（不按 task 派发）：

- **forge-spec-writer**：规格文档生成
- **forge-code-reviewer**：两轮代码审查 + 安全扫描
- **forge-test-runner**：自动生成并运行单测 / E2E + 视觉回归
- **forge-security**：基于 METATRON 的部署目标渗透测试

各工程工种（平台/前端/后端/数据库/合约/QA/安全）各自带有**派发角色指令**（`skills/forge-*/dispatch-prompt.md`）：Controller 派发 subagent 时把该文件全文注入为角色指令（role-by-prompt——不依赖宿主的具名 agent 注册表，Claude Code 的 Agent 工具与 Codex 的 spawn_agent 通用）。每个 subagent 加载同名 skill 作为唯一行为准则来源。subagent 对状态文件只读——只有 Controller 写 specs/状态（单写入者规则）。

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

审查深度随**风险 × 体量**浮动，由 Router 在派发时一并判定：

| 档位 | 条件 | 阶段 |
| ---- | ---- | ---- |
| **Fast** | 低风险、≤2 文件、不跨模块 | 仅独立 Reviewer（同时顺带核对 task 规格） |
| **Standard** | 跨文件 / 跨模块 / 契约变更 | **Spec 合规** → **Reviewer 质量** |
| **Full** | 认证、支付、合约、对外接口、敏感数据 | 两段 + 强制 QA 与安全门 |

1. **Spec 合规审查**：验证实现与规格严格一致——不多也不少
2. **Reviewer 质量审查**：独立审查 subagent（`forge-code-reviewer` 角色）核查代码质量、逻辑缺陷、安全问题（OWASP Top 10）

两条不变量在任何档位都成立：**至少一道正确性审查不可为零**，**高风险变更永不降级**。审查未过会自动触发修复。reviewer 意见冲突时由独立 Reviewer 仲裁该次冲突——但它不因此成为 Spec / QA / 安全的唯一放行权。

### 断点恢复（`RUN_STATE.md`）

Forge 在 `docs/specs/RUN_STATE.md` 中跟踪每个 task 的阶段生命周期（`IMPLEMENTING → VERIFYING → REVIEWING → QA → DONE → IDLE`）。配合 `tasks.md` 的 checkbox 与记录的 Git 基线（commit + 工作树文件快照），重跑 `/forge:run` 可以**中段续跑**——断在审查阶段就从审查阶段接上，而不是重做整个 task——并在继续前校验现场没有被改动过。恢复过程完全不依赖聊天历史。

checkbox 是提交点：task 只有在审查、QA、AC 回写**全部完成之后**才会被标 `[x]`，所以「跳过已 `[x]` 的 task」永远不会等于跳过某道质量门。若基线显示有预期外的改动，Forge 会置 `BLOCKED` 并给出精确恢复指令，而不是猜着往下跑。

`RUN_STATE.md`、`STATUS.md`、`tasks.md`、`requirements.md`、`memory/`、`LESSONS.md` 遵守**单写入者**规则：只有 Controller 写。subagent 只回报结果、从不碰状态文件，因此并行作业不会破坏恢复点。

### 自学习闭环（`memory/`）

经验是结构化、可检索的，而不只是追加的流水账。task 完成后 Controller 把踩坑、决策、可复用封装写入 `docs/specs/memory/{slug}.md`（带 `type`/`tags` frontmatter）并登记进 `INDEX.md`。后续 feature 启动时按关键词检索该索引，注入命中度最高的若干条（≤5）——这一轮学到的，下一轮读得到。命中已知高危踩坑会抬高 Router 的难度档。

### 执行路由（Router）

Controller 不用固定的派发策略，而是对 feature（粗判）和每个 task（细判）各判一次，一次给出**执行路径 + 工种 + 审查档位**：

- `inline` —— Controller 自己实现，省掉 subagent 冷启动。仅限微小、低风险改动，高风险绝不使用
- `single` —— 派一个具名工种 subagent（默认路径）
- `serial` —— 有依赖的任务逐个串行
- `swarm` —— 无依赖任务并行，各自在独立的 `git worktree` 中作业

所有路径在审查前都回到 Controller 收口。选定的路径记录在 `RUN_STATE.md` 中。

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

无依赖的任务会派发给并行 subagent——但**前提是每个都在独立的 `git worktree` 中运行**，否则它们会互相踩工作树、污染 diff 归属。不满足 worktree 隔离时，Forge 只把它们标为「并行候选」，实际降级为串行执行。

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
- [ ] 自动化 E2E 测试生成

---

使用 [Claude Code](https://claude.ai/code) 构建 | 面向 Claude 5 系列模型调优
