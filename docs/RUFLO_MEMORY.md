# Ruflo Memory

Ruflo is the recommended memory layer for this kit.

This repository does not vendor or redistribute Ruflo. It only provides install commands that ask the user's environment to download Ruflo from npm.

## Recommended Install

Windows PowerShell:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\install.ps1 -ApplyConfig -InstallAgents -RegisterRuflo
.\scripts\doctor.ps1 -RequireRuflo
```

macOS or Linux:

```bash
chmod +x scripts/install.sh scripts/doctor.sh
./scripts/install.sh --apply-config --install-agents --register-ruflo
./scripts/doctor.sh --require-ruflo
```

## Optional Global CLI

Global installation is not required because MCP registration uses `npx`.

Use it only when you want the `ruflo` command available directly:

```powershell
.\scripts\install.ps1 -InstallRufloGlobal
```

```bash
./scripts/install.sh --install-ruflo-global
```

## Initialize Memory

Ruflo CLI memory uses a workspace-local database. Initialize it in the workspace where you want Ruflo to persist memory:

```powershell
npx -y ruflo@latest memory init
```

```bash
npx -y ruflo@latest memory init
```

This command creates Ruflo runtime state. Keep that state local and do not commit it.

## Memory Smoke Test

After memory initialization, the doctor can run a store/search smoke test through the Ruflo CLI:

```powershell
.\scripts\doctor.ps1 -RequireRuflo -SmokeRufloMemory
```

```bash
./scripts/doctor.sh --require-ruflo --smoke-ruflo-memory
```

By default, smoke-test failure is reported as optional because Ruflo memory behavior can vary across versions, platforms, and database backends.

Use strict mode only when memory persistence is required:

```powershell
.\scripts\doctor.ps1 -RequireRuflo -SmokeRufloMemory -RequireRufloMemory
```

```bash
./scripts/doctor.sh --require-ruflo --smoke-ruflo-memory --require-ruflo-memory
```

## What To Store

Store durable work context:

- decisions,
- commands that worked,
- verification results,
- repo-specific gotchas,
- compact/resume handoff notes.

Do not store secrets, API keys, bearer tokens, passwords, private personal data, or full local config files.

## If Ruflo Fails

Continue with the fallback workflow in `docs/FALLBACK.md`.
