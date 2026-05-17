# Naming Conventions

Per-language naming standards. Verified 2026 against the cited authorities.

Each project-template doc references the relevant section of this file
instead of duplicating the table.

---

## TypeScript + React (Next.js, NestJS, Fastify, React Native, generic Node)

Sources: 2026 React community consensus; Next.js 16 docs.

| Thing | Convention | Example |
|---|---|---|
| Component file | `kebab-case.tsx` | `user-profile.tsx` |
| Component identifier inside | `PascalCase` | `export function UserProfile()` |
| Hook file | `kebab-case` starting with `use-` | `use-current-user.ts` |
| Hook identifier inside | `camelCase` starting with `use` | `export function useCurrentUser()` |
| Utility / service file | `kebab-case.ts` | `format-date.ts` |
| Function inside | `camelCase` | `formatDate()` |
| Types / interfaces file | `kebab-case.ts` | `user-types.ts` |
| Type identifier inside | `PascalCase`, no `I` prefix | `interface User {}` |
| Variables, props, state | `camelCase` | `firstName`, `isLoading` |
| Constants | `SCREAMING_SNAKE_CASE` | `MAX_RETRIES` |
| Event handler (internal) | `camelCase` prefixed `handle…` | `handleSubmit` |
| Event handler props | `camelCase` prefixed `on…` | `onChange` |
| Test file | `<thing>.test.ts(x)` or `<thing>.spec.ts` | `user-profile.test.tsx` |

**Why kebab-case for files:** avoids case-sensitivity collisions between
macOS / Windows (case-insensitive) and Linux / CI (case-sensitive).
Next.js's own route conventions (`page.tsx`, `layout.tsx`, `route.ts`)
already follow this style.

### Framework-specific additions

**NestJS** adds role suffixes that are part of the filename:
- `users.controller.ts` exports `UsersController`
- `users.service.ts` exports `UsersService`
- `users.module.ts` exports `UsersModule`
- `create-user.dto.ts` exports `CreateUserDto`
- `user.entity.ts` exports `User`
- Test files: `users.service.spec.ts` (colocated next to the source)

**Fastify** with Zod:
- Zod schema variable: `PascalCase` + `Schema` suffix → `CreateTodoSchema`
- Inferred type: `z.infer<typeof XSchema>` → `type CreateTodo = z.infer<typeof CreateTodoSchema>`
- Plugin function: `register<Thing>` → `registerTodoRoutes(app)`
- Route URLs: `kebab-case` → `/v1/todo-lists`

**Expo Router** route files allow `[param]` segment syntax:
- `app/todos/[id].tsx`
- `app/(tabs)/profile.tsx`

---

## Go

