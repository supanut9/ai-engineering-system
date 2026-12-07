# Astro Reference Example Plan

**Status:** in progress
**Last updated:** 2026-05-28
**Owner:** supanut9
**Audience:** maintainers adding and reviewing AI Engineering System stack examples

---

## 1. Context And Goal

Problem:
- `astro-default` now exists as a starter template, but there is no filled Astro
  reference project under `examples/` showing the full workflow, docs, tests,
  and verification path.

Prompt / trigger:
- After adding `astro-default`, plan the next feature.

Intended outcome:
- Add `examples/hello-todo-astro/` as the Astro proof-of-correctness example,
  wired into docs and `scripts/verify-example.sh`.

---

## 2. Locked Scope

In scope:
- A content-first Astro todo example that demonstrates Astro's route-oriented
  structure, content/static rendering defaults, and small interactive island.
- Full workflow artifact set under `docs/` and `.ai/workflow/`.
- `make setup`, `make test`, `make lint`, and `make build`.
- `scripts/verify-example.sh --example hello-todo-astro`.
- Docs updates in `docs/examples.md` and any reference lists.
- Astro AI tooling note aligned with `docs/maintenance/ai-tools.md`.

Out of scope:
- SSR adapter setup.
- Database persistence.
- Authentication.
- A full API equivalent to the backend examples.
- Releasing a new package version.

---

## 3. Audit

| Area | Exists | Status |
|---|---:|---|
| `astro-default` skeleton | Yes | Committed and pushed |
| Astro stack blueprint/profile | Yes | Includes Astro Docs MCP standard |
| `examples/hello-todo-astro/` | Yes | Phase 1 scaffold complete |
| `verify-example.sh` Astro detection | Yes | Phase 1 complete |
| `docs/examples.md` Astro entry | No | Needs update |
| Astro example CI workflow | No | Needs example-local workflow |

---

## 4. Locked Stack / Versions

| Layer | Choice | Version |
|---|---|---|
| Runtime | Node.js | `>=22.12.0` |
| Framework | Astro | `6.3.8` |
| Language | TypeScript | `6.0.3` |
| Type/template check | `@astrojs/check` | `0.9.9` |
| Test runner | Vitest | latest compatible at implementation time |
| Package manager | npm in example | package-lock committed |

Use the same Astro and TypeScript pins as `templates/skeletons/astro-default/`
unless a fresh audit at implementation time finds a required patch.

---

## 5. Architecture

`hello-todo-astro` should be a static-first Astro app with a small todo
experience:

- `src/pages/index.astro` renders the initial page shell.
- `src/components/TodoApp.tsx` or `src/components/TodoApp.astro` owns the
  interactive todo UI. Prefer Astro-only behavior if it stays ergonomic; add a
  React integration only if interactivity becomes clearer and the tradeoff is
  documented.
- `src/lib/todos.ts` owns pure todo operations and local persistence helpers.
- Tests cover the pure todo behavior and at least one rendered component/page
  contract.
- Docs explicitly explain how this example differs from API-backed examples:
  static-first page, browser-local state, no server-owned persistence.

---

## 6. File Layout

```text
examples/hello-todo-astro/
  .ai/workflow/
  .github/workflows/ci.yml
  docs/
    architecture/
    maintenance/
    plan/
    release/
    requirements/
    specs/
    tests/
  public/
  src/
    components/
    lib/
    pages/
  CHANGELOG.md
  Makefile
  README.md
  astro.config.mjs
  package.json
  package-lock.json
  tsconfig.json
```

---

## 7. Phased Roadmap

### Phase 1 - Scaffold And Verification Harness

Status: complete.

| Lane | Work |
|---|---|
| L1 | Copy/derive the Astro skeleton into `examples/hello-todo-astro/` and rename project metadata. |
| L2 | Add Astro detection and verify flow to `scripts/verify-example.sh`. |

Exit criteria:
- `scripts/verify-example.sh --example hello-todo-astro` reaches setup, test,
  lint, and build steps.

