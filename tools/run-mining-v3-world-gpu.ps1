[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][string]$GodotPath,
    [Parameter(Mandatory=$true)][string]$FamilyProfile,
    [Parameter(Mandatory=$true)][ValidatePattern('^[a-f0-9]{64}$')][string]$FamilySha,
    [Parameter(Mandatory=$true)][string]$EvidenceRoot,
    [switch]$ResumeCompleted
)
$ErrorActionPreference='Stop'
$projectRoot=Split-Path -Parent $PSScriptRoot
if (-not $EvidenceRoot.StartsWith('res://test-results/') -or $EvidenceRoot.Contains('..') -or $EvidenceRoot.Contains('\')) { throw 'Use uma pasta nova em test-results.' }
$rootPath=Join-Path $projectRoot $EvidenceRoot.Substring(6)
if (Test-Path -LiteralPath $rootPath) { throw 'Manifesto/logs precisam de pasta nova.' }
$null=New-Item -ItemType Directory -Path $rootPath
$jobs=@(
    @{id='rate_stone';tier='lunar';rates='30,144';conditions='empty,ore';kind='stone';mode='normal';cases=32;frames=4096},
    @{id='registered_stone';tier='copper';rates='60';conditions='empty,ore';kind='stone';mode='registered';cases=16;frames=1408},
    @{id='normal_copper';tier='copper';rates='60';conditions='ore,ore_minus4';kind='copper';mode='normal';cases=10;frames=880},
    @{id='registered_copper';tier='copper';rates='60';conditions='ore,ore_plus8';kind='copper';mode='registered';cases=10;frames=880},
    @{id='normal_iron';tier='iron';rates='60';conditions='ore,ore_minus4';kind='iron';mode='normal';cases=10;frames=880},
    @{id='registered_iron';tier='iron';rates='60';conditions='ore,ore_plus8';kind='iron';mode='registered';cases=10;frames=880},
    @{id='normal_crystal';tier='lunar';rates='60';conditions='ore,ore_minus4';kind='crystal';mode='normal';cases=10;frames=880},
    @{id='registered_crystal';tier='lunar';rates='60';conditions='ore,ore_plus8';kind='crystal';mode='registered';cases=10;frames=880}
)
$variants=@{stone='res://assets/art/tile_resources_v1/pilot_stone01/variant_pending01.json';copper='res://assets/art/tile_resources_v1/small_family02/copper/take01/variant_pending01.json';iron='res://assets/art/tile_resources_v1/small_family02/iron/take01/variant_pending01.json';crystal='res://assets/art/tile_resources_v1/small_family02/crystal/take02/variant_pending02.json'}
$results=@()
foreach ($job in $jobs) {
    $child='res://test-results/mining_v3_M3_'+$job.id+'_GPU01'
    $childPath=Join-Path $projectRoot $child.Substring(6)
    $reportPath=Join-Path $childPath 'timeline.json'
    $existing=Test-Path -LiteralPath $childPath
    if ($existing -and -not $ResumeCompleted) { throw "Preserve lote $($job.id); retome explicitamente ou use sucessor." }
    if (-not $existing) {
        $commandArgs=@('--path',$projectRoot,'--script','tests/test_mining_family_v3_flow.gd','--',"--family-profile=$FamilyProfile","--family-profile-sha=$FamilySha","--evidence-root=$child","--tiers=$($job.tier)","--rates=$($job.rates)","--conditions=$($job.conditions)",'--capture')
        if ($job.mode -eq 'normal') { $commandArgs+="--mineral-kind=$($job.kind)" } else { $commandArgs+="--tile-resource-profile=$($variants[$job.kind])" }
        & $GodotPath @commandArgs 2>&1 | Tee-Object -LiteralPath (Join-Path $rootPath ($job.id+'.log')) | Out-Null
        if ($LASTEXITCODE -ne 0) { throw "Captura $($job.id) falhou; preservar tentativa e interromper sem aceite." }
    }
    if (-not (Test-Path -LiteralPath $reportPath)) { throw "Lote $($job.id) sem relatório completo." }
    $r=Get-Content -LiteralPath $reportPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $flowPin=$r.sources_before.PSObject.Properties['res://tests/test_mining_family_v3_flow.gd'].Value
    if ($r.profile_sha256 -ne $FamilySha -or $flowPin -ne '3cdc683810ff8634a2aa6dacd857abaf0b14a401d18c886a2ca326c8937eda94' -or -not $r.capture -or $r.failures.Count -ne 0 -or $r.cases.Count -ne $job.cases -or $r.frames.Count -ne $job.frames -or $r.sticky_focus_lost -or -not $r.teardown.released -or -not $r.progress_override_restored) { throw "Lote $($job.id) não satisfaz contrato fechado; não retomar como aceito." }
    if (($r.sources_before | ConvertTo-Json -Depth 12 -Compress) -cne ($r.sources_after | ConvertTo-Json -Depth 12 -Compress)) { throw "Fontes mudaram em $($job.id)." }
    $results+=@{id=$job.id;mode=$job.mode;kind=$job.kind;tier=$job.tier;rates=$job.rates;conditions=$job.conditions;cases=$r.cases.Count;frames=$r.frames.Count;checks=$r.checks;report=$child+'/timeline.json';sha256=(Get-FileHash -LiteralPath $reportPath).Hash.ToLowerInvariant();resumed_completed=$existing}
    Write-Output "$($job.id) : $($r.cases.Count) casos / $($r.frames.Count) PNG / 0falhas"
}
@{schema='mining_v3_world_GPU_manifest01';profile=$FamilyProfile;profile_sha256=$FamilySha;cases=108;frames=10784;runs=$results;independent_visual_approval=$false;publication=$false} | ConvertTo-Json -Depth 12 | Set-Content -LiteralPath (Join-Path $rootPath 'manifest01.json') -Encoding UTF8
