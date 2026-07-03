# Publishing

This repository is prepared as a local Git repo. To publish it, choose a GitHub owner, repository name, and visibility.

## Recommended Name

`codex-context-preservation-kit`

## GitHub CLI

```bash
gh repo create <owner>/codex-context-preservation-kit --public --source . --remote origin --push
```

Use `--private` instead of `--public` for a private first pass.

## Manual Remote

Create an empty GitHub repository, then run:

```bash
git remote add origin https://github.com/<owner>/codex-context-preservation-kit.git
git branch -M main
git push -u origin main
```

## Pre-Publish Checklist

- `scripts/check-public.ps1` passes.
- `git status --short` shows only intended files.
- README does not claim official affiliation.
- License choice is intentional.
- No local machine paths, credentials, or session logs are included.

