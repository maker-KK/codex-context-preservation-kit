#!/usr/bin/env bash
set -euo pipefail

CODEX_HOME_DIR="${CODEX_HOME:-$HOME/.codex}"
APPLY_CONFIG=false
INSTALL_AGENTS=false
REGISTER_RUFLO=false
REGISTER_REPOMIX=false
INSTALL_RUFLO_GLOBAL=false
INSTALL_REPOMIX_GLOBAL=false
DRY_RUN=false

usage() {
  cat <<'EOF'
Usage: scripts/install.sh [options]

Options:
  --codex-home PATH              Codex home directory. Default: $CODEX_HOME or ~/.codex
  --apply-config                 Add context settings to config.toml
  --install-agents               Append context-preservation AGENTS.md section
  --register-ruflo               Register Ruflo MCP with Codex
  --register-repomix             Register Repomix MCP with Codex
  --install-ruflo-global         Run npm install -g ruflo@latest
  --install-repomix-global       Run npm install -g repomix@latest
  --dry-run                      Print actions without writing
  -h, --help                     Show help
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --codex-home)
      CODEX_HOME_DIR="$2"
      shift 2
      ;;
    --apply-config)
      APPLY_CONFIG=true
      shift
      ;;
    --install-agents)
      INSTALL_AGENTS=true
      shift
      ;;
    --register-ruflo)
      REGISTER_RUFLO=true
      shift
      ;;
    --register-repomix)
      REGISTER_REPOMIX=true
      shift
      ;;
    --install-ruflo-global)
      INSTALL_RUFLO_GLOBAL=true
      shift
      ;;
    --install-repomix-global)
      INSTALL_REPOMIX_GLOBAL=true
      shift
      ;;
    --dry-run)
      DRY_RUN=true
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage
      exit 1
      ;;
  esac
done

if ! $APPLY_CONFIG && ! $INSTALL_AGENTS && ! $REGISTER_RUFLO && ! $REGISTER_REPOMIX && ! $INSTALL_RUFLO_GLOBAL && ! $INSTALL_REPOMIX_GLOBAL; then
  echo "No action selected."
  usage
  exit 0
fi

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

backup_file() {
  local target="$1"
  if [ -f "$target" ]; then
    local backup="${target}.$(date +%Y%m%d-%H%M%S).backup"
    if $DRY_RUN; then
      echo "Would back up $target to $backup"
    else
      cp "$target" "$backup"
      echo "Backed up $target to $backup"
    fi
  fi
}

apply_config() {
  local config="$CODEX_HOME_DIR/config.toml"
  local temp
  temp="$(mktemp)"

  mkdir -p "$CODEX_HOME_DIR"
  touch "$config"
  grep -Ev '^[[:space:]]*(model_context_window|model_auto_compact_token_limit)[[:space:]]*=' "$config" > "$temp" || true

  local output
  output="$(mktemp)"
  awk '
    BEGIN { inserted = 0 }
    {
      print
      if (!inserted && $0 ~ /^[[:space:]]*model_reasoning_effort[[:space:]]*=/) {
        print "model_context_window = 250000"
        print "model_auto_compact_token_limit = 200000"
        inserted = 1
      }
    }
    END {
      if (!inserted) {
        print "model_context_window = 250000"
        print "model_auto_compact_token_limit = 200000"
      }
    }
  ' "$temp" > "$output"

  if $DRY_RUN; then
    echo "Would write context settings to $config"
  else
    backup_file "$config"
    mv "$output" "$config"
    echo "Updated $config"
  fi

  rm -f "$temp"
  [ -f "$output" ] && rm -f "$output"
}

install_agents() {
  local target="$CODEX_HOME_DIR/AGENTS.md"
  local source="$repo_root/examples/AGENTS.context-preservation.md"

  mkdir -p "$CODEX_HOME_DIR"
  touch "$target"

  if grep -q '^# Context Preservation / Compact Workflow$' "$target"; then
    echo "AGENTS.md already contains the context-preservation section"
    return
  fi

  if $DRY_RUN; then
    echo "Would append context-preservation section to $target"
  else
    backup_file "$target"
    {
      printf '\n'
      cat "$source"
      printf '\n'
    } >> "$target"
    echo "Updated $target"
  fi
}

ensure_mcp() {
  local name="$1"
  shift

  if ! command -v codex >/dev/null 2>&1; then
    echo "codex command not found; skipping MCP registration for $name" >&2
    return
  fi

  if codex mcp list 2>/dev/null | grep -q "^${name}[[:space:]]"; then
    echo "MCP server '$name' already registered"
    return
  fi

  if $DRY_RUN; then
    echo "Would run: codex mcp add $name -- $*"
  else
    codex mcp add "$name" -- "$@"
  fi
}

echo "Using Codex home: $CODEX_HOME_DIR"

$APPLY_CONFIG && apply_config
$INSTALL_AGENTS && install_agents
$INSTALL_RUFLO_GLOBAL && {
  if $DRY_RUN; then
    echo "Would run: npm install -g ruflo@latest"
  else
    npm install -g ruflo@latest
  fi
}
$INSTALL_REPOMIX_GLOBAL && {
  if $DRY_RUN; then
    echo "Would run: npm install -g repomix@latest"
  else
    npm install -g repomix@latest
  fi
}
$REGISTER_RUFLO && ensure_mcp ruflo npx -y ruflo@latest mcp start
$REGISTER_REPOMIX && ensure_mcp repomix npx -y repomix --mcp

echo "Done"
