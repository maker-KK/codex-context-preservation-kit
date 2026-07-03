# Architecture

This kit keeps the first adoption step intentionally small.

```mermaid
flowchart TD
  A["Codex global config"] --> B["Earlier auto-compaction threshold"]
  C["AGENTS.md workflow"] --> D["Checkpoints during long work"]
  D --> E["Resume from newest request and saved state"]
  F["Ruflo MCP"] --> G["Search and store reusable memory"]
  J["No Ruflo"] --> K["Conversation and file checkpoints"]
  H["Repomix MCP"] --> I["Pack repositories into compact context"]
  B --> E
  G --> E
  K --> E
  I --> E
```

## Layers

### 1. Config Margin

`model_context_window = 250000` and `model_auto_compact_token_limit = 200000` give the runtime an explicit target for large-context operation and earlier compaction.

The exact usable context still depends on the model and Codex runtime. Treat the values as configuration intent, not a guaranteed capacity override.

### 2. Operating Rules

`AGENTS.md` adds explicit behavior:

- checkpoint long work,
- store reusable decisions in Ruflo memory when available,
- use explicit checkpoints when Ruflo is unavailable,
- avoid storing secrets,
- resume from the newest user request after compaction,
- verify actual state before claiming completion.

### 3. MCP Helpers

Ruflo and Repomix are optional but useful:

- Ruflo remembers reusable patterns across sessions.
- Repomix creates compact repository packs for codebase understanding.

When Ruflo is unavailable, the workflow still works but loses semantic, cross-session memory. The fallback is plain text checkpoints in the conversation, a project-local `SESSION_CHECKPOINT.md`, Git commits, PR descriptions, and fresh Repomix packs when code context needs to be rebuilt.

### 4. Deferred Hook Systems

Oh My Codex can provide richer lifecycle hook behavior. This kit does not install it by default because a smaller first step is easier to audit, especially on Windows and Codex Desktop.
