# Context Preservation / Compact Workflow

- Global Codex config should include `model_context_window = 250000` and `model_auto_compact_token_limit = 200000`.
- For long work, autonomous work, multi-step work, or tasks where context grows quickly, keep short checkpoints with the goal, current state, decisions, touched files, observed results, remaining work, and gotchas.
- If Ruflo MCP is available, store reusable decisions, commands, results, and gotchas in the `patterns` namespace so they can be recalled after compaction. Do not store tokens, API keys, passwords, personal data, or other secrets.
- If Ruflo MCP is not available, do not stop. Use conversation checkpoints, a project-local `SESSION_CHECKPOINT.md`, Git commits, PR descriptions, and selected file reads or Repomix packs as the fallback memory path.
- If a goal engine is active, compare the current goal against the latest user request after compaction or resume.
- If context compaction or resume appears to have happened, continue from the remaining summary, Ruflo memory when available, fallback checkpoints, goal state, and recent tool results instead of starting over.
- Before the final response, check that the newest user request has actually been handled and that stale pre-compaction context has not taken over.
