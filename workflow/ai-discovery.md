# AI Discovery — how an agent learns project conventions

When an AI assistant (Claude Code, Codex, Cursor, Aider) opens a project
bootstrapped from this system, it needs to discover the conventions to
follow. This doc describes the three layers of discovery, what each
layer is for, and how to extend them safely.

The mechanism is the same regardless of which agent is in use; only the
file names and trigger semantics differ between tools.

## Layer 1 — Auto-loaded every session

Files in this layer are read by the agent at the start of every session
without any prompting. They are the "system prompt extension" for the
project.

| File | Role | Trigger |
|---|---|---|
| `CLAUDE.md` (root) | Boot ritual, expectations, where things live | Loaded on every session by Claude Code |
| `AGENTS.md` (root) | Cross-agent equivalent (Codex, Cursor, Aider) | Loaded by every tool that supports it |
| `.codex/config.toml` + `.codex/agents/*.toml` | Codex per-agent prompts | Loaded by Codex |
| `.claude/settings.json` | Hooks, permissions, model defaults | Loaded by Claude Code |
| `.claude/agents/*.md` | Subagent definitions (architect, planner, …) | Listed as available specialists |
| `.claude/skills/*/SKILL.md` | Skills, with `description:` frontmatter used for fuzzy triggering | Listed as available skills; fired when the user's phrasing matches |

Keep these files short and focused. `CLAUDE.md` should never exceed
~200 lines — past that, attention drops off and instructions get
ignored. Long content belongs in linked docs (workflow files,
phase artifacts), not in `CLAUDE.md`.

## Layer 2 — Read when relevant

Files in this layer are read only when the agent is instructed to
look. The instructions come from `CLAUDE.md` (Layer 1) or from a
skill that fires. All of these files are **bundled into the
bootstrapped project at init time**, so the agent never needs access
to the system repo to read them.

| File | When the agent reads it |
|---|---|
| `.ai/workflow/project-context.md` | On every new session, as part of the boot ritual in `CLAUDE.md` |
| `.ai/workflow/workflow-state.md` | Same — used to know the current phase + next step |
| `.ai/conventions/stack.md` | On every session — the chosen project-template blueprint (naming conventions, folder layout, function/pattern rules) |
| `.ai/conventions/workflow/ai-workflow.md` | When a skill or phase question references the 9-phase model |
| `.ai/conventions/workflow/phase-gates.md` | When checking whether a phase can advance |
| `.ai/conventions/workflow/subagent-contract.md` | When splitting work into parallel lanes |
| `.ai/conventions/workflow/task-lifecycle.md` | During Phase 5 task execution |
| `.ai/workflow/active-task.md` | When Phase 5 is active and a task is in flight |
| `.ai/workflow/service-map.md` | When the user asks about cross-app effects in a multi-service repo |
| `docs/requirements/*.md` | When Phase 0–1 work is happening, or to reference acceptance criteria during Phase 5 |
| `docs/specs/*.md` | When implementing a feature whose contract lives in the API or data-model spec |
| `docs/architecture/*.md` and `docs/architecture/decisions/*.md` | When discussing technical decisions or proposing changes that touch the boundaries |
| `docs/plan/*.md` | When selecting the next unit of work |
| `docs/tests/*.md` | During Phase 6 testing work |
| `docs/release/*.md` | During Phase 7 release prep |
| `docs/maintenance/*.md` | During Phase 8 ops work |

These files are the **state** of the project at any given moment.
`CLAUDE.md` is the **constitution** that tells the agent how to use them.

## Layer 3 — Skill-triggered specialised behavior

Skills under `.claude/skills/<name>/SKILL.md` are matched by their
`description:` field against the user's prompt. When a skill fires, its
body becomes available as additional context.

Default skills shipped by `init-project.sh`:

| Skill | Trigger phrasing |
|---|---|
| `workflow-runner` | "what's next", "what phase are we in", "drive this forward", "advance the workflow" |
| `project-intake` | "start a new project", "I want to build…", or any vague problem statement at Phase 0 |
| `requirements-prd` | "write a PRD", "user stories", "acceptance criteria" |
| `functional-spec` | "write the spec", "API contract", "data model" |
| `architecture-design` | "design the architecture", "system design", "data flow" |
| `adr-write` | "record this decision as an ADR", "write an ADR" |
| `implementation-planning` | "plan the implementation", "milestones", "task breakdown" |
| `test-planning` | "write the test plan", "what tests do we need" |
| `release-readiness` | "release checklist", "go-live plan", "rollback plan" |
| `pr-review` | "review this PR", "code review this change" |
| `changelog-update` | "update the changelog" |
| `dependency-review` | dependency-bump PRs, security advisories |

If a user prompt doesn't match any skill description, the agent falls
back to general behavior — that is when the `CLAUDE.md` boot ritual
matters most, since it tells the agent to consult workflow state
before coding.

## Extending discovery

When adding a new convention you want agents to follow, ask:

1. Is this short, universal, and always applicable? → Add to `CLAUDE.md`.
2. Is this a repeatable workflow with a clear "use when" trigger? → Add a skill.
3. Is this isolated work that benefits from a fresh context? → Add a subagent.
4. Is this project-state that changes over time? → Add to `.ai/workflow/` or `docs/`.

Avoid duplicating across layers. Each fact should have one canonical
location; everything else should link to it.

## Why the boot ritual matters

When the user opens Claude Code on a fresh bootstrapped project and
says "add a login button", there is no skill in the catalogue that
triggers on that phrasing. Without the boot ritual in `CLAUDE.md`,
the agent will happily write code without first knowing what phase
the project is in, what the locked non-goals are, or whether the
architecture has been chosen.

The boot ritual is what makes the workflow gates effective. Without
it, the skills are passive — they fire when the user thinks to invoke
them. With it, the agent self-orients on every session and routes
work through the right skill automatically.
