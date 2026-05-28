# Astro Default

## Use When

Use this blueprint when:

- the stack is Astro
- the product is primarily a content-first website or static web application
- you want a small TypeScript baseline before choosing integrations

## Stack

- runtime: Node.js
- framework: Astro
- language: TypeScript
- output mode: static by default

Astro 6 requires Node.js 22.12.0 or newer.

## Code Architecture

- style: route-oriented content application structure

## Bootstrap

Initial setup:

```bash
npm create astro@latest my-site
```

For TypeScript projects, choose the strict TypeScript preset.

## Folder Structure

```text
public/
src/
  components/
  content/
  layouts/
  pages/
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

- `src/pages/` = file-based routes and entry screens
- `src/layouts/` = shared page shells and document structure
- `src/components/` = reusable Astro or framework components
- `src/content/` = content collections and schemas when the project needs them
- `public/` = static assets served from the site root

## Required Workflow Files

- `AGENTS.md` or `CLAUDE.md` depending on tool
- `.ai/workflow/project-context.md`
- `.ai/workflow/workflow-state.md`
- `.ai/workflow/active-task.md`
- `docs/maintenance/ai-tools.md`

## AI Documentation Standard

Astro projects must follow Astro's "Building Astro sites with AI tools" guide.
Use the Astro Docs MCP server so coding agents can consult current Astro
documentation before changing framework APIs:

```toml
[mcp_servers.astro-docs]
command = "npx"
args = ["-y", "mcp-remote", "https://mcp.docs.astro.build/mcp"]
```

When the Codex adapter is selected, `init-project.sh` writes this into
`.codex/config.toml` automatically. For Claude, Gemini, Cursor, VS Code, and
other tools, follow the tool-specific setup in the Astro guide.

## Naming Conventions

See `.ai/conventions/naming-conventions.md` for shared TypeScript and frontend naming rules.

## Component and Export Patterns

- Prefer `.astro` components for static markup and content-driven UI.
- Add client framework integrations only when interactivity requires them.
- Keep data loading close to the route or content collection that owns it.
- Use `astro check` as the baseline type and template validation gate.

## Notes

- keep Astro pages focused on document structure and route composition
- use content collections before inventing custom file parsers
- choose SSR adapters deliberately; the default skeleton is static
- the `build` script runs `astro check` before `astro build`
- before generating or changing Astro-specific code, consult current Astro docs
  through the Astro Docs MCP server or the official docs site
