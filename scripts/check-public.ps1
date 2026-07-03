param(
  [string]$Path = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
)

$ErrorActionPreference = "Stop"

$blockedNames = @(
  "auth.json",
  "history.jsonl",
  "session_index.jsonl",
  "logs_2.sqlite",
  "memories_1.sqlite"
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

Get-ChildItem -LiteralPath $Path -Recurse -File -Force |
  Where-Object {
    $_.FullName -notmatch '\\\.git\\' -and
    $_.FullName -ne $self
  } |
  ForEach-Object {
    $file = $_
    if ($blockedNames -contains $file.Name) {
      $failures.Add("Blocked private file name: $($file.FullName)")
      return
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

