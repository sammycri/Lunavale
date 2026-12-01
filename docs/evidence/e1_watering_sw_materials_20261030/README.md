# Rega S/W4 — lote conjunto de fonte

Os ciclos sul03 e oeste02 foram aceitos pela coordenação no parecer independente `e1_watering_sw_cycle_20261030/independent_successor_review03/review03.json` (126 verificações sem falhas). Este lote expande **apenas as ferramentas** para cobre, ferro e lunar. Não cria Main individual, modifica Core/Game/catálogos normais ou publica parcialmente.

Workbench manual gratuito `3f9475e0-1127-43be-b165-bbeb7b35d1ce`: seis vistas, duas projeções por vista, canvas40×36; exports nativos em `watering_{south,west}_pose01/materials01/{copper,iron,lunar}/`. Cada `full.png` é atlas80×36. Não há IA paga, pintura local, rotação, esticamento ou recorte de alfa. Os PNGs nativos são usados diretamente, sem reconversão de arte.

Sul tem472/487 pixels opacos nas duas projeções; oeste452/405. Todos os pixels opacos e todo alfa coincidem literalmente com o respectivo starter. As onze cores de cada rampa são exatamente os mapas oficiais E/N, verificados pixel a pixel. Retêm-se os mesmos retângulos, datasets, densidade, duas pegas e bico por projeção. `source_checks01.json` contém101 verificações literais sem falhas.

O perfil conjunto `assets/art/action_v6/watering_sw_family01/profile_pending01.json` tem oito pares direção/material e16 entradas de projeção. Corpos, atlas, camadas, relógios e flags de S03/W02 são literais; o último quadro sul continua reutilizando o retângulo inicial. `fluid_by_direction`, `timelines_by_direction` e `accepted_stills_by_direction` conservam os dados físicos próprios de cada vista, sem inventar um plano global de água. O relógio compartilhado continua420/210ms, água210..290.

O harness `review_watering_south_west_materials01.gd` deriva da galeria de ciclos já validada e reaproveita seus guards completos/compositor/cache forte. Valida cada direção/tier antes do decoder; o namespace starter temporário é apenas adaptador da validação, e os decoders leem sempre o tier real do perfil não modificado. As ferramentas são trocadas sem redesenhar corpos.

Ensaio conjunto:576 composições numéricas (2vistas×4tiers×12chaves×3origens×2alturas), limites1µs e amostras puras30/60/144Hz. GPU:96 cartões reais47px em quatro páginas24chaves, crops literais2×, regressão54RGBA K0/K11 nas duas vistas e comparação sul com o normal standalone capturado no probe. A amostragem de fonte não é Main, desempenho de FPS ou gameplay. Sem input, gasto, solo, save pessoal ou instalação normal.

`preflight01.json` registra532 verificações adicionais de **autor**, sem falhas; não é revisão independente nem aceite óptico. `source_freeze01.json` fixa69 fontes explicitamente necessárias e protegidas; `handoff01.json` entrega CLI/hashes para root fazer check-only, importação dos seis PNGs novos e headless/GPU. Outro agente deverá revisar os originais antes do aceite.

Após o gate de fonte, S/W4 poderá integrar a família de rega8×4. A validação Main será conjunta para a família inteira, com os demais gates de input/solo/custos/tier/FX/Save5; não se repetirá um Main por material ou vista sem defeito novo concreto. Nada deste lote conclui E1.
