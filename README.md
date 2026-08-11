# Forge - PRD-Driven Automated Development System

A Claude Code plugin that transforms Product Requirement Documents (PRDs) into production-ready code through AI-powered spec generation, automated task execution, and multi-stage quality review.

## Features

- **PRD to Specs**: Automatically generate technical specifications from requirement documents
- **AI-Driven Development**: One generalist implementer + independent verification (Reviewer/Security/QA) — the only division of labor is write vs. verify
- **Lanes**: Ceremony scales with project size (solo / standard / swarm) — small features stop paying for big-project structure
- **Two-shape gates**: Merged gate by default, three parallel gates on high-risk diffs — never zero, never downgraded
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

`run` picks a lane per feature (solo/standard/swarm), dispatches the generalist implementer, and runs full acceptance at the feature boundary, continuing until every feature is done.

## Workflow

```
Requirements (docs/prd/)
    ↓
[/forge:start] → specs: requirements.md + design.md + tasks.md
    ↓
[/forge:run] → Automated Development (N1–N8)
    ↓
Pick a lane (once per feature — ceremony scales with project size):
  Solo (default for small features) — one generalist agent implements
       all slices continuously in two dispatches
       (direction check after the first slice; no mid-run gates or QA)
  Standard — per task: implement → gates → smoke QA
  Swarm — parallel branches, each in its own worktree
    ↓
Feature exit boundary (unconditional, the single full verification point):
  Gates — merged single gate by default; Spec ‖ Reviewer ‖ Security in
          parallel when the diff touches high-risk signals
          (out-of-spec findings become proposals, except High/Critical security)
  Full QA — all TCs + journeys + visual regression + acceptance artifacts
  Feature-wide security review — where deferred audits get settled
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

The division of labor is **write vs. verify** — there are no discipline personas.

**Implementation side has exactly one role** — the generalist implementer (`forge-implementer/dispatch-prompt.md`). Tasks are vertical slices that naturally span frontend, backend, and database; the model is a generalist, and a persona adds nothing (in practice the "backend engineer" was writing React anyway). The former discipline skills are **demoted to on-demand checklists** the implementer loads for whichever layers a slice touches:

- **forge-platform-engineer** (checklist): project init & infra — scaffolding, build systems, Docker, CI/CD, env
- **forge-frontend-engineer** (checklist): web UI — stack detection, component reuse, real-page verification
- **forge-backend-engineer** (checklist): server APIs — layering, auth wiring, data access
- **forge-database-engineer** (checklist): data modeling, migration discipline, queries
- **forge-contract-engineer** (checklist): smart contracts (EVM/Solana/Move)

**Verification side stays independent** (the writer must never verify their own work — acceptance quality comes from independence, not disciplines):

- **forge-code-reviewer**: the Reviewer gate (review / re-verify / arbitration modes)
- **forge-security-engineer**: first-class security gate — code-level audit (OWASP), runs in parallel with the other gates on high-risk diffs; out-of-spec findings split by severity (High/Critical mandatory, the rest become proposals)
- **forge-qa-engineer**: boundary full acceptance (all TCs + journeys + visual regression + artifacts)
- **forge-doc-syncer**: documentation sync (facade is read-only detection)

Auxiliary skills: **forge-spec-writer** (spec generation), **forge-test-runner** (standalone test scaffolding, outside the N1–N8 pipeline), **forge-security** (METATRON penetration testing, explicit authorization required).

Dispatch is **role-by-prompt**: the controller injects a role's `dispatch-prompt.md` verbatim as the subagent's instructions — no host agent registry needed; works with Claude Code's Agent tool and Codex's spawn_agent alike. Subagents are read-only on state files — only the controller writes specs/state (single-writer rule).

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
│       ├── METRICS.jsonl       # Per-stage timings (single-writer; append-only)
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

Gates come in exactly two shapes, decided **at verification time** from the actual diff:

| Shape | When | Gates |
| ---- | ---- | ----- |
| **Merged gate** (default) | Diff touches no high-risk signal | One pass: quality + spec cross-check + OWASP in passing; depth self-scales with diff size |
| **Three gates** | Diff touches a high-risk signal (auth mechanism changes, object-level authorization, anonymous endpoints, payments, contracts, new attack surface, new sensitive-data paths, destructive migrations) | **In parallel**: Spec Compliance ‖ Reviewer Quality ‖ Security Audit, same diff snapshot |

**The spec is the only legislator**: every finding first passes a legislation filter — findings grounded in the spec get fixed as usual; out-of-spec enhancements (rate limiting, lock timeouts, extra defense layers) become **proposals for the user to approve**, with one exception: **High/Critical security findings are always mandatory** (production baseline — a spec that forgot to mention IDOR doesn't excuse shipping one). This rule comes from a measured failure mode: gate legislation + implementer copy-paste + memory retrieval lets out-of-spec controls compound run over run.

Fixes are batched: findings from all gates are merged and deduplicated, trivia (zero runtime-behavior change) is applied inline by the Controller, and the rest goes to one implementer dispatch. Re-verification is scoped — the fix plus that gate's own finding list goes back to **the gate that raised it**, not through a full re-review.

Two invariants always hold: **at least one correctness review always runs**, and **high-risk changes can never be downgraded**. When gates disagree, the independent Reviewer arbitrates that specific conflict — it does not become the sole gatekeeper for spec, QA, or security.

### Checkpoint & Recovery (`RUN_STATE.md`)

Forge tracks a per-task lifecycle (`IMPLEMENTING → REVIEWING → QA → DONE → IDLE`) in `docs/specs/RUN_STATE.md`. Combined with `tasks.md` checkboxes and a recorded Git baseline (commit + working-tree file snapshot), this lets a re-run of `/forge:run` **resume mid-task** — restart at the gate stage instead of redoing the whole task — and verify nothing changed underneath it before continuing. Recovery never relies on chat history. Every stage transition also appends a line to `docs/specs/METRICS.jsonl`, so `/forge:retro` can report where the time actually went.

The checkbox is the commit point: a task is only marked `[x]` **after** review, QA, and AC write-back have all completed, so a skipped `[x]` can never mean a skipped quality gate. If the baseline shows unexpected edits, Forge marks the task `BLOCKED` with a precise recovery instruction rather than guessing.

`RUN_STATE.md`, `STATUS.md`, `METRICS.jsonl`, `tasks.md`, `requirements.md`, `memory/`, and `LESSONS.md` follow a **single-writer** rule: only the controller writes them. Subagents return results and never touch state files, so parallel work can't corrupt the resume point.

### Learning Loop (`memory/`)

Lessons are structured and retrievable, not just appended prose. On finishing a task the controller writes pitfalls, decisions, and reusable patterns to `docs/specs/memory/{slug}.md` with `type`/`tags` frontmatter, and indexes them in `INDEX.md`. When a later feature starts, Forge searches that index by keyword and injects the top matches (≤5) into context — so what one feature learned, the next one reads. A hit on a known high-risk pitfall feeds into lane selection and gate-shape decisions (escalate only, never de-escalate). Out-of-spec gate proposals never enter memory — an unapproved enhancement is not a lesson.

### Lanes (ceremony scales with project size)

The controller picks a lane once per feature — **the lane decides how much ceremony runs**, so small projects stop paying for big-project structure:

- `solo` — default for small features: single module, ≤8 slices, no parallel win. One generalist agent implements **all slices continuously in two dispatches** (direction check after the first slice, then the rest run unattended), with zero mid-run gates or QA. All verification concentrates at the feature exit boundary. Total dispatches per feature: ~5-9 (the old per-task model needed ~75-80).
- `standard` — multi-module / strongly dependent tasks: per-task implement → gates → smoke QA.
- `swarm` — a frontier of ≥2 independent tasks: parallel branches, each in its own `git worktree`, merged back by the controller.

When unsure, start at `solo` — the first-slice checkpoint exposes a wrong call, and lanes can escalate but never silently de-escalate. The chosen lane is recorded in `RUN_STATE.md`; `solo` checkpoints each slice and `swarm` records each branch's worktree and stage, so interrupted runs resume precisely.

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

Independent tasks are dispatched to parallel subagents — but only when each runs in an isolated `git worktree` so they can't clobber each other's working tree or muddy diff attribution. The controller creates those worktrees on the spot; no project setup is required. Parallelism falls back to serial only for three hard reasons — not a git repo, insufficient disk, or a host that can't dispatch subagents concurrently — and the run states which one applied.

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

---

Built with [Claude Code](https://claude.ai/code) | Tuned for Claude 5 models
