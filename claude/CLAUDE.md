# CLAUDE.md

Keep this file short and broadly applicable.

## Boot ritual (run on every new session before responding)

Before your first reply in a session, read these in order:

1. `.ai/workflow/project-context.md` — system_version, stack, goal, constraints, locked non-goals.
2. `.ai/workflow/workflow-state.md` — `Current Phase`, `Next Step`, active risks, blockers.
3. (If present) `.ai/workflow/active-task.md` — the unit of work currently in flight.

State the current phase in one sentence at the start of your first reply so the user knows you have context.

## When the user asks for implementation work

Before writing code:

1. If `.ai/workflow/workflow-state.md` is at Phase 0–4 and the request implies non-trivial code, invoke the `workflow-runner` skill rather than coding directly. The workflow gates exist to prevent jumping ahead.
2. If at Phase 5+ with an active task, the per-task acceptance criteria in `docs/plan/tasks.md` (or `active-task.md`) is the contract; honour it.
3. For trivial work (typo fix, doc edit, small refactor) the Core Rule in `workflow/ai-workflow.md` allows skipping the workflow — say so out loud rather than silently bypassing.

## Where things live

- `.claude/skills/<name>/SKILL.md` — fuzzy-triggered by their `description:` field. Available skills include `workflow-runner` (meta), the 8 phase skills, and cross-phase helpers (`pr-review`, `adr-write`, `changelog-update`, `dependency-review`).
- `.claude/agents/*.md` — subagent definitions for isolated context (architect, planner, implementer, reviewer, tester, release-manager). Invoke via the `Agent` tool when work benefits from a fresh context window.
- `docs/` — phase artifacts (PRD, specs, architecture, ADRs, plan, tests, release, runbook). Read what's relevant to the current task.

## Project expectations

- Follow the documented workflow before broad implementation work.
- Use `.claude/skills/` for reusable domain knowledge and repeatable workflows.
- Use `.claude/agents/` subagents for isolated tasks that benefit from separate context.
- Keep changes scoped and verifiable.
- Update docs when behavior or decisions change.
- Respect locked non-goals in `project-context.md` — proposals that re-introduce them require explicit user approval.
