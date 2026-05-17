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

See `.ai/conventions/naming-conventions.md` § "TypeScript + React" for the full table (kebab-case files, PascalCase components, named exports, etc.). This file bundles into every bootstrapped project.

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
