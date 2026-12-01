# Quatro níveis oeste com o cobre compartilhado

A bancada carrega os dois PNGs do [piloto compartilhado leste/oeste](../../../../../shared_copper01/README.md). O [preparador](prepare_shared_west_tiers01.py) deriva um controlador e um teste a partir da [matriz oeste original](../README.md), com as mesmas posições, cores, relógio e apoio. O [manifesto](sources01.json) identifica os dois PNGs assinados e os templates. Em cada caso o controlador confirma a fonte de cobre pelo catálogo privado e mede o aço da picareta capturada no mesmo terreno.

O [resultado nativo](native_west_shared_tiers01.json) passou em 12 execuções, 36 ciclos, 13.416 verificações e 1.116 estados a 60 Hz. Foram 24 contatos, 18 depleções e 12 gestos livres. A comparação com a matriz original encontrou os mesmos valores em todos os casos. [Registros completos](native_west_shared_tiers01.zip)

O verificador compara com a matriz original todas as posições medidas dos pés, células anunciadas, apoios K1/K2/K3, contatos, dano, energia, minérios e XP. Os dados brutos também preservam o ponto de contato visual de cada composição.

## Reproduzir

Prepare a bancada de quatro níveis descrita no [handoff original](../README.md). A partir da raiz, usando o cache de texturas já importado:

~~~powershell
$work = 'docs/evidence/e1_mining_E_lane_20261111/seam_selector01/west_contact_pilot01/continuous01/planted01/tiers01/shared01'
python -B "$work/prepare_shared_west_tiers01.py"
$manifest = Get-Content -Raw -LiteralPath "$work/sources01.json" | ConvertFrom-Json
foreach ($entry in $manifest.templates.PSObject.Properties) {
    $name = $entry.Name
    $target = "tests/$name"
    if (-not (Test-Path -LiteralPath $target)) {
        Copy-Item -LiteralPath "$work/$name.txt" -Destination $target
    }
    if ((Get-FileHash -LiteralPath $target).Hash -ne $entry.Value) { throw "Fonte divergente: $name" }
}
python -B "$work/run_shared_west_tiers01.py" --godot $godot --output test-results/e1_west_shared_tier_matrix02 --jobs 2
~~~

O [arquivador](archive_shared_west_tiers01.py) verifica cada caso e associa o relatório às duas famílias de arte. As capturas em janela de cobre, ferro e lunar passaram nas três posições da pedra 1×1. A leitura quadro a quadro confirmou que o aço e as mãos mantêm a forma e que as solas ficam no mesmo lugar entre K1, K2 e K3. A pedra desaparece no quadro do acerto letal e a recompensa aparece acima do gesto. A análise de outros tamanhos e posições continua em BL-011.04. [Recibo gráfico](visual01/capture_receipt01.json) · [Sequência](visual01/gesto_oeste_tiers_2x.gif)
