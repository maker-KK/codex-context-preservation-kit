# Fallback Without Ruflo

Ruflo is the preferred memory layer for this kit, but it is not required.

## Behavior Matrix

| Capability | With Ruflo | Without Ruflo |
| --- | --- | --- |
| Search prior decisions | `memory_search` in the `patterns` namespace | Read conversation summary, `SESSION_CHECKPOINT.md`, commit history, and PR notes |
| Store reusable decisions | `memory_store` or AgentDB pattern storage | Append a checkpoint to the conversation or project-local checkpoint file |
| Resume after compaction | Summary + Ruflo memory + goal state + tool results | Summary + checkpoint file + Git state + recent tool results |
| Share codebase context | Repomix MCP or CLI | Repomix CLI, `git diff`, and selected files |
| Cross-session recall | Semantic memory | Explicit text artifacts only |

## Fallback Order

When Ruflo MCP is missing, unavailable, unhealthy, or fails the optional memory smoke test:

1. Continue the task instead of stopping.
2. Write a short checkpoint in the conversation.
3. For long work, maintain a project-local `SESSION_CHECKPOINT.md`.
4. Put durable decisions in commits, PR descriptions, or issue comments.
5. Use Repomix or selected file reads to rebuild code context after resume.
6. Before final response, compare the newest user request with the checkpoint and actual repo state.

## Checkpoint Shape

Use this structure:

```md
## Checkpoint

- Goal:
- Latest user request:
- Current state:
- Decisions:
- Files changed:
- Commands run:
- Verification:
- Remaining work:
- Risks or gotchas:
```

## Important Limitation

Without Ruflo, there is no semantic memory lookup across sessions. The fallback is reliable because it is explicit and inspectable, but it depends on the agent writing useful checkpoints.
