#!/usr/bin/env bash
set -euo pipefail

CODEX_HOME_DIR="${CODEX_HOME:-$HOME/.codex}"
REQUIRE_RUFLO=false
REQUIRE_REPOMIX=false
failed=0

while [ "$#" -gt 0 ]; do
  case "$1" in
    --require-ruflo)
      REQUIRE_RUFLO=true
      shift
      ;;
    --require-repomix)
      REQUIRE_REPOMIX=true
      shift
      ;;
    --codex-home)
      CODEX_HOME_DIR="$2"
      shift 2
      ;;
    -h|--help)
      echo "Usage: scripts/doctor.sh [--codex-home PATH] [--require-ruflo] [--require-repomix]"
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 1
      ;;
  esac
done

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

optional_check() {
  local ok="$1"
  local message="$2"
  local required="$3"

  if [ "$required" = "true" ]; then
    check "$ok" "$message"
    return
  fi

  if [ "$ok" = "true" ]; then
    echo "[ok] $message"
  else
    echo "[optional] $message"
  fi
}

has_toml_setting() {
  local file="$1"
  local key="$2"
  local value="$3"

  sed '1s/^\xEF\xBB\xBF//' "$file" | grep -Eq "^[[:space:]]*${key}[[:space:]]*=[[:space:]]*${value}[[:space:]]*$"
}

config="$CODEX_HOME_DIR/config.toml"
agents="$CODEX_HOME_DIR/AGENTS.md"

echo "Codex home: $CODEX_HOME_DIR"

if [ -f "$config" ]; then
  check true "config.toml exists"
  has_toml_setting "$config" "model_context_window" "250000" \
    && check true "model_context_window = 250000" \
    || check false "model_context_window = 250000"
  has_toml_setting "$config" "model_auto_compact_token_limit" "200000" \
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
    && optional_check true "Ruflo MCP is registered" "$REQUIRE_RUFLO" \
    || optional_check false "Ruflo MCP is registered" "$REQUIRE_RUFLO"
  echo "$mcp_list" | grep -q '^repomix[[:space:]]' \
    && optional_check true "Repomix MCP is registered" "$REQUIRE_REPOMIX" \
    || optional_check false "Repomix MCP is registered" "$REQUIRE_REPOMIX"
else
  check false "codex command is available"
fi

command -v npx >/dev/null 2>&1 \
  && check true "npx is available" \
  || check false "npx is available"

exit "$failed"