### Phase 2 - Working Todo Example

Status: complete.

| Lane | Work |
|---|---|
| L1 | Implement the todo page, pure todo model, and browser-local persistence. |
| L2 | Add tests and Makefile scripts for test/lint/build. |

Exit criteria:
- Fresh checkout can run `make setup && make test && make lint && make build`.

### Phase 3 - Workflow Docs And Example Catalog

| Lane | Work |
|---|---|
| L1 | Fill Phase 0-8 docs in the example. |
| L2 | Update `docs/examples.md`, README/reference lists, and example comparison tables. |

Exit criteria:
- Example docs explain the Astro-specific architecture and the no-backend
  divergence clearly.

### Phase 4 - CI And Final Verification

| Lane | Work |
|---|---|
| L1 | Add example-local GitHub Actions workflow. |
| L2 | Run full verification and update changelog if release-facing. |

Exit criteria:
- `verify-example.sh --example hello-todo-astro` passes locally.
- `git diff --check` passes.
- Production dependency audit is clean or documented.

---

## 8. Parallel Sub-Agent Execution Plan

### Wave 1

| Lane | Agent Type | Owned Paths | Must-not-touch | Acceptance Criteria |
|---|---|---|---|---|
| L1 | implementer | `examples/hello-todo-astro/**` | `scripts/**`, root docs | Example scaffold exists and installs. |
| L2 | implementer | `scripts/verify-example.sh` | `examples/**` except read-only inspection | Astro example is detected and verified through setup/test/lint/build. |

### Wave 2

| Lane | Agent Type | Owned Paths | Must-not-touch | Acceptance Criteria |
|---|---|---|---|---|
| L1 | implementer | `examples/hello-todo-astro/src/**`, tests | docs catalog | Todo behavior works and tests pass. |
| L2 | planner | `examples/hello-todo-astro/docs/**`, `.ai/workflow/**` | source code | Workflow docs are complete and Astro-specific. |

### Wave 3

| Lane | Agent Type | Owned Paths | Must-not-touch | Acceptance Criteria |
|---|---|---|---|---|
| L1 | reviewer | `docs/examples.md`, README/reference docs | source code | Catalog documents the new example consistently. |
| L2 | tester | verification only | source files | Reports exact verification commands and results. |

---

## 9. Critical Decisions

| # | Decision | Rationale |
|---|---|---|
| 1 | Build `hello-todo-astro` as a static-first local todo app, not an API clone. | Astro's core value is content/static rendering; forcing an API clone would hide the stack's actual shape. |
| 2 | Keep npm as the example package manager. | Existing examples commit npm lockfiles; npm keeps example verification broadly portable. |
| 3 | Use Astro Docs MCP guidance in the example docs. | This follows Astro's official AI tooling standard and the new starter convention. |
| 4 | Add `verify-example.sh` support before broad docs work. | Verification defines the done path and prevents a docs-only example from drifting. |

---

## 10. Verification

Concrete smoke tests:

1. `PATH=/opt/homebrew/bin:$PATH /opt/homebrew/bin/bash scripts/verify-example.sh --example hello-todo-astro`
2. `cd examples/hello-todo-astro && make setup && make test && make lint && make build`
3. `cd examples/hello-todo-astro && npm audit --omit=dev --audit-level=moderate`
4. `git diff --check`

---

## 11. Risks And Open Questions

1. Astro component testing can pull in extra DOM tooling; keep the first test
   slice focused on pure todo logic plus build/check gates unless UI tests are
   cheap.
2. Adding a client framework integration increases the example's scope. Prefer
   no integration unless the interaction layer becomes awkward.
3. Astro 6 requires Node 22.12.0 or newer; verify local and CI Node versions
   before implementation.

---

## 12. Pre-Flight Before Execution

- [x] Scope locked and agreed
- [x] Stack / version choices confirmed
- [x] Agent wave assignments reviewed
- [x] Must-not-touch paths listed for every lane
- [x] Acceptance criteria defined for every lane
