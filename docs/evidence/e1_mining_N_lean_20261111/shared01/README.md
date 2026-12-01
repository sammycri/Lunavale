# Contato norte com o cobre compartilhado

Os quatro níveis usaram as [duas texturas de cobre já validadas nos acessos leste e oeste](../../e1_mining_E_lane_20261111/seam_selector01/shared_copper01/README.md). A bancada preservou o ciclo norte autorado e carregou os seletores normais no Main 74167b3a. O ensaio começou em histórias isoladas e entrou no piso 1 gerado pelo V2. As três rotas usam as aproximações assinadas de 1×1 à esquerda e 2×2 à esquerda e à direita. O seletor 4 e Espaço são eventos de teclado. Nos níveis de cobre, ferro e lunar, recompensas da bancada financiaram as compras pela API normal de upgrade.

O [recibo nativo](native_north_shared01.json) registrou 12 execuções, 36 gestos principais e 8.703 verificações a 60 Hz. Foram 24 golpes reais com contato óptico e uma marca, 12 gestos livres e 18 depleções com recompensa. Os níveis aprimorados fizeram nove percursos de Salvar/Continuar depois da depleção. Os [relatórios, saves isolados e logs](native_north_shared01.zip) preservam os valores e a conferência de integridade das fontes.

## Incompatibilidade que permanece

A comparação com os arquivos [norte inicial](../native_north_lean_full01.zip) e [norte com upgrades](../tiers01/native_matrix01.zip) encontrou os mesmos pés, seleção e distância do aço nas 200 amostras de caminhada. Em seis posições por tier, o K2 projetado toca a pedra enquanto a célula selecionada ainda está vazia. São 24 ocorrências nos quatro níveis. As distâncias e células nessas posições já constavam nos arquivos norte anteriores. Nos pontos de impacto reais admitidos, as 24 marcas fecharam. Durante a caminhada, todas as amostras admitidas tiveram contato óptico.

| Acesso | Pés (X; Y) | Célula que ainda está vazia |
| --- | --- | --- |
| 1×1, esquerda | 1008,321; 229,6289 / 227,7622 / 225,8955 | (31,6) |
| 2×2, esquerda | 944,9487; 449,9347 | (29,13) |
| 2×2, direita | 976,6426; 451,2546 / 449,3879 | (30,13) |

A leitura nesses seis pontos projeta o K2 durante o avanço, antes de Espaço. O teste de gesto real foi feito na posição mais distante, na primeira seleção e perto da colisão. A divergência da borda continua aberta em BL-007.08. A apresentação gráfica dos quatro níveis no cobre compartilhado ainda aguarda revisão.

## Reproduzir

A [preparação](prepare_north_shared01.py) confere as fontes do Main instalado, os seletores, as duas texturas e o cache de importação disponível. Ela gera os templates privados do [manifesto](sources01.json). As dependências correspondem à [bancada norte já arquivada](../tiers01/README.md).

~~~powershell
$work = 'docs/evidence/e1_mining_N_lean_20261111/shared01'
python -B "$work/prepare_north_shared01.py"
$manifest = Get-Content -Raw -LiteralPath "$work/sources01.json" | ConvertFrom-Json
foreach ($entry in $manifest.templates.PSObject.Properties) {
    $name = $entry.Name
    $target = "tests/$name"
    if (-not (Test-Path -LiteralPath $target)) {
        Copy-Item -LiteralPath "$work/$name.txt" -Destination $target
    }
    if ((Get-FileHash -LiteralPath $target).Hash -ne $entry.Value) { throw "Fonte divergente: $name" }
}
python -B "$work/run_north_shared01.py" --godot $godot --output test-results/e1_north_shared_matrix02 --jobs 2
~~~

O [arquivador](archive_north_shared01.py) verifica a comparação de trajetória a 60 Hz e separa as divergências de caminhada das falhas de execução ou do golpe. Os registros a 30 e 144 Hz citados no dossiê anterior pertencem à arte norte anterior.
