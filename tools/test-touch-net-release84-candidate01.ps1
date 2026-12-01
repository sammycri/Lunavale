# Proposed 84-suite wrapper for the candidate touch adapter with active rod and net03.
[CmdletBinding()]
param(
    [string]$GodotPath = $env:GODOT_BIN,
    [string]$EvidenceRoot,
    [switch]$PreflightOnly,
    [double]$TimeoutPerSuiteSeconds = 600
)
$ErrorActionPreference = 'Stop'
if ([double]::IsNaN($TimeoutPerSuiteSeconds) -or [double]::IsInfinity($TimeoutPerSuiteSeconds) -or $TimeoutPerSuiteSeconds -le 0) { throw 'Timeout por suíte deve ser finito e positivo.' }
$projectRoot = Split-Path -Parent $PSScriptRoot
if (-not (Test-Path -LiteralPath (Join-Path $projectRoot 'project.godot') -PathType Leaf)) { throw 'project.godot ausente.' }

function Resolve-GodotExecutable([string]$ExplicitPath) {
    if ($ExplicitPath) {
        if (Test-Path -LiteralPath $ExplicitPath -PathType Leaf) { return (Resolve-Path -LiteralPath $ExplicitPath).Path }
        $resolvedCommand = Get-Command $ExplicitPath -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($resolvedCommand) { return $resolvedCommand.Source }
        throw 'GodotPath/GODOT_BIN não resolve um executável.'
    }
    foreach ($name in @('godot','godot4','godot.exe','godot4.exe','Godot')) {
        $resolvedCommand = Get-Command $name -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($resolvedCommand) { return $resolvedCommand.Source }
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
    throw 'Godot4.7.2 necessário no PATH ou -GodotPath/GODOT_BIN.'
}

function Invoke-RecordedProcess([string]$Executable, [string[]]$ArgumentTokens, [string]$Prefix, [int]$MaximumSeconds = 600) {
    foreach ($token in $ArgumentTokens) {
        if ($token.Contains('"') -or $token.EndsWith('\')) { throw 'Token nativo fora do contrato do wrapper.' }
    }
    $info = New-Object System.Diagnostics.ProcessStartInfo
    $info.FileName = $Executable
    $info.Arguments = (($ArgumentTokens | ForEach-Object { '"' + $_ + '"' }) -join ' ')
    $info.WorkingDirectory = $projectRoot
    $info.UseShellExecute = $false
    $info.CreateNoWindow = $true
    $info.WindowStyle = [System.Diagnostics.ProcessWindowStyle]::Hidden
    $info.RedirectStandardOutput = $true
    $info.RedirectStandardError = $true
    $info.StandardOutputEncoding = New-Object System.Text.UTF8Encoding($false)
    $info.StandardErrorEncoding = New-Object System.Text.UTF8Encoding($false)
    $process = New-Object System.Diagnostics.Process
    $process.StartInfo = $info
    $stdout = ''; $stderr = ''; $code = -1; $timedOut = $false
    try {
        if (-not $process.Start()) { throw 'Falha ao iniciar processo de validação.' }
        $outTask = $process.StandardOutput.ReadToEndAsync()
        $errTask = $process.StandardError.ReadToEndAsync()
        if ($MaximumSeconds -le 0) {
            # Worker bounds every native suite itself and owns FixedReports restoration.
            # Do not kill the transaction owner with an outer timer.
            $process.WaitForExit()
        } elseif (-not $process.WaitForExit($MaximumSeconds * 1000)) {
            $timedOut = $true
            $process.Kill(); $process.WaitForExit()
        }
        $stdout = $outTask.Result; $stderr = $errTask.Result; $code = $process.ExitCode
    } catch {
        $stderr += "`n" + $_.Exception.Message
    } finally {
        $encoding = New-Object System.Text.UTF8Encoding($false)
        [System.IO.File]::WriteAllText($Prefix + '.stdout.log', $stdout, $encoding)
        [System.IO.File]::WriteAllText($Prefix + '.stderr.log', $stderr, $encoding)
        [System.IO.File]::WriteAllText($Prefix + '.log', "STDOUT`n" + $stdout + "`nSTDERR`n" + $stderr, $encoding)
        $process.Dispose()
    }
    return @{ TimedOut = $timedOut; MaximumSeconds = $MaximumSeconds; ExitCode = $code; Log = $Prefix + '.log'; LogSha256 = (Get-FileHash -LiteralPath ($Prefix + '.log') -Algorithm SHA256).Hash.ToLowerInvariant(); HasDiagnostic = (($stdout + "`n" + $stderr) -match 'SCRIPT ERROR:|ERROR:|FAIL:|WARNING:') }
}

$pythonExecutable = $null
if ($env:PYTHON_BIN) {
    if (Test-Path -LiteralPath $env:PYTHON_BIN -PathType Leaf) { $pythonExecutable = (Resolve-Path -LiteralPath $env:PYTHON_BIN).Path }
    else {
        $pythonCommand = Get-Command $env:PYTHON_BIN -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($pythonCommand) { $pythonExecutable = $pythonCommand.Source }
    }
} else {
    foreach ($name in @('python','python3','py')) {
        $pythonCommand = Get-Command $name -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($pythonCommand) { $pythonExecutable = $pythonCommand.Source; break }
    }
}
if (-not $pythonExecutable) { throw 'Python3.10+ necessário no PATH ou PYTHON_BIN.' }
$pythonPrefix = @()
if ([System.IO.Path]::GetFileNameWithoutExtension($pythonExecutable) -eq 'py') { $pythonPrefix = @('-3') }
$worker = Join-Path $projectRoot 'docs/evidence/e1_touch_emulation_order_20261112/run_legacy84_touch_candidate01.py'
$workerSha256 = '90e8c87f3ee6d16616218688774698b87bc073508db743f8241182c7634b7b47'
if (-not (Test-Path -LiteralPath $worker -PathType Leaf) -or (Get-FileHash -LiteralPath $worker -Algorithm SHA256).Hash.ToLowerInvariant() -ne $workerSha256) { throw 'Worker da vara e da rede ausente ou SHA divergente.' }
# The frozen worker owns the finalized v6 inventory and baseline checks.
# No new inventory/finalization or source mutation belongs in this wrapper.
if (-not $EvidenceRoot) { $EvidenceRoot='res://test-results/touch_net03_release84_' + (Get-Date -Format 'yyyyMMdd_HHmmss_ffff') + '_' + $PID }
if (-not $EvidenceRoot.StartsWith('res://test-results/') -or $EvidenceRoot.Contains('..') -or $EvidenceRoot.Contains('\') -or $EvidenceRoot.Contains('"')) { throw 'EvidenceRoot deve ser um diretório novo res://test-results/<nome>.' }
$outer = [System.IO.Path]::GetFullPath((Join-Path $projectRoot $EvidenceRoot.Substring(6)))
$resultsBase = [System.IO.Path]::GetFullPath((Join-Path $projectRoot 'test-results'))
$boundedPrefix=$resultsBase.TrimEnd([System.IO.Path]::DirectorySeparatorChar)+[System.IO.Path]::DirectorySeparatorChar
if (-not $outer.StartsWith($boundedPrefix,[System.StringComparison]::OrdinalIgnoreCase) -or (Test-Path -LiteralPath $outer)) { throw 'Diretório de evidência precisa ser novo e estritamente dentro de test-results.' }
[System.IO.Directory]::CreateDirectory($outer) | Out-Null
$ignore=Join-Path $resultsBase '.gdignore'
if (-not (Test-Path -LiteralPath $ignore)) { $marker=[System.IO.File]::Open($ignore,[System.IO.FileMode]::CreateNew);$marker.Dispose() }
$before=@{}
foreach ($path in @((Join-Path $projectRoot 'project.godot'),$PSCommandPath,$worker,(Join-Path $projectRoot 'tools/test-save5-v6.ps1'),(Join-Path $projectRoot 'tools/run_save5_release_regressions_v6.py'),(Join-Path $projectRoot 'tools/run_mining_release_regressions.py'),(Join-Path $projectRoot 'tools/test.ps1'),(Join-Path $projectRoot 'tools/fixtures/test_manifest70_v1.ps1.txt'),(Join-Path $projectRoot 'docs/evidence/e1_save5_20261029/runner_source02/output_inventory06_final01.json'))) { $before[$path]=(Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant() }
# Guard the same project code family across import and worker execution.
foreach ($file in (Get-ChildItem -LiteralPath $projectRoot -Recurse -File -Filter '*.gd')) { $before[$file.FullName]=(Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash.ToLowerInvariant() }
foreach ($relative in @('tools/run_runstop64_release_regressions_v7.py','tools/test-runstop64-v7.ps1','tools/run_seed8_release_regressions_v8.py','tools/test-seed8-v8.ps1','docs/evidence/e1_watering_publication_20261030/normal_validation01/seed_loader/source_freeze01.json','docs/evidence/e1_watering_publication_20261030/normal_validation01/seed_normal/source_freeze02.json','docs/evidence/e1_watering_publication_20261030/normal_validation01/water_loader/source_freeze01.json','docs/evidence/e1_watering_publication_20261030/normal_validation01/water_normal/source_freeze01.json','docs/evidence/e1_watering_publication_20261030/final_normal_review01/review01.json')) { $path=Join-Path $projectRoot $relative; $before[$path]=(Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant() }
$pointerPath=Join-Path $projectRoot 'assets/art/body_actions_v1/publication.json'
$pointer=Get-Content -LiteralPath $pointerPath -Raw -Encoding UTF8 | ConvertFrom-Json
$profilePath=Join-Path $projectRoot $pointer.profile_path.Substring(6)
$profile=Get-Content -LiteralPath $profilePath -Raw -Encoding UTF8 | ConvertFrom-Json
foreach ($path in @($pointerPath,$profilePath)) { $before[$path]=(Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant() }
foreach ($binding in $profile.source_hashes.PSObject.Properties) { $path=Join-Path $projectRoot $binding.Name.Substring(6); $before[$path]=(Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant() }
# Protect the complete installedWater32 data and93sourcePNGs across import too.
$waterPointerPath=Join-Path $projectRoot 'assets/art/rigid_actions_v1/watering/publication.json'
$waterPointer=Get-Content -LiteralPath $waterPointerPath -Raw -Encoding UTF8 | ConvertFrom-Json
$waterProfilePath=Join-Path $projectRoot $waterPointer.profile_path.Substring(6)
$waterProfile=Get-Content -LiteralPath $waterProfilePath -Raw -Encoding UTF8 | ConvertFrom-Json
foreach ($path in @($waterPointerPath,$waterProfilePath)) { $before[$path]=(Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant() }
foreach ($binding in $waterProfile.source_hashes.PSObject.Properties) { $path=Join-Path $projectRoot $binding.Name.Substring(6); $before[$path]=(Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant() }
$rodPointerPath=Join-Path $projectRoot 'assets/art/rod_actions_v1/publication.json'
$rodPointerSha='c29b80a90ae559dc29dd72c61dd12022d85c98ba4f3a3dd304e36a8edcf8dad7'
if (-not (Test-Path -LiteralPath $rodPointerPath -PathType Leaf) -or (Get-FileHash -LiteralPath $rodPointerPath -Algorithm SHA256).Hash.ToLowerInvariant() -ne $rodPointerSha) {
    throw 'O ponteiro ativo da família completa da vara está ausente ou diverge da versão ensaiada.'
}
$before[$rodPointerPath]=$rodPointerSha
$rodProfilePath=Join-Path $projectRoot 'assets/art/rod_actions_v1/profile_candidate02.json'
$rodProfile=Get-Content -LiteralPath $rodProfilePath -Raw -Encoding UTF8 | ConvertFrom-Json
$before[$rodProfilePath]=(Get-FileHash -LiteralPath $rodProfilePath -Algorithm SHA256).Hash.ToLowerInvariant()
foreach ($binding in $rodProfile.source_hashes.PSObject.Properties) {
    $path=Join-Path $projectRoot $binding.Name.Substring(6)
    $before[$path]=(Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant()
}
$netPointerPath=Join-Path $projectRoot 'assets/art/net_actions_v1/publication.json'
$netPointerSha='3723cd9f4c0697f8de064d37dbae8388a1c3bcc8665ca6007ef42b61f30c27de'
if (-not (Test-Path -LiteralPath $netPointerPath -PathType Leaf) -or (Get-FileHash -LiteralPath $netPointerPath -Algorithm SHA256).Hash.ToLowerInvariant() -ne $netPointerSha) {
    throw 'O ponteiro ativo da família completa da rede está ausente ou diverge da versão ensaiada.'
}
$before[$netPointerPath]=$netPointerSha
$netProfilePath=Join-Path $projectRoot 'assets/art/net_actions_v1/vertical_retake_candidate03.json'
$netProfileSha='83346402e89e99ff44a8727c203a8f1642df38b3c145390e3efbf5990cd619a6'
if ((Get-FileHash -LiteralPath $netProfilePath -Algorithm SHA256).Hash.ToLowerInvariant() -ne $netProfileSha) { throw 'Perfil assinado da rede diverge da versão ensaiada.' }
$netProfile=Get-Content -LiteralPath $netProfilePath -Raw -Encoding UTF8 | ConvertFrom-Json
$before[$netProfilePath]=$netProfileSha
foreach ($binding in $netProfile.source_authority.PSObject.Properties) {
    $path=Join-Path $projectRoot $binding.Name.Substring(6)
    $before[$path]=(Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant()
}
$netEvidence=Join-Path $projectRoot 'docs/evidence/e1_net_retake_release_20261112'
$netSourcesPath=Join-Path $netEvidence 'regression_sources03.json'
$netSources=Get-Content -LiteralPath $netSourcesPath -Raw -Encoding UTF8 | ConvertFrom-Json
$before[$netSourcesPath]=(Get-FileHash -LiteralPath $netSourcesPath -Algorithm SHA256).Hash.ToLowerInvariant()
foreach ($binding in $netSources.suites.PSObject.Properties) {
    $path=Join-Path $projectRoot $binding.Value.source.Substring(6)
    if ((Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant() -ne $binding.Value.source_sha256) { throw 'Sucessor da rede ausente ou com SHA divergente.' }
}
for ($i=1; $i -le 4; $i++) {
    $freeze=Join-Path (Join-Path $projectRoot 'docs/evidence/e1_net_normal_support_20261112') ('net_regression84_freeze_{0:00}.json' -f $i)
    $before[$freeze]=(Get-FileHash -LiteralPath $freeze -Algorithm SHA256).Hash.ToLowerInvariant()
}
$touchEvidence=Join-Path $projectRoot 'docs/evidence/e1_touch_emulation_order_20261112'
foreach ($artifact in @('touch_regression84_freeze_02.json','touch_regression84_freeze_04.json','test_seed_family8_normal_water02_touch84_bridge01.gd.txt','test_watering_family32_normal01_touch84_bridge01.gd.txt','touch_controls_candidate01.gd.txt')) {
    $path=Join-Path $touchEvidence $artifact
    $before[$path]=(Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant()
}
$historicWrapper=Join-Path $projectRoot 'tools/test-rod-net-release-v12.ps1'
$before[$historicWrapper]=(Get-FileHash -LiteralPath $historicWrapper -Algorithm SHA256).Hash.ToLowerInvariant()
$receiptPath=Join-Path $outer 'wrapper_report.json'
$receipt=@{ Schema='touch_net_test_wrapper_candidate01';EvidenceRoot=$EvidenceRoot;WorkerPath=$worker;WorkerSha256=$workerSha256;GodotResolved=$null;PythonResolved=$pythonExecutable;PreflightOnly=[bool]$PreflightOnly;NativeSuiteTimeoutSeconds=$TimeoutPerSuiteSeconds;OuterWorkerKillTimer=$false;SourcesBefore=$before;ImportRequested=(-not $PreflightOnly);GodotStarted=$false;ExportRequested=$false;WorkerStarted=$false;PublicationChanged=$false;InstalledReleaseVerified=$false;Passed=$false }
try {
    $version=Invoke-RecordedProcess $pythonExecutable ($pythonPrefix+@('-c','import sys; assert sys.version_info >= (3, 10), sys.version; print(sys.version)')) (Join-Path $outer 'python_version')
    $receipt.PythonVersion=$version
    if ($version.TimedOut -or $version.ExitCode -ne 0 -or $version.HasDiagnostic) { throw 'Python3.10+ falhou; consultar log.' }
    $preflight=Invoke-RecordedProcess $pythonExecutable ($pythonPrefix+@($worker,'--preflight-only')) (Join-Path $outer 'preflight')
    $receipt.Preflight=$preflight
    if ($preflight.TimedOut -or $preflight.ExitCode -ne 0 -or $preflight.HasDiagnostic) { throw 'Preflight da vara e da rede falhou. Godot não foi iniciado.' }
    $active=Get-Content -LiteralPath (Join-Path $outer 'preflight.stdout.log') -Raw -Encoding UTF8 | ConvertFrom-Json
    $expectedMain='514a4e2232c2d0bc92e024335f5ca946041a9351a65412033be43b7255e1befa'
    if ($active.preflight -ne $true -or $active.engine_started -ne $false -or
        $active.touch_candidate_sha256 -cne '4b791647913919c06180e8ec6495218511f190fc2506b6aedf0d3d22dc3d6d7c' -or $active.touch_active_sha256 -cne $active.touch_candidate_sha256 -or
        (@($active.touch_bridge_positions) -join ',') -ne '81,83' -or
        $active.rod_pointer_present -ne $true -or $active.net_pointer_present -ne $true -or $active.candidate_net_pointer_active -ne $true -or
        $active.Main_sha256 -cne $expectedMain -or $active.inherited_suites -ne 84 -or $active.selected_suites -ne 84 -or
        @($active.behavior_successors.PSObject.Properties).Count -ne 5 -or
        $active.freeze_only_successors -ne 4 -or $active.fixed_report_targets -ne 31) {
        throw 'O preflight exige Main e os dois seletores ativos, 84 suítes e 31 saídas protegidas.'
    }
    $receipt.InstalledReleaseVerified=$true
    $receipt.PreflightResult=$active
    if ($PreflightOnly) {
        $receipt.Passed=$true
        Write-Host "Preflight84 passou com Main, vara e rede ativos. Evidências: $EvidenceRoot"
        return
    }
    $godot = Resolve-GodotExecutable $GodotPath
    $receipt.GodotResolved=$godot
    $receipt.GodotStarted=$true
    $import=Invoke-RecordedProcess $godot @('--headless','--path',$projectRoot,'--editor','--import') (Join-Path $outer 'import')
    $receipt.Import=$import
    if ($import.TimedOut -or $import.ExitCode -ne 0 -or $import.HasDiagnostic) { throw 'Importação falhou ou emitiu diagnóstico; consultar log.' }
    foreach ($path in $before.Keys) { if ((Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant() -ne $before[$path]) { throw 'Fonte protegida mudou durante importação.' } }
    $receipt.WorkerStarted=$true
    $workerResult=Invoke-RecordedProcess $pythonExecutable ($pythonPrefix+@($worker,'--godot',$godot,'--output',($EvidenceRoot.TrimEnd('/')+'/suites'),'--timeout',$TimeoutPerSuiteSeconds.ToString([System.Globalization.CultureInfo]::InvariantCulture))) (Join-Path $outer 'worker') 0
    $receipt.Worker=$workerResult
    if ($workerResult.ExitCode -ne 0 -or $workerResult.HasDiagnostic) { throw 'A bateria da vara e da rede falhou ou emitiu diagnóstico. Consulte o log.' }
    $suiteReportPath=Join-Path $outer 'suites/report01.json'
    if (-not (Test-Path -LiteralPath $suiteReportPath -PathType Leaf)) { throw 'Worker não produziu seu relatório84.' }
    $suiteReport=Get-Content -LiteralPath $suiteReportPath -Raw | ConvertFrom-Json
    if ($suiteReport.schema -ne 'lv_touch_release_legacy84_candidate01' -or $suiteReport.touch_candidate_sha256 -cne '4b791647913919c06180e8ec6495218511f190fc2506b6aedf0d3d22dc3d6d7c' -or (@($suiteReport.touch_bridge_positions) -join ',') -ne '81,83' -or $suiteReport.passed -ne $true -or $suiteReport.scope -ne 'exact84' -or $suiteReport.suites_expected -ne 84 -or $suiteReport.suites_executed -ne 84 -or $suiteReport.Main_sha256 -cne $expectedMain -or @($suiteReport.exact_execution_plan).Count -ne 84 -or @($suiteReport.fixed_reports_before.PSObject.Properties).Count -ne 31 -or @($suiteReport.failures).Count -ne 0) { throw 'Relatório do worker não certifica84 suítes sem falhas.' }
    $receipt.WorkerReport=@{Path=$suiteReportPath;Sha256=(Get-FileHash -LiteralPath $suiteReportPath -Algorithm SHA256).Hash.ToLowerInvariant();Suites=84}
    $receipt.Passed=$true
    Write-Host "Importação e as 84 suítes passaram. Evidências: $EvidenceRoot"
} catch {
    $receipt.Passed=$false;$receipt.Error=$_.Exception.Message
    throw
} finally {
    $after=@{}
    $allProtectedPaths=@(@($before.Keys)+@(Get-ChildItem -LiteralPath $projectRoot -Recurse -File -Filter '*.gd' | Select-Object -ExpandProperty FullName) | Sort-Object -Unique)
    foreach ($path in $allProtectedPaths) { $after[$path]=if(Test-Path -LiteralPath $path -PathType Leaf){(Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant()}else{$null} }
    $receipt.SourcesAfter=$after
    $changed=@($allProtectedPaths | Where-Object { $before[$_] -ne $after[$_] })
    $receipt.SourcesStable=($changed.Count -eq 0)
    if ($changed.Count -ne 0) { $receipt.Passed=$false;$receipt.ChangedSources=$changed }
    $receipt | ConvertTo-Json -Depth 12 | Set-Content -LiteralPath $receiptPath -Encoding utf8
    if ($changed.Count -ne 0) { throw 'Fontes protegidas mudaram durante validação; recibo preservado.' }
}
