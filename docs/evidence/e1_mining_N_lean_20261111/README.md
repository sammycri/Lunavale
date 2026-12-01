# Mineração norte com inclinação do torso

O piloto move a cabeça, os ombros e as mãos juntos. K1 e K3 deslocam esse conjunto 8 px nativos à esquerda e K2 desloca 12 px. Entre os ombros e o quadril, o deslocamento diminui gradualmente até encontrar o apoio original. A parte inferior do corpo preserva os mesmos pixels e coordenadas. O atlas e a distância entre as palmas são literais, com escala 47/56 e profundidade −10. O pivô fica em `[32,60]`. K0 e K4 continuam sendo os do [piloto anterior](../e1_mining_N_occlusion_20261111/README.md). O evento permanece em 140 ms. [Fixture de cinco poses](../../../assets/art/action_v6/mining_north_lean01/transition01/fixture01.json)

A composição com os PNGs exportados fechou o contato nas 24 amostras admitidas a 60 Hz e manteve a célula nos 50 registros das três rotas anteriores. O conjunto cobre o cobre 1×1 e as duas colunas do 2×2. As pedras e os pés são os das capturas de referência. O marco fixo na borda metálica passou para `(+2,94; −33,15)` px do pivô no mundo. Isso permite que o aço se aproxime do centro do corredor sem passar por cima da cabeça. Essa prova usa a trajetória registrada no teste anterior. A admissão, as colisões e o ciclo no novo controlador ainda exigem nova execução. [Cápsula das rotas](native_route_contexts01.json) · [Recibo óptico](art_readback01.json)

Na comparação, K2 é a pose de maior inclinação. A palma viaja 2,65 px de K0 para K1, 6,05 px de K1 para K2, 7,74 px de K2 para K3 e 8,56 px de K3 para K4. O cobre e a câmera da prévia permanecem fixos para comparar as fontes. [Prancha em 1×](north_lean_compare_1x01.png) · [Prancha em 2×](north_lean_compare_2x01.png) · [Ciclo animado em 2×](north_lean_preview_2x01.png)

## Ensaio privado no Main combinado

Os rascunhos `.gd.txt` derivam do controlador privado de ombro e da bancada North02. Copie os dois para `tests/`, retirando somente `.txt`, quando a coordenação liberar a pasta. O teste exige Main `514a4e22`, os ponteiros exatos da vara e da rede e as mesmas fontes de mineração. Exercita gesto vazio, primeira admissão e primeira colisão. O piloto continua isolado da seleção normal da mineração.

```powershell
$env:LUNAVALE_MINING_REVIEW_NORTH_COLUMN = 'left'
$env:LUNAVALE_MINING_REVIEW_FOOTPRINT = '2x2'
python -B tools/run_scoped_candidate.py --godot $GodotConsole --script res://tests/test_mining_head_cell_north_lean01.gd --output res://test-results/e1_mining_north_lean01/left_2x2_cpu01 --mode headless --timeout 180 -- --only-60
```

Repita para a coluna `right` do cobre 2×2 e uma coluna no cobre 1×1. Sem `--only-60`, a execução lógica cobre 30/60/144 Hz. O modo gráfico em 60 Hz registra K1, K2 e K3 nos três gestos por coluna. Para repetir só a prova de fonte e preparar os rascunhos sem abrir Godot, use os comandos abaixo.

```powershell
python -B docs/evidence/e1_mining_N_lean_20261111/export_north_lean01.py
python -B docs/evidence/e1_mining_N_lean_20261111/prepare_native_north_lean01.py
```

O Workbench recusou a primeira chamada porque ela enviou as fontes de referência a uma receita que já continha os pixels. A segunda chamada rasterizou a mesma receita sem anexar essas fontes. O exportador compara cada pixel com as fontes assinadas locais e preserva os dois recibos. [Recibo de exportação](download_receipt01.json)
