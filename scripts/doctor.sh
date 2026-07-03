#!/usr/bin/env bash
set -euo pipefail

CODEX_HOME_DIR="${CODEX_HOME:-$HOME/.codex}"
failed=0

check() {
  local ok="$1"
  local message="$2"
  if [ "$ok" = "true" ]; then
    echo "[ok] $message"
  else
    echo "[missing] $message"
    failed=1
  fi
}

config="$CODEX_HOME_DIR/config.toml"
agents="$CODEX_HOME_DIR/AGENTS.md"

echo "Codex home: $CODEX_HOME_DIR"

if [ -f "$config" ]; then
  check true "config.toml exists"
  grep -Eq '^[[:space:]]*model_context_window[[:space:]]*=[[:space:]]*250000[[:space:]]*$' "$config" \
    && check true "model_context_window = 250000" \
    || check false "model_context_window = 250000"
  grep -Eq '^[[:space:]]*model_auto_compact_token_limit[[:space:]]*=[[:space:]]*200000[[:space:]]*$' "$config" \
    && check true "model_auto_compact_token_limit = 200000" \
    || check false "model_auto_compact_token_limit = 200000"
else
  check false "config.toml exists"
fi

if [ -f "$agents" ]; then
  check true "AGENTS.md exists"
  grep -q '^# Context Preservation / Compact Workflow$' "$agents" \
    && check true "context-preservation workflow is installed" \
    || check false "context-preservation workflow is installed"
else
  check false "AGENTS.md exists"
fi

if command -v codex >/dev/null 2>&1; then
  check true "codex command is available"
  mcp_list="$(codex mcp list 2>/dev/null || true)"
  echo "$mcp_list" | grep -q '^ruflo[[:space:]]' \
    && check true "Ruflo MCP is registered" \
    || check false "Ruflo MCP is registered"
  echo "$mcp_list" | grep -q '^repomix[[:space:]]' \
    && check true "Repomix MCP is registered" \
    || check false "Repomix MCP is registered"
else
  check false "codex command is available"
fi

command -v npx >/dev/null 2>&1 \
  && check true "npx is available" \
  || check false "npx is available"

exit "$failed"

