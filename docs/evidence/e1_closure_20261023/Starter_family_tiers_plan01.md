# Picaretas — oito starters, master conjunto e três tiers restantes

23/10/2026. **Inventário/plano, sem geração, engine, promoção ou publicação.** Foram lidos os oito fixtures atuais, quarenta registros de equipamento e oito PNGs próprios; hashes de fixtures/fontes foram conferidos antes/depois. Detalhes completos por chave, IDs, retângulos, pegas, arestas, giros, depth, flags e segmentos estão em [Starter_family_tiers_inventory01.json](Starter_family_tiers_inventory01.json), SHA `759e8c17…936f095b4`.

O [handoff de tiers02](Pickaxe_tier_handoff02.md), SHA `df72559e…366481ef`, continua referência da lacuna: os upgrades históricos foram recolorações de quatro rasters/17aliases por tier. Isso não constitui quatro tiers próprios das oito vistas novas. Suas menções NE/NW/W em autoria são um retrato anterior; o inventário abaixo fixa as fontes novas atuais, sem reescrever o histórico do colega.

## Fontes starter imutáveis neste corte

K0–4 = carga, avanço, contato, assentamento, recolhimento. Todos são starter; os fixtures conservam seus estados pending/flags originais. Aceites focais posteriores estão em pareceres externos e não autorizam editar esses JSONs para parecerem uma família já aprovada. N/S/SE/SW/NE/NW/E têm Main focal favorável no escopo dos respectivos pareceres; W possui fonte/ciclo e Main coletado pela root, com fechamento independente do Main ainda pendente neste corte. Nenhum desses gates é master conjunto ou rig global.

| Vista | Fixture atual / SHA inicial | dataset_id | view_id nas cinco chaves | GeometriasK0–4 | PNG próprio / SHA inicial |
|---|---|---|---|---|---|
| N/up | [north_human_pilot02/fixture_pending01](../../../assets/art/action_v6/mining_north_human_pilot02/fixture_pending01.json) `8cd00919` | BL01105_N_Lunavale_starter01 | north_load, north_advance, north_contact, north_settle, north_recover | N,N,N,N,N | tool_lunavale01/source01 `891ecb14`;240×64 |
| NE/up_right | [northeast_projection01/fixture_pending01](../../../assets/art/action_v6/mining_northeast_projection01/fixture_pending01.json) `297ab11a` | BL01105_NE_Lunavale_starter01 | ne_load, ne_advance, ne_contact, ne_settle, ne_recover | A,A,C,C,C | tool01/source01 `3f5bf0fe`;200×56 |
| E/right | [east_retention01/fixture_pending02](../../../assets/art/action_v6/mining_east_retention01/fixture_pending02.json) `cf60959b` | BL01105_E_own_retention01 | e_load, e_advance, e_contact, e_settle, e_recover | A,A,A,A,A | action_v5/equipment/pickaxe_short_tail01/east.png `744523ff`;40×56 |
| SE/down_right | [southeast_projection01/fixture_pending01](../../../assets/art/action_v6/mining_southeast_projection01/fixture_pending01.json) `55781998` | BL01105_SE_Lunavale_starter01 | se_load, se_advance, se_contact, se_settle, se_recover | A,A,A,A,A | tool01/source01 `e4b3568c`;200×56 |
| S/down | [south_projection01/fixture_pending01](../../../assets/art/action_v6/mining_south_projection01/fixture_pending01.json) `f18c4dfd` | BL01105_S_Lunavale_starter01 | south_load, south_advance, south_contact, south_settle, south_recover | A,A,A,A,A | tool01/source01 `42a7a93e`;200×56 |
| SW/down_left | [southwest_projection01/fixture_pending01](../../../assets/art/action_v6/mining_southwest_projection01/fixture_pending01.json) `49b8b9b5` | BL01105_SW_Lunavale_starter01 | sw_load, sw_advance, sw_contact, sw_settle, sw_recover | A,A,B,B,C | tool01/source01 `2a0029a6`;200×56 |
| W/left | [west_projection01/fixture_pending01](../../../assets/art/action_v6/mining_west_projection01/fixture_pending01.json) `4affd61b` | BL01105_W_Lunavale_starter01 | w_load, w_advance, w_contact, w_settle, w_recover | A,A,B,B,C | tool01/source01 `9eba619b`;200×56 |
| NW/up_left | [northwest_projection01/fixture_pending01](../../../assets/art/action_v6/mining_northwest_projection01/fixture_pending01.json) `51d3d61f` | BL01105_NW_Lunavale_starter01 | nw_load, nw_advance, nw_contact, nw_settle, nw_recover | A,A,C,C,D | tool01/source02 `b17b0e62`;200×56 |

