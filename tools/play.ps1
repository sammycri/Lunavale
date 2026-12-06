[CmdletBinding()]
param(
    [string]$GodotPath = $env:GODOT_BIN,
    [ValidateSet('todos', 'post', 'return_fair', 'linen', 'boats', 'light_night', 'stones', 'marsh_vigil', 'broth', 'root_celebration')]
    [string]$FestivalTour,
    [switch]$Editor,
    [switch]$LegacyE1,
    [switch]$DiscoveryPlaytest,
    [switch]$E2Preview,
    [switch]$E2IncursionPlaytest,
    [switch]$E2ReviewPlaytest,
    [switch]$E3Preview,
    [ValidateSet('campanha-a', 'campanha-b', 'campanha-c', 'vida-livre')]
    [string]$E5Playtest,
    [ValidateSet('campanha-a', 'campanha-b', 'campanha-c', 'vida-livre', 'descoberta', 'fatia')]
    [string]$E7Playtest,
    [switch]$CeliaReview,
    [switch]$BentoReview,
    [switch]$MiningContactPreview,
    [switch]$AnimationReview,
    [switch]$MiningNorthReview,
    [switch]$MiningNorthPlaytest,
    [switch]$MiningSouthReview,
    [switch]$MiningSouthPlaytest,
    [switch]$MiningFamilyReview,
    [ValidateSet("E", "S")]
    [string]$MiningProjectionReview,
    [ValidateSet("SE", "SW")]
    [string]$MiningDirectionPlaytest
)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
if (-not (Test-Path -LiteralPath (Join-Path $projectRoot 'project.godot'))) {
    throw "project.godot não encontrado em $projectRoot. Preserve tools/ dentro do projeto."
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
if ($FestivalTour) {
    $otherModes = @($PSBoundParameters.Keys | Where-Object {
        $_ -notin @('FestivalTour', 'GodotPath') -and
        $_ -notin [System.Management.Automation.PSCmdlet]::CommonParameters -and $PSBoundParameters[$_]
    })
    if ($otherModes.Count -gt 0) { throw 'Use -FestivalTour separadamente dos outros modos.' }
    $homeDir = Join-Path $env:LOCALAPPDATA 'Lunavale\Passeios'
    $null = [IO.Directory]::CreateDirectory($homeDir)
    $processInfo = [Diagnostics.ProcessStartInfo]::new()
    $processInfo.FileName = $godot
    $processInfo.WorkingDirectory = $projectRoot
    $processInfo.Arguments = "--path . res://tools/festival_tour/visit.tscn -- --festival-tour=$($FestivalTour.ToLowerInvariant())"
    $processInfo.UseShellExecute = $false
    $processInfo.EnvironmentVariables['APPDATA'] = $homeDir
    $processInfo.EnvironmentVariables['LUNAVALE_FESTIVAL_HOME'] = $homeDir
    $child = [Diagnostics.Process]::Start($processInfo)
    try {
        $child.WaitForExit()
        $result = $child.ExitCode
    } finally { $child.Dispose() }
    exit $result
}
$godotArgs = @('--path', $projectRoot)
if ($E7Playtest) {
    $otherModes = @($PSBoundParameters.Keys | Where-Object {
        $_ -notin @('E7Playtest', 'GodotPath') -and
        $_ -notin [System.Management.Automation.PSCmdlet]::CommonParameters -and $PSBoundParameters[$_]
    })
    if ($otherModes.Count -gt 0) { throw 'Use -E7Playtest separadamente dos outros modos.' }
    $godotArgs += @('--script', 'tests/playtest_final.gd', '--', $E7Playtest.ToLowerInvariant())
}
if ($E2Preview -or $E2IncursionPlaytest -or $E2ReviewPlaytest -or $E3Preview -or $E5Playtest -or $CeliaReview -or $BentoReview) {
    $mode = if ($E5Playtest) { 'E5Playtest' } elseif ($BentoReview) { 'BentoReview' } elseif ($CeliaReview) { 'CeliaReview' } elseif ($E3Preview) { 'E3Preview' } elseif ($E2ReviewPlaytest) { 'E2ReviewPlaytest' } elseif ($E2IncursionPlaytest) { 'E2IncursionPlaytest' } else { 'E2Preview' }
    $otherModes = @($PSBoundParameters.Keys | Where-Object {
        $_ -ne $mode -and $_ -ne 'GodotPath' -and
            $_ -notin [System.Management.Automation.PSCmdlet]::CommonParameters -and
            $PSBoundParameters[$_]
    })
    if ($otherModes.Count -gt 0) { throw "Use -$mode separadamente dos outros modos." }
    $godotArgs += @('--script', 'tests/playtest_vertical_slice.gd')
    if ($E2IncursionPlaytest) { $godotArgs += @('--', '--e2-incursion-playtest') }
    if ($E2ReviewPlaytest) { $godotArgs += @('--', '--e2-review-playtest') }
    if ($E3Preview) { $godotArgs += @('--', '--e3-preview') }
    if ($E5Playtest) { $godotArgs += @('--', '--e3-preview', "--e5-playtest=$($E5Playtest.ToLowerInvariant())") }
    if ($CeliaReview) { $godotArgs += @('--', '--e3-preview', '--celia-family-review') }
    if ($BentoReview) { $godotArgs += @('--', '--e3-preview', '--bento-review') }
}
if ($MiningProjectionReview -and ($Editor -or $DiscoveryPlaytest -or $AnimationReview -or $MiningNorthReview -or $MiningNorthPlaytest -or $MiningSouthReview -or $MiningSouthPlaytest -or $MiningFamilyReview -or $MiningDirectionPlaytest)) {
    throw 'Use -MiningProjectionReview E ou S separadamente dos outros modos.'
}
if ($MiningFamilyReview -and ($Editor -or $DiscoveryPlaytest -or $AnimationReview -or $MiningNorthReview -or $MiningNorthPlaytest -or $MiningSouthReview -or $MiningSouthPlaytest -or $MiningDirectionPlaytest)) {
    throw 'Use -MiningFamilyReview separadamente dos outros modos.'
}
if ($DiscoveryPlaytest -and $Editor) { throw 'Use -DiscoveryPlaytest ou -Editor separadamente.' }
if ($AnimationReview -and ($Editor -or $DiscoveryPlaytest)) { throw 'Use -AnimationReview separadamente de -Editor e -DiscoveryPlaytest.' }
if ($MiningNorthReview -and ($Editor -or $DiscoveryPlaytest -or $AnimationReview)) { throw 'Use -MiningNorthReview separadamente dos outros modos.' }
if ($MiningNorthPlaytest -and ($Editor -or $DiscoveryPlaytest -or $AnimationReview -or $MiningNorthReview)) { throw 'Use -MiningNorthPlaytest separadamente dos outros modos.' }
if ($MiningSouthReview -and ($Editor -or $DiscoveryPlaytest -or $AnimationReview -or $MiningNorthReview -or $MiningNorthPlaytest)) { throw 'Use -MiningSouthReview separadamente dos outros modos.' }
if ($MiningSouthPlaytest -and ($Editor -or $DiscoveryPlaytest -or $AnimationReview -or $MiningNorthReview -or $MiningNorthPlaytest -or $MiningSouthReview)) { throw 'Use -MiningSouthPlaytest separadamente dos outros modos.' }
if ($MiningDirectionPlaytest -and ($Editor -or $DiscoveryPlaytest -or $AnimationReview -or $MiningNorthReview -or $MiningNorthPlaytest -or $MiningSouthReview -or $MiningSouthPlaytest)) {
    throw 'Use -MiningDirectionPlaytest SE ou SW separadamente dos outros modos.'
}
if ($Editor) { $godotArgs += '--editor' }
if ($MiningProjectionReview) {
    $projectionReviews = @{
        E = @{
            Fixture = 'assets/art/action_v6/mining_east_physical_repair01/fixture_pending02.json'
            Sha = '8716a46bb58d4cdd54b3769059d86764fd73064b22b6c3c52d83d217a3e77c5d'
        }
        S = @{
            Fixture = 'assets/art/action_v6/mining_south_physical_repair01/fixture_pending03.json'
            Sha = '38e891ce44961c89846d28666fceec4b8da4988fe4faa10a45e51f7384e5707b'
        }
    }
    $projectionReview = $projectionReviews[$MiningProjectionReview]
    $projectionPath = Join-Path $projectRoot $projectionReview.Fixture
    if (-not (Test-Path -LiteralPath $projectionPath -PathType Leaf) -or (Get-FileHash -LiteralPath $projectionPath -Algorithm SHA256).Hash.ToLowerInvariant() -ne $projectionReview.Sha) {
        throw "Fonte da revisão $MiningProjectionReview mudou. Revalide antes de abrir."
    }
    $godotArgs += @(
        '--script', 'tests/playtest_mining_direction.gd', '--',
        "--review-fixture=res://$($projectionReview.Fixture)",
        "--review-fixture-sha=$($projectionReview.Sha)"
    )
}
if ($MiningContactPreview) {
    if ($Editor -or $DiscoveryPlaytest -or $AnimationReview -or $MiningNorthReview -or $MiningNorthPlaytest -or $MiningSouthReview -or $MiningSouthPlaytest -or $MiningFamilyReview -or $MiningProjectionReview -or $MiningDirectionPlaytest) {
        throw 'Use -MiningContactPreview separadamente.'
    }
    $godotArgs += @('--script', 'tests/playtest_mining_contact.gd')
}
if ($DiscoveryPlaytest) { $godotArgs += @('--script', 'tests/playtest_discovery.gd') }
if ($AnimationReview) { $godotArgs += @('--script', 'tests/playtest_animation.gd') }
if ($MiningNorthReview) { $godotArgs += @('--script', 'tests/playtest_north_human.gd') }
if ($MiningSouthReview) { $godotArgs += @('--script', 'tests/playtest_south_human.gd') }
if ($MiningNorthPlaytest) {
    $godotArgs += @(
        '--script', 'tests/playtest_north_human_main.gd', '--',
        '--review-fixture=res://assets/art/action_v6/mining_north_human_pilot02/fixture_pending01.json',
        '--review-fixture-sha=8cd00919eb4ecde850a3d6587af11ca6d65dc33735cfef9c1e7cbeadb2d67df2',
        '--review-qa=res://docs/evidence/e1_tile_alignment_20261022/qa_N_Lunavale_cycle01_portable_review.json',
        '--review-qa-sha=90f6f7ac6eb1e4dfc7adc54cdbf56be0d107e7f7e3de17ca1fdea29c1a869e8e'
    )
}
if ($MiningSouthPlaytest) {
    $godotArgs += @(
        '--script', 'tests/playtest_south_human_main.gd', '--',
        '--review-fixture=res://assets/art/action_v6/mining_south_projection01/fixture_pending01.json',
        '--review-fixture-sha=f18c4dfdbd7d302f9507e5b08367f5b71565f57bada4d54b4e85400eacfa8734',
        '--review-qa=res://docs/evidence/e1_tile_alignment_20261022/qa_S_Lunavale_cycle02_review.json',
        '--review-qa-sha=a2e85b84aa5ac664814ff728c923956f2866d382e9937b33eac3ee456b52a22e'
    )
}
if ($MiningDirectionPlaytest) {
    $directionReviews = @{
        SE = @{
            Fixture = 'assets/art/action_v6/mining_southeast_projection01/fixture_pending01.json'
            FixtureSha = '557819987202fe6e62cc920893528ca0e3cfaef0269547472ceb954555fe243d'
            CycleGate = 'docs/evidence/e1_tile_alignment_20261022/qa_SE_Lunavale_cycle01_review_utf8.json'
            CycleGateSha = '48bdcad617f437737cdd3daebff06abdee8db4083df2ba5fe53ad70a8ddcc26d'
            MainGate = 'docs/evidence/e1_tile_alignment_20261022/qa_SE_Main02_review.json'
            MainGateSha = 'a12e3c34b5082210eab4caf2814060613e33354e757315b718da8e5d3c0d450b'
        }
        SW = @{
            Fixture = 'assets/art/action_v6/mining_southwest_projection01/fixture_pending01.json'
            FixtureSha = '49b8b9b5db5fb4617de8e69cc29475777c23790fa4cd1fbc120ebb452afaf92a'
            CycleGate = 'docs/evidence/e1_tile_alignment_20261022/qa_SW_Lunavale_cycle01_review.json'
            CycleGateSha = '885fc305a5f0b93860539852792a47da6de80140a9ba8bbfff87e2528f5354c4'
            MainGate = 'docs/evidence/e1_tile_alignment_20261022/qa_SW_Main02_review.json'
            MainGateSha = '90c269681c2bb4e0cf58804ad8172602f496a5e0ec0567f6c5b70e2ea3ab0690'
        }
    }
    $review = $directionReviews[$MiningDirectionPlaytest]
    foreach ($pair in @(@($review.Fixture, $review.FixtureSha), @($review.CycleGate, $review.CycleGateSha), @($review.MainGate, $review.MainGateSha))) {
        $candidatePath = Join-Path $projectRoot $pair[0]
        if (-not (Test-Path -LiteralPath $candidatePath -PathType Leaf) -or (Get-FileHash -LiteralPath $candidatePath -Algorithm SHA256).Hash.ToLowerInvariant() -ne $pair[1]) {
            throw "Fonte ou parecer da revisão $MiningDirectionPlaytest mudou: $($pair[0]). Revalide antes de abrir."
        }
    }
    $godotArgs += @(
        '--script', 'tests/playtest_directional_human_main.gd', '--',
        "--review-fixture=res://$($review.Fixture)", "--review-fixture-sha=$($review.FixtureSha)",
        "--review-qa=res://$($review.CycleGate)", "--review-qa-sha=$($review.CycleGateSha)"
    )
}
if ($MiningFamilyReview) {
    $familyPins = @(
        @('tests/playtest_starter_mining_family.gd', '21c50040a4c57b6c765283a6bca356bd7f780b2a52572077ddf5c2d147ff0f4f'),
        @('docs/evidence/e1_closure_20261023/starter_family_review02/manifest_ready04.json', 'daabdfde1a589dffe203ef642609ad2ba5427140da2f87c9d151ef3fb0c0aa1a'),
        @('docs/evidence/e1_closure_20261023/starter_family_review02/source_qa01/review01.json', '44d0e8f8e99b3b6154b110f15a05964a647e25389e9a602b2e8b76ee0ad3897b'),
        @('docs/evidence/e1_closure_20261023/starter_family_review02/GPU_QA01/review01.json', '17b7fe418395c182c7e3cc7a90ca833c14b6594b6fd759e822b467616554a66c')
    )
    foreach ($pair in $familyPins) {
        $candidatePath = Join-Path $projectRoot $pair[0]
        if (-not (Test-Path -LiteralPath $candidatePath -PathType Leaf) -or (Get-FileHash -LiteralPath $candidatePath -Algorithm SHA256).Hash.ToLowerInvariant() -ne $pair[1]) {
            throw "Fonte ou parecer da bancada mudou: $($pair[0]). Revalide antes de abrir."
        }
    }
    $godotArgs += @(
        '--script', 'tests/playtest_starter_mining_family.gd', '--',
        '--manifest=res://docs/evidence/e1_closure_20261023/starter_family_review02/manifest_ready04.json',
        '--manifest-sha=daabdfde1a589dffe203ef642609ad2ba5427140da2f87c9d151ef3fb0c0aa1a'
    )
}
if ($LegacyE1 -and $godotArgs.Count -ne 2) {
    throw 'Use -LegacyE1 separadamente para abrir o progresso histórico da E1.'
}
if ($godotArgs.Count -eq 2) {
    $godotArgs += if ($LegacyE1) { 'res://scenes/main.tscn' } else { 'res://scenes/release.tscn' }
}
Write-Host "Godot: $godot"
& $godot @godotArgs
if ($LASTEXITCODE -ne 0) { throw "Godot encerrou com código $LASTEXITCODE." }
