# Retomada artística após BL-011.05

22/10/2026. Handoff de insumos existentes, conferidos em leitura durante o freeze de promoção/preflight/Full05. Não fecha esse gate, não cria outro backlog e não autoriza operação nova durante o freeze. Nenhum asset, teste, catálogo, perfil ou dossiê anterior foi alterado.

## BL-012.03 — continuar a pedra própria, sem redesenhá-la

Fonte pronta: `assets/art/tile_resources_v1/large_family01/stone_2x2/take02/source.png`, SHA256 `408c0f7f078a116d1a736e1a43a1a5d7ae1f4d1c36550fbe06126eb9367cbeeb`. É uma massa conectada assimétrica própria, corrigida por forma após a retenção do take01; não ampliar, repetir ou espelhar a pequena. NativeQA favorável em `qa_stone_2x2_source02.json` (`160ca6bac14627552a6c8a521e4df8d98ebe5f7ab46a2bc04c8199668aa7ff15`). O Main anterior que reteve E/W continua histórico; o gesto corrigido encontra os 12 acessos na leitura autoral starter/60 Hz em `design_ew_main60_01.json` (`9e2c4e5b1aca5ec0a9276b20f655bb59b8a0a695073f0831b34dc5912e100b93`). Aceite completo/publicação cabem à coordenação após QA e regressão atuais.

| Insumo preservado | Caminho dentro de `assets/art/tile_resources_v1/large_family01/` | SHA256 |
| --- | --- | --- |
| Perfil real 2×2 | `stone_2x2/take02/variant_pending02.json` | `f6cbe1f5eaae982245a35c7c8e989fefbe566974b12ccf1fb8449780d1d6a987` |
| Quatro camadas próprias | `stone_2x2/take02/layers.npz` | `99a1468bace5d9633e75e66b5a520c31e17a8d8e1ebc42a9103eb450338d606e` |
| Receita 2×1 preparada | `stone_2x1/recipe_authored01.json` | `3a6c3350b914d6e2f7b47bd74df5313bad50e6dfe13fb00135920adcffc7bf0f` |
| Medidas planejadas 2×1 | `stone_2x1/geometry_design01.json` | `bcfbefcd3f5bbf40e8ee884d7aa8bf90d306e3d901a857e33e606270e6199ae0` |
| Receita 1×2 preparada | `stone_1x2/recipe_authored01.json` | `85355acaa31fcad42a89f903aa1247962885efba171e67154f765942632909b8` |
| Medidas planejadas 1×2 | `stone_1x2/geometry_design01.json` | `c5193978f249920bd31b59597a93b3a4e493592facbeab8fe5aba64ddb1957a3` |

Medidas reais 2×2: canvas80×80 → raster67×67, reserva64×64; alpha `[5,9,76,74)`; base `(40,45)`, sort `(40,68)`, impacto `(40,31)`, altura própria11,725. Os polígonos completos estão no perfil. O handoff02 e a errata01 permanecem juntos: 13 referências artísticas/documentais do take01 intactas, com avanço legítimo do ledger compartilhado; não repetir a antiga afirmação de 14 referências imutáveis incluindo esse ledger.

Próxima entrega concreta, após liberação da coordenação: executar a receita própria stone2×1 e depois stone1×2 no Workbench exato gratuito, 0 IA/US$0, em siblings novos. Elas ainda são **receitas sem PNG, sem aceite artístico ou geométrico**. A 2×1 planeja80×40→67×34, reserva64×32, base40,26/altura9,35; a 1×2 planeja40×80→34×67, reserva32×64, base20,45/altura10,05. Cada forma é própria e retangular, não uma rotação/esticamento da outra. Medir alpha/base/face/sort/altura no PNG efetivo, conferir as quantizações de ambas as bordas, NativeQA e Main por célula/linha de visão/oclusão/contato antes da integração. Não ajustar ator, ferramenta, relógio ou alvo para acomodar o minério. Gerador/save, demais materiais/tamanhos e desgaste/quebra E2 conservam suas dependências; a arte antiga `kit_v1` não foi aprovada por esses testes corporais.

