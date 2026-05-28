# AI tools

Astro projects should give coding agents access to current Astro documentation.
Astro's official guide recommends the Astro Docs MCP server:

- name: Astro Docs
- URL: `https://mcp.docs.astro.build/mcp`
- transport: Streamable HTTP

For Codex, generated projects include this project-local configuration when the
Codex adapter is selected:

```toml
[mcp_servers.astro-docs]
command = "npx"
args = ["-y", "mcp-remote", "https://mcp.docs.astro.build/mcp"]
```

For other AI tools, follow the tool-specific setup in:

https://docs.astro.build/en/guides/build-with-ai/
