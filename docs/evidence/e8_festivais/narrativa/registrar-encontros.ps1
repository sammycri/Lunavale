param(
    [string]$Godot = "Godot_v4.7.2-stable_win64_console.exe",
    [string]$Python = "python",
    [switch]$MorningOnly,
    [switch]$PostOnly
)
# Reproduce the audited conversations without opening a window or touching player saves.
$ErrorActionPreference = "Stop"
$repo = (Resolve-Path (Join-Path $PSScriptRoot "../../../..")).Path
$folder = Join-Path ([IO.Path]::GetTempPath()) ("lv-encontros-" + [guid]::NewGuid().ToString("N"))
$vars = @("APPDATA","XDG_DATA_HOME","LUNAVALE_E8_PROFILE","LUNAVALE_E8_OUTPUT")
$before = @{}
foreach ($name in $vars) { $before[$name] = [Environment]::GetEnvironmentVariable($name, "Process") }

function Invoke-Probe([string]$Name, [string[]]$Flags, [string]$SceneScript="encontros") {
    $output = Join-Path $folder $Name
    $profile = Join-Path $output "data"
    New-Item -ItemType Directory -Path $profile -Force | Out-Null
    $env:APPDATA = $profile
    $env:XDG_DATA_HOME = $profile
    $env:LUNAVALE_E8_PROFILE = $profile
    $env:LUNAVALE_E8_OUTPUT = $output
    $log = Join-Path $output "log.txt"
    $script = "res://docs/evidence/e8_festivais/narrativa/$SceneScript.gd"
    & $Godot --headless --path $repo --script $script -- @Flags 2>&1 | Tee-Object -FilePath $log
    if ($LASTEXITCODE -ne 0 -or (Select-String -Path $log -Pattern "SCRIPT ERROR|^ERROR:")) {
        throw "Falha no ensaio $Name. Consulte $log"
    }
    if (!(Test-Path (Join-Path $output "encontros.json"))) {
        throw "Registro ausente no ensaio $Name."
    }
}

try {
    Write-Host "Pasta de evidências $folder"
    if ($PostOnly) {
        Invoke-Probe "posto" @("--case=4","--step=0.0166666667") "posto_celia"
        Copy-Item -LiteralPath "$folder/posto/encontros.json" -Destination "$folder/posto_celia.json"
        return
    }
    Invoke-Probe "amanha" @("--from=4","--to=7") "manha"
    Copy-Item -LiteralPath "$folder/amanha/encontros.json" -Destination "$folder/manha.json"
    if ($MorningOnly) { return }
    Invoke-Probe "visitas" @("--walk","--to=17")
    Invoke-Probe "pedidos" @("--walk","--from=18")
    Invoke-Probe "proximidade" @("--to=13")
    Invoke-Probe "controle60" @("--walk","--zones","--from=4","--to=7","--step=0.0166666667")
    $dest = Join-Path $folder "falas.json"
    & $Python (Join-Path $PSScriptRoot "consolidar.py") "$folder/visitas/encontros.json" "$folder/pedidos/encontros.json" --verify "$folder/proximidade/encontros.json" "$folder/controle60/encontros.json" --output $dest
    if ($LASTEXITCODE -ne 0) { throw "Falha ao consolidar a leitura." }
    Write-Host "Registro consolidado em $dest"
} finally {
    foreach ($name in $vars) { [Environment]::SetEnvironmentVariable($name, $before[$name], "Process") }
}