Os caminhos completos de PNG e IDs individuais de equipamento estão no inventário. E mantém o raster próprio744523ff já avaliado, referenciado cinco vezes; não são cinco desenhos novos. NWsource01 não existe: a tentativa01 foi recusada antes do render, e source02 é o primeiro original real. Não renomear/copiar para ocultar esse histórico. Nenhum estudo provisório, imagem do usuário ou raster Stardew pode entrar na família.

## Geometria por chave, sem esticar canvas

Escala nominal de equipamento56 em todas as classes; canvas do corpo64/pivô32,60/registro0,0 seguem os fixtures. A origem do crop avança por slot na PNG, sem alterar os anchors locais. N tem slots48×64; seis PNGs novos usam slots40×56 com padding transparente; E mantém sua PNG única40×56. Não esticar os crops48/44/40 para56, nem N para40×56, nem fazer fit pela bbox. Normalizar o tamanho da prancha de revisão não autoriza modificar a arte.

| Classe | Crop nativo | P | S | Segmentos literais: rect local / depth_offset |
|---|---|---|---|---|
| N |48×64|23,58|25,52|ausentes; preservar ausência e contrato específicoN |
| A |40×56|14,32|14,24|[0,0,40,33]/0 + [0,33,40,23]/−20 |
| B |40×48|18,35|20,28|[0,0,40,36]/0 + [0,36,40,12]/−20 |
| C |40×44|17,29|20,23|[0,0,40,30]/0 + [0,30,40,14]/−20 |
| D |40×40|14,22|17,18|[0,0,40,23]/0 + [0,23,40,17]/−20 |

As flags corporais e a proveniência da mão escondida continuam por quadro; guia local opaca não certifica palma corporal. Não unificar giros/depths nem inventar segundo braço. Clock de gameplay475ms, contato190ms emS/SE/SW e140ms nas demais; o transporte nativo de480ms não substitui esse relógio. K2/K3 só podem repetir a ferramenta quando a orientação/pegas realmente coincidem.

## Ordem e critérios de saída

1. **Master starter conjunto.** A bancada conjunta das oito vistas em construção pelo integrador é o próximo gate próprio. Reutilizar fontes/capturas válidas pinadas, sem transferir seus aceites: ler as oito atuações juntas, referência lateralE e material/cabeça/cabo nos contextos próprios1×/47px. Conferir contraste, proporção, ponta longa/contraponta, encaixe, cabo, mão/oclusão e continuidade entre direções. E tem contorno atéy37 comP32, cinco linhas de cauda nativas; as sete fontes novas têm duas. Isso pede comparação com mãos/profundidade na composição, não rejeição por contagem, corte automático ou reabertura silenciosa do aceite focalE. Registrar qualquer ajuste necessário como novo candidato, preservando fontes/gates anteriores. **Saída:** oito starters coerentes visualmente como a mesma ferramenta, parecer independente conjunto e pendências de master/rig que afetem a propagação resolvidas; nenhum tier propagado de uma vista ainda retida.
2. **Contrato de montagem/reader novo.** O reader histórico [mining_family.gd](../../../scripts/review/mining_family.gd) exige quatro tiers completos, IDs `direction_projection`, quatro tamanhos legados e arestas antigas fixas. Não aceita diretamente os IDs `north_*`/`se_*`, N48×64 ou as arestas factuais novas. A revisão conjunta pode consumir a coleção dos oito fixtures isolados. Para o perfil master será necessário reader/adapter **novo e versionado**, revisado independentemente, que ligue cada chave ao contrato geométrico pinado de seu fixture. Preservar o reader antigo e suas recusas; não relaxar o contrato para aceitar qualquer geometria nem fabricar copper/iron/lunar duplicando starter para passar `incomplete_tiers`. **Saída:** validação de fontes/corpos,40IDs únicos, relógios e geometria por chave, com negativos significativos de tier incompleto, troca de fixture, P/S/crop/segmento/aresta/hash indevidos.
3. **Pilotos de identidade dos três upgrades.** Após o master starter, desenhar cobre/ferro/lunar primeiro em projeções lateral, frontal e de costas, tendoE/S/N como referências próprias. São nove estudos de tier novo, não nove aceites nem a família pronta. Julgar material/forja/encaixe em1×/47px e no encurtamento mais difícil doN; a paleta isolada não basta. **Saída:** cada tier reconhecível pela construção, com fronteira de material clara e hardware que não vira ruído, pá/machado ou brilho sobre mãos.
4. **Expandir às oito vistas e cinco chaves.** Autorar faces por ângulo, conservar corpo/rotações/custos/pegas/segmentos, sem espelhar uma PNG ou aplicar recolor automático a32combinações. PNG/receita nativos e recibo por tier/vista fixam fonte, slots/crops, P/S, aresta factual, paleta, conectividade e cauda. Detalhes de forja podem mudar dentro do volume aprovado; alteração útil de silhueta/aresta exige novo contrato e validação de contato, não ajuste para coincidir com alvo. **Saída:**32combinações vista×tier completas e coerentes, cada uma com fonte e gate próprios.
5. **Perfil completo, validação afetada e publicação.** Montar em caminho novo, mantendo os fixtures originais. Exercitar troca de tier no mesmo gesto/pose, negativos de seleção, entrada livre e contato conforme grade, oclusão e retorno sem resíduos; cobrir30/60/144 e tamanhos/alvos exigidos pela matriz BL-011.05. Reusar provas anteriores apenas quando os dados/comportamento são idênticos e o reuso estiver explícito; toda nova ponta/apresentação precisa da leitura correspondente. N continua sem certificação óptica de mãos/contato escondidos por mero efeito contado. **Saída:** parecer artístico conjunto dos quatro tiers, integridade/rig/clock/contato aprovados nos escopos obrigatórios, todas as dependências do backlog satisfeitas e publicação única com rollback. Nenhuma mudança do pointer normal até esse gate.

