# Astro Tooling

Astro projects use the generic Node.js tooling plus Astro's own validation
commands from the generated `package.json`.

Astro 6 requires Node.js 22.12.0 or newer.

Astro's official AI guide recommends configuring the Astro Docs MCP server for
AI coding tools:

```toml
[mcp_servers.astro-docs]
command = "npx"
args = ["-y", "mcp-remote", "https://mcp.docs.astro.build/mcp"]
```

The baseline lint gate is `astro check`; add ESLint or Prettier plugins only
when the project has a concrete formatting or static-analysis requirement.
