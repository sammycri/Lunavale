[CmdletBinding()]
param(
    [string]$GodotPath = $env:GODOT_BIN,
    [string]$EvidenceRoot,
    [switch]$PreflightOnly
)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$runner = Join-Path $projectRoot 'docs/evidence/e1_sword_full_gate/run_sword_canonical01.py'
$python = Get-Command python -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
$prefix = @()
if (-not $python) {
    $python = Get-Command py -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    $prefix = @('-3')
}
if (-not $python) { throw 'Python 3 é necessário para o comando de testes.' }
$arguments = @($prefix) + @('-B', $runner)
if ($EvidenceRoot) { $arguments += @('--output', $EvidenceRoot) }
if ($PreflightOnly) { $arguments += '--preflight-only' }
if (-not $PreflightOnly) {
    if ($GodotPath -and (Test-Path -LiteralPath $GodotPath -PathType Leaf)) {
        $GodotPath = (Resolve-Path -LiteralPath $GodotPath).Path
    } elseif ($GodotPath) {
        $binary = Get-Command $GodotPath -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
        if (-not $binary) { throw 'GodotPath/GODOT_BIN não resolve um executável.' }
        $GodotPath = $binary.Source
    } else {
        $binary = Get-Command godot,godot4 -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($binary) { $GodotPath = $binary.Source }
        if (-not $GodotPath -and $env:USERPROFILE) {
            $downloads = Join-Path $env:USERPROFILE 'Downloads'
            if (Test-Path -LiteralPath $downloads) {
                foreach ($folder in (Get-ChildItem -LiteralPath $downloads -Directory -Filter 'Godot*_win64.exe' | Sort-Object Name -Descending)) {
                    $binary = Get-ChildItem -LiteralPath $folder.FullName -File -Filter '*win64_console.exe' | Select-Object -First 1
                    if ($binary) { $GodotPath = $binary.FullName; break }
                }
            }
        }
    }
    if (-not $GodotPath) { throw 'Godot é necessário no PATH ou em -GodotPath/GODOT_BIN.' }
    $arguments += @('--godot', $GodotPath)
}
& $python.Source @arguments
exit $LASTEXITCODE
