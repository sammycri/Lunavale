[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string]$FamilyProfile,
    [string]$TileResourceProfile = '',
    [string]$GodotPath = $env:GODOT_BIN,
    [switch]$Capture,
    [switch]$StaticGallery,
    [ValidateSet('right','down_right','down','down_left','left','up_left','up','up_right')]
    [string[]]$Directions = @('right','down_right','down','down_left','left','up_left','up','up_right'),
    [ValidateSet('starter','copper','iron','lunar')][string[]]$Tiers = @('starter','copper','iron','lunar'),
    [ValidateSet('30','60','144')][int[]]$Rates = @(30,60,144),
    [ValidateSet('empty','ore','ore_minus4','ore_plus4')][string[]]$Conditions = @('empty','ore','ore_minus4'),
    [string]$EvidenceRoot = ''
)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
if (-not $EvidenceRoot) { $EvidenceRoot = 'res://test-results/mining_family_review_' + (Get-Date -Format 'yyyyMMdd_HHmmss_ffff') }
if (-not (Test-Path -LiteralPath (Join-Path $projectRoot 'project.godot') -PathType Leaf)) { throw 'project.godot não encontrado.' }
if ($Capture -and $StaticGallery) { throw 'Use -Capture ou -StaticGallery separadamente.' }
if ($StaticGallery -and $TileResourceProfile) { throw '-StaticGallery não resolve recursos do mundo. Use a sessão jogável ou -Capture com -TileResourceProfile.' }
if ($Capture -and $TileResourceProfile -and -not $PSBoundParameters.ContainsKey('Conditions')) { $Conditions = @('empty','ore','ore_plus4') }
$projectPrefix = [IO.Path]::GetFullPath($projectRoot).TrimEnd([IO.Path]::DirectorySeparatorChar) + [IO.Path]::DirectorySeparatorChar
function Resolve-ProjectReference([string]$Reference) {
    if (-not $Reference.StartsWith('res://')) { throw 'Use referências res:// explícitas para perfil e evidência.' }
    $relative = $Reference.Substring(6).Replace('/', [IO.Path]::DirectorySeparatorChar)
    $resolved = [IO.Path]::GetFullPath((Join-Path $projectRoot $relative))
    if (-not $resolved.StartsWith($projectPrefix, [StringComparison]::OrdinalIgnoreCase)) { throw 'Referência fora deste projeto.' }
    return $resolved
}
$profileAbsolute = Resolve-ProjectReference $FamilyProfile
$evidenceAbsolute = Resolve-ProjectReference $EvidenceRoot
if (-not (Test-Path -LiteralPath $profileAbsolute -PathType Leaf)) { throw 'O perfil real da família precisa existir.' }
if ($TileResourceProfile) {
    $tileAbsolute = Resolve-ProjectReference $TileResourceProfile
    if (-not (Test-Path -LiteralPath $tileAbsolute -PathType Leaf)) { throw 'O perfil explícito da pedra precisa existir.' }
    $tileDefinition = Get-Content -LiteralPath $tileAbsolute -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($tileDefinition.kind -ne 'stone' -or $tileDefinition.fixture -isnot [bool] -or $tileDefinition.fixture -ne $false -or $tileDefinition.tile_size.Count -ne 2 -or $tileDefinition.tile_size[0] -ne 1 -or $tileDefinition.tile_size[1] -ne 1) { throw 'A sessão exige uma pedra real 1×1 com fixture=false explícito.' }
    $tileSourceAbsolute = Resolve-ProjectReference ([string]$tileDefinition.path)
    if (-not (Test-Path -LiteralPath $tileSourceAbsolute -PathType Leaf)) { throw 'O PNG original da pedra precisa existir.' }
    if ((Get-FileHash -LiteralPath $tileSourceAbsolute -Algorithm SHA256).Hash.ToLowerInvariant() -ne [string]$tileDefinition.source_sha256) { throw 'O SHA-256 do PNG da pedra diverge do perfil.' }
}
if (($Capture -or $StaticGallery) -and (Test-Path -LiteralPath $evidenceAbsolute -PathType Container) -and (Get-ChildItem -LiteralPath $evidenceAbsolute -Force | Select-Object -First 1)) { throw 'A pasta de evidência não está vazia. Use uma nova pasta para preservar as capturas anteriores.' }
if ($Directions.Count -eq 0 -or $Tiers.Count -eq 0 -or $Rates.Count -eq 0 -or $Conditions.Count -eq 0) { throw 'Os filtros não podem ser vazios.' }

function Resolve-FamilyGodot([string]$ExplicitPath) {
    if ($ExplicitPath) {
        if (Test-Path -LiteralPath $ExplicitPath -PathType Leaf) { return (Resolve-Path -LiteralPath $ExplicitPath).Path }
        $explicitCommand = Get-Command $ExplicitPath -CommandType Application -ErrorAction SilentlyContinue
        if ($explicitCommand) { return $explicitCommand.Source }
        throw "Godot não encontrado em '$ExplicitPath'."
    }
    foreach ($name in @('godot','godot4','godot.exe','godot4.exe','Godot')) {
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

$godot = Resolve-FamilyGodot $GodotPath
$consumer = if ($StaticGallery) { 'tests/render_mining_family_static.gd' } elseif ($Capture) { 'tests/test_mining_family_flow.gd' } else { 'tests/playtest_mining_family.gd' }
$godotArgs = @('--path', $projectRoot, '--script', $consumer, '--', "--family-profile=$FamilyProfile", "--evidence-root=$EvidenceRoot", "--directions=$($Directions -join ',')", "--tiers=$($Tiers -join ',')")
if (-not $StaticGallery) { $godotArgs += @("--rates=$($Rates -join ',')", "--conditions=$($Conditions -join ',')") }
if ($Capture) { $godotArgs += '--capture' }
if ($TileResourceProfile) { $godotArgs += "--tile-resource-profile=$TileResourceProfile" }
Write-Host "Revisão isolada da mineração: $consumer"
Write-Host "Perfil real explícito: $FamilyProfile"
Write-Host 'A família completa é validada; filtros são lotes de revisão e não publicam arte.'
if ($TileResourceProfile) { Write-Host 'Pedra: piloto 1×1 em revisão. Catálogo e progresso normais permanecem separados.' }
& $godot @godotArgs
if ($LASTEXITCODE -ne 0) { throw "Revisão encerrou com código $LASTEXITCODE." }
