param(
    [string]$Godot = 'Godot_v4.7.2-stable_win64_console.exe',
    [string]$Output = (Join-Path ([System.IO.Path]::GetTempPath()) ("lunavale_festas_" + [guid]::NewGuid())),
    [string[]]$Festivals = @('linen','boats','stones','broth','return_fair','light_night','marsh_vigil','root_celebration'),
    [switch]$Trial,
    [switch]$Quick,
    [switch]$Archive
)
$ErrorActionPreference = 'Stop'
$folder = 'docs/evidence/e8_festivais/narrativa/turnos'
if (!(Test-Path 'project.godot')) { throw 'Execute na pasta do projeto.' }
if ($Quick -and $Archive) { throw 'O arquivo de provas exige a campanha completa.' }
$engine=(Get-Command $Godot).Source
$earlier=@('return_fair','light_night','marsh_vigil','root_celebration')
$names=@('APPDATA','LUNAVALE_E8_PROFILE','LUNAVALE_E8_OUTPUT','LUNAVALE_E8_ROLE','LUNAVALE_E8_TRIAL','LUNAVALE_E8_ROLES_ONLY','LUNAVALE_E8_CAST_FULL')
$initial=@{}
foreach($name in $names){$initial[$name]=[Environment]::GetEnvironmentVariable($name,'Process')}
function Set-Profile($id) {
    $dest=Join-Path $Output $id
    $dir=Join-Path $dest ([guid]::NewGuid().ToString())
    New-Item $dir -ItemType Directory -Force | Out-Null
    $env:APPDATA=(Resolve-Path $dir).Path
    $env:LUNAVALE_E8_PROFILE=$env:APPDATA
    $env:LUNAVALE_E8_OUTPUT=(Resolve-Path $dest).Path
}
function Test-Log {
    if ($LASTEXITCODE -ne 0 -or (Select-String -Pattern '^(SCRIPT )?ERROR:' -Path (Join-Path $env:LUNAVALE_E8_OUTPUT 'godot.log'))) {
        throw "Falha em $env:LUNAVALE_E8_OUTPUT"
    }
}
try {
    $env:LUNAVALE_E8_CAST_FULL=[int](!$Quick)
    $env:LUNAVALE_E8_TRIAL=[int]$Trial.IsPresent
    $env:LUNAVALE_E8_ROLES_ONLY='0'
    Set-Profile 'lv_variants_all'
    & $engine --headless --path . --script "res://$folder/vozes.gd" --log-file "$env:LUNAVALE_E8_OUTPUT/godot.log"
    Test-Log
    foreach($id in $Festivals) {
        if($id -notin ($earlier+@('linen','boats','stones','broth'))) { throw "Festa desconhecida $id" }
        $env:LUNAVALE_E8_ROLE=$id
        Set-Profile ('lv_travel_'+$id)
        & $engine --headless --path . --script "res://$folder/trajetos.gd" --log-file "$env:LUNAVALE_E8_OUTPUT/godot.log"
        Test-Log
        Set-Profile ('lv_praça_108_'+$id)
        $script = if ($id -in $earlier) {'tradicoes'} else {'conversa'}
        python docs/evidence/e8_festivais/base/capturar_windows.py $engine "res://$folder/$script.gd" "$env:LUNAVALE_E8_OUTPUT"
        Test-Log
    }
    if($Archive) {
        python "$folder/guardar.py" $Output @Festivals
        if ($LASTEXITCODE -ne 0) {throw 'Falha ao arquivar as provas.'}
        Copy-Item (Join-Path $Output 'lv_variants_all/vozes.json') "$folder/prova/vozes.json" -Force
    }
    Write-Host "Registros em $Output"
} finally {
    foreach($name in $initial.Keys){[Environment]::SetEnvironmentVariable($name,$initial[$name],'Process')}
}
