param(
  [string]$Path = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
)

$ErrorActionPreference = "Stop"

$blockedNames = @(
  "auth.json",
  "history.jsonl",
  "session_index.jsonl",
  "logs_2.sqlite",
  "memories_1.sqlite",
  "ruvector.db",
  "memory.db"
)

$blockedPathSegments = @(
  ".swarm",
  ".claude-flow",
  ".claude",
  ".agents",
  ".fablize-gpt-5-5-xhigh"
)

$patterns = @(
  @{ Name = "OpenAI-style API key"; Regex = 'sk-[A-Za-z0-9_\-]{20,}' },
  @{ Name = "Notion token"; Regex = 'ntn_[A-Za-z0-9]{20,}' },
  @{ Name = "Bearer token assignment"; Regex = '(?i)bearer[_ -]?token\s*[:=]' },
  @{ Name = "Private Codex home copy"; Regex = '(?i)\\\.codex\\(auth|sessions|memories|log|sqlite)' },
  @{ Name = "Local Windows user path"; Regex = 'C:\\Users\\[^\\]+' }
)

$self = $MyInvocation.MyCommand.Path
$failures = New-Object System.Collections.Generic.List[string]

function Get-RelativePathSafe {
  param([string]$Root, [string]$FullName)

  $rootPath = (Resolve-Path -LiteralPath $Root).Path.TrimEnd('\', '/')
  if ($FullName.StartsWith($rootPath, [System.StringComparison]::OrdinalIgnoreCase)) {
    return $FullName.Substring($rootPath.Length).TrimStart('\', '/')
  }

  return $FullName
}

function Get-PublicCandidateFiles {
  param([string]$Root)

  $git = Get-Command git -ErrorAction SilentlyContinue
  if ($git) {
    Push-Location $Root
    try {
      $gitFiles = & git ls-files --cached --others --exclude-standard 2>$null
      if ($LASTEXITCODE -eq 0 -and $gitFiles) {
        return $gitFiles |
          ForEach-Object { Get-Item -LiteralPath (Join-Path $Root $_) -ErrorAction SilentlyContinue } |
          Where-Object { $_ -and !$_.PSIsContainer }
      }
    } finally {
      Pop-Location
    }
  }

  return Get-ChildItem -LiteralPath $Root -Recurse -File -Force |
    Where-Object { $_.FullName -notmatch '\\\.git\\' }
}

Get-PublicCandidateFiles -Root $Path |
  Where-Object { $_.FullName -ne $self } |
  ForEach-Object {
    $file = $_
    if ($blockedNames -contains $file.Name) {
      $failures.Add("Blocked private file name: $($file.FullName)")
      return
    }

    $relative = Get-RelativePathSafe -Root $Path -FullName $file.FullName
    foreach ($segment in $blockedPathSegments) {
      $escaped = [regex]::Escape($segment)
      if ($relative -match "(^|[\\/])$escaped([\\/]|$)") {
        $failures.Add("Blocked private path segment '$segment': $($file.FullName)")
        return
      }
    }

    $text = ""
    try {
      $text = Get-Content -Raw -LiteralPath $file.FullName -ErrorAction Stop
    } catch {
      return
    }

    foreach ($pattern in $patterns) {
      if ($text -match $pattern.Regex) {
        $failures.Add("$($pattern.Name): $($file.FullName)")
      }
    }
  }

if ($failures.Count -gt 0) {
  Write-Host "Public safety check failed:"
  $failures | ForEach-Object { Write-Host " - $_" }
  exit 1
}

Write-Host "Public safety check passed."
exit 0
