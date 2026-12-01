# Encaixe do novo corpo norte — preparação somente leitura

Esta nota não instala arte, perfil, builder ou runtime. A base experimental é `mining_nw_contact01/integration01/profile_pending01.json`, SHA `6f953cdabc391405d3570c3866f8e145038761a5b7bff860a54aadb6a2bb47a6`; a publicação normal continua EE1. Os aceites anteriores não se transferem ao novo corpo ou ao problema de costas relatado pelo usuário.

O autor prepara `assets/art/action_v6/mining_north_body_pilot01/raw01/00.png` até `04.png`, a partir do idle norte próprio SHA `20923741079e80e1d69a9d812a8f7d96dc2fbf1491d954b529bdb0646d9352a6`. Na consulta ao autor, o job `6b9bd7b4-3b9b-45c9-b560-294446aa808c` estava em processamento; ainda não havia fonte nova, partições, palmas observadas ou dataset de runtime escolhido. O esqueleto projetado é orientação de atuação, não testemunho de pele ou socket.

## Inventário que será substituído

Os cinco corpos atuais são regiões de dois atlas de 320×64, com canvas de 64×64 por quadro. Cada região usa `[64×índice,0,64,64]`. `body_base` está na profundidade0 e `hands_front` na20. Todas as secundárias estão inativas; seus `[0,0]` são sentinelas, não mãos reais.

| Quadro / autoria | Início; hold | Região x | Primária atual | Ferramenta atual |
|---|---|---:|---|---|
| K0 `load` | 0;100ms |0|35,9; pele observada `#fdb77dff`|`up_north_long`, visível|
| K1 `advance` |100;40ms|64|38,7; pele observada `#fdb77dff`|`up_north_long`, visível|
| K2 `contact` |140;40ms|128|33,35; **guia oculta**, RGBA nulo, não observada|`up_north_short`, oculta|
| K3 `followthrough` |180;220ms|192|33,36; **guia oculta**, RGBA nulo, não observada|`up_north_short`, oculta|
| K4 `recover` |400;75ms|256|43,41; pele observada `#c95125ff`|`up_north_short`, oculta|

Em todos os quadros atuais, `tool.origin` coincide com a primária, rotação0 e profundidade−10; as duas partes da ferramenta têm offsets0/−20, portanto ficam em−10/−30, atrás do corpo. A ocultação de K2/K3/K4 é explícita (`visibility_reason=authored_occluded`), não um efeito de ordem mundial.

Fontes renderizadas atuais, ambas em `assets/art/action_v6/mining_family01/body/up/layers/`:

| Fonte | SHA dos bytes PNG | SHA RGBA8 canônico do perfil |
|---|---|---|
|`body_base.png`|`c62b4ae99e08c11698939494bf13ac00af138093536d21399d61253a33e274c8`|`c23327025fa42be6dd699c7d480e944ab7bac7ad5446ba38415cb00f2d986fce`|
|`hands_front.png`|`30b6fa5b2aaf632dd82355761eef4a844821e81df5d1c05cef793bd66a21ca92`|`2eff6c3dc581947a0c375221285a405e67e1b2439388a75ece426a85bf02a632`|

Os originais históricos `body/up/raw01/00..04.png`, `palm_observations.json`, `clip.json`, atlas, recibos e perfis permanecem intactos. A candidata precisa fornecer cinco corpos próprios, e não preservar K0/K1/K4 antigos sem uma decisão explícita sobre o novo conjunto.

## Contratos preservados no piloto

Preservar literalmente total475ms, contato140ms, cinco slots/autorías, inícios0/100/140/180/400ms, `contact_frame=2`, canvas `[64,64]`, pivô `[32,60]`, registro `[0,0]`, `scale_height=56` e `contact_native=[32.0,15.914893617021278]`. As fases armazenadas são as atuais, incluindo sua representação float; não recalcular horários para encaixar a arte. A altura47 do herói permanece uma escala fixa de47/56, resultando em destino do corpo54×54; altura56 mantém64×64. Sem ajuste por alvo, câmera ou posição fracionária.

Também permanecem os sete outros clips, seus aceites e fontes literais; força/HP/custo/alcance/célula/evento de contato, input, relógios e capturas imutáveis; PNGs originais e geometria dos quatro tiers de ferramentas. A visibilidade, projeção, origem, rotação e profundidade de **cada nova pose N** ainda precisam de autoria/QA: não copiar as guias de camisa, nem tratar o toggle diagnóstico como rig aprovado. `contact_native` não é uma palma.

