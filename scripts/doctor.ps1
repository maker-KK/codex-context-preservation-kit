param(
  [string]$CodexHome = $(if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $HOME ".codex" }),
  [switch]$RequireRuflo,
  [switch]$RequireRepomix,
  [switch]$SmokeRufloMemory,
  [switch]$RequireRufloMemory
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

function Invoke-ExternalCommand {
  param(
    [string]$FileName,
    [string[]]$Arguments,
    [int]$TimeoutSeconds = 90
  )

  $psi = New-Object System.Diagnostics.ProcessStartInfo
  $psi.FileName = $FileName
  $psi.Arguments = ($Arguments | ForEach-Object {
    if ($_ -match '[\s"]') {
      '"' + ($_ -replace '"', '\"') + '"'
    } else {
      $_
    }
  }) -join " "
  $psi.RedirectStandardOutput = $true
  $psi.RedirectStandardError = $true
  $psi.UseShellExecute = $false

  $process = New-Object System.Diagnostics.Process
  $process.StartInfo = $psi

  try {
    [void]$process.Start()
    if (!$process.WaitForExit($TimeoutSeconds * 1000)) {
      try { $process.Kill() } catch {}
      return [pscustomobject]@{ Ok = $false; Output = "Timed out after $TimeoutSeconds seconds" }
    }

    $output = ($process.StandardOutput.ReadToEnd() + "`n" + $process.StandardError.ReadToEnd()).Trim()
    return [pscustomobject]@{ Ok = ($process.ExitCode -eq 0); Output = $output }
  } catch {
    return [pscustomobject]@{ Ok = $false; Output = $_.Exception.Message }
  } finally {
    if ($process) {
      $process.Dispose()
    }
  }
}

function Test-RufloMemory {
  param([string]$NpxPath)

  $stamp = Get-Date -Format "yyyyMMddHHmmss"
  $key = "codex-context-kit-smoke-$stamp"
  $value = "smoke-ok-$stamp"
  $namespace = "codex-context-kit-doctor"

  $store = Invoke-ExternalCommand -FileName $NpxPath -Arguments @(
    "-y", "ruflo@latest", "memory", "store",
    "--namespace", $namespace,
    "--key", $key,
    "--value", $value
  )

  if (!$store.Ok) {
    $hint = ""
    if ($store.Output -match "Database not initialized") {
      $hint = "`n" + 'hint: run `npx -y ruflo@latest memory init` in the workspace where Ruflo memory should live.'
    }
    return [pscustomobject]@{ Ok = $false; Output = "store failed: $($store.Output)$hint" }
  }

  $search = Invoke-ExternalCommand -FileName $NpxPath -Arguments @(
    "-y", "ruflo@latest", "memory", "search",
    "--namespace", $namespace,
    "--query", $value,
    "--limit", "3"
  )

  $found = $search.Ok -and (($search.Output -match [regex]::Escape($key)) -or ($search.Output -match [regex]::Escape($value)))
  if (!$found) {
    return [pscustomobject]@{ Ok = $false; Output = "search failed or did not find smoke key: $($search.Output)" }
  }

  return [pscustomobject]@{ Ok = $true; Output = "stored and found $key" }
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

if ($SmokeRufloMemory) {
  if (!$npx) {
    OptionalCheck $false "Ruflo memory store/search smoke test" $RequireRufloMemory
  } else {
    $npxCmd = Get-Command npx.cmd -ErrorAction SilentlyContinue
    $npxPath = if ($npxCmd) { $npxCmd.Source } else { $npx.Source }
    $memoryResult = Test-RufloMemory -NpxPath $npxPath
    OptionalCheck $memoryResult.Ok "Ruflo memory store/search smoke test" $RequireRufloMemory
    if (!$memoryResult.Ok) {
      Write-Host $memoryResult.Output
    }
  }
}

if ($failed) {
  exit 1
}

exit 0
