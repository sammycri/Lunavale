[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [ValidateSet('All', 'Windows Desktop', 'Linux', 'Web', 'macOS', 'Android', 'iOS')]
    [string]$Preset = 'All',
    [string]$GodotPath = $env:GODOT_BIN,
    [string]$OutputDirectory = 'builds/e6',
    [switch]$SkipImport,
    [switch]$DebugBuild
)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
foreach ($requiredFile in @('project.godot', 'export_presets.cfg')) {
    if (-not (Test-Path -LiteralPath (Join-Path $projectRoot $requiredFile))) {
        throw "$requiredFile não encontrado em $projectRoot. Preserve tools/ dentro do projeto."
    }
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
$destinationRoot = if ([IO.Path]::IsPathRooted($OutputDirectory)) {
    [IO.Path]::GetFullPath($OutputDirectory)
} else {
    [IO.Path]::GetFullPath((Join-Path $projectRoot $OutputDirectory))
}
New-Item -ItemType Directory -Path (Join-Path $projectRoot 'builds') -Force | Out-Null
New-Item -ItemType File -Path (Join-Path $projectRoot 'builds/.gdignore') -Force | Out-Null
$exports = [ordered]@{
    'Windows Desktop' = 'windows/Lunavale.exe'
    'Linux' = 'linux/Lunavale.x86_64'
    'Web' = 'web/index.html'
    'macOS' = 'macos/Lunavale.zip'
    'Android' = 'android/Lunavale.apk'
    'iOS' = 'ios/Lunavale.zip'
}
$selectedPresets = if ($Preset -eq 'All') { @('Windows Desktop', 'Linux', 'Web', 'macOS') } else { @($Preset) }
$exportMode = if ($DebugBuild) { '--export-debug' } else { '--export-release' }
Write-Host "Godot: $godot"
if (-not $SkipImport -and $PSCmdlet.ShouldProcess($projectRoot, 'Importar recursos com Godot')) {
    & $godot --headless --path $projectRoot --editor --import
    if ($LASTEXITCODE -ne 0) { throw "Importação falhou com código $LASTEXITCODE; exportação interrompida." }
}
foreach ($name in $selectedPresets) {
    $outputPath = Join-Path $destinationRoot $exports[$name]
    if ($PSCmdlet.ShouldProcess($outputPath, "Exportar $name ($exportMode)")) {
        New-Item -ItemType Directory -Path (Split-Path -Parent $outputPath) -Force | Out-Null
        & $godot --headless --path $projectRoot $exportMode $name $outputPath
        if ($LASTEXITCODE -ne 0) { throw "Exportação $name falhou com código $LASTEXITCODE." }
        $artifact = $outputPath
        if ($name -eq 'iOS') {
            $artifact = [IO.Path]::ChangeExtension($outputPath, '.xcodeproj')
            $dataPack = [IO.Path]::ChangeExtension($outputPath, '.pck')
            if (-not (Test-Path -LiteralPath (Join-Path $artifact 'project.pbxproj') -PathType Leaf) -or
                -not (Test-Path -LiteralPath $dataPack -PathType Leaf)) {
                throw "Godot não criou o projeto Xcode e o pacote de dados em $(Split-Path -Parent $outputPath)."
            }
        } elseif (-not (Test-Path -LiteralPath $artifact -PathType Leaf)) {
            throw "Godot não criou o artefato esperado: $artifact"
        }
        Copy-Item -LiteralPath (Join-Path $projectRoot 'docs/evidence/e6_distribuicao/GODOT_COPYRIGHT.txt') `
            -Destination (Join-Path (Split-Path -Parent $outputPath) 'GODOT_COPYRIGHT.txt') -Force
        Write-Host "Criado: $artifact"
    }
}
