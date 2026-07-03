param(
  [string]$CodexHome = $(if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $HOME ".codex" }),
  [switch]$ApplyConfig,
  [switch]$InstallAgents,
  [switch]$RegisterRuflo,
  [switch]$RegisterRepomix,
  [switch]$InstallRufloGlobal,
  [switch]$InstallRepomixGlobal,
  [switch]$DryRun
)

$ErrorActionPreference = "Stop"

function Write-Step {
  param([string]$Message)
  Write-Host "==> $Message"
}

function Backup-File {
  param([string]$Path)
  if (Test-Path $Path) {
    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $backup = "$Path.$stamp.backup"
    if ($DryRun) {
      Write-Host "Would back up $Path to $backup"
    } else {
      Copy-Item -LiteralPath $Path -Destination $backup
      Write-Host "Backed up $Path to $backup"
    }
  }
}

function Set-ContextConfig {
  param([string]$Path)

  $parent = Split-Path -Path $Path -Parent
  $settings = @(
    "model_context_window = 250000",
    "model_auto_compact_token_limit = 200000"
  )

  if ($DryRun) {
    if (!(Test-Path -LiteralPath $parent)) {
      Write-Host "Would create $parent"
    }
  } else {
    Write-Host "Ensuring directory $parent"
    New-Item -ItemType Directory -Force -Path $parent | Out-Null
  }

  $lines = @()
  if (Test-Path $Path) {
    $lines = @(Get-Content -LiteralPath $Path)
  }

  $filtered = @(
    $lines | Where-Object {
      ($_ -notmatch '^\s*model_context_window\s*=') -and
      ($_ -notmatch '^\s*model_auto_compact_token_limit\s*=')
    }
  )

  $insertAt = 0
  for ($i = 0; $i -lt $filtered.Count; $i++) {
    if ($filtered[$i] -match '^\s*model_reasoning_effort\s*=') {
      $insertAt = $i + 1
      break
    }
    if ($insertAt -eq 0 -and $filtered[$i] -match '^\s*model\s*=') {
      $insertAt = $i + 1
    }
  }

  $newLines = New-Object System.Collections.Generic.List[string]
  for ($i = 0; $i -lt $insertAt; $i++) { $newLines.Add($filtered[$i]) }
  foreach ($line in $settings) { $newLines.Add($line) }
  for ($i = $insertAt; $i -lt $filtered.Count; $i++) { $newLines.Add($filtered[$i]) }

  if ($DryRun) {
    Write-Host "Would write context settings to $Path"
  } else {
    Backup-File -Path $Path
    Set-Content -LiteralPath $Path -Value $newLines -Encoding utf8
    Write-Host "Updated $Path"
  }
}

function Install-AgentsSection {
  param([string]$CodexHomePath)

  $target = Join-Path $CodexHomePath "AGENTS.md"
  $repoRoot = Split-Path -Path $PSScriptRoot -Parent
  $source = Join-Path $repoRoot "examples\AGENTS.context-preservation.md"

  if (!(Test-Path $source)) {
    throw "Missing template: $source"
  }

  $section = Get-Content -Raw -LiteralPath $source
  $existing = ""
  if (Test-Path $target) {
    $existing = Get-Content -Raw -LiteralPath $target
  }

  if ($existing -match '(?m)^# Context Preservation / Compact Workflow\s*$') {
    Write-Host "AGENTS.md already contains the context-preservation section"
    return
  }

  if ($DryRun) {
    Write-Host "Would append context-preservation section to $target"
  } else {
    if (!(Test-Path $CodexHomePath)) {
      New-Item -ItemType Directory -Force -Path $CodexHomePath | Out-Null
    }
    Backup-File -Path $target
    Add-Content -LiteralPath $target -Value "`r`n$section"
    Write-Host "Updated $target"
  }
}

function Ensure-McpServer {
  param(
    [string]$Name,
    [string[]]$Args
  )

  $codex = Get-Command codex -ErrorAction SilentlyContinue
  if (!$codex) {
    Write-Warning "codex command not found; skipping MCP registration for $Name"
    return
  }

  $list = (& codex mcp list 2>$null) -join "`n"
  if ($list -match "(?m)^$([regex]::Escape($Name))\s") {
    Write-Host "MCP server '$Name' already registered"
    return
  }

  if ($DryRun) {
    Write-Host "Would run: codex mcp add $Name -- $($Args -join ' ')"
  } else {
    & codex mcp add $Name -- @Args
  }
}

if (!$ApplyConfig -and !$InstallAgents -and !$RegisterRuflo -and !$RegisterRepomix -and !$InstallRufloGlobal -and !$InstallRepomixGlobal) {
  Write-Host "No action selected."
  Write-Host "Example: .\scripts\install.ps1 -ApplyConfig -InstallAgents -RegisterRuflo -RegisterRepomix"
  exit 0
}

Write-Step "Using Codex home: $CodexHome"

if ($ApplyConfig) {
  Set-ContextConfig -Path (Join-Path $CodexHome "config.toml")
}

if ($InstallAgents) {
  Install-AgentsSection -CodexHomePath $CodexHome
}

if ($InstallRufloGlobal) {
  if ($DryRun) {
    Write-Host "Would run: npm install -g ruflo@latest"
  } else {
    & npm install -g ruflo@latest
  }
}

if ($InstallRepomixGlobal) {
  if ($DryRun) {
    Write-Host "Would run: npm install -g repomix@latest"
  } else {
    & npm install -g repomix@latest
  }
}

if ($RegisterRuflo) {
  Ensure-McpServer -Name "ruflo" -Args @("npx", "-y", "ruflo@latest", "mcp", "start")
}

if ($RegisterRepomix) {
  Ensure-McpServer -Name "repomix" -Args @("npx", "-y", "repomix", "--mcp")
}

Write-Step "Done"
