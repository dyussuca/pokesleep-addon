<#
.SYNOPSIS
    Deterministic preflight for the pokesleep-addon (Windows).
#>
$ErrorActionPreference = 'Continue'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
# Keep this file ASCII-only: Windows PowerShell 5.1 reads BOM-less .ps1 as ANSI (CP932), corrupting Japanese literals.
$MyDriveJa = (-join ([char[]](0x30DE, 0x30A4, 0x30C9, 0x30E9, 0x30A4, 0x30D6)))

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
foreach ($base in @((Get-PSDrive -PSProvider FileSystem | ForEach-Object { $_.Root }) + $env:USERPROFILE)) {
    foreach ($sub in @($MyDriveJa, "My Drive")) {
        $cand = Join-Path $base $sub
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
    $vault = Join-Path $driveFound (-join ([char[]](0x30DD, 0x30B1, 0x30B9, 0x30EA)))
    if (Test-Path -LiteralPath $vault) { Write-Output "EXISTS  | vault | $vault (copy new files only; never overwrite)" }
    else { Write-Output "NEW     | vault | will be created at $vault" }
    if (Test-Path -LiteralPath (Join-Path $driveFound "ai_context\topics\environment\channel_contexts.json")) {
        Write-Output "INFO    | addon_discord | installed (offer a #pokesleep channel channel in Step 5)"
    }
}
$tool = Join-Path $env:USERPROFILE "pokesleep-tool"
if (Test-Path -LiteralPath $tool) { Write-Output "EXISTS  | pokesleep_tool | $tool" } else { Write-Output "NEW     | pokesleep_tool | will be cloned to $tool" }
