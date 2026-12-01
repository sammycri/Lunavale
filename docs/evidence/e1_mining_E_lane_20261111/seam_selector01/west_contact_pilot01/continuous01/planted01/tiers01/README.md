# Picareta oeste com apoio plantado nos quatro níveis

O [resultado nativo](native_west_tiers01.json) passou em 12 execuções, 36 ciclos, 13.320 verificações e 1.116 estados a 60 Hz. O [arquivo](native_west_tiers01.zip) reúne os relatórios, a execução e as provas de fonte. Os seletores normais de espada, rede e vara estavam ativos no Main 74167b3a. O personagem partiu de uma nova história isolada. Recompensas de fixture financiaram as compras, e Game.upgrade() aplicou os custos normais em ouro e material. Cada gesto começou pelo slot 4 e pela tecla Espaço.

| Posições por tier | Resultado por tier |
| --- | --- |
| Cobre 1×1, posição da emenda e seus vizinhos X−1/X+1 | Dois contatos, uma tentativa livre |
| Cobre 2×2, fileira superior, antes e após admitir a célula e perto da colisão | Dois contatos, uma tentativa livre |
| Cobre 2×2, fileira inferior, antes e após admitir a célula e perto da colisão | Dois contatos, uma tentativa livre |

A picareta inicial fez seis golpes de 1 HP. Os níveis de cobre, ferro e lunar depletaram seis minérios cada, liberando as células e rendendo um cobre e 8 XP por acerto. Cada um dos 24 contatos gastou 4 de energia e gerou uma marca. As 12 tentativas na célula vazia concluíram o gesto com custo zero. O verificador conferiu a mesma posição dos pés, célula, admissão e apoio em K1/K2/K3 nos quatro tiers. Os [nove pontos assinados](west_tier_stances01.json) vêm da varredura original. A pose K2 manteve o corpo plantado e usou o atlas e a máscara de aço próprios do nível capturado. Os quadros vizinhos vieram do perfil normal publicado.

O [sucessor de cobre compartilhado](shared01/README.md) repetiu a matriz sobre os dois PNGs do leste, com os mesmos resultados por posição.

A revisão gráfica do gesto inicial está no [dossiê do apoio](../README.md) e no [recibo das duas composições](../../native_west_cycles01.json). A matriz atual prova ciclos por input, projeções e efeito com a textura selecionada. O próximo ensaio visual deve conferir em janela a cor do metal e a junção dos punhos durante K1/K2/K3 nos três upgrades. O perfil oeste permanece candidato.

## Reproduzir a matriz privada

A [preparação](prepare_west_tiers01.py) deriva duas bancadas privadas da variante plantada com os hashes do [release de sinalização](../../../../../../e1_discovery_next_gate/local_wayfinding_release01.json). O [manifesto](west_tier_sources01.json) lista os quatro templates a materializar após preparar as dependências da [bancada anterior](../README.md). Usar o Godot do projeto e o cache já importado das texturas publicadas.

~~~powershell
$work = 'docs/evidence/e1_mining_E_lane_20261111/seam_selector01/west_contact_pilot01/continuous01/planted01/tiers01'
python -B "$work/prepare_west_tiers01.py"
$manifest = Get-Content -Raw -LiteralPath "$work/west_tier_sources01.json" | ConvertFrom-Json
foreach ($entry in $manifest.templates.PSObject.Properties) {
    $name = $entry.Name
    $target = "tests/$name"
    if (-not (Test-Path -LiteralPath $target)) {
        Copy-Item -LiteralPath "$work/$name.txt" -Destination $target
    }
    if ((Get-FileHash -LiteralPath $target).Hash -ne $entry.Value) { throw "Fonte divergente: $name" }
}
python -B "$work/run_west_tiers01.py" --godot $godot --output test-results/e1_west_tier_matrix02 --jobs 2
~~~

O [arquivador](archive_west_tiers01.py) confere contagens, relógio, resultados de cada posição, identidade das texturas e conservação do apoio através dos quatro níveis. A comparação de apoio é feita sobre os dados do motor. Para o ensaio gráfico da emenda, a mesma bancada registra 93 PNGs nativos em janela a 60 Hz. Executar cada nível em uma janela focada e em uma saída própria.

~~~powershell
$env:LUNAVALE_MINING_REVIEW_VIEW = 'left'
$env:LUNAVALE_MINING_REVIEW_WEST_ROW = 'single'
$env:LUNAVALE_MINING_REVIEW_FOOTPRINT = '1x1'
foreach ($material in @('copper','iron','lunar')) {
    $env:LUNAVALE_MINING_REVIEW_WEST_MATERIAL = $material
    python -B tools/run_scoped_candidate.py --godot $godot --script res://tests/test_mining_west_lattice_tiers01.gd --output "res://test-results/e1_west_tiers_gpu01/$material" --mode gpu --timeout 180 -- --only-60
    if ($LASTEXITCODE -ne 0) { break }
}
~~~