Há um vínculo de schema a decidir antes da montagem: o dataset atual é `BL01105_family01_up_raw01`, usado pelo clip e por oito descritores (`up_north_long` e `up_north_short` nos quatro tiers). A alteração mínima pode mantê-lo, com nova revisão/proveniência e estado pendente; um novo dataset experimental requer rebinding explícito desses oito metadados, sem mudar os PNGs/geometria. Não existe `up_north_middle` no perfil atual. Adicioná-lo seria um delta separado de quatro descritores, não herança automática do resolver temporário do diagnóstico.

## Entrega sugerida e sequência mínima

Usar o sibling já pertencente ao autor, `assets/art/action_v6/mining_north_body_pilot01/`: `raw01/00..04.png`, observações de palmas com SHA/coords/RGBA/máscaras reais, `layers01/{body_base,hands_front}.png`, recibos/ledger e um fragmento dos cinco quadros. Uma eventual montagem pode ficar em `integration01/profile_pending01.json`, somente após liberação da fonte e das partições. Caminhos são proposta; nenhum desses artefatos de integração foi criado por esta nota.

1. **Corpo nativo antes do rig:** ler cinco originais em1×/6×; identidade, nuca, alça/bolsa e roupa, ombros→cotovelos→punhos, inclinação/recuperação e apoio devem ser coerentes. Ausência de ferramenta pintada e cinco rasters distintos. Comparar carga→impacto→assentamento→retorno ao idle; um corpo parado com ferramenta visível não conclui atuação.
2. **Partições e observações:** união RGBA exata com o corpo aceito, nenhum overlap/perda/recolor; máscara da parte à frente justificada por anatomia, sem apagar cuffs para esconder erros. Palmas visíveis precisam de pixels de pele reais por quadro. Guia oculta continua explicitamente não observada; secundária só ativa se houver evidência. Preparar composição nativa e47/56 com as ferramentas originais e pegas fixas, tolerância2px apenas onde visível/ativa, sem fitted grip ou exceções por origem mundial.
3. **Perfil pendente e piloto real:** completar8×4 e índices exatos, com `review_status=pending` no novo clip/família e linhagem explícita. Com dois atlas novos substituindo os dois N antigos, o índice renderizado permanece50 fontes:48 mantidas+2 novas; remover só as referências não mais usadas, sem apagar arquivos históricos. Dez PNGs por pose/partição dariam58, não50. Raw/provas ficam na proveniência, fora do índice de texturas não referenciadas. Recalcular hashes PNG e RGBA8 canônicos (RGB zerado somente onde alpha0).
4. **Ensaio focado antes de ampliar:** root roda parser/fonte, precisão finita em47/56 e origens adversariais, depois Main real N/starter60 com dois ciclos completos→idle, vazio e minério, pedra registrada1×1 e normal. Registrar contato nominal140ms versus primeiro tick150ms, corpos/pegas/oclusão/working edge, HP/energia/evento único e fronteiras; olhar a sequência, não só K2. Se favorável, ampliar N aos quatro tiers e30/60/144, quatro minerais nos dois modos e perímetros grandes relevantes. N não resolve NE3 nem certifica NW por associação; a promoção geral continua retida até esses defeitos e os gates já combinados fecharem.

O diagnóstico estático anterior (`north_static01_review/manifest.json`, SHA `07e5b93d956269e83a697747a8304937665e9269e1170528ee9bab8e67066cb8`) conserva apenas a comparação de visibilidade/projeção no corpo velho; não fornece palmas observadas, máscara para corpo novo ou aprovação de contato/ciclo. Esta nota não exige nova publicação para executar o piloto isolado.

Referências de leitura: `design_north_body_pilot01.md` SHA `3d86c6720efdf97d720cf3dd4f90513b489d4514ef8cac17261c33af7929768e`; `mining_north_body_pilot01/skeleton_native01.json` SHA `45b38b8a0e87f51d9516dba50d1e59c7590feda8a01884538d29a8a3a7a868b4`; `request01.json` SHA `5a1ef969a4057bdf51f8d835462b565ce580d2c3840dd04c02453ceb68572a50`. Nenhuma execução Godot ou alteração de fonte/arte/perfil/runtime nesta entrega.
