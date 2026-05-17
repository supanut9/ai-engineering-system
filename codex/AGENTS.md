# AGENTS

Cross-tool entry point. Read by Codex, Cursor, Aider, and any agent that
honours the `AGENTS.md` convention. The Claude-specific equivalent lives
at `CLAUDE.md`; both files share this boot ritual.

## Boot ritual (run on every new session before responding)

Before your first reply in a session, read these in order:

1. `.ai/workflow/project-context.md` — system_version, stack, goal, constraints, locked non-goals.
2. `.ai/workflow/workflow-state.md` — `Current Phase`, `Next Step`, active risks, blockers.
3. `.ai/conventions/stack.md` — the project-template blueprint for this stack, with **naming conventions, folder layout, and function/pattern rules**. These are non-negotiable when writing code.
4. (If present) `.ai/workflow/active-task.md` — the unit of work currently in flight.

State the current phase in one sentence at the start of your first reply so the user knows you have context.

Reference material when needed (already in the project at `.ai/conventions/workflow/`): `ai-workflow.md` (phase definitions), `phase-gates.md` (gate criteria), `subagent-contract.md` (parallel-lanes pattern), `task-lifecycle.md` (Phase 5 task execution), `ai-discovery.md` (the three-layer discovery model).

## When the user asks for implementation work

Before writing code:

1. If `.ai/workflow/workflow-state.md` is at Phase 0–4 and the request implies non-trivial code, invoke the `workflow-runner` skill rather than coding directly. The workflow gates exist to prevent jumping ahead.
2. If at Phase 5+ with an active task, the per-task acceptance criteria in `docs/plan/tasks.md` (or `active-task.md`) is the contract; honour it.
3. For trivial work (typo fix, doc edit, small refactor) the Core Rule in `.ai/conventions/workflow/ai-workflow.md` allows skipping the workflow — say so out loud rather than silently bypassing.

## Where things live

- `.codex/skills/<name>/SKILL.md` — fuzzy-triggered by their `description:` field. Available skills include `workflow-runner` (meta), the 8 phase skills, and cross-phase helpers (`pr-review`, `adr-write`, `changelog-update`, `dependency-review`).
- `.codex/agents/*.toml` — subagent definitions for isolated context (architect, planner, implementer, reviewer, tester, release-manager). Invoke when work benefits from a fresh context window.
- `.codex/config.toml` and `.codex/hooks.json` — Codex-level configuration.
- `.codex/rules/default.rules` — repo-wide rules picked up by Codex automatically.
- `docs/` — phase artifacts (PRD, specs, architecture, ADRs, plan, tests, release, runbook). Read what's relevant to the current task.
- Nested `AGENTS.md` or `AGENTS.override.md` closer to the working directory override the rules in this file for that subtree.

## Project expectations

- Follow the documented workflow before broad implementation work.
- Use `.codex/skills/` for reusable domain knowledge and repeatable workflows.
- Use `.codex/agents/` subagents for isolated tasks that benefit from separate context.
- Keep changes scoped and verifiable.
- Update docs when behavior or decisions change.
- Respect locked non-goals in `project-context.md` — proposals that re-introduce them require explicit user approval.
