# Install Guide

## Prerequisites

- Codex CLI installed and available as `codex`.
- Node.js and `npx` available for MCP servers.
- A writable Codex home directory, usually `~/.codex`.

Ruflo and Repomix are launched through `npx` by default, so global npm installation is optional.

The recommended setup includes Ruflo MCP because Ruflo memory is the primary cross-session recall path for this kit.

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

Optional global Ruflo CLI:

```powershell
.\scripts\install.ps1 -InstallRufloGlobal
```

Initialize Ruflo memory in the workspace where you want memory to persist:

```powershell
npx -y ruflo@latest memory init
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

Optional global Ruflo CLI:

```bash
./scripts/install.sh --install-ruflo-global
```

Initialize Ruflo memory in the workspace where you want memory to persist:

```bash
npx -y ruflo@latest memory init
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

To run an optional Ruflo memory store/search smoke test:

```powershell
.\scripts\doctor.ps1 -SmokeRufloMemory
```

```bash
./scripts/doctor.sh --smoke-ruflo-memory
```

If the smoke test reports that the database is not initialized, run `npx -y ruflo@latest memory init` in the workspace where Ruflo memory should live, then rerun the doctor.

Use this with `-RequireRufloMemory` or `--require-ruflo-memory` when memory persistence is a release gate.

Restart Codex after global config changes.
