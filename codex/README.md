# Forge Codex 适配层

本目录把 Forge 移植到 OpenAI Codex CLI（2026-03 subagents GA 之后的版本）。根目录保持 Claude Code 插件布局不变，Codex 专属的翻译产物全部收在这里；`skills/` 与 `commands/forge-ai-nodes/` 是双端共享内容，用 symlink 单源维护。

## 安装

```bash
./install-codex.sh
```

脚本以 symlink 方式安装（幂等，可重复执行）：

| 源 | 目标 | 说明 |
| --- | --- | --- |
| `codex/agents/*.toml` | `~/.codex/agents/` | 7 个工种 subagent |
| `skills/*/` | `~/.codex/skills/` | SKILL.md 跨工具标准，零改动共享 |
| `codex/prompts/*.md` | `~/.codex/prompts/` | Forge 命令（移植中） |
| 仓库根 | `~/.codex/forge` | 供 prompts 以固定路径引用节点文件 |

装完后手动把 `config.snippet.toml` 的 `[agents]` 配置合入 `~/.codex/config.toml`。

## 与 Claude Code 版的差异

- **agent 定义**：`agents/*.md`（frontmatter + markdown）翻译为 `codex/agents/*.toml`（`name` / `description` / `developer_instructions`）。正文语义逐条对应，以下几点做了宿主适配：
  - skill 加载：Claude 的 `Skill` 工具调用改为按路径读取 `~/.codex/skills/<name>/SKILL.md`
  - 项目规则入口：`.claude/CLAUDE.md` 改为优先读项目根 `AGENTS.md`，无则回退 `.claude/CLAUDE.md`；`.claude/rules/` 是普通文件目录，双端共用不迁移
  - 工具白名单：Claude 的 `tools:` 列表映射为 sandbox 模式——security 为 `read-only`（沙箱兜底"只审查不改码"边界），其余为 `workspace-write`
  - MCP 依赖（Figma / Playwright）：不再出现在工具白名单里，改为 agent 指令中的"未配置则跳过并回报"降级策略，需要时在 `config.toml` 的 `[mcp_servers]` 自行配置
  - model：不写死（Claude 版固定 `sonnet`），默认继承会话模型，TOML 内留有降级注释
- **并发**：Codex 默认 `max_threads = 6`，`max_depth = 1`。Forge 的派发拓扑（Controller 一层、工种不再下派）天然满足 depth 限制；同批超过 6 个 task 时 Controller 需拆批。
- **N4 审查与仲裁**：Claude 版经 `codex:rescue` 命令外呼 Codex 做阶段 2 审查与冲突仲裁，属于出站调用，diff 须先过 PII 脱敏门。Codex 版宿主即 Codex，改为原生派发 `forge-code-reviewer` subagent——本地互传不出站，PII 出站门只保留真正外发的场景（外部 API、Telegram、Memory 外部写入）。仲裁语义不变：不投票、Controller 按其结论收口、仲裁范围只限审查意见冲突。

## 字段名兼容性说明

`sandbox_mode` / `reasoning_effort` 等可选字段名以你安装的 Codex CLI 版本文档为准（`codex --help` 或官方 docs）。若某字段不被识别，删掉该行即可——核心的 `name` / `description` / `developer_instructions` 是稳定字段，agent 行为约束在指令正文里均有同义表述，不依赖配置字段生效。

## 移植进度

- [x] `codex/agents/` —— 7 个工种 + 1 个 N4 审查/仲裁（`forge-code-reviewer`）subagent TOML
- [x] `install-codex.sh` + `config.snippet.toml`
- [x] `codex/nodes` -> `commands/forge-ai-nodes` symlink
- [ ] `codex/prompts/` —— `/forge:run`、`/forge:ai` 等命令改写（去 `${CLAUDE_PLUGIN_ROOT}`、节点路径固定为 `~/.codex/forge/commands/forge-ai-nodes/`、派发语言改为显式 spawn 措辞、swarm 批次上限 6、N4 阶段 2 与仲裁由 `codex:rescue` 外呼改为 spawn `forge-code-reviewer`、PII 出站门范围相应收窄）
- [ ] 用户项目侧 `AGENTS.md` 生成（与 CLAUDE.md 同源）
