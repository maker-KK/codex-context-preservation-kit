# Security

Do not publish your real Codex home directory.

In particular, never commit:

- `~/.codex/auth.json`
- API keys or bearer tokens
- MCP server tokens
- private Notion, GitHub, Calendar, or internal service credentials
- full `~/.codex/config.toml` copied from a personal machine
- local project trust lists
- runtime paths containing user names or machine-specific details
- session logs, memory databases, or browser state
- Ruflo or Claude Flow runtime state such as `.swarm/`, `.claude-flow/`, `.claude/`, `.agents/`, `ruvector.db`, or `memory.db`

Use the examples in this repository as templates only.

## Before Publishing

Run:

```powershell
.\scripts\check-public.ps1
```

Also inspect:

```bash
git status --short
git diff --cached
```

The safest public shape is:

- docs,
- sanitized templates,
- install scripts,
- doctor scripts,
- no real `~/.codex` files.
