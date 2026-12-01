# K2 oeste com as solas plantadas

A [bancada anterior](../README.md) desloca toda a composição K2 em −1 px na única posição amostrada em que o aço arredondado cai na coluna vizinha. A nova candidata usa os mesmos comandos de equipamento e mãos do ajuste anterior e volta apenas o plano opaco do corpo para a origem do apoio. A rotação da picareta, as duas palmas, a ponta do aço e a seleção da célula permanecem no mesmo lugar que no piloto anterior. O aço que se mede está no plano 10, acima do corpo no plano 0 e abaixo das mãos no plano 20. Assim, a máscara de oclusão das mãos sobre o aço não muda.

O [replay independente](wrist_overlap01.json) verificou as 197 posições oeste registradas e os vizinhos de ±1 px. Usou amostragem nearest dos dois PNGs originais no destino de 54×54, as regiões de pulso autoradas e as posições de origem calculadas. O punho próximo passa de seis para cinco pixels de sobreposição entre manga e camada das mãos. No punho distante, permanece um pixel opaco sobre a manga. Esse pixel passa de pele para contorno escuro. A pele continua adjacente pela borda horizontal ao pixel da manga, com o contorno sobreposto. A leitura gráfica desse punho distante continua sendo o ponto decisivo. Se o contorno parecer romper o apoio do braço em movimento, ajustar um ou dois pixels autorais de junção da manga ou da mão ao redor desse punho, sem tocar nas solas nem nos centros das palmas. Repetir a mesma medição e confirmar a oclusão do aço no quadro do golpe.

O [teste](test_mining_west_lattice_planted01.gd.txt) reutiliza as três sequências de input e o relatório da prova anterior. No K2, exige equipamento e camada de mãos exatamente nas transformações assinadas, e apoio do corpo com a projeção exatamente igual à composição sem deslocamento. No centro e em X−1 verifica o golpe real, uma marca, custo 4 e HP 2→1. Em X+1 verifica o gesto no vazio. Captura 93 quadros a 1× quando executado com janela em foco. A execução ainda está pendente.

## Executar

A partir da raiz, com o Main publicado a406 restaurado, preparar a [bancada anterior](../README.md) e materializar também os dois nomes do [manifesto desta candidata](planted_sources01.json).

~~~powershell
$work = 'docs/evidence/e1_mining_E_lane_20261111/seam_selector01/west_contact_pilot01/continuous01/planted01'
python -B "$work/check_wrist_overlap01.py"
python -B "$work/prepare_west_planted01.py"
foreach ($name in @('review_main_mining_west_lattice_planted01.gd','test_mining_west_lattice_planted01.gd')) {
    Copy-Item -LiteralPath "$work/$name.txt" -Destination "tests/$name"
}
$env:LUNAVALE_MINING_REVIEW_VIEW = 'left'
$env:LUNAVALE_MINING_REVIEW_WEST_ROW = 'single'
$env:LUNAVALE_MINING_REVIEW_FOOTPRINT = '1x1'
python -B tools/run_scoped_candidate.py --godot $godot --script res://tests/test_mining_west_lattice_planted01.gd --output res://test-results/e1_west_lattice_planted01/headless --mode headless --timeout 180 -- --only-60
python -B tools/run_scoped_candidate.py --godot $godot --script res://tests/test_mining_west_lattice_planted01.gd --output res://test-results/e1_west_lattice_planted01/gpu --mode gpu --timeout 180 -- --only-60
~~~

O [leitor de quadros](review_planted_frames01.py) compara as posições de apoio de K1, K2 e K3 e produz uma prancha 2×. Usar também os PNGs originais para conferir dedos, manga, cabo, silhueta e alvo no jogo. O teste continua restrito ao tier inicial. A [compatibilidade dos quatro atlas publicados](../tier_source_compatibility01.json) comprova geometria e máscara de aço iguais em fonte, sem concluir a integração dos outros materiais.
