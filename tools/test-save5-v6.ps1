[CmdletBinding()]
param(
    [string]$GodotPath = $env:GODOT_BIN,
    [string]$EvidenceRoot,
    [Parameter(Mandatory = $true)][string]$InventoryReference,
    [Parameter(Mandatory = $true)][string]$InventorySha256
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
$worker = Join-Path $projectRoot 'tools/run_save5_release_regressions_v6.py'
if (-not $InventoryReference.StartsWith('res://docs/evidence/e1_save5_20261029/runner_source02/') -or $InventoryReference.Contains('..') -or $InventoryReference.Contains('\') -or $InventoryReference.Contains('"') -or -not $InventoryReference.EndsWith('.json')) { throw 'Use inventário06 finalizado em runner_source02, com caminho res:// explícito.' }
if ($InventorySha256 -notmatch '^[a-f0-9]{64}$') { throw 'InventorySha256 deve ser SHA256 minúsculo explícito.' }
$inventoryPath = Join-Path $projectRoot $InventoryReference.Substring(6)
if (-not (Test-Path -LiteralPath $inventoryPath -PathType Leaf) -or (Get-FileHash -LiteralPath $inventoryPath -Algorithm SHA256).Hash.ToLowerInvariant() -ne $InventorySha256) { throw 'Inventário finalizado ausente ou SHA divergente.' }
$inventory = Get-Content -LiteralPath $inventoryPath -Raw | ConvertFrom-Json
if ($inventory.schema -ne 'save5_release80_output_inventory06' -or $inventory.state -ne 'finalized_source_pins') { throw 'Inventário pendente não pode iniciar importação/testes; finalize explicitamente as fontes estáveis.' }
foreach ($reference in @('res://tools/run_save5_release_regressions_v6.py','res://tools/test-save5-v6.ps1')) {
    $path = Join-Path $projectRoot $reference.Substring(6)
    $pin = $inventory.finalization.runner_sources.PSObject.Properties[$reference].Value
    if (-not $pin -or (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant() -ne $pin) { throw 'Novo runner mudou depois do freeze explícito.' }
}
if (-not $EvidenceRoot) { $EvidenceRoot='res://test-results/save5_release80_' + (Get-Date -Format 'yyyyMMdd_HHmmss_ffff') + '_' + $PID }
if (-not $EvidenceRoot.StartsWith('res://test-results/') -or $EvidenceRoot.Contains('..') -or $EvidenceRoot.Contains('\') -or $EvidenceRoot.Contains('"')) { throw 'EvidenceRoot deve ser um diretório novo res://test-results/<nome>.' }
$outer = [System.IO.Path]::GetFullPath((Join-Path $projectRoot $EvidenceRoot.Substring(6)))
$resultsBase = [System.IO.Path]::GetFullPath((Join-Path $projectRoot 'test-results'))
$boundedPrefix=$resultsBase.TrimEnd([System.IO.Path]::DirectorySeparatorChar)+[System.IO.Path]::DirectorySeparatorChar
if (-not $outer.StartsWith($boundedPrefix,[System.StringComparison]::OrdinalIgnoreCase) -or (Test-Path -LiteralPath $outer)) { throw 'Diretório de evidência precisa ser novo e estritamente dentro de test-results.' }
[System.IO.Directory]::CreateDirectory($outer) | Out-Null
$ignore=Join-Path $resultsBase '.gdignore'
if (-not (Test-Path -LiteralPath $ignore)) { $marker=[System.IO.File]::Open($ignore,[System.IO.FileMode]::CreateNew);$marker.Dispose() }
$before=@{}
foreach ($path in @((Join-Path $projectRoot 'project.godot'),$PSCommandPath,$worker,$inventoryPath,(Join-Path $projectRoot 'tools/run_mining_release_regressions.py'),(Join-Path $projectRoot 'tools/test.ps1'),(Join-Path $projectRoot 'tools/fixtures/test_manifest70_v1.ps1.txt'))) { $before[$path]=(Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant() }
$receiptPath=Join-Path $outer 'wrapper_report.json'
$receipt=@{ Schema='save5_opt_in_test_wrapper06';EvidenceRoot=$EvidenceRoot;InventoryReference=$InventoryReference;InventorySha256=$InventorySha256;SourcesBefore=$before;ImportRequested=$true;ExportRequested=$false;WorkerStarted=$false;NormalRunnerReplaced=$false;Publication=$false;Passed=$false }
try {
    $version=Invoke-RecordedProcess $pythonExecutable ($pythonPrefix+@('-c','import sys; assert sys.version_info >= (3, 10), sys.version; print(sys.version)')) (Join-Path $outer 'python_version')
    $receipt.PythonVersion=$version
    if ($version.ExitCode -ne 0 -or $version.HasDiagnostic) { throw 'Python3.10+ falhou; consultar log.' }
    $preflight=Invoke-RecordedProcess $pythonExecutable ($pythonPrefix+@($worker,'--preflight-only','--inventory',$InventoryReference,'--inventory-sha',$InventorySha256)) (Join-Path $outer 'preflight')
    $receipt.Preflight=$preflight
    if ($preflight.ExitCode -ne 0 -or $preflight.HasDiagnostic) { throw 'Preflight de inventário/fontes falhou; Godot não foi iniciado.' }
    $import=Invoke-RecordedProcess $godot @('--headless','--path',$projectRoot,'--editor','--import') (Join-Path $outer 'import')
    $receipt.Import=$import
    if ($import.ExitCode -ne 0 -or $import.HasDiagnostic) { throw 'Importação falhou ou emitiu diagnóstico; consultar log.' }
    foreach ($path in $before.Keys) { if ((Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant() -ne $before[$path]) { throw 'Fonte protegida mudou durante importação.' } }
    $receipt.WorkerStarted=$true
    $workerResult=Invoke-RecordedProcess $pythonExecutable ($pythonPrefix+@($worker,'--godot',$godot,'--output',($EvidenceRoot.TrimEnd('/')+'/suites'),'--inventory',$InventoryReference,'--inventory-sha',$InventorySha256)) (Join-Path $outer 'worker')
    $receipt.Worker=$workerResult
    if ($workerResult.ExitCode -ne 0 -or $workerResult.HasDiagnostic) { throw 'Regressões80 falharam ou emitiram diagnóstico; consultar log.' }
    $receipt.Passed=$true
    Write-Host "Importação e80 suítes passaram no sucessor opt-in. Evidências: $EvidenceRoot"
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
