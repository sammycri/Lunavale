[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][string]$FamilyProfile,
    [Parameter(Mandatory=$true)][ValidatePattern('^[a-f0-9]{64}$')][string]$FamilySha,
    [Parameter(Mandatory=$true)][string]$GodotPath,
    [Parameter(Mandatory=$true)][string]$EvidenceRoot
)
$ErrorActionPreference='Stop'
$projectRoot=Split-Path -Parent $PSScriptRoot
if (-not $EvidenceRoot.StartsWith('res://test-results/') -or $EvidenceRoot.Contains('..') -or $EvidenceRoot.Contains('\')) { throw 'Use uma pasta nova dentro de test-results.' }
if (-not $FamilyProfile.StartsWith('res://assets/art/action_v6/') -or $FamilyProfile.Contains('..') -or $FamilyProfile.Contains('\')) { throw 'Perfil explícito da família fora do projeto.' }
$profilePath=Join-Path $projectRoot $FamilyProfile.Substring(6)
if ((Get-FileHash -LiteralPath $profilePath).Hash.ToLowerInvariant() -ne $FamilySha) { throw 'SHA do perfil divergente.' }
$evidencePath=Join-Path $projectRoot $EvidenceRoot.Substring(6)
if (Test-Path -LiteralPath $evidencePath) { throw 'Preserve os lotes anteriores; use uma pasta nova.' }
$null=New-Item -ItemType Directory -Path $evidencePath
$definitions=@{
    stone='res://assets/art/tile_resources_v1/pilot_stone01/variant_pending01.json'
    copper='res://assets/art/tile_resources_v1/small_family02/copper/take01/variant_pending01.json'
    iron='res://assets/art/tile_resources_v1/small_family02/iron/take01/variant_pending01.json'
    crystal='res://assets/art/tile_resources_v1/small_family02/crystal/take02/variant_pending02.json'
}
$rows=@()
foreach ($mode in @('normal','registered')) {
    foreach ($kind in @('stone','copper','iron','crystal')) {
        $label=$mode+'_'+$kind
        $child=$EvidenceRoot+'/'+$label
        $commandArgs=@('--headless','--path',$projectRoot,'--script','tests/test_mining_family_v3_flow.gd','--',"--family-profile=$FamilyProfile","--family-profile-sha=$FamilySha","--evidence-root=$child")
        if ($mode -eq 'normal') { $commandArgs+="--mineral-kind=$kind" } else { $commandArgs+="--tile-resource-profile=$($definitions[$kind])" }
        $log=Join-Path $evidencePath ($label+'.log')
        & $GodotPath @commandArgs 2>&1 | Tee-Object -LiteralPath $log | Out-Null
        $runExit=$LASTEXITCODE
        $reportPath=Join-Path $evidencePath ($label+'/timeline.json')
        if ($runExit -ne 0 -or -not (Test-Path -LiteralPath $reportPath)) { throw "Lote $label falhou (exit $runExit). Fontes e logs preservados." }
        $report=Get-Content -LiteralPath $reportPath -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($report.failures.Count -ne 0 -or $report.cases.Count -ne 192 -or -not $report.progress_override_restored -or -not $report.teardown.released) { throw "Lote $label não completou os192casos/teardown." }
        $rows+=@{mode=$mode;kind=$kind;exit_code=$runExit;checks=$report.checks;cases=$report.cases.Count;frames=$report.frames.Count;report=$child+'/timeline.json';sha256=(Get-FileHash -LiteralPath $reportPath).Hash.ToLowerInvariant();log_sha256=(Get-FileHash -LiteralPath $log).Hash.ToLowerInvariant()}
        Write-Output "$label : $($report.cases.Count) casos; $($report.checks) checks; 0falhas"
    }
}
$summary=@{schema='mining_v3_logic_matrix01';profile=$FamilyProfile;profile_sha256=$FamilySha;directions=8;tiers=4;rates=@(30,60,144);conditions=@('empty','ore');catalogs=2;materials=4;case_count=1536;runs=$rows;GPU_capture=$false;publication=$false}
$summary | ConvertTo-Json -Depth 12 | Set-Content -LiteralPath (Join-Path $evidencePath 'matrix01.json') -Encoding UTF8
