[CmdletBinding()]
param(
    [string]$GodotPath = $env:GODOT_BIN,
    [string]$Profile = 'res://assets/art/action_v6/mining_lunavale_family02/full_review01/profile_pending01.json',
    [string]$ProfileSha = 'a634958f236c29af19edfa7b1456ba6e685544bdf5c1a4d6a87419599ca2934e'
)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
if ($PSBoundParameters.ContainsKey('Profile') -ne $PSBoundParameters.ContainsKey('ProfileSha')) {
    throw 'Ao trocar o perfil, informe -Profile e -ProfileSha juntos.'
}
if (-not (Test-Path -LiteralPath (Join-Path $projectRoot 'project.godot') -PathType Leaf)) { throw 'Projeto Godot ausente.' }
if ($Profile -notmatch '^res://[^\\]+\.json$' -or $Profile.Contains('..') -or $ProfileSha -notmatch '^[a-f0-9]{64}$') {
    throw 'Use um perfil JSON res:// dentro do projeto e SHA256 exato em minúsculas.'
}
$profilePath = Join-Path $projectRoot $Profile.Substring(6)
if (-not (Test-Path -LiteralPath $profilePath -PathType Leaf) -or (Get-FileHash -LiteralPath $profilePath -Algorithm SHA256).Hash.ToLowerInvariant() -ne $ProfileSha) {
    throw 'Perfil ausente ou diferente do SHA informado. Revalide antes de abrir.'
}

function Resolve-GodotExecutable([string]$ExplicitPath) {
    if ($ExplicitPath) {
        if (Test-Path -LiteralPath $ExplicitPath -PathType Leaf) {
            return (Resolve-Path -LiteralPath $ExplicitPath).Path
        }
        $explicitCommand = Get-Command $ExplicitPath -CommandType Application -ErrorAction SilentlyContinue
        if ($explicitCommand) { return $explicitCommand.Source }
        throw "Godot não encontrado em '$ExplicitPath'. Corrija -GodotPath ou GODOT_BIN."
    }
    foreach ($name in @('godot', 'godot4', 'godot.exe', 'godot4.exe', 'Godot')) {
        $command = Get-Command $name -CommandType Application -ErrorAction SilentlyContinue
        if ($command) { return $command.Source }
    }
    $versioned = Get-Command 'Godot_v4*console.exe' -CommandType Application -ErrorAction SilentlyContinue | Sort-Object Name -Descending | Select-Object -First 1
    if ($versioned) { return $versioned.Source }
    # Also support the standard extracted portable download on this workstation.
    $downloads = Join-Path $env:USERPROFILE 'Downloads'
    if (Test-Path -LiteralPath $downloads) {
        $portableFolders = Get-ChildItem -LiteralPath $downloads -Directory -Filter 'Godot*_win64.exe' | Sort-Object Name -Descending
        foreach ($folder in $portableFolders) {
            $binary = Get-ChildItem -LiteralPath $folder.FullName -File -Filter '*win64_console.exe' | Select-Object -First 1
            if ($binary) { return $binary.FullName }
        }
    }
    throw 'Instale Godot 4.7.2 no PATH ou use -GodotPath C:\caminho\Godot.exe (também aceito: GODOT_BIN).'
}

$godot = Resolve-GodotExecutable $GodotPath
$godotArgs = @('--path', $projectRoot, '--script', 'tests/playtest_mining_family_v3_tiers.gd', '--', "--family-profile=$Profile", "--family-profile-sha=$ProfileSha")
Write-Host 'Lunavale: revisão isolada; escolha Nova história. F1 inicial / F2 cobre / F3 ferro / F4 lunar para o próximo gesto. Progresso separado; sem publicação.'
& $godot @godotArgs
exit $LASTEXITCODE
