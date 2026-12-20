param(
    [string]$Script,
    [Parameter(ValueFromRemainingArguments = $true)][string[]]$ScriptArgs
)

$ErrorActionPreference = 'Continue'

function Skip([string]$Reason) {
    [Console]::Error.WriteLine("$Script is OFF: $Reason")
    exit 0
}

try {
    $bash = @(Get-Command bash.exe -All -ErrorAction SilentlyContinue | ForEach-Object Source) +
        "$env:ProgramFiles\Git\bin\bash.exe",
        "${env:ProgramFiles(x86)}\Git\bin\bash.exe",
        "$env:LOCALAPPDATA\Programs\Git\bin\bash.exe" |
        Where-Object { $_ -and $_ -notlike '*\System32\*' -and (Test-Path -LiteralPath $_) } |
        Select-Object -First 1
    if (-not $bash) { Skip 'Git Bash was not found. Install Git for Windows to enable it.' }

    $target = Join-Path $PSScriptRoot $Script
    if (-not $Script -or -not (Test-Path -LiteralPath $target)) { Skip "$target does not exist." }

    $OutputEncoding = New-Object System.Text.UTF8Encoding $false
    [Console]::InputEncoding = $OutputEncoding
    [Console]::In.ReadToEnd() | & $bash ($target -replace '\\', '/') @ScriptArgs
    if ($LASTEXITCODE -eq 2) { exit 2 }
    exit 0
} catch {
    exit 0
}
