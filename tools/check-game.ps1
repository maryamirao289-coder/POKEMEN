# Run from a Windows checkout after importing the project in Godot.
[CmdletBinding()]
param(
    [string]$Godot = 'godot',
    [string]$Package = '',
    [switch]$WithGuides,
    [switch]$Long
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$engine = (Get-Command -Name $Godot -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
$logDir = Join-Path $root ('local-archive/qa-' + [DateTime]::UtcNow.ToString('yyyyMMdd-HHmmss') + '-' + $PID)
New-Item -ItemType Directory -Path $logDir -Force | Out-Null
$cases = 'baseline v4 story realm harbor cave ocean interface guide journey omens storage controls terrain combat paths campaign menus collection objectives postgame trials remedies calendar hud bake survey targets techniques workshop postal chart portraits folio history optics mailguard capture firststeps audio reserve prepare transfer boxes rail manuals'.Split(' ')
function Invoke-GameCheck {
    param([string]$TestName, [string[]]$Flags)
    $log = Join-Path $logDir ($TestName + '.log')
    $console = Join-Path $logDir ($TestName + '-output.log')
    & $engine --headless --log-file $log @Flags *> $console
    $rc = $LASTEXITCODE
    $lines = Get-Content -LiteralPath $console
    if ($rc -ne 0 -or ($lines -match 'ERROR|FAIL') -or !($lines -match 'PASS')) {
        $lines | Select-Object -Last 20 | Write-Output
        throw "Failed $TestName. See $console"
    }
    $lines | Select-String -Pattern 'PASS|SOAK|WARNING' | ForEach-Object { $_.Line }
}
Push-Location -LiteralPath $root
try {
    Write-Output "Logs in $logDir"
    Invoke-GameCheck 'database' @('--path', '.', '--script', 'design/build.gd', '--', '--check')
    foreach ($case in $cases) {
        Invoke-GameCheck $case @('--path', '.', '--quit-after', '350', '--script', "tests/$case.gd")
    }
    if ($Long) {
        Invoke-GameCheck 'voyage' @('--path', '.', '--quit-after', '350', '--script', 'tests/voyage.gd')
        Invoke-GameCheck 'league' @('--path', '.', '--script', 'tests/simulate.gd')
        Invoke-GameCheck 'trials-large' @('--path', '.', '--script', 'tests/trials.gd', '--', '120')
    }
    if ($WithGuides) {
        & node 'tools/refresh-guides.cjs' --check
        if ($LASTEXITCODE -ne 0) { throw 'Offline guides are stale' }
        Invoke-GameCheck 'almanac' @('--path', '.', '--quit-after', '350', '--script', 'tests/almanac.gd', '--', $logDir)
        & node 'tools/test-guides.cjs' (Join-Path $logDir 'expected.json')
        if ($LASTEXITCODE -ne 0) { throw 'Offline guide lookup failed' }
    }
    if ($Package) {
        $pack = (Resolve-Path -LiteralPath $Package).Path
        $driver = (Resolve-Path -LiteralPath 'tests/package.gd').Path
        Push-Location -LiteralPath $logDir
        try {
            Invoke-GameCheck 'package' @('--main-pack', $pack, '--quit-after', '200', '--script', $driver, '--', $logDir)
        } finally { Pop-Location }
    }
    Write-Output "PASS $($cases.Count) game suites"
} finally { Pop-Location }
