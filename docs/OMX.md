# Oh My Codex Notes

Oh My Codex is a useful project for Codex lifecycle hooks and context-preservation workflows.

This kit does not install Oh My Codex globally by default.

## Why Not First?

The safest first adoption step is smaller:

```toml
model_context_window = 250000
model_auto_compact_token_limit = 200000
```

These values are easy to review, easy to remove, and do not introduce a full hook stack.

## When To Consider OMX

Consider adding Oh My Codex after the basic setup is stable if you need:

- richer session start behavior,
- lifecycle hook automation,
- notepad or wiki context restoration,
- project-specific compact/resume workflows.

Before installing it globally, review how it behaves on your operating system and Codex runtime. Native Windows and Codex Desktop environments deserve extra testing because hook support and path behavior can differ from macOS/Linux terminal-first setups.

## Practical Sequence

1. Apply this kit.
2. Run long tasks for a few sessions.
3. Check whether checkpointing and Ruflo memory solve the immediate problem.
4. Add OMX only if the remaining failure mode specifically needs lifecycle hooks.

