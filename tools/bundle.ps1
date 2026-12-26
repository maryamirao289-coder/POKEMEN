# Compatibility entry point. All staging, verification and cleanup is in release.py.
[CmdletBinding()]
param(
    [string]$Godot = 'godot',
    [string]$Package = '',
    [string]$UpgradeFrom = '',
    [switch]$SkipGameChecks,
    [switch]$Long,
    [switch]$Graphics,
    [ValidateRange(1,4)][int]$Jobs,
    [switch]$KeepLogs
)
$ErrorActionPreference = 'Stop'
$options = @('bundle', '--godot', $Godot)
if ($Package) {
    if (-not [IO.Path]::IsPathRooted($Package) -and -not (Test-Path -LiteralPath $Package)) {
        $Package = Join-Path (Split-Path -Parent $PSScriptRoot) $Package
    }
    $options += @('--package', (Resolve-Path -LiteralPath $Package).Path)
}
if ($SkipGameChecks) { $options += '--skip-game-checks' }
if ($UpgradeFrom) {
    if (-not [IO.Path]::IsPathRooted($UpgradeFrom) -and -not (Test-Path -LiteralPath $UpgradeFrom)) {
        $UpgradeFrom = Join-Path (Split-Path -Parent $PSScriptRoot) $UpgradeFrom
    }
    $options += @('--upgrade-from', (Resolve-Path -LiteralPath $UpgradeFrom).Path)
}
if ($Long) { $options += '--long' }
if ($Graphics) { $options += '--graphics' }
if ($Jobs) { $options += @('--jobs', $Jobs) }
if ($KeepLogs) { $options += '--keep-logs' }
& python -B -X utf8 (Join-Path $PSScriptRoot 'release.py') @options
if ($LASTEXITCODE -ne 0) { throw 'Windbell bundle failed. Check the console and local-archive/reports.' }
