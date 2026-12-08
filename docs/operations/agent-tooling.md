# Agent tooling

OpenCode is installed by `modules/home/opencode`. MCP servers are **not**
registered globally. Each repository declares the servers it needs in its own
`.opencode/opencode.json`, so a project that does not need a server never pays
for its tool definitions.

## Why project-scoped

MCP tool definitions are loaded on every turn. A global GitHub server (46 tools)
costs roughly 19k tokens before the agent does anything, and a global NixOS
server in an unrelated TypeScript project is pure overhead. The active servers
should follow the repository, not the user.

Use the CLI + a skill when one already exists: `gh` for GitHub, `git` for local
history, `nix` for evaluation. Add an MCP server when the agent needs a typed,
authenticated, or stateful interface that the shell cannot provide.

## This repository

`.opencode/opencode.json` enables:

| Server | Why |
|---|---|
| `mcp-nixos` | Live package/option truth for NixOS, Home Manager, nvf, Noogle, and FlakeHub. Two tools, about 1k tokens. |
| `nix-agent` | Build, diff, eval, locate, and check. Runs without activation. |

Both binaries are on the wrapped OpenCode `PATH` via
`programs.opencode.extraPackages`.

`nix-agent` privileged automation stays **off**. `switch` and rollback fail
with a privilege error until a human authenticates, which matches the rule in
`AGENTS.md` that activation is human-only.

## Adding a server to a project

Create `.opencode/opencode.json` in that repository:

```json
{
  "$schema": "https://opencode.ai/config.json",
  "mcp": {
    "servers": {
      "example": {
        "type": "local",
        "command": ["example-mcp"],
        "environment": { "EXAMPLE_TOKEN": "{env:EXAMPLE_TOKEN}" }
      }
    }
  }
}
```

Keep secrets in the environment or a secret manager, never in the file. Use
`"disabled": true` to commit a server without connecting it. Prefer a skill for
runbooks and house rules; use MCP only for access.
