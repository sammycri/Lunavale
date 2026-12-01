# BL-007.08 — contato sudeste de 1×1 na faixa superior

O avanço de (0,−6) fecha as 28 faltas de contato na faixa +10,5, passo 30, das sementes 82424 e 84418. São sete rotas por quatro níveis de picareta. As 2.116 posições vizinhas conservaram todos os dados dos laudos da candidata 08, totalizando 2.144 posições sudeste com contato no minério escolhido. [Recibo e posições](receipt01.json) · [Laudos nativos](native01.zip)

| Semente | Material | Célula | Marca |
| --- | --- | --- | --- |
| 82424 | Cobre | (23,19) | (750,5; 632) |
| 82424 | Cristal | (7,9) | (238,5; 312) |
| 82424 | Pedra | (32,25) | (1038,5; 824,5) |
| 84418 | Cobre | (22,5) | (718,5; 184) |
| 84418 | Cristal | (26,5) | (846,5; 184) |
| 84418 | Ferro | (12,10) | (400,5; 344,5) |
| 84418 | Pedra | (31,25) | (1006,5; 824,5) |

A correção desloca as palmas e a ferramenta juntas. O preparo chega a (−6,−3), o contato ocorre a 190 ms e a recolha começa em (−6,+1) a 230 ms, regressando à pose normal. As mãos mantiveram pelo menos seis pixels de ligação ao corpo nos 588 estados amostrados. O gume ficou livre até o impacto. Na recolha houve sobreposição com o minério nos quadros que já a apresentavam no gesto anterior. A nova posição inicial de K3 reduziu essa sobreposição e os quadros seguintes voltaram gradualmente à posição assinada.

Houve 16 contatos de borda e 12 por sobreposição, todos confirmados pelo golpe completo de teclado, com uma cobrança de quatro pontos de energia. A quebra produziu a recompensa correspondente a cada recurso, inclusive duas unidades para pedra, e 8 XP. A arte do corpo, as palmas, os quatro sprites de minério e o instante do acerto são os originais. [Candidata](candidate11.gd.txt)

O módulo parte da manga longa 2×2 e restringe a opção adicional aos quatro contornos 1×1 assinados quando os alcances anteriores já foram tentados. A prova em Godot ocorreu em cópia privada sem janela. A leitura gráfica e a campanha da família inteira seguem para o ensaio conjunto. [Manga longa 2×2](../holdout_large01/long_cuff01/README.md)

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/southeast01/corridors01/holdout_small01'
$project = 'test-results/e1_se_seed_short_cuff02'
python -B "$work/run_small_upper01.py" --project $project --godot $godot --output southeast-small-scout-novo
python -B "$work/run_small_upper01.py" --project $project --godot $godot --output southeast-small-piloto-novo --paid --all-lanes
python -B "$work/archive_small_upper01.py" --scout "$project/test-results/southeast-small-scout-novo" --candidate "$project/test-results/southeast-small-piloto-novo"
~~~