# Forge 在 Codex 中使用

Forge 采用 skill-native 结构（借鉴 [obra/superpowers](https://github.com/obra/superpowers) 的多宿主模式）：全部能力——入口、N1–N8 编排、实现与验证角色——都收敛在 `skills/` 的标准 SKILL.md 体系里，宿主中立。Codex 侧不需要任何适配层，靠原生 skill 发现直接使用。

## 安装

```bash
./install-codex.sh
```

只做一件事：`ln -s <repo>/skills ~/.agents/skills/forge`。Codex 启动时扫描 `~/.agents/skills/`，自动发现全部 forge skill。重启 Codex 生效。

脚本会顺带清理旧版适配层（agents TOML / prompts shim / 逐个 skill 链接）留下的 symlink。

## 前置

- subagent 并行派发需要 `multi_agent` 功能（近期版本默认 stable 开启）：`codex features list` 确认；未开启则 `codex features enable multi_agent`。
- **浏览器验收用 Codex 提供的浏览器/计算机操作能力**——`browser_use` / `computer_use` / Computer 插件，不同版本打包方式不同，以 `codex features list` 与官方文档为准（可能需要安装官方插件）。forge 不使用 Playwright / Cypress 之类的 E2E 框架。
- Figma 等可选能力按需在 `~/.codex/config.toml` 的 `[mcp_servers]` 配置；未配置时相关步骤自动降级并在回报中说明。

## 使用

没有斜杠命令，用自然语言触发对应 skill：

| 说法 | 触发 | 作用 |
| --- | --- | --- |
| 「用 forge 生成规格」「forge start」 | `forge-start` | PRD → requirements/design/tasks 三件套 |
| 「继续 forge 开发」「forge run」 | `forge-run` | 从 RUN_STATE 续跑，N1–N8 自动开发 |
| 「forge 进度」「forge status」 | `forge-status` | 只读进度汇报 |
| 「forge 复盘」「forge retro」 | `forge-retro` | 迭代复盘，沉淀 LESSONS |
| 「forge init」（高级） | `forge-init` | 只初始化项目上下文（forge-start 会自动做，一般不用单独跑） |
| 「forge prd」（高级） | `forge-prd` | 直接从需求文档生成规格三件套（forge-start 会自动做） |

## 工作机制

- **编排**：`skills/forge-run/` 内含 `SKILL.md`（入口）、`engine.md`（N1–N8 流程图）、`nodes/`（节点细则），按需加载。
- **角色派发（role-by-prompt）**：实现侧只有一个通才角色（`forge-implementer/dispatch-prompt.md`，按切片触及的层加载各领域清单），验证侧是 Reviewer / 安全 / QA。Controller 派发时把对应 `dispatch-prompt.md` 全文作为角色指令注入——不依赖任何宿主的具名 agent 注册表。Codex 用 `spawn_agent`，Claude Code 用 Agent 工具，同一份文本两边通用。
- **项目门面**：内容只维护一份在 `.claude/CLAUDE.md`；初始化会在项目根生成一行指针式 `AGENTS.md`（"请读取 `.claude/CLAUDE.md`"），两宿主共读同一正本。
- **状态文件**：`docs/specs/` 下的 `tasks.md` / `RUN_STATE.md` / `STATUS.md` / `LESSONS.md` 与宿主无关，可在两边交替续跑同一个项目。

## 更新与卸载

```bash
cd <repo> && git pull      # 更新，symlink 即时生效
rm ~/.agents/skills/forge  # 卸载
```
