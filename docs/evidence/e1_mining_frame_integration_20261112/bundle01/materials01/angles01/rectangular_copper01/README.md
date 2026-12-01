# Seleção e contato nas reservas de cobre e nas pedras retangulares

Ensaio headless a 60 Hz no Main candidato da grade, com o perfil V4
`lunavale_mining_joint_four_static01` carregado em memória. O Main tem SHA-256
`014f1e7dc32f7e271254e73ddaf92b22ab23b5bd630efcbb06953c1783475247` e o perfil tem
SHA-256 `5cc7fe6dc513ae4f7377b504f8e528d74fdf500aafe6d9176929daae85b19e23`.
Os dois ensaios usaram slots próprios e restauraram o estado inicial. O protocolo
envia Tab, Enter, teclas de movimento, 4 e Espaço pelo fluxo de entrada do jogo.

## Cobre 2×2 gerado

O ensaio usou a reserva autoral `ore:1:1:false:1` da primeira mina V2, de origem
`(29, 11)`. O cenário entra na mina pelo ponto inicial do gerador. Cada tentativa
começa de novo nesse ponto e caminha pelas passagens reais até a célula
exterior. As quatro células ocupadas entraram na amostra de 20 aproximações.

A mira visível, a célula congelada e a reserva concordaram em todos os golpes.
Cada golpe de picareta inicial reduziu o HP de 2 para 1 e consumiu 4 pontos de
energia uma vez. A composição original emitiu marca dentro da célula congelada
em 15 aproximações. As outras cinco completaram o golpe sem marca.

| Direção do golpe | Célula | Marca original | Com ajuste candidato |
| --- | --- | --- | --- |
| Sudeste | (30, 11) | Ausente | Ausente |
| Sul | (30, 11) | Ausente | Ausente |
| Nordeste | (29, 12) | Ausente | Ausente |
| Noroeste | (30, 12) | Ausente | Ausente |
| Nordeste | (30, 12) | Ausente | (967,5; 405), mesma célula |

O ajuste candidato gira o punho 2° no sentido anti-horário sem transladar a
picareta nem trocar o sprite. A seleção do ajuste exige os dois pontos de
empunhadura em pixels de pele e contato verificável na superfície assinada.
O giro regressa à pose original nos primeiros 33 ms do recolhimento. As marcas
dos 15 casos antes aprovados mantiveram exatamente suas posições. O mesmo contato
em `(30, 12)` passou com as quatro picaretas. Isso eleva a amostra inicial a
16/20 marcas; no ensaio estendido, 22/29 golpes tiveram marca e 29/29
confirmaram HP e custo. Os tiers avançados esgotam os 2 HP disponíveis, de modo
que a diferença observada é limitada pelo HP restante. O ajuste também preservou os 32 contatos do ensaio de minérios 1×1. [Regressão da família 8×4](ne_single_cell_regression01.json)

A prova seguinte reuniu este ajuste de pulso, a mira pela célula e a pose de maior alcance sul. Passaram 20 golpes com 17 marcas. As 15 marcas da primeira execução conservaram as mesmas posições. Restam três lacunas no sudeste, nordeste e noroeste. [Recibo conjunto](copper_south_ne_receipt01.json)

## Pedras 2×1 e 1×2

As pedras foram posicionadas em uma arena privada de floresta para isolar as
artes autorais do gerador. O 2×1 tem reserva lógica `(800,672,64,32)` com centro
`(832,688)`. O 1×2 tem reserva lógica `(800,672,32,64)` com centro `(816,704)`.
As artes compiladas se ancoram nesses centros de chão. Seus retângulos de
desenho de 67×34 e 34×67 px incluem a altura visual; a ocupação permanece de
64×32 e 32×64 px.

| Pedra | Direção do golpe | Células atingidas | Dano e custo | Marcas |
| --- | --- | --- | --- | --- |
| 2×1 | Sul | (25, 21) e (26, 21) | 20→19 HP e 4 de energia por tentativa | 0/2 |
| 1×2 | Leste | (25, 21) e (25, 22) | 20→19 HP e 4 de energia por tentativa | 0/2 |

