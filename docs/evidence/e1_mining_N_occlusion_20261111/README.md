# Contato norte pelo ombro

O K2 publicado desenha a ferramenta a −10 e um único PNG corporal a 0. A projeção rígida já leva a ponta à região do minério, mas os 65 pixels de metal rasterizados ficam todos atrás da nuca e do ombro. São 30 pixels ocultos quando o contorno é retirado da contagem. A região opaca do corpo que cobre o metal ocupa x31–40 e y16–31 na fonte. A mesma causa aparece nos dois lados do cobre 2×2 e nas três posições da coorte norte. [Contextos arquivados](archived_K2_contexts01.json) · [Medição da oclusão](measure_north01.json)

O piloto muda o avanço dos braços para o lado direito da imagem. O braço distante passa atrás da nuca, e o cotovelo próximo flexiona com o punho ligeiramente adiante do ombro. As duas palmas são pixels da própria pose e fecham sobre as mesmas pegas da picareta publicada. O aço passa pelo lado da cabeça com profundidade −10, rotação zero e escala 47/56. Cabeça e nuca têm 457 pixels opacos idênticos ao original. Da linha 34 para baixo, todas as linhas do corpo são idênticas. A primeira rasterização alterou um pixel no contorno da nuca. O raster que entrou no piloto preserva esse pixel. [Fonte K2](../../../assets/art/action_v6/mining_north_shoulder_contact01/contact01/fixture01.json) · [Recibo de máscaras](pilot_masks01.json)

| Posição arquivada | Metal exposto | Sobreposição com cobre | Sobreposição só do preenchimento |
| --- | ---: | ---: | ---: |
| Norte pelo tile esquerdo | 35 | 35 | 19 |
| Norte pelo tile direito | 35 | 12 | 8 |
| Centro do acesso R2 | 35 | 12 | 8 |
| Primeira posição elegível pelo R2 | 35 | 19 | 13 |
| Junto à primeira colisão | 39 | 22 | 15 |

Os números acima vieram da recomposição dos PNGs e dos retângulos arquivados, com os mesmos pés, rocha, câmera e ordem. O teste experimental de 925 deslocamentos foi usado somente para orientar a autoria. A mão escolhida `[43,22]` preserva a medida original do cabo. O ponto projetado alcança a linha interna do mesmo cobre em duas posições próximas. O ensaio real ainda precisa conferir a primeira admissão, o tile indicado e o ponto visível do efeito nas duas colunas e em pedra 1×1. A máscara serve à apresentação e não decide dano, energia ou alcance. [Prévia K2 em 1×](north_K2_compare_1x01.png) · [Prévia K2 em 2×](north_K2_compare_2x01.png)

## Continuidade do gesto

K1 mantém o cotovelo flexionado e abre o caminho pela direita antes da descida. K3 baixa o punho e recolhe o cotovelo em direção ao tronco. As palmas `[45,18]`, `[43,22]` e `[41,31]` ligam as três poses com o mesmo conjunto de projeções, na ordem 100, 140 e 180 ms. K0 e K4 são os originais. A passagem da palma de K1 para K2 cai de 7,17 para 3,75 px a 47 px de altura. De K2 para K3, cai de 13,27 para 7,74 px. A saída de K3 para o K4 antigo ainda tem 11,87 px e precisa de leitura em movimento. Cada pose mantém a cabeça e as linhas inferiores da respectiva fonte original. [Fixture das poses](../../../assets/art/action_v6/mining_north_shoulder_contact01/transition01/fixture01.json) · [Recibo de trajetória](cycle_transition_review01.json)

Na prancha, a primeira linha mostra os quadros publicados e a segunda mostra o piloto sobre a mesma posição arquivada no cobre. O contato medido continua restrito a K2. K1 e K3 foram conferidos como fontes e composição estática, sem inferir nova admissão, acerto ou fluidez em tempo real. [Prévia do ciclo em 1×](north_cycle_compare_1x01.png) · [Prévia do ciclo em 2×](north_cycle_compare_2x01.png)

## Reproduzir a leitura

```powershell
python -B docs/evidence/e1_mining_N_occlusion_20261111/measure_north01.py
python -B docs/evidence/e1_mining_N_occlusion_20261111/export_north_contact01.py
python -B docs/evidence/e1_mining_N_occlusion_20261111/export_north_transition01.py
```

`--extract` atualiza a cápsula somente a partir dos relatórios e capturas nativos. A revisão dos PNGs já preservados não precisa executar Godot nem chamar o Workbench. O piloto continua fora do controlador normal.
