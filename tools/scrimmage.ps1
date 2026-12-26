#requires -Version 7.0
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Godot,
    [Parameter(Mandatory)][string]$Destination,
    [ValidateRange(1,50)][int]$Level = 50,
    [ValidateRange(1,8)][int]$Jobs = 4
)
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$engine = (Get-Command $Godot -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
$folder = (New-Item -ItemType Directory -Path $Destination -Force).FullName
0..($Jobs-1) | ForEach-Object -ThrottleLimit $Jobs -Parallel {
    $ErrorActionPreference = "Stop"
    $bin=$using:engine
    $name="lv$using:Level-$_"
    $out=Join-Path $using:folder "$name.json"
    $log=Join-Path $using:folder "$name.log"
    $data=& $bin --headless --path $using:root --log-file $log --script tests/scrimmage.gd -- $_ $using:Jobs $using:Level $out 2>&1
    if ($LASTEXITCODE -or ($data -match 'ERROR|FAIL') -or !($data -match 'PASS')) {
        $data | Select-Object -First 12 | Write-Output
        throw "Failed $name"
    }
    $data | Select-String -Pattern 'PASS'
}
if (-not $?) {throw "A balance check failed"}
