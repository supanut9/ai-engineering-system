# React Native + Expo

## Use When

Use this blueprint when:

- the product targets iOS and/or Android (with optional web support)
- the team wants a managed Expo workflow with OTA updates
- the stack is React Native + TypeScript
- file-based routing is preferred (Expo Router)

## Stack

| Layer | Choice | Notes |
|---|---|---|
| Language | TypeScript (strict) | All source files `.ts` / `.tsx` |
| Framework | React Native | Version pinned by Expo SDK |
| SDK / toolchain | Expo SDK 55 | Source of truth for all native packages |
| Routing | Expo Router | File-based; screens under `app/` |
| Styling | StyleSheet.create | Add NativeWind or Tamagui for design system |
| State | useState + Context | Add Zustand when justified |
| Networking | fetch + @tanstack/react-query | Query when server state gets complex |
| Secure storage | expo-secure-store | Required for tokens; never AsyncStorage |
| Testing | jest-expo + @testing-library/react-native | Pin jest@29 (jest-expo requirement) |
| Linting | eslint-config-expo | |
| Native builds | EAS Build | |
| OTA updates | EAS Update | |

## Code Architecture

Screens live under `app/` following Expo Router file conventions. Keep screens
thin — business rules and API calls belong in `services/` and `hooks/`.

- `components/` — presentational, platform-agnostic UI components
- `hooks/` — custom React hooks (data fetching, device APIs, auth state)
- `services/` — API clients, third-party integrations, auth flows
- `types/` — shared TypeScript types and interfaces
- `constants/` — design tokens, route names, environment values
- `assets/` — images, fonts, icon sets

## Bootstrap

Use the pre-configured skeleton:

```bash
cp -r templates/skeletons/react-native-expo/ my-app
cd my-app
npm install --legacy-peer-deps
npm start
```

## Folder Structure

```text
app/
  _layout.tsx          <- root layout (Stack navigator, providers)
  index.tsx            <- home screen
components/
hooks/
services/
types/
constants/
assets/
__tests__/
docs/
  requirements/ specs/ architecture/ plan/ tests/ release/ maintenance/
.ai/
  workflow/
```

## Folder Responsibilities

- `app/` — Expo Router screens and layouts only; keep thin
- `components/` — shared UI; no screen-level business logic
- `hooks/` — abstract device APIs, auth state, data fetching
- `services/` — API clients, third-party wrappers
- `types/` — TypeScript types and enums shared across the app
- `constants/` — colors, spacing, config values
- `__tests__/` — test files; mirror source structure
- `docs/` — workflow phase artifacts (requirements through maintenance)
- `.ai/workflow/` — agent context files

## Required Workflow Files

- `AGENTS.md` or `CLAUDE.md` depending on the agent tool in use
- `.ai/workflow/project-context.md`
- `.ai/workflow/workflow-state.md`
- `.ai/workflow/active-task.md`

## Naming Conventions

Verified against the 2026 React Native + Expo community style; same as the Next.js template since the React/TS layer is identical.

| Thing | Convention | Example |
|---|---|---|
| Component file | `kebab-case.tsx` | `todo-list.tsx`, `add-todo-form.tsx` |
| Component identifier inside | `PascalCase` | `export function TodoList() {}` |
| Hook file | `use-<thing>.ts` | `use-todos.ts` |
| Hook identifier inside | `useThing` (camelCase, must start with `use`) | `export function useTodos()` |
| Utility / service file | `kebab-case.ts` | `format-date.ts`, `api-client.ts` |
| Function inside | `camelCase` | `formatDate()` |
| Types / interfaces file | `kebab-case.ts` | `todo-types.ts` |
| Type identifier inside | `PascalCase` | `interface Todo` |
| Variables / props / state | `camelCase` | `firstName`, `isLoading` |
| Constants | `SCREAMING_SNAKE_CASE` | `MAX_TODOS` |
| Event handler (internal) | `camelCase` prefixed `handle…` | `handlePress`, `handleSubmit` |
| Event handler props | `camelCase` prefixed `on…` | `onPress`, `onChange` |
| Expo Router route file | `kebab-case` (or `[param]` segment) | `app/todos/[id].tsx`, `app/(tabs)/profile.tsx` |
| Test file | `<thing>.test.ts` or `__tests__/<thing>.test.tsx` | `todo-list.test.tsx` |

## Component and Export Patterns

- **Named exports by default.** Reserve `export default` for files Expo Router requires it (route screens, layouts) and for lazy-loaded components.
- **Avoid `React.FC`** — type props inline as a `type` or `interface` and destructure on the function signature.
- **Use `Pressable`, not `TouchableOpacity`** (Pressable is the React Native team's recommended interactive primitive since RN 0.72).
- **Compose styles via `StyleSheet.create({...})` at the bottom of the file**; co-locate styles with their component.
- **`useState` for component-local state, `useReducer` once it has 3+ related fields**, lift to a hook or store only when shared.

## React 19 Hooks Worth Knowing

Same as the Next.js template — RN 0.85 ships with React 19.2 so all four new hooks (`use()`, `useActionState()`, `useFormStatus()`, `useOptimistic()`) are available.

## Notes and Constraints

**app.json / app.config.ts** — holds name, slug, version, icons, and platform
config. Rename to `app.config.ts` for dynamic config (env vars at build time).
Set `bundleIdentifier` (iOS) and `package` (Android) before the first EAS build.

**Native vs JS-only changes** — JS changes (screens, styles, API calls) deploy
via EAS Update without store review. Native changes (new SDK module, config
plugin, permissions) require a full EAS Build + store submission. Batch native
changes into dedicated sprints.

**expo prebuild** — generates `ios/` and `android/` directories. In the managed
workflow, gitignore these and let EAS Build generate them on the build server.

**TypeScript** — extends `expo/tsconfig.base`. Keep `"strict": true`. Add
`"types": ["jest"]` to include jest globals in test files.
