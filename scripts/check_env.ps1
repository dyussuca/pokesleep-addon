<#
.SYNOPSIS
    Deterministic preflight for the pokesleep-addon (Windows).
#>
$ErrorActionPreference = 'Continue'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

function Check-Cmd {
    param([string]$Name, [string[]]$VersionArgs = @("--version"))
    $cmd = Get-Command $Name -ErrorAction SilentlyContinue
    if (-not $cmd) { Write-Output "MISSING | $Name | not found in PATH"; return }
    $ver = ""
    try { $ver = "$(& $cmd.Source @VersionArgs 2>&1 | Select-Object -First 1)".Trim() } catch { $ver = "(version check failed)" }
    Write-Output "OK      | $Name | $($cmd.Source) | $ver"
}

Write-Output "=== pokesleep-addon preflight (Windows) ==="
Check-Cmd "git" @("--version")
Check-Cmd "node" @("--version")
Check-Cmd "npm" @("--version")

$driveFound = $null
foreach ($letter in @("G", "H", "I", "D", "E", "F")) {
    foreach ($sub in @("マイドライブ", "My Drive")) {
        $cand = "${letter}:\${sub}"
        if (Test-Path -LiteralPath $cand) { $driveFound = $cand; break }
    }
    if ($driveFound) { break }
}
if (-not $driveFound) {
    Write-Output "MISSING | gdrive | Google Drive for Desktop mount not found"
} else {
    Write-Output "OK      | gdrive | $driveFound"
    $idx = Join-Path $driveFound "ai_context\index.md"
    if ((Test-Path -LiteralPath $idx) -and (Select-String -LiteralPath $idx -Pattern "<!-- ADDONS:" -Quiet)) {
        Write-Output "OK      | ai_context | $(Join-Path $driveFound 'ai_context')"
    } else {
        Write-Output "MISSING | ai_context | install https://github.com/dyussuca/ai-context-kit first"
    }
    $vault = Join-Path $driveFound "ポケスリ"
    if (Test-Path -LiteralPath $vault) { Write-Output "EXISTS  | vault | $vault (copy new files only; never overwrite)" }
    else { Write-Output "NEW     | vault | will be created at $vault" }
    if (Test-Path -LiteralPath (Join-Path $driveFound "ai_context\topics\environment\channel_contexts.json")) {
        Write-Output "INFO    | addon_discord | installed (offer a #ポケスリ channel in Step 5)"
    }
}
$tool = Join-Path $env:USERPROFILE "pokesleep-tool"
if (Test-Path -LiteralPath $tool) { Write-Output "EXISTS  | pokesleep_tool | $tool" } else { Write-Output "NEW     | pokesleep_tool | will be cloned to $tool" }