## Identidade de materiais a desenhar

| Tier/dado | Construção própria proposta, além da rampa de cor |
|---|---|
| starter/0 | Metal de trabalho simples e bevel discreto; referência comum aprovada das proporções |
| copper/1 | Facetas de forja quente e pequeno encaixe/rebite central próprio; acabamento cobre legível nas faces estreitas |
| iron/2 | Colar de união reforçado e bevel metálico mais definido, com acabamento frio; não engrossar haste/empunhadura |
| lunar/3 | Motivo lunar pequeno no encaixe e luz turquesa contida em faces; hardware próprio, sem aura que esconda contato/mãos |

São propostas de autoria, não novos pixels aceitos. Conservar coordenadas e material de apoio das pegas, cabo curto e volume reconhecível ao trocar tier. Não usar a aparência como pretexto para aumentar alcance, trocar a orientação da madeira ou regenerar o personagem.

## Dados para troca de equipamento e perfil novo

Manter o gesto corporal separado de equipamento, como no contrato atual de [SemanticMotion](../../../scripts/semantic_motion.gd): `equipment[family][tier_key][view_id]` resolve textura/rect/pegas/aresta/segmentos e o clip escolhe `view_id` por chave. No perfil de revisão familiar, o mapa correspondente é `equipment[tier_key][view_id]`; `directions[direction].clip` continua independente de tier. As chaves `starter,copper,iron,lunar` correspondem a0–3. Assim, trocar tier altera a ferramenta; a mesma animação corporal continua válida.

Caminho proposto, sujeito à coordenação: `assets/art/action_v6/mining_lunavale_family01/`. Primeiro um `starter_sources01.json`/manifesto de coleção pinando oito fixtures+gates e contratos por chave, **sem fingir ser perfil completo**; depois `profile_pending01.json` somente quando houver os quatro mapas de equipamento reais. Preservar os40view_ids e dataset_ids corporais individuais ou declarar qualquer remapeamento somente na cópia nova, com equivalência verificável; não editar os fixtures congelados. Unir `source_hashes` e hashes de pixels canônicos sem aceitar colisão de caminho com hashes diferentes, referindo corpos existentes uma única vez. Guardar proveniência fixture/recibo/receita nativa por entrada e decisões de QA por fonte/coorte.

O assembler/reader novo terá revisão própria antes de consumo; ainda não foi implementado por este inventário. A promoção final deve registrar os gates reais na cópia nova, sem transformar todos os falsos/pending antigos em aprovação por declaração. Este plano não fecha BL-011.05, não altera outros cartõesE1, não produz arte, não executa testes no motor e não publica uma família parcial.
