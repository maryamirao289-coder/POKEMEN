#requires -Version 7.0
# Prepare a local portable release using a package already exported in Godot.
[CmdletBinding()]
param(
    [string]$Godot = 'godot',
    [Parameter(Mandatory)][string]$Package,
    [switch]$SkipGameChecks
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$engine = (Get-Command -Name $Godot -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
$exe = (Resolve-Path -LiteralPath $Package).Path
if ([IO.Path]::GetExtension($exe) -ne '.exe') {throw 'Please point -Package to the Windows export.'}
$stage = Join-Path $root ('local-archive/package-' + [DateTime]::UtcNow.ToString('yyyyMMdd-HHmmss') + '-' + $PID)
New-Item -ItemType Directory -Path $stage -Force | Out-Null
Push-Location -LiteralPath $root
try {
    $settings = [IO.File]::ReadAllText((Join-Path $root 'project.godot'))
    $version = [regex]::Match($settings, '(?m)^config/version="(\d+\.\d+\.\d+)"').Groups[1].Value
    if (-not $version) {throw 'Could not read the project version'}
    $edition = [IO.Path]::GetFileNameWithoutExtension($version)
    $name = 'Windbell-v' + $version + '-Windows.zip'
    $out = Join-Path $root ('Play/' + $name)
    if (-not $SkipGameChecks) {
        & ./tools/check-game.ps1 -Godot $engine -Package $exe -WithGuides
    } else {
        & node tools/refresh-guides.cjs --check
        if ($LASTEXITCODE) {throw 'Guides are stale'}
    }
    $notices = Join-Path $stage 'GODOT-LICENSES.txt'
    $console = & $engine --headless --path . --log-file "$stage/notices.log" --script tools/notices.gd --quit-after 40 -- $notices 2>&1
    if ($LASTEXITCODE -or ($console -match 'ERROR') -or !($console -match 'PASS')) {throw ('Engine notices failed ' + ($console -join ' '))}
    $entries = [ordered]@{
        ([IO.Path]::GetFileName($exe)) = $exe
        '出发之前.html' = 'docs/出发之前.html'
        '星灵形态图鉴.html' = 'docs/星灵形态图鉴.html'
        '野外手册.html' = 'docs/野外手册.html'
        '试玩指南.txt' = "docs/风铃湾V${edition}试玩指南.md"
        'LICENSE.txt' = 'LICENSE'
        'GODOT-LICENSES.txt' = $notices
    }
    $zip = Join-Path $stage $name
    $writer = [IO.Compression.ZipFile]::Open($zip, [IO.Compression.ZipArchiveMode]::Create, [Text.Encoding]::UTF8)
    try {
        foreach ($pair in $entries.GetEnumerator()) {
            $path = (Resolve-Path -LiteralPath $pair.Value).Path
            [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($writer, $path, $pair.Key, [IO.Compression.CompressionLevel]::Optimal)
        }
    } finally { $writer.Dispose() }
    $reader = [IO.Compression.ZipFile]::OpenRead($zip)
    try {
        if ($reader.Entries.Count -ne $entries.Count) {throw 'Unexpected entry count'}
        foreach ($pair in $entries.GetEnumerator()) {
            $entry = $reader.GetEntry($pair.Key)
            if (-not $entry) {throw "Missing entry $($pair.Key)"}
            $stream = $entry.Open()
            try { $hash = (Get-FileHash -InputStream $stream -Algorithm SHA256).Hash }
            finally { $stream.Dispose() }
            if ($hash -ne (Get-FileHash -LiteralPath $pair.Value -Algorithm SHA256).Hash) {
                throw "Mismatched contents $($pair.Key)"
            }
        }
    } finally { $reader.Dispose() }
    Copy-Item -LiteralPath $zip -Destination $out
    $hash = (Get-FileHash -LiteralPath $out -Algorithm SHA256).Hash
    if ($hash -ne (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash) {throw 'Incomplete copy'}
    Write-Output "PASS BUNDLE $name $($entries.Count) entries"
    Write-Output "SHA256 $hash"
} finally {
    Pop-Location
}
