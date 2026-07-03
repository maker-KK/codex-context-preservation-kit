# Codex Context Preservation Kit

A conservative starter kit for keeping long Codex work coherent across context compaction.

This repository packages three ideas:

- Give Codex more room before auto-compaction by setting:
  - `model_context_window = 250000`
  - `model_auto_compact_token_limit = 200000`
- Add an `AGENTS.md` workflow that tells Codex to create checkpoints, compare resumed work against the latest user request, and store reusable decisions in Ruflo memory.
- Register MCP helpers:
  - Ruflo as the recommended memory and orchestration layer.
  - Repomix as an optional repository-packing helper.

This is not an official OpenAI, Ruflo, Repomix, or Oh My Codex project.

Korean guide: `docs/KO.md`

## What This Solves

Long agent sessions often fail in two places:

- The conversation compacts before the agent has written down the useful state.
- After compaction, the agent continues from stale assumptions instead of the latest user request.

This kit makes that less likely by combining a wider compaction margin with explicit operating rules.

## What This Does Not Guarantee

- It does not bypass the actual context limit of your model, account, or Codex runtime.
- It does not automatically run a custom pre-compact hook.
- It does not replace source control, tests, or explicit handoff notes.
- It does not require installing Oh My Codex globally.

The two config values are a safe first-stage setup. They are also used by Oh My Codex as seed values for GPT-5.5-oriented Codex setups, but this kit keeps the first adoption step smaller.

## Quick Start

Windows PowerShell:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\install.ps1 -ApplyConfig -InstallAgents -RegisterRuflo -RegisterRepomix
.\scripts\doctor.ps1
```

Minimal setup without MCP helpers:

```powershell
.\scripts\install.ps1 -ApplyConfig -InstallAgents
.\scripts\doctor.ps1
```

macOS or Linux:

```bash
chmod +x scripts/install.sh scripts/doctor.sh
./scripts/install.sh --apply-config --install-agents --register-ruflo --register-repomix
./scripts/doctor.sh
```

Minimal setup without MCP helpers:

```bash
./scripts/install.sh --apply-config --install-agents
./scripts/doctor.sh
```

Restart Codex after changing global config so a new session reads the settings.

## What Gets Changed

By default, the install scripts target:

- Windows: `%USERPROFILE%\.codex`
- macOS/Linux: `$HOME/.codex`
- Custom: set `CODEX_HOME` or pass the script option documented in `docs/INSTALL.md`

The scripts can:

- Back up `config.toml`.
- Add or replace only the two context settings.
- Append the context-preservation section to `AGENTS.md` if it is not already present.
- Register Ruflo MCP with `codex mcp add ruflo -- npx -y ruflo@latest mcp start`.
- Optionally install the global Ruflo CLI with `npm install -g ruflo@latest`.
- Register Repomix MCP with `codex mcp add repomix -- npx -y repomix --mcp`.

They do not copy your existing `config.toml`, tokens, auth files, project trust list, desktop settings, or private MCP credentials into this repository.

## Repository Layout

```text
.
├── docs/
│   ├── ARCHITECTURE.md
│   ├── FALLBACK.md
│   ├── INSTALL.md
│   ├── KO.md
│   ├── OMX.md
│   ├── PUBLISHING.md
│   ├── RUFLO_MEMORY.md
│   └── SECURITY.md
├── examples/
│   ├── AGENTS.context-preservation.md
│   ├── codex-config.context.toml
│   ├── mcp-servers.json
│   └── SESSION_CHECKPOINT.md
├── scripts/
│   ├── doctor.ps1
│   ├── doctor.sh
│   ├── install.ps1
│   ├── install.sh
│   └── check-public.ps1
├── README.md
└── THIRD_PARTY_NOTICES.md
```

## Ruflo Memory

Ruflo is the default recommended memory path for this kit. The install scripts register Ruflo through `npx` by default, which means this repository does not vendor, copy, or redistribute Ruflo code.

For strict environments, initialize memory in the workspace you want to verify, then run the doctor with Ruflo required and a memory smoke test:

```powershell
npx -y ruflo@latest memory init
.\scripts\doctor.ps1 -RequireRuflo -SmokeRufloMemory
```

```bash
npx -y ruflo@latest memory init
./scripts/doctor.sh --require-ruflo --smoke-ruflo-memory
```

See `docs/RUFLO_MEMORY.md` and `THIRD_PARTY_NOTICES.md`.

## Core Workflow

Use this pattern for long work:

1. If Ruflo MCP is available, start by searching Ruflo memory for relevant prior decisions.
2. Keep a small checkpoint when the task crosses a meaningful boundary.
3. If Ruflo MCP is available, store reusable decisions, commands, results, and gotchas in Ruflo memory.
4. If Ruflo is not available, keep the same information in conversation checkpoints, `SESSION_CHECKPOINT.md`, commits, or PR descriptions.
5. After context compaction or resume, compare the summary against the newest user request before continuing.
6. Before final response, verify the actual state with current tool results.

## Ruflo Fallback

Ruflo is the preferred memory layer, not a hard dependency. Without Ruflo, this kit falls back to explicit checkpointing and local project artifacts. See `docs/FALLBACK.md`.

## Related Projects

- [Ruflo](https://github.com/ruvnet/ruflo)
- [Repomix](https://github.com/yamadashy/repomix)
- [Repomix MCP guide](https://repomix.com/guide/mcp-server)
- [Oh My Codex](https://github.com/Yeachan-Heo/oh-my-codex)
- [Fix Compacting Conversation](https://bendd.me/article/fix-compacting-conversation)
