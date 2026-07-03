# Third Party Notices

This repository does not vendor or redistribute third-party package source code. It provides commands that install or run third-party tools from their upstream package registries.

## Ruflo

- Package: `ruflo`
- Current npm version checked: `3.16.3`
- License: MIT
- Author: RuvNet
- Repository: `https://github.com/ruvnet/claude-flow`
- Copyright notice from upstream license: `Copyright (c) 2024-2026 ruvnet`

Used by this kit as the recommended memory and orchestration layer through:

```bash
codex mcp add ruflo -- npx -y ruflo@latest mcp start
```

## Claude Flow Codex Adapter

- Package: `@claude-flow/codex`
- Current npm version checked: `3.0.0-alpha.12`
- License: MIT
- Author: rUv
- Repository: `https://github.com/ruvnet/ruflo`, directory `v3/@claude-flow/codex`

Referenced for Codex/Ruflo compatibility context. This kit does not install it directly by default.

## Repomix

- Package: `repomix`
- Current npm version checked: `1.16.0`
- License: MIT
- Author: Kazuki Yamada
- Repository: `https://github.com/yamadashy/repomix`

Used by this kit as an optional repository-packing MCP helper through:

```bash
codex mcp add repomix -- npx -y repomix --mcp
```

## License Handling

Because these packages are not vendored into this repository, their upstream licenses are not copied into this project as bundled source notices. If you vendor any third-party source code in the future, include the full corresponding license text and copyright notices.
