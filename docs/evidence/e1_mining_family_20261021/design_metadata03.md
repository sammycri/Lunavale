# Revisão autoral fixa 03 — pegas W2 e NW1

O ensaio `precision02_diagnostic/report.json` encontrou 592 falhas entre 256.632 preparações reais do Renderer: 520 em NW1 a 47 px e 72 em W2 a 56 px, somando os quatro tiers. A revisão 03 altera somente as pegas fixas dessas duas poses; não muda corpo, máscara, escala, tolerância, Renderer, origem mundial ou alvo.

| Pose | Mudança literal observada | Projeção/rotação fixa | Erro secundário nativo |
| --- | --- | --- | --- |
| W2 | P `[29,39]` permanece na pele `#fac891ff`; S passa de `[21,36]` a `[22,37]`, pele `#e37a40ff` da pequena mão distante | `north_long`, −90°; distância entre pegas √53, igual à peça | 0 px |
| NW1 | P passa de `[20,16]` a `[21,15]`, pele `#fea15bff` dentro da mesma palma; S `[25,8]` permanece em pele `#f38743ff` | `canonical_east`, 29,744881°; distância entre palmas √65 para uma peça de 8 px | 0,062258 px |

As leituras RGBA foram conferidas nos PNGs originais e em recortes estreitos ampliados no Workbench. A mão distante de W2 é pequena; o ponto S escolhido pertence à pele real e à partição original de mão. O ponto P de NW1 fica acima e à direita dentro da palma já desenhada, sem usar cabelo ou punho de tecido. A origem de cada ferramenta coincide com P e permanece constante para toda execução da pose.

Os metadados anteriores estão preservados em `body/metadata_revision02/{left,up_left}`; `left` carregava a revisão 01 sem alterações na revisão 02. As cópias novas estão em `body/metadata_revision03/{left,up_left}`. O índice `metadata_revision02/unchanged_layers_precision03_sha256.json` verifica que 35 arquivos de fontes, camadas, receitas e patches continuam idênticos. Nenhuma nova geração ou edição de raster foi feita; o ledger permanece em 21 gerações incluídas consumidas, 21 disponíveis no teto e US$ 0.

Freeze 03: `assets/art/action_v6/mining_family01/body/metadata_revision03/freeze.json`, SHA-256 `2437c4130600f0702b68f44c46f3904a00217bd69285d8eecd4c77d836aa42e4`.

- `left/clip.json`: `8342714fcc6e1ca0cc3bd53beb4b58abb76d6a70c3735b692b9d834b9b360cba`.
- `left/palm_observations.json`: `e6217eed74d1fdc1abfaf872bd6a4de3cb6155daa70c8e0c2fe88f4fc3f1795c`.
- `up_left/clip.json`: `7b8b5ad8a84e9d7f7e66ab3e1180a3e761fd65642d56e766a6887b95412363e3`.
- `up_left/palm_observations.json`: `93bb8607c705fdff0db716b4ee27e56e8cbf1a09e9cb4d9ff5f682e8a57294cf`.

Esta revisão é uma proposta de composição fixa baseada em pixels próprios observados. A checagem no Godot e a revisão artística das composições finais continuam a cargo da coordenação e do QA. A leitura de pegas e o pequeno erro geométrico não aprovam sozinhos animação, contato ou publicação normal.
