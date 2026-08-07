# Forge 宿主适配表（Codex）

本文件是 Codex 宿主下执行 Forge 的**全局映射规则**。`codex/prompts/` 的每个入口命令都会先加载本表，再读 `commands/` 与 `commands/forge-ai-nodes/` 下的 canonical 流程文件——那些文件按 Claude Code 宿主书写，**读到下表左列的写法时，一律按右列语义执行**。canonical 文件本身保持单源，不做任何 Codex 分叉。

## 路径与命名

| canonical 写法 | Codex 宿主语义 |
| --- | --- |
| `${CLAUDE_PLUGIN_ROOT}` | `~/.codex/forge`（安装脚本创建的 symlink，指向 forge 仓库根） |
| `/forge:xxx`（命令名） | `/forge-xxx`（Codex custom prompt 名，冒号换连字符） |

## 工具与机制

| canonical 写法 | Codex 宿主语义 |
| --- | --- |
| 调用 `Skill` 工具加载 `<name>` | 读取 `~/.codex/skills/<name>/SKILL.md` 全文并严格遵循 |
| `Agent` 工具派发具名 subagent | spawn `~/.codex/agents/` 已注册的同名 agent（forge-backend-engineer 等 8 个），派发 prompt 内容要求不变 |
| `forge-implementer`（general-purpose 兜底） | spawn 通用 agent（default/worker 角色），按 `~/.codex/forge/skills/forge-implementer/implementer-prompt.md` 构建 prompt |
| Spec Reviewer 专用 subagent（N4 阶段 1） | spawn 通用只读 agent（explorer 角色），按 `~/.codex/forge/skills/forge-implementer/spec-reviewer-prompt.md` 构建 prompt |
| `TodoWrite` / 任务清单工具 | 用宿主自带的计划机制；没有则在回复中维护清单 |
| Telegram / Figma / Playwright MCP 工具 | 未在 `~/.codex/config.toml` 配置对应 `[mcp_servers]` 时跳过该步骤并在回报中写明，不报错卡死 |

## N4 审查与仲裁（语义变更，非等价映射）

| canonical 写法 | Codex 宿主语义 |
| --- | --- |
| 调用 `codex:rescue`（阶段 2 Codex Review） | spawn `forge-code-reviewer` subagent（审查模式），传入变更 diff、task 需求、审查档位 |
| Codex 冲突仲裁 | spawn `forge-code-reviewer` subagent（仲裁模式），带双方意见与相关代码；不投票、Controller 按其结论收口、只仲裁审查意见冲突 |
| PII 出站门（出站边界含 `codex:rescue`） | 审查派发已是本地 subagent 互传，**不再过出站门**；出站门只保留真正外发场景（外部 API、Telegram、任何会被外部读取的写入），拦截规则不变 |

其余 N4 语义不变：档位定义、「至少一道正确性审查不可为零」、高风险禁降级、Fast 档附加 spec 一致性核对。

## 项目上下文入口

| canonical 写法 | Codex 宿主语义 |
| --- | --- |
| 读 `{PROJECT_DIR}/.claude/CLAUDE.md` | 优先读项目根 `AGENTS.md`；不存在则回退 `.claude/CLAUDE.md` |
| 生成 `CLAUDE.md`（init/start 初始化） | 照常生成 `.claude/CLAUDE.md` 与 `rules/`，**并在项目根创建 `AGENTS.md` symlink 指向它**（双宿主共用一份门面） |
| 读 `.claude/rules/` | 原样使用，路径不变（普通文件目录，双端共用） |

## 模型与并发

| canonical 写法 | Codex 宿主语义 |
| --- | --- |
| `model: sonnet`（具名工种自带） | agent TOML 未写死 model，继承会话模型；需降级在 TOML 中取消注释 |
| implementer 模型表（fast/标准/最强） | fast=轻量档（如 gpt-5-codex-mini），标准=会话模型，最强=会话可用最高档 |
| Swarm 并行 ≤3–4（worktree） | 上限不变（比 `max_threads = 6` 更严格者优先）；任何同批派发不得超过 6 |

## 不变量（禁止被映射稀释）

- 单写入者纪律：只有 Controller 写 specs/状态文件，subagent 只回报。
- 状态文件体系（`tasks.md` / `RUN_STATE.md` / `STATUS.md` / `LESSONS.md`）格式与语义完全不变。
- 各质量门（Spec / Review / QA / 安全）独立把关，仲裁不收敛放行权。
- 暂停规则、恢复校验、`--feature` / `--stage` 语义以 canonical 文件为准。
