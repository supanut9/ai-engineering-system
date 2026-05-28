# Stack Profile: Astro

Astro is the default choice for content-first sites, documentation sites,
marketing pages, and mostly-static web applications that may need isolated
interactive islands later.

## Default Template

- Blueprint: `project-templates/astro/astro-default.md`
- Skeleton: `templates/skeletons/astro-default/`

## Defaults

- Use TypeScript with Astro's strict tsconfig preset.
- Use Node.js 22.12.0 or newer for Astro 6.
- Keep the default output static until SSR is an explicit product requirement.
- Use `astro check` for type and template validation.
- Use the Astro Docs MCP server for AI-assisted Astro work:
  `https://mcp.docs.astro.build/mcp`.
- Add framework integrations such as React, Vue, or Svelte only for interactive
  islands that need them.

## Local Commands

```bash
make setup
make run
make lint
make build
```
