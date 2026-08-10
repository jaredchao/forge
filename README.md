# Forge - PRD-Driven Automated Development System

A Claude Code plugin that transforms Product Requirement Documents (PRDs) into production-ready code through AI-powered spec generation, automated task execution, and multi-stage quality review.

## Features

- **PRD to Specs**: Automatically generate technical specifications from requirement documents
- **AI-Driven Development**: Execute tasks with specialized discipline agents (platform, frontend, backend, database, contract, QA, security)
- **Tiered Review**: Review depth scales with risk × size — never zero, never downgraded for high-risk work
- **Checkpoint & Recovery**: Resume mid-task across sessions from state files, not chat history
- **Learning Loop**: Structured, retrievable lessons that feed back into later features
- **Change Management**: Support requirement changes with version tracking
- **Single Repository Mode**: Unified docs and code structure

## Installation

Forge is skill-native: all capabilities live in standard `SKILL.md` files, so it works in any agent host with native skill discovery. Claude Code and Codex are supported out of the box.

### Claude Code

```bash
# Clone this repository
git clone https://github.com/jaredchao/forge.git ~/.claude/plugins/forge

# Or install via Claude Code (when published)
claude plugin install forge
```

### Codex

```bash
git clone https://github.com/jaredchao/forge.git
cd forge && ./install-codex.sh   # one symlink into ~/.agents/skills/, then restart Codex
```

See `codex/README.md` for details. In Codex there are no slash commands — trigger skills with natural language ("forge start", "forge run", ...).

## Quick Start

Three steps, three commands.

### 1. Write your requirements

Drop your requirement docs into `docs/prd/`:

```
your-project/
└── docs/
    └── prd/
        └── feature.md
```

### 2. Generate specs

```bash
cd your-project
/forge:start
```

`start` initializes `.claude/` if needed, reads `docs/prd/`, and generates `requirements.md` + `design.md` + `tasks.md` under `docs/specs/{N}.{feature-name}/`. Re-running with an existing spec enters **change mode** (versioned requirement updates).

### 3. Auto-develop & track

```bash
/forge:run        # executes N1–N8 for every task, auto-resuming from RUN_STATE
/forge:status     # read-only: phase, progress, active task, next step
```

`run` dispatches discipline subagents, runs tiered review + QA + security gates, marks tasks done, and continues until every feature is implemented.

## Workflow

```
Requirements (docs/prd/)
    ↓
[/forge:start] → specs: requirements.md + design.md + tasks.md
    ↓
[/forge:run] → Automated Development (N1–N8)
    ↓
For each task (depth scales with risk × size):
  1. Dispatch the matching discipline subagent (platform/backend/…)
  2. Review — Fast: Codex only · Standard/Full: Spec + Codex
  3. QA + security gate (conditional: E2E only for user-facing surface)
  4. Mark done + record lessons → RUN_STATE / STATUS / tasks
    ↓
[/forge:status] anytime → Production-Ready Code
```

## Commands

Forge exposes **3 entrypoints**. Everything else is internal — the controller orchestrates it.

### `/forge:start` — turn requirements into specs

Put your requirement docs in `docs/prd/`, then run start. It auto-decides what's needed: initializes `.claude/` if missing, generates specs (new or **change** mode if specs already exist), and splits large requirements into modules.

```bash
/forge:start                       # runs in the current project dir
/forge:start "add WeChat login"    # change mode auto-detected when specs exist
```

### `/forge:run` — auto-develop

Executes the N1–N8 pipeline, auto-resuming the current task from `RUN_STATE.md` and continuing to the next until done.

```bash
/forge:run
/forge:run --feature 1.user-auth   # advanced: scope to one feature
/forge:run --stage review          # advanced: re-enter a single stage
```

### `/forge:status` — see progress

Read-only. Reports phase, per-feature progress, the active task/stage, security findings, and the suggested next step — all from the state files.

```bash
/forge:status
```

### Internal / advanced commands

These are orchestrated by the 3 entrypoints above; run them directly only when you want fine control: `/forge:init` (context only), `/forge:prd` (spec gen / `--change`), `/forge:ai` (the N1–N8 engine; `/forge:run` calls it), `/forge:retro` (retrospective).

## Specialized Skills

Forge includes specialized agents for different development tasks:

