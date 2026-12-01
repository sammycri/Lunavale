# D — entrada canônica estática, candidata

Uma pose corporal nova, autorada gratuitamente no PixelLab Workbench e ainda pendente de revisão estática independente e da coordenação. O desenho `6b5cdb01-c58a-440a-84fa-836483e8f08f` exporta cinco vistas da mesma pose: núcleo, braço esquerdo, braço direito, braços reunidos e corpo composto. Não são cinco corpos nem um ciclo.

O núcleo inteiro de B_bridge_inert/revision01 foi preservado em RGBA: cabeça, cabelo, pescoço, tronco, ombros, pernas, botas, solas e transparência. `source_B_core_literal.png` é cópia byte a byte dessa referência (SHA256 `34063e55a3fa1b111f11b486053750342ebf5b3e711b6e55cf75ecc7882c2b81`). O PNG exportado do núcleo pode ter codificação diferente, mas seus pixels são exatos. Os dois braços foram desenhados completos, em camadas atrás do núcleo, dentro das máscaras da proposta; não houve ampliação das máscaras nem janela no corpo.

## Fontes e anatomia

Os cinco PNGs de 64 × 64 e os cinco arquivos `*_layers_original.npz` são exportações originais preservadas. `original_exports.json` registra URLs e hashes; `recipe.json`, `sources.json`, `recipe_server_original.json` e `receipt_accepted.json` preservam pedido, fontes e recibo. Python apenas recuperou bytes, auditou e montou evidência; não pintou os rasters de jogo.

`source_audit.json` registra 28 verificações sem falhas: RGBA do núcleo exato, composição exata, paleta literal do idle N, alpha binário, conectividade e nenhum pixel dos braços fora das máscaras. `actual_masks.json` contém a segmentação efetiva. As palmas existem nas camadas isoladas:

| Palma | Pixel nativo | Alvo nativo | Erro nativo |
| --- | --- | --- | --- |
| Primária, braço direito | (32, 25) | (32,03748; 24,96019) | 0,05468 px |
| Secundária, braço esquerdo | (35, 21) | (35,37469; 21,23688) | 0,44329 px |

Ambas as palmas ficam naturalmente cobertas pelo núcleo opaco. Isso não significa que os braços inteiros desapareçam: 14 pixels do braço esquerdo e 11 do direito emergem no exterior transparente da silhueta. Nenhum pixel opaco do núcleo foi coberto por pele nova. A ligação manga–cotovelo–punho–palma deve ser julgada também nas camadas, não apenas pelas distâncias.

## Comparação visual

- `evidence/D_layers_1x.png` e `D_layers_4x.png`: núcleo e camadas separadas.
- `evidence/D_arms_8x.png`: braços isolados.
- `evidence/BD_native_1x.png` e `BD_native_4x.png`: B média e D curta, fontes nativas.
- `evidence/BD_CPU47_1x.png` e `BD_CPU47_4x.png`: composição diagnóstica comum a 47/56, sem Main.

A ferramenta curta N03 é a fonte literal separada, a 5°, no primeiro nó ativo histórico: ponta mundial (0, −37), pivô corporal (32, 60), registro (0, 2) aplicado uma vez. O metal aparece estreito à direita da cabeça, menos exposto que na vista média de B. O núcleo de D é literalmente B por contrato; esta pose não demonstra novo esforço do tronco nem aprova a leitura de um golpe pesado.

## Custo, preservação e limites

Custo: zero gerações incluídas e US$ 0; saldo observado 841 → 841. Houve uma recusa de schema antes de qualquer ID porque um nome de nó continha maiúscula. `receipt.json` e `recipe_refused_uppercase_node.json` a preservam. A única correção foi o identificador para minúsculas; o desenho aceito manteve os comandos de pixels e as máscaras. Uma tentativa local de correção teve erro de sintaxe, sem gravar arquivos; consta em `submission_state.json`.

`preservation_audit.json` confere os pacotes históricos e a proposta. `freeze_index.json` congela este pacote, excluindo o próprio índice e metadados de importação. O parecer independente fica em pasta irmã.

Este é somente o endpoint estático D. Não houve Main, GPU, curva, intervalo, nova API, física, catálogo ou publicação. A mudança da projeção média para a curta e a emenda B→D continuam sem prova temporal. Os números da auditoria não aprovam anatomia, visibilidade ou movimento por si só.
