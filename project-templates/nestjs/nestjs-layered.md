# NestJS Layered

## Use When

Use this blueprint when:

- the stack is NestJS
- the code architecture is layered
- the service should align with standard Nest module structure

## Stack

- runtime: Node.js
- framework: NestJS
- default database: PostgreSQL

## Code Architecture

- style: layered architecture

## Bootstrap

Initial setup:

```bash
nest new my-service --strict
```

## Folder Structure

```text
src/
  modules/
    users/
      users.controller.ts
      users.service.ts
      users.module.ts
      dto/
      entities/
  common/
    filters/
    guards/
    interceptors/
    pipes/
  config/
test/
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

- `src/modules/*` = feature modules
- `*.controller.ts` = transport edge
- `*.service.ts` = application and business logic
- `dto/` = request validation and transport contracts
- `entities/` = persistence or internal data structures as needed
- `src/common/` = shared cross-cutting framework utilities
- `src/config/` = environment and app configuration

## Required Workflow Files

- `AGENTS.md` or `CLAUDE.md` depending on tool
- `.ai/workflow/project-context.md`
- `.ai/workflow/workflow-state.md`
- `.ai/workflow/active-task.md`

## Naming Conventions

See `.ai/conventions/naming-conventions.md` § "TypeScript + React" for the full table. See the "NestJS" subsection for the `<name>.controller.ts` / `UsersController` role-suffix pattern.

## Module and DI Patterns

- **Feature-based layout:** one module per feature; controllers, services, DTOs, entities, and tests in the same folder. Avoid splitting by technical layer.
- **Export only what other modules need to inject.** A module that doesn't `exports:` a provider keeps it private — that's the right default.
- **Constructor injection.** Avoid property injection (`@Inject()` on fields) except when constructor injection is impossible (circular dependencies).
- **No business logic in controllers.** Controllers translate HTTP → DTO → service call → response shape. Validation lives in `class-validator` decorators on DTOs.
- **One `@Module()` per feature folder** with `imports/controllers/providers/exports` always in that order. New devs find what they need faster.

## Testing

- **Unit tests** use `Test.createTestingModule({...}).compile()` with `useValue` mocks for collaborators. Test the service, not the controller, by default.
- **e2e tests** under `test/` use `supertest` against `app.getHttpServer()`. One file per feature.
- **The v12 roadmap moves the default test runner to Vitest** (ESM-default). For v11 stick with Jest 30 + ts-jest; migrate when v12 lands.

## Notes

- keep controllers thin
- do not let DTOs become the domain model for everything
- use this as the default NestJS blueprint unless there is a clear reason to
  introduce stricter clean architecture boundaries