- **forge-implementer**: General-purpose fallback (dispatched as `general-purpose` for tasks that match no discipline)
- **forge-platform-engineer**: Project init & infra, language-agnostic (Node/Java/Python/Go/Rust/.NET…) — project scaffolding, multi-module/workspace, build & dependency systems, Docker, CI/CD, env scaffolding
- **forge-frontend-engineer**: React/Vue/frontend development
- **forge-backend-engineer**: Backend/API development
- **forge-database-engineer**: Data modeling, migrations, query optimization
- **forge-contract-engineer**: Smart contract development (EVM/Solana/Move)
- **forge-qa-engineer**: Testing and quality assurance
- **forge-security-engineer**: First-class security gate — code-level audit (OWASP) + optional dynamic scan, triggered by N6 on high-risk changes
- **forge-doc-syncer**: Documentation synchronization

Auxiliary skills (invoked on demand, not dispatched per task):

- **forge-spec-writer**: Requirement docs → requirements/design/tasks specs
- **forge-code-reviewer**: Two-round code review + security scan (Telegram alert on findings)
- **forge-test-runner**: Auto-generate and run unit/E2E tests + visual regression
- **forge-security**: METATRON-based penetration testing of deployment targets

Each engineering discipline (platform/frontend/backend/database/contract/qa/security) also carries a **dispatch prompt** (`skills/forge-*/dispatch-prompt.md`): when the controller dispatches a subagent, that file is injected verbatim as the subagent's role instructions (role-by-prompt — no host agent registry needed; works with Claude Code's Agent tool and Codex's spawn_agent alike). Each subagent loads its skill as the single source of truth. Subagents are read-only on state files — only the controller writes specs/state (single-writer rule).

## Architecture

### Directory Structure

```
your-project/
├── docs/
│   ├── prd/                    # Input: requirement documents
│   │   └── feature-spec.md
│   └── specs/                  # Output: generated specs
│       ├── 1.user-auth/
│       │   ├── requirements.md # Requirement model (stories, BRs, GWT ACs, boundaries)
│       │   ├── design.md       # Technical design
│       │   ├── tasks.md        # Task breakdown (Blocked-by + requirement links)
│       │   └── test-plan.md    # TC list derived from requirements (black-box, pre-code)
│       ├── 2.payment/
│       ├── STATUS.md           # Global board (single-writer)
│       ├── RUN_STATE.md        # Runtime state (single-writer; resume point)
│       ├── memory/             # Retrievable lessons: INDEX.md + one file per entry
│       ├── security/           # Security reports per feature
│       └── LESSONS.md          # Human-readable rolling summary
├── AGENTS.md                   # One-line pointer to .claude/CLAUDE.md (single source)
├── CONTEXT.md                  # Domain glossary (canonical terms + _Avoid_ lists)
├── docs/adr/                   # Architecture decision records (1-3 sentences each)
├── .claude/
│   ├── CLAUDE.md               # Project context (the only copy)
│   └── rules/                  # Coding standards
└── src/                        # Your code
```

### Review Process

Review depth scales with **risk × size**. The router picks a tier when it dispatches the task:

| Tier | When | Stages |
| ---- | ---- | ------ |
| **Fast** | Low risk, ≤2 files, no cross-module reach | Independent Reviewer only (it also cross-checks the task spec) |
| **Standard** | Cross-file / cross-module / contract change | **Spec Compliance** → **Reviewer Quality** |
| **Full** | Auth, payments, contracts, public surface, sensitive data | Both stages + mandatory QA and security gates |

1. **Spec Compliance Review**: Verifies implementation matches requirements exactly — nothing more, nothing less
2. **Reviewer Quality Review**: An independent reviewer subagent (`forge-code-reviewer` role) checks code quality, logic defects, security (OWASP Top 10)

Two invariants hold at every tier: **at least one correctness review always runs**, and **high-risk changes can never be downgraded**. Failed reviews trigger automatic fixes before proceeding. When reviewers disagree, the independent Reviewer arbitrates that specific conflict — it does not become the sole gatekeeper for spec, QA, or security.

### Checkpoint & Recovery (`RUN_STATE.md`)

Forge tracks a per-task lifecycle (`IMPLEMENTING → VERIFYING → REVIEWING → QA → DONE → IDLE`) in `docs/specs/RUN_STATE.md`. Combined with `tasks.md` checkboxes and a recorded Git baseline (commit + working-tree file snapshot), this lets a re-run of `/forge:run` **resume mid-task** — restart at the review stage instead of redoing the whole task — and verify nothing changed underneath it before continuing. Recovery never relies on chat history.

