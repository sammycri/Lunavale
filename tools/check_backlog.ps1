[CmdletBinding()]
param([string]$Path = (Join-Path (Split-Path -Parent $PSScriptRoot) 'docs/21_backlog_producao.md'))
$ErrorActionPreference = 'Stop'
$source = Get-Content -LiteralPath $Path -Raw -Encoding utf8
$records = [regex]::Matches($source, '(?ms)^### (BL-\d{3}(?:\.\d+)?) ([^\r\n]+)\r?\n(.*?)(?=^### BL-|^## |\z)')
if ($records.Count -eq 0) { throw 'Nenhum cartão encontrado no backlog.' }
$cards = @{}
foreach ($record in $records) {
    $id = $record.Groups[1].Value
    $body = $record.Groups[3].Value
    if ($cards.ContainsKey($id)) { throw "ID duplicado: $id" }
    $meta = [regex]::Match($body, '(?m)^Etapa: (E[0-7]) \| Prioridade: (P[0-3]) \| Estado: ([^|\r\n]+) \| Responsável: ([^\r\n]+)')
    if (-not $meta.Success) { throw "Metadados incompletos em $id" }
    $status = $meta.Groups[3].Value.Trim()
    if ($status -notin @('Triagem','Planejado','Pronto','Em execução','Em revisão','Concluído','Reaberto','Bloqueado')) { throw "Estado desconhecido em ${id}: $status" }
    $dependencyLine = [regex]::Match($body, '(?m)^Depende de: ([^\r\n]+)')
    if (-not $dependencyLine.Success) { throw "Dependências ausentes em $id" }
    $dependencies = @([regex]::Matches($dependencyLine.Groups[1].Value, 'BL-\d{3}(?:\.\d+)?') | ForEach-Object { $_.Value })
    if ($dependencies.Count -eq 0 -and $dependencyLine.Groups[1].Value.Trim() -ne 'nenhum.') { throw "Lista de dependências inválida em $id" }
    foreach ($field in @('Entrega','Concluído quando')) {
        if ($body -notmatch "(?m)^${field}: .+") { throw "Campo '$field' ausente em $id" }
    }
    $cards[$id] = [pscustomobject]@{Id=$id;Title=$record.Groups[2].Value;Stage=$meta.Groups[1].Value;Priority=$meta.Groups[2].Value;Status=$status;Owner=$meta.Groups[4].Value.Trim();Dependencies=$dependencies}
}
foreach ($card in $cards.Values) {
    foreach ($dependency in $card.Dependencies) {
        if (-not $cards.ContainsKey($dependency)) { throw "Dependência inexistente: $($card.Id) -> $dependency" }
        if ($dependency -eq $card.Id) { throw "Autodependência em $dependency" }
        if ($card.Status -in @('Pronto','Em execução','Em revisão','Concluído') -and $cards[$dependency].Status -ne 'Concluído') { throw "$($card.Id) avançou com dependência aberta: $dependency" }
    }
}
$visiting = @{}
$visited = @{}
$ordered = [System.Collections.Generic.List[string]]::new()
function Visit-BacklogCard([string]$Id, [string[]]$Trail) {
    if ($visiting.ContainsKey($Id)) { throw ('Ciclo de dependências: ' + (($Trail + $Id) -join ' -> ')) }
    if ($visited.ContainsKey($Id)) { return }
    $visiting[$Id] = $true
    foreach ($dependency in $cards[$Id].Dependencies) { Visit-BacklogCard -Id $dependency -Trail ($Trail + $Id) }
    $visiting.Remove($Id)
    $visited[$Id] = $true
    $ordered.Add($Id)
}
foreach ($id in ($cards.Keys | Sort-Object)) { Visit-BacklogCard -Id $id -Trail @() }
$docFolder = Split-Path -Parent (Resolve-Path -LiteralPath $Path).Path
$localLinks = @([regex]::Matches($source, '\]\(([^)]+)\)') | ForEach-Object { $_.Groups[1].Value.Trim('<','>') } | Where-Object { $_ -notmatch '^(https?://|#)' } | Sort-Object -Unique)
foreach ($link in $localLinks) {
    $target = [uri]::UnescapeDataString(($link -split '#')[0])
    if (-not (Test-Path -LiteralPath (Join-Path $docFolder $target))) { throw "Link local ausente: $link" }
}
Write-Host "PASS: $($cards.Count) cartões com metadados, responsáveis e critérios; dependências sem ciclos; $($localLinks.Count) links locais válidos."
$cards.Values | Group-Object Stage | Sort-Object Name | ForEach-Object { Write-Host "$($_.Name): $($_.Count) cartões" }
Write-Host 'A validação estrutural não substitui revisão de escopo, viabilidade ou aceitação do jogo.'