Sources: [Effective Go](https://go.dev/doc/effective_go); [Go Code Review Comments](https://github.com/golang/go/wiki/CodeReviewComments).

| Thing | Convention | Example |
|---|---|---|
| Source file | `lowercase.go` (single word) or `snake_case_test.go` | `handler.go`, `handler_test.go` |
| Package | `lowercase`, single word, no underscores or mixedCase | `package todo`, `package httpapi` |
| Exported identifier | `MixedCaps` (PascalCase) | `func NewService`, `type Repository` |
| Unexported identifier | `mixedCaps` (camelCase) | `func parseInput`, `var defaultPort` |
| Constants | `MixedCaps` or `mixedCaps` (NOT SCREAMING) | `const MaxRetries = 3` |
| Acronyms | preserve case throughout the identifier | `HTTPServer`, `userID`, `parseURL` |
| One-method interface | `<Verb>er` | `Reader`, `Closer`, `TodoSaver` |
| Method receiver | short, 1–2 letters, type-based | `func (s *Service) Get(...)` |
| Error sentinels | prefix `Err` | `var ErrNotFound = errors.New(...)` |
| Error types | suffix `Error` | `type ValidationError struct {}` |

**Context first:** every function touching IO takes `ctx context.Context`
as the first parameter, no exceptions. **Tests are table-driven** by default.

---

## Python (FastAPI)

Sources: [PEP 8](https://peps.python.org/pep-0008/).

| Thing | Convention | Example |
|---|---|---|
| Module (file) | `snake_case.py` | `todo_service.py`, `user_routes.py` |
| Package (directory) | `snake_case` | `src/my_service/services/` |
| Class | `PascalCase` | `class TodoService`, `class CreateTodoRequest` |
| Function / method | `snake_case` | `def create_todo()`, `async def list_todos()` |
| Variable / parameter | `snake_case` | `user_id`, `page_size` |
| Constants | `SCREAMING_SNAKE_CASE` at module scope | `MAX_RETRIES = 3` |
| Private | leading underscore | `_internal_helper()`, `_cache` |
| Type alias | `PascalCase` | `TodoId: TypeAlias = str` |
| Pydantic model | `PascalCase` + role suffix | `CreateTodoRequest`, `TodoResponse`, `TodoInDB` |
| Test file | `test_<thing>.py` | `test_todo_service.py` |
| Test function | `test_<verb_phrase>` | `def test_creates_todo_with_tags():` |
| FastAPI route URL | `kebab-case` plurals | `/v1/todo-lists`, `/v1/users` |

**Type hints are mandatory** in `src/` (enforced by `mypy --strict`).
**Pydantic `BaseModel`** for any boundary value — never plain
`dict[str, Any]` at API edges.

---

## Rust

Sources: [Rust API Guidelines — Naming](https://rust-lang.github.io/api-guidelines/naming.html); [Rust style guide](https://doc.rust-lang.org/nightly/style-guide/).

| Thing | Convention | Example |
|---|---|---|
| Source file / module | `snake_case.rs` | `todo_service.rs`, `health.rs` |
| Crate / package | `kebab-case` (Cargo) → `snake_case` inside | `Cargo.toml: name = "my-service"` → `use my_service::…` |
| Module path | `snake_case::snake_case` | `mod adapters::inbound::http` |
| Type / struct / enum / trait | `UpperCamelCase` | `struct TodoService`, `enum AppError`, `trait Repository` |
| Function / method | `snake_case` | `fn create_todo()`, `async fn find_by_id()` |
| Variable / parameter | `snake_case` | `let user_id = …` |
| Constants and statics | `SCREAMING_SNAKE_CASE` | `const MAX_RETRIES: u32 = 3;` |
| Enum variant | `UpperCamelCase` | `enum Error { NotFound, Invalid { reason: String } }` |
| Lifetime parameter | short lowercase prefixed `'` | `'a`, `'de`, `'static` |
| Generic type parameter | single `UpperCamelCase` letter, `T` by default | `fn map<T, U>(…)` |
| Macro | `snake_case!` | `assert_eq!`, `tracing::info!` |
| Trait conversion | `as_/to_/into_` per ownership | `as_str`, `to_string`, `into_inner` |
| Constructor | `new`, or `with_<field>` for variants | `Server::new()`, `Server::with_port(8080)` |

**Errors are types, not panics.** Library code returns `Result<T, E>`
everywhere. Use `thiserror` for domain error enums, `anyhow::Error` at
adapter boundaries or in `main`. `unwrap()` and `expect()` are only
acceptable in tests or after a `match` proves the variant.

---

## Cross-language patterns

- **One concept, one name.** A `User` in the database, `User` type in the
  domain, `User` in API responses. Resist `UserDTO`, `UserModel`,
  `UserDbo` variants unless they genuinely diverge in shape.
- **Avoid `Manager`, `Helper`, `Util`** as type suffixes — they signal a
  bag-of-functions that should be split into focused services.
- **Boolean names answer a yes/no question:** `isLoading`, `hasError`,
  `canEdit`, `should_retry`. Avoid bare adjectives like `loading` that
  read ambiguously.
- **Plurals match collections:** `users` is a list/iterable, `user` is a
  single value. URL paths use plurals for collection endpoints
  (`/v1/users`), singulars for the singleton case (`/v1/health`).