O mapa de superfícies V4 registra as artes 1×1 e o cobre 2×2. A etapa de
superfície assinada para as duas pedras retangulares estava pendente neste ensaio. A [prova seguinte](../rectangular_stone01/rectangular_stone_south_receipt01.json) habilitou a assinatura em cópia privada.
Os ensaios registram os eventos reais de marca do jogo e não incluem captura
visual da janela.

## Reprodução

Copie o runner de `.gd.txt` para `.gd` na raiz de uma cópia privada do espelho
`test-results/e1_mining_canonical_south01`, que fornece os auxiliares
`real_input_driver.gd`, `scene_shutdown.gd` e os ativos V4. Execute
`godot --headless --path <espelho-privado> --script res://focal_rectangles01.gd`.
Para o ajuste, aplique `ne_back_turn01.patch` à cópia privada e execute
`focal_rectangles_ne_turn01.gd` pelo mesmo fluxo. Cada runner grava o JSON com o
mesmo nome do laudo correspondente neste diretório. O patch permanece candidato
até validação da família e publicação pelo backlog.

## Matriz integrada de 20/11

A reserva do cobre 2×2 passou em 948 golpes com dano, 4 de energia e uma marca na célula selecionada. Foram testados os apoios de duas caminhadas gravadas e posições até 2 px ao redor dos três contatos corrigidos. Cada grupo foi repetido nos quatro níveis e a 30, 60 e 144 Hz. Os 32 controles do minério 1×1 mantiveram as marcas originais. [Resumo](copper_completed_sample_receipt01.json) · [Saída nativa](copper_completed_sample_native01.zip)

O runner monta os PNGs com os URIs finais e usa o controlador da candidata em espelho privado. Obtenha as três matrizes abaixo a partir da raiz do projeto, com o executável do Godot indicado em `$godot`. A saída detalhada acompanha cada JSON em um arquivo compactado.

```powershell
$evidence = "docs/evidence"
$base = "$evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01"
$art = "assets/art/action_v6/mining_frame_family_candidate01"
$suite = "$base/rectangular_copper01/run_copper_rate_matrix01.py"
$ne = "$base/rectangular_copper_ne_left01"
$ne2 = "$base/rectangular_copper_ne_neighbors01"
$nw = "$base/rectangular_northwest01"
$hold = "$base/rectangular_copper_south_holdout01"
$se = "$evidence/e1_mining_rectangles_southeast_20261120"
$se2 = "$evidence/e1_mining_rectangles_southeast_margin_20261120"
$patches = @(
    '--patch', "$nw/northwest_copper_center02.patch",
    '--patch', "$ne/ne_back_left01.patch",
    '--patch', "$se/southeast_right_deep01.patch",
    '--patch', "$hold/south_right_deep02.patch",
    '--patch', "$ne2/ne_back_neighbors01.patch",
    '--patch', "$se2/southeast_margin_incremental01.patch",
    '--texture', "res://$art/northeast_back_left01/grips.png=$ne/grips.png",
    '--texture', "res://$art/northeast_back_neighbors01/grips.png=$ne2/grips.png",
    '--texture', "res://$art/south_right_deep02/poses.png=$hold/poses.png",
    '--texture', "res://$art/southeast_right_deep01/poses.png=$se/source/candidate/$art/southeast_right_deep01/poses.png",
    '--texture', "res://$art/southeast_right_margin01/poses.png=$se2/source/candidate/$art/southeast_right_margin01/poses.png"
)
$matrix = 'test-results/e1_mining_copper_matrix01'
python $suite --godot $godot --output "$matrix/rate_final01.json" --expect-complete --single-cell-check @patches
python $suite --godot $godot --output "$matrix/rate_final_neighborhood01.json" --expect-complete --neighborhood @patches
python $suite --godot $godot --output "$matrix/rate_final_walk_14401.json" --expect-complete --approaches "$base/rectangular_copper01/copper_walk_144_approaches01.json" @patches
```