## BL-011.02 — partir da enxada E/S/N corrigida

Usar `assets/art/action_v6/hoe_family01/profile_pending02.json`, SHA256 `608ff7d939d8d64c01a0204ad785d2349e6738e73a55fbd55f1804ed13a81377`. Suas 17 fontes atuais conferem: cinco atlases corporais +12 equipamentos. Fonte01 e pilotos históricos continuam preservados. E/S/N×quatro tiers foram aceitos como lote parcial no ciclo03; QA em `docs/evidence/e1_hoe_family_20261022/qa_capture03_review.json` (`0cede9ca9811800e32794295654cb6705b13e6bb8c960151ea750a9975b028c3`) e precisão finita em `qa_precision02_review02.json` (`45a7326c234b4e2239775134b8206d656d7162718b2a3e28698bfc370d55d948`). Full02 amplo já preservado no dossiê; não confundir esse aceite parcial com família publicada.

| Vista | Fontes dentro de `assets/art/action_v6/hoe_family01/` | Registro preservado |
| --- | --- | --- |
| E | `body/right/layers01/{body_base,hands_front}.png`; clip `body/right/clip.json` | Atlas320×192/15 poses64×64; pivô32,60 |
| S | `body/down/layers01/{body_base,hands_front}.png`; clip `body/down/clip.json` | Atlas384×448; célula96×112, crop16,12,64,64; pivô32,60 |
| N corrigido | `body/up/layers02/body_base.png`; `body/up/clip_repair01.json` | Atlas384×448; célula96×112, crop16,14,64,64; pivô32,58 |

O atlas N corrigido tem SHA256 `8c4ffe22372cf1fbaa2e8969e8d94417a500aa1a4477482cc88f0d086973b5d1`: somente12 pixels cinza externos removidos, pele/cuff/contorno mantidos. N conserva camada única/oclusão autorada, sem inventar mão oculta. E/S têm partições complementares exatas. Todos os starts, pegas, flags e profundidades já estão no perfil02: 15 poses, **420/210ms**, escala56/jogo47; E encerra a última chave em fase1, S/N em0,99, com endpoints avaliados separadamente. Não importar475/140ms nem a geometria da picareta.

Equipamentos prontos em `equipment/{starter,copper,iron,lunar}/{east,south,north}.png`; manifesto `equipment/manifest_pending01.json`, SHA256 `7f59fa9173e09678b04000809dc0683d8a0b2dedc029e6761345ebe94396e13f`. E40×64/P14,42/S14,30; S48×80/P24,24/S24,36; N48×48/P12,36/S20,28. Materiais alteram somente a rampa metálica; preservar cabo/alpha/âncoras/segmentos. Pilotos próprios E/S/N: `50baadab-159b-4292-924f-d212c3065d84`, `c287ea38-ffbb-4e07-b38f-14d80169810f`, `212f1769-c5f6-4c39-adef-c595444a0bab`. Reparo N gratuito: `c73be000-c769-426d-b765-a369706698f6`; ledger atual15 operações gratuitas/0 IA/US$0, sem transportar saldo histórico21/24 ou mineração.

Próxima entrega concreta da frente de ações: plano/poses/fontes direcionais reais para W/NE/NW/SE/SW, depois autoria dos cinco corpos e ferramentas separadas compatíveis, com palmas medidas nos pixels e QA antes da integração. Não espelhar E, não usar corpos de mineração, não certificar anatomia oculta por socket. Qualquer geração nova precisa de escopo/ledger específico da coordenação; este handoff não gasta nem cria créditos. Publicação somente da família8×4 após seus gates próprios. As duas frentes acima retomam as dependências existentes assim que a coordenação encerrar BL-011.05 e liberar o freeze; nenhuma operação foi iniciada neste handoff.
