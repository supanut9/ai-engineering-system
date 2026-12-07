# hello-todo-astro

A minimal, static-first todo-list application built with Astro 6 and
TypeScript. It serves as the Astro reference example for the AI Engineering
System workflow: a mostly static page with one small browser-local interaction
island.

## Quickstart

```bash
make setup
make test
make lint
make build
make run
```

Open [http://localhost:4321](http://localhost:4321) in a browser to use the
interactive UI.

## Project layout

```text
src/
  components/
    TodoApp.astro        browser-local todo island
  lib/
    todos.ts            pure todo model and persistence helpers
    todos.test.ts       Vitest tests for todo behavior
  pages/
    index.astro         static page shell
docs/                   workflow artifacts
```

## Makefile targets

| Target | Description |
|---|---|
| setup | `npm install` |
| run | `npm run dev` |
| test | `vitest run` |
| lint | `astro check` |
| build | `astro check && astro build` |

## Architecture notes

- Static-first page: `src/pages/index.astro` renders the document shell.
- No backend: todos persist in `localStorage` for the current browser.
- Pure model: `src/lib/todos.ts` owns create/toggle/delete/parse behavior so the
  important logic is testable without a DOM.
