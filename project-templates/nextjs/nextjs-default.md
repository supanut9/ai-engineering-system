# Next.js Default

## Use When

Use this blueprint when:

- the stack is Next.js
- the product is primarily a web application
- you want the standard App Router baseline

## Stack

- runtime: Node.js
- framework: Next.js
- router: App Router

## Code Architecture

- style: feature-oriented application structure

## Bootstrap

Initial setup:

```bash
npx create-next-app@latest my-app --ts --eslint --app
```

## Folder Structure

```text
app/
public/
src/
  components/
  features/
  lib/
  services/
  types/
docs/
  requirements/
  specs/
  architecture/
  plan/
  tests/
  release/
  maintenance/
.ai/
  workflow/
```

## Folder Responsibilities

- `app/` = routing, layouts, and entry screens
- `src/components/` = shared presentational components
- `src/features/` = feature-owned UI and local behavior
- `src/lib/` = lower-level helpers
- `src/services/` = backend calls and orchestration helpers
- `src/types/` = shared TypeScript types

## Required Workflow Files

- `AGENTS.md` or `CLAUDE.md` depending on tool
- `.ai/workflow/project-context.md`
- `.ai/workflow/workflow-state.md`
- `.ai/workflow/active-task.md`

## Naming Conventions

Verified against 2026 community consensus (Next.js docs, ESLint 10 migration guide, React 19 patterns).

| Thing | Convention | Example |
|---|---|---|
| Component file | `kebab-case.tsx` | `user-profile.tsx` |
| Component identifier inside | `PascalCase` | `export function UserProfile() {}` |
| Hook file | `kebab-case` starting with `use-` | `use-current-user.ts` |
| Hook identifier inside | `camelCase` starting with `use` | `export function useCurrentUser()` |
| Utility / service file | `kebab-case.ts` | `format-date.ts` |
| Function inside | `camelCase` | `formatDate()` |
| Types/interfaces file | `kebab-case.ts` | `user-types.ts` |
| Type identifier inside | `PascalCase` | `interface User {}` |
| Variables, props, state | `camelCase` | `firstName`, `isLoading` |
| Constants | `SCREAMING_SNAKE_CASE` | `MAX_RETRIES` |
| Event handlers (internal) | `camelCase` prefixed `handle…` | `handleSubmit` |
| Event handler props | `camelCase` prefixed `on…` | `onChange` |

**Why kebab-case for files:** avoids case-sensitivity collisions between
macOS / Windows (case-insensitive) and Linux / CI (case-sensitive). The
Next.js route conventions (`page.tsx`, `layout.tsx`, `route.ts`) already
follow this style; matching it for everything else keeps the tree uniform.

## Component and Export Patterns

- **Named exports by default.** Reserve `export default` for Next.js route
  components that require it (`page.tsx`, `layout.tsx`, `error.tsx`,
  `not-found.tsx`, `loading.tsx`, `route.ts`) and for `lazy()` code splits.
- **Server Components are the default.** Add `"use client"` only when the
  component uses hooks, browser APIs, or interactive event handlers.
- **Import direction:** server components may import client components,
  never the reverse. Cross the boundary by passing children/props.
- **Avoid `React.FC`** — type props inline as a `type` or `interface` and
  destructure on the function signature.

## React 19 Hooks Worth Knowing

- `use()` — read promises or context. Replaces most `useEffect` + `useState`
  fetch-on-mount patterns.
- `useActionState()` — form submission state machine.
- `useFormStatus()` — pending / error state inside a `<form>` action.
- `useOptimistic()` — optimistic updates while a server action resolves.

## Notes

- keep business logic out of page components where possible
- keep server and client responsibilities explicit
- use this as the default Next.js blueprint until a stronger frontend
  architecture pattern is needed
- the system's `tooling/nextjs/eslint.config.mjs` is the canonical ESLint
  flat config — projects bootstrapped via `init-project.sh` get it
  automatically
