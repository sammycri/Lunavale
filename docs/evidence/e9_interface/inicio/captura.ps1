# Recebe a seleção intacta de tools/play.ps1. Os argumentos extras
# registram a imagem e encerram a instância ao fim da tomada.
$ErrorActionPreference = 'Stop'
if (!$env:LUNAVALE_BOOT_ENGINE -or !$env:LUNAVALE_BOOT_ARGS -or !$env:LUNAVALE_BOOT_OUTPUT) {
    throw 'Use o condutor de abertura com perfil temporário.'
}
$sceneArgs = @($args)
$trialArgs = @(ConvertFrom-Json $env:LUNAVALE_BOOT_ARGS)
ConvertTo-Json -InputObject $sceneArgs | Set-Content -LiteralPath $env:LUNAVALE_BOOT_OUTPUT -Encoding UTF8
& $env:LUNAVALE_BOOT_ENGINE @sceneArgs @trialArgs
if ($LASTEXITCODE -ne 0) { throw "Godot encerrou com código $LASTEXITCODE." }
