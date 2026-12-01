# BL-049 · Piloto da enxada a sudeste e sudoeste

A candidata usa a vista sul do herói e apoia a enxada nos dois encaixes do atlas. O gesto gira o cabo e a lâmina como um conjunto rígido e recompõe as mangas a partir dos ombros. A ferramenta conserva as quatro artes de metal. A cabeça, as botas e o tronco usam as camadas frontais existentes do herói. O pivô permanece no mesmo ponto do renderer de produção.

## Validação em 24/11/2026

O Godot 4.7.2 confirmou 72 contatos aos 210 ms, em nove posições dos pés, quatro materiais e duas diagonais. A bancada passou as mesmas posições pelas consultas de direção e apontamento do jogo e conferiu 144 intenções. As células de cultivo reais foram `(21, 21)` e `(19, 21)`, a partir da célula `(20, 20)`.

| Observação | Resultado |
| --- | --- |
| Amostras do gesto em intervalos de 7 ms | 4.320 |
| Menor margem entre a ponta e a borda da célula no contato | 3 px |
| Maior translação adicional da ferramenta | 7,98 px |
| Maior rotação de contato | 33,84° |
| Maior distância do ombro à mão | 25,23 px nativos |
| Maior deslocamento da ponta em 7 ms | 11,79 px |

A interpolação mantém os dois punhos e a lâmina no mesmo corpo rígido entre as chaves visíveis da animação. O quadro de contato conserva a chave de 210 ms.

[Prancha em tamanho nativo](enxada_sul_piloto.png) · [Alteração candidata](enxada_sul_piloto.patch) · [Roteiro da bancada](enxada_sul_bancada.gd.txt)

## Integração futura

A alteração acrescenta três entradas à projeção da enxada. `solve_south` resolve a transformação de contato para `WorldGrid.rect(intent.cell)` com a pose aos 210 ms. `south_pose` interpola essa transformação com as chaves de animação. `draw_south_pilot` compõe o corpo e desenha as duas partes originais da ferramenta. O arquivo preserva a projeção norte e pode receber a mudança norte em seguida. A solução deve ser registrada com a intenção e reutilizada até o fim do gesto.

Os dois patches aplicaram em sequência em uma cópia temporária do helper. A bancada sul repetiu as 4.320 amostras com o helper combinado e confirmou os mesmos resultados.

O ensaio cobre o atlas sul de revisão `BL01102_hoe_family01_down_support01` e aproximações de até 8 px horizontais e 6 px verticais em torno do centro. Integração na cena jogável, margens extremas da célula e revisão conjunta com o norte seguem pendentes.

## Reproduzir

1. Em uma cópia de trabalho, verifique e aplique o patch no helper de projeção.
2. Copie o helper alterado para `test-results/e5_bl049_south_hoe_projection.gd` e o roteiro para `test-results/e5_bl049_south_hoe_bench.gd`.
3. Inicie com `APPDATA` temporário e `LUNAVALE_E5_HOE_SOUTH_APPDATA` apontando para o mesmo diretório. Execute `--headless --path . --script res://test-results/e5_bl049_south_hoe_bench.gd -- --e3-preview`.
4. Para a prancha, execute a bancada num desktop privado a 960 × 540 com `LUNAVALE_E5_HOE_SOUTH_PHOTO` apontando para o PNG no diretório temporário.
