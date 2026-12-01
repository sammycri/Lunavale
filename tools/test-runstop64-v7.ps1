[CmdletBinding()]
param(
    [string]$GodotPath = $env:GODOT_BIN,
    [string]$EvidenceRoot,
    [switch]$PreflightOnly
)
$ErrorActionPreference = 'Stop'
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

function Invoke-RecordedProcess([string]$Executable, [string[]]$ArgumentTokens, [string]$Prefix) {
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
    $process = New-Object System.Diagnostics.Process
    $process.StartInfo = $info
    $stdout = ''; $stderr = ''; $code = -1
    try {
        if (-not $process.Start()) { throw 'Falha ao iniciar processo de validação.' }
        $outTask = $process.StandardOutput.ReadToEndAsync()
        $errTask = $process.StandardError.ReadToEndAsync()
        $process.WaitForExit()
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
    return @{ ExitCode = $code; Log = $Prefix + '.log'; LogSha256 = (Get-FileHash -LiteralPath ($Prefix + '.log') -Algorithm SHA256).Hash.ToLowerInvariant(); HasDiagnostic = (($stdout + "`n" + $stderr) -match 'SCRIPT ERROR:|ERROR:|FAIL:|WARNING:') }
}

$godot = Resolve-GodotExecutable $GodotPath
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
$worker = Join-Path $projectRoot 'tools/run_runstop64_release_regressions_v7.py'
$workerSha256 = '918ca2f37cdabbd5f7fbda47c5ff0908ba15005153f8995a867bc285d7318ae0'
if (-not (Test-Path -LiteralPath $worker -PathType Leaf) -or (Get-FileHash -LiteralPath $worker -Algorithm SHA256).Hash.ToLowerInvariant() -ne $workerSha256) { throw 'Worker runstop64 v7 sucessor03 ausente ou SHA divergente.' }
# The frozen worker owns the finalized v6 inventory and baseline checks.
# No new inventory/finalization or source mutation belongs in this wrapper.
if (-not $EvidenceRoot) { $EvidenceRoot='res://test-results/runstop64_release80_' + (Get-Date -Format 'yyyyMMdd_HHmmss_ffff') + '_' + $PID }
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
$receiptPath=Join-Path $outer 'wrapper_report.json'
$receipt=@{ Schema='runstop64_test_wrapper07';EvidenceRoot=$EvidenceRoot;WorkerPath=$worker;WorkerSha256=$workerSha256;GodotResolved=$godot;PythonResolved=$pythonExecutable;PreflightOnly=[bool]$PreflightOnly;SourcesBefore=$before;ImportRequested=(-not $PreflightOnly);GodotStarted=$false;ExportRequested=$false;WorkerStarted=$false;Publication=$false;Passed=$false }
try {
    $version=Invoke-RecordedProcess $pythonExecutable ($pythonPrefix+@('-c','import sys; assert sys.version_info >= (3, 10), sys.version; print(sys.version)')) (Join-Path $outer 'python_version')
    $receipt.PythonVersion=$version
    if ($version.ExitCode -ne 0 -or $version.HasDiagnostic) { throw 'Python3.10+ falhou; consultar log.' }
    $preflight=Invoke-RecordedProcess $pythonExecutable ($pythonPrefix+@($worker,'--preflight-only')) (Join-Path $outer 'preflight')
    $receipt.Preflight=$preflight
    if ($preflight.ExitCode -ne 0 -or $preflight.HasDiagnostic) { throw 'Preflight do worker v7 falhou; Godot não foi iniciado.' }
    if ($PreflightOnly) {
        $receipt.Passed=$true
        Write-Host "Preflight80 passou; Godot resolvido, não iniciado. Evidências: $EvidenceRoot"
        return
    }
    $receipt.GodotStarted=$true
    $import=Invoke-RecordedProcess $godot @('--headless','--path',$projectRoot,'--editor','--import') (Join-Path $outer 'import')
    $receipt.Import=$import
    if ($import.ExitCode -ne 0 -or $import.HasDiagnostic) { throw 'Importação falhou ou emitiu diagnóstico; consultar log.' }
    foreach ($path in $before.Keys) { if ((Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant() -ne $before[$path]) { throw 'Fonte protegida mudou durante importação.' } }
    $receipt.WorkerStarted=$true
    $workerResult=Invoke-RecordedProcess $pythonExecutable ($pythonPrefix+@($worker,'--godot',$godot,'--output',($EvidenceRoot.TrimEnd('/')+'/suites'))) (Join-Path $outer 'worker')
    $receipt.Worker=$workerResult
    if ($workerResult.ExitCode -ne 0 -or $workerResult.HasDiagnostic) { throw 'Regressões80 v7 falharam ou emitiram diagnóstico; consultar log.' }
    $suiteReportPath=Join-Path $outer 'suites/report01.json'
    if (-not (Test-Path -LiteralPath $suiteReportPath -PathType Leaf)) { throw 'Worker não produziu seu relatório80.' }
    $suiteReport=Get-Content -LiteralPath $suiteReportPath -Raw | ConvertFrom-Json
    if ($suiteReport.schema -ne 'runstop64_release80_regressions07' -or $suiteReport.passed -ne $true -or $suiteReport.suites_expected -ne 80 -or $suiteReport.suites_executed -ne 80 -or @($suiteReport.failures).Count -ne 0) { throw 'Relatório do worker não certifica80 suítes sem falhas.' }
    $receipt.WorkerReport=@{Path=$suiteReportPath;Sha256=(Get-FileHash -LiteralPath $suiteReportPath -Algorithm SHA256).Hash.ToLowerInvariant();Suites=80}
    $receipt.Passed=$true
    Write-Host "Importação e80 suítes v7 passaram. Evidências: $EvidenceRoot"
} catch {
    $receipt.Passed=$false;$receipt.Error=$_.Exception.Message
    throw
} finally {
    $after=@{}
    foreach ($path in $before.Keys) { $after[$path]=if(Test-Path -LiteralPath $path -PathType Leaf){(Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant()}else{$null} }
    $receipt.SourcesAfter=$after
    $changed=@($before.Keys | Where-Object { $before[$_] -ne $after[$_] })
    $receipt.SourcesStable=($changed.Count -eq 0)
    if ($changed.Count -ne 0) { $receipt.Passed=$false;$receipt.ChangedSources=$changed }
    $receipt | ConvertTo-Json -Depth 12 | Set-Content -LiteralPath $receiptPath -Encoding utf8
    if ($changed.Count -ne 0) { throw 'Fontes protegidas mudaram durante validação; recibo preservado.' }
}
