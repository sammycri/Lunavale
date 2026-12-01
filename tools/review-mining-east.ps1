[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string]$PilotProfile,
    [string]$GodotPath = $env:GODOT_BIN,
    [switch]$Capture,
    [string]$EvidenceRoot = 'res://test-results/mining_east_pilot_review'
)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
if (-not (Test-Path -LiteralPath (Join-Path $projectRoot 'project.godot') -PathType Leaf)) {
    throw "project.godot não encontrado em $projectRoot."
}
if (-not $PilotProfile.StartsWith('res://')) { throw 'Use -PilotProfile res://assets/art/.../profile.json explícito.' }
$profileRelative = $PilotProfile.Substring(6).Replace('/', [IO.Path]::DirectorySeparatorChar)
$profileAbsolute = [IO.Path]::GetFullPath((Join-Path $projectRoot $profileRelative))
$projectPrefix = [IO.Path]::GetFullPath($projectRoot).TrimEnd([IO.Path]::DirectorySeparatorChar) + [IO.Path]::DirectorySeparatorChar
if (-not $profileAbsolute.StartsWith($projectPrefix, [StringComparison]::OrdinalIgnoreCase) -or -not (Test-Path -LiteralPath $profileAbsolute -PathType Leaf)) {
    throw 'O perfil de revisão precisa existir dentro deste projeto.'
}

function Resolve-ReviewGodot([string]$ExplicitPath) {
    if ($ExplicitPath) {
        if (Test-Path -LiteralPath $ExplicitPath -PathType Leaf) { return (Resolve-Path -LiteralPath $ExplicitPath).Path }
        $explicitCommand = Get-Command $ExplicitPath -CommandType Application -ErrorAction SilentlyContinue
        if ($explicitCommand) { return $explicitCommand.Source }
        throw "Godot não encontrado em '$ExplicitPath'."
    }
    foreach ($name in @('godot', 'godot4', 'godot.exe', 'godot4.exe', 'Godot')) {
        $command = Get-Command $name -CommandType Application -ErrorAction SilentlyContinue
        if ($command) { return $command.Source }
    }
    $versioned = Get-Command 'Godot_v4*console.exe' -CommandType Application -ErrorAction SilentlyContinue | Sort-Object Name -Descending | Select-Object -First 1
    if ($versioned) { return $versioned.Source }
    $downloads = Join-Path $env:USERPROFILE 'Downloads'
    if (Test-Path -LiteralPath $downloads) {
        foreach ($folder in (Get-ChildItem -LiteralPath $downloads -Directory -Filter 'Godot*_win64.exe' | Sort-Object Name -Descending)) {
            $binary = Get-ChildItem -LiteralPath $folder.FullName -File -Filter '*win64_console.exe' | Select-Object -First 1
            if ($binary) { return $binary.FullName }
        }
    }
    throw 'Use -GodotPath com Godot4.7.2 ou configure GODOT_BIN.'
}

$godot = Resolve-ReviewGodot $GodotPath
$consumer = if ($Capture) { 'tests/capture_mining_east_pilot.gd' } else { 'tests/playtest_mining_east_pilot.gd' }
$godotArgs = @('--path', $projectRoot, '--script', $consumer, '--', "--pilot-profile=$PilotProfile", "--evidence-root=$EvidenceRoot")
Write-Host "Revisão leste opt-in: $PilotProfile"
Write-Host "Consumidor: $consumer | Godot: $godot"
Write-Host 'Slot isolado. Fixture sintética é recusada; catálogo normal não é publicado.'
& $godot @godotArgs
if ($LASTEXITCODE -ne 0) { throw "Revisão encerrou com código $LASTEXITCODE." }
