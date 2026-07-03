# Install Guide

## Prerequisites

- Codex CLI installed and available as `codex`.
- Node.js and `npx` available for MCP servers.
- A writable Codex home directory, usually `~/.codex`.

Ruflo and Repomix are launched through `npx` by default, so global npm installation is optional.

## Windows

From the repository root:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\install.ps1 -ApplyConfig -InstallAgents -RegisterRuflo -RegisterRepomix
.\scripts\doctor.ps1
```

Minimal setup without Ruflo or Repomix:

```powershell
.\scripts\install.ps1 -ApplyConfig -InstallAgents
.\scripts\doctor.ps1
```

Use a custom Codex home:

```powershell
.\scripts\install.ps1 -CodexHome "D:\codex-home" -ApplyConfig -InstallAgents
```

Preview the changes:

```powershell
.\scripts\install.ps1 -ApplyConfig -InstallAgents -DryRun
```

Optional global Repomix CLI:

```powershell
.\scripts\install.ps1 -InstallRepomixGlobal
```

## macOS and Linux

From the repository root:

```bash
chmod +x scripts/install.sh scripts/doctor.sh
./scripts/install.sh --apply-config --install-agents --register-ruflo --register-repomix
./scripts/doctor.sh
```

Minimal setup without Ruflo or Repomix:

```bash
./scripts/install.sh --apply-config --install-agents
./scripts/doctor.sh
```

Use a custom Codex home:

```bash
./scripts/install.sh --codex-home "$HOME/.codex-alt" --apply-config --install-agents
```

Preview the changes:

```bash
./scripts/install.sh --apply-config --install-agents --dry-run
```

Optional global Repomix CLI:

```bash
./scripts/install.sh --install-repomix-global
```

## Manual Install

Add this to `~/.codex/config.toml`:

```toml
model_context_window = 250000
model_auto_compact_token_limit = 200000
```

Append `examples/AGENTS.context-preservation.md` to `~/.codex/AGENTS.md`.

Register MCP servers:

```bash
codex mcp add ruflo -- npx -y ruflo@latest mcp start
codex mcp add repomix -- npx -y repomix --mcp
```

Doctor treats Ruflo and Repomix as optional by default. To require them:

```powershell
.\scripts\doctor.ps1 -RequireRuflo -RequireRepomix
```

```bash
./scripts/doctor.sh --require-ruflo --require-repomix
```

Restart Codex after global config changes.
