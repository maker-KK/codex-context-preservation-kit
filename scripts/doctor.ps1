param(
  [string]$CodexHome = $(if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $HOME ".codex" }),
  [switch]$RequireRuflo,
  [switch]$RequireRepomix
)

$ErrorActionPreference = "Continue"
$failed = $false

function Check {
  param([bool]$Ok, [string]$Message)
  if ($Ok) {
    Write-Host "[ok] $Message"
  } else {
    Write-Host "[missing] $Message"
    $script:failed = $true
  }
}

function OptionalCheck {
  param([bool]$Ok, [string]$Message, [bool]$Required)
  if ($Required) {
    Check $Ok $Message
    return
  }

  if ($Ok) {
    Write-Host "[ok] $Message"
  } else {
    Write-Host "[optional] $Message"
  }
}

$config = Join-Path $CodexHome "config.toml"
$agents = Join-Path $CodexHome "AGENTS.md"

Write-Host "Codex home: $CodexHome"

Check (Test-Path $config) "config.toml exists"
if (Test-Path $config) {
  $text = Get-Content -Raw -LiteralPath $config
  Check ($text -match '(?m)^\s*model_context_window\s*=\s*250000\s*$') "model_context_window = 250000"
  Check ($text -match '(?m)^\s*model_auto_compact_token_limit\s*=\s*200000\s*$') "model_auto_compact_token_limit = 200000"
}

Check (Test-Path $agents) "AGENTS.md exists"
if (Test-Path $agents) {
  $agentText = Get-Content -Raw -LiteralPath $agents
  Check ($agentText -match '(?m)^# Context Preservation / Compact Workflow\s*$') "context-preservation workflow is installed"
}

$codex = Get-Command codex -ErrorAction SilentlyContinue
Check ($null -ne $codex) "codex command is available"

if ($codex) {
  $list = (& codex mcp list 2>$null) -join "`n"
  OptionalCheck ($list -match '(?m)^ruflo\s') "Ruflo MCP is registered" $RequireRuflo
  OptionalCheck ($list -match '(?m)^repomix\s') "Repomix MCP is registered" $RequireRepomix
}

$npx = Get-Command npx -ErrorAction SilentlyContinue
Check ($null -ne $npx) "npx is available"

if ($failed) {
  exit 1
}

exit 0
