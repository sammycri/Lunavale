# Master visual inicial e sessão 31

23/10/2026. E0 concluída; E1 aberta; E2 não iniciada. Este registro agrega evidência concluída, sem substituir o [backlog único](../../21_backlog_producao.md).

O [master visual dos oito starters](starter_family_review01/GPU_QA02/review01.json), SHA `caa70897…644325`, recebeu aceite independente limitado: 2.291 verificações sem falhas, 73 PNGs comparados à leitura da GPU, 36 pares e 74 fontes estáveis. A nova fonte E resolveu o excesso de volume que reteve a primeira coorte. O [Main E02](../e1_tile_alignment_20261022/qa_E_Main02_review.json), com 3.570 verificações independentes sem falhas, confirma a ferramenta em dois contextos minerais, no vazio e no recolhimento. Os sete outros fixtures e respectivos gates foram preservados literalmente; a [QA de dados](starter_family_review01/manifest03_data_qa/review01.json) passou em 940 verificações. A fonte E anterior, a primeira coorte e seus gates permanecem como histórico.

Esse aceite libera os estudos de cobre, ferro e lunar em E/S/N e o adapter versionado de revisão. Continuam pendentes as 32 combinações, o rig global, o contato oculto, as matrizes afetadas e a publicação. O ponteiro normal continua `dc0eaa816b06d3cae50b14b24bf61a4e2ad78594cf62672f0a0d6f42c5a74033`; nenhuma exportação foi feita.

A parada [Run3/left](Run3_AI_controller01_qa/review01.json), SHA `75cc0c58…b5716`, recebeu aceite focal: 333 verificações no headless limpo, 584 na execução gráfica e 732 na QA, todas sem falhas; foram registrados 251 quadros e 42 transições entre poses. A rota R3 → W0 normal → AI1 → AI4 → repouso literal usa 205 ms. O job AI completo foi retido por giro frontal excessivo; a seleção explícita aproveita somente os quadros 1 e 4 após revisão estática e temporal. Run0 e os outros índices não herdam o aceite. A primeira execução, com seis erros de PNG não importado, foi retida; a importação nativa Godot e o reteste limpo permanecem registrados.

A [sessão 31](../e1_animation_session/current31_20261023/qa_review01.json), com 226 verificações independentes sem falhas, abre em headless e Windows com 48 fontes estáveis e progresso separado. Trinta definições anteriores foram preservadas; só W3 entrou. A recusa inicial de integração foi reproduzida: JSON converte `3` para Float, e a igualdade de arrays com o inteiro literal falha. A fonte 02 verifica tipo numérico finito, integralidade e índice exato, preservando gate e candidata; as tentativas anteriores foram mantidas. O teste de abertura usa os botões de título e prólogo por input e restauração por API; não pressiona F8 nem reproduz todas as 31 paradas.

Revisão experimental disponível:

- `./tools/play.ps1 -MiningFamilyReview`: oito starters lado a lado, em 1×/2×, com pausa, avanço por quadro e controle de velocidade, sem mundo ou progresso.
- `./tools/play.ps1 -AnimationReview`: 31 de 64 paradas, dash em oito direções e enxada parcial; restam 33 paradas, sem publicação normal.

Nenhuma dessas sessões constitui a família final do jogo. BL-011.02/012.03 e o fechamento de E1 continuam dependentes dos critérios completos de BL-011.05 e das demais frentes registradas.