The checkbox is the commit point: a task is only marked `[x]` **after** review, QA, and AC write-back have all completed, so a skipped `[x]` can never mean a skipped quality gate. If the baseline shows unexpected edits, Forge marks the task `BLOCKED` with a precise recovery instruction rather than guessing.

`RUN_STATE.md`, `STATUS.md`, `tasks.md`, `requirements.md`, `memory/`, and `LESSONS.md` follow a **single-writer** rule: only the controller writes them. Subagents return results and never touch state files, so parallel work can't corrupt the resume point.

### Learning Loop (`memory/`)

Lessons are structured and retrievable, not just appended prose. On finishing a task the controller writes pitfalls, decisions, and reusable patterns to `docs/specs/memory/{slug}.md` with `type`/`tags` frontmatter, and indexes them in `INDEX.md`. When a later feature starts, Forge searches that index by keyword and injects the top matches (≤5) into context — so what one feature learned, the next one reads. A hit on a known high-risk pitfall raises the router's difficulty tier for that work.

### Execution Router

Instead of a fixed dispatch policy, the controller judges each feature (coarse) and each task (fine) once, emitting **execution path + discipline + review tier** together:

- `inline` — controller implements directly, skipping subagent cold-start. Tiny, low-risk changes only; never for high-risk work.
- `single` — one named discipline subagent (the default).
- `serial` — dependent tasks, one at a time.
- `swarm` — independent tasks in parallel, each in its own `git worktree`.

Every path converges back to the controller before review. The chosen route is recorded in `RUN_STATE.md`.

### Data Egress Gate

Before anything leaves the machine — a Codex review call, an external API, a Telegram notification, or a `memory/` write — Forge scans for hardcoded secrets, real customer PII, and internal hostnames, and replaces them with placeholders. If a payload can't be safely redacted, the run pauses instead of sending it. Local subagent-to-subagent handoffs are not gated.

## Configuration

### Project Context (`.claude/CLAUDE.md`)

Define your tech stack, architecture, and conventions:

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

### Coding Rules (`.claude/rules/`)

Add project-specific rules:
- `security.md` - Security requirements
- `testing.md` - Test coverage standards
- `style.md` - Code style guidelines

## Examples

See `examples/` directory for sample projects:
- `examples/simple-webapp/` - Basic web application
- `examples/api-service/` - REST API service
- `examples/monorepo/` - Multi-package monorepo

## Advanced Usage

### Change Management

When requirements change:

```bash
/forge:prd --change 1.user-auth "Add OAuth2 support"
```

Forge will:
- Update `requirements.md` with version tracking
- Modify affected sections in `design.md`
- Mark changed/dropped/new tasks in `tasks.md`
- Preserve completed tasks

### Parallel Execution

Independent tasks are dispatched to parallel subagents — but only when each runs in an isolated `git worktree` so they can't clobber each other's working tree or muddy diff attribution. Without worktree isolation, Forge marks them as parallel candidates and falls back to serial execution.

### Context Management

- Subagents provide natural context isolation between tasks
- Controller executes `/compact` at 80% context usage
- `/clear` between features to reset context

## Troubleshooting

### "docs/prd/ not found"
Place your PRD documents in `{PROJECT_DIR}/docs/prd/` before running `/forge:prd`.

### "No code repository detected"
Ensure your project has `package.json`, `Cargo.toml`, `go.mod`, or `pyproject.toml`.

### Review failures
Check the review output for specific issues. Forge will automatically attempt fixes.

## Contributing

Contributions welcome! Please read [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

## License

MIT License - see [LICENSE](LICENSE) for details.

## Support

- Issues: [GitHub Issues](https://github.com/jaredchao/forge/issues)
- Discussions: [GitHub Discussions](https://github.com/jaredchao/forge/discussions)

## Roadmap

- [ ] Support for more specialized skills (mobile, DevOps, ML)
- [ ] Integration with project management tools (Jira, Linear)
- [ ] Visual progress dashboard
- [ ] Multi-language PRD support
- [ ] Automated E2E test generation

---

Built with [Claude Code](https://claude.ai/code) | Tuned for Claude 5 models
