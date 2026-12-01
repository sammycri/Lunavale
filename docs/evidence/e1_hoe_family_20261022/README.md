# BL-011.02 — transferência da enxada para o contrato atual

22/10/2026. **E/S/N em revisão integrada; família de oito vistas não publicada.** E1 continua aberta. Os pilotos históricos próprios foram transferidos para partições complementares e ferramentas rígidas intercambiáveis de quatro materiais; esta transferência precisa passar em Main antes da produção das outras cinco direções.

## Fontes

[Pacote e proveniência](../../../assets/art/action_v6/hoe_family01/README.md):15 poses por vista,420ms de duração/210ms de contato,12 ferramentas em três projeções. E/S foram separados em corpo e mãos dianteiras sem sobreposição/perda/recoloração. N preserva oclusão autorada. Quatro materiais mudam somente metal; cabo, alfa, canvas, pegas e geometria são idênticos entre tiers. Todas as17 fontes runtime foram conferidas. Não se reutiliza a cadência475ms da mineração.

A [revisão01](qa_sources01.md) reteve12 pixels cinza externos da pose2 norte. O sibling02 os removeu no Workbench gratuito; o [parecer02](qa_sources02_northrepair.md) aceitou a conexão restante de pele/punho/contorno. Zero outrosRGBA e37 fontes históricas intactos. Perfil02SHA256 `608ff7d939d8d64c01a0204ad785d2349e6738e73a55fbd55f1804ed13a81377`. A revisão e o perfil01 não foram sobrescritos.

## Execuções reais e limites

| Execução | Resultado | Alcance |
| --- | --- | --- |
| `current01_rejected` |233 falhas |196asserts mediam mão inativa ou ferramenta oculta;36 ignoravam regeneração após700ms;1 revelou resíduo real no término exato420000µs |
| `current02` |108.752checks serializados/108.753 no terminal,0falhas |108casos,36combos vista/tier/taxa,6guards,10.955estados;30/60/144Hz;vazio/compatível/incompatível;dois ciclos |
| `capture02` |39.487checks serializados/39.488 no terminal,0falhas |36casos/3.731estados;936PNGoriginais60Hz dos12combos válidos;12cards de endpoint separados;30/144Hz só lógica |

A diferença de um check é a confirmação final de escrita do relatório, executada depois de serializar sua contagem e confirmada no log. Os [arquivos comprimidos](archives01/index.json) preservam os JSONs literalmente e seus SHA, incluindo a tentativa rejeitada. [Log lógico](run_logs/hoe_current02.txt), [logGPU](run_logs/hoe_capture02.txt). PNGs inteiros continuam em `test-results/hoe-family-20261022/capture02/`; os arquivos não são recortados, retimados ou substituídos por pranchas. O harness registra hashPNG; não se alega hashRGBA pré-encoder.

O teste usa título/prólogo/InputEvents e saves isolados. Spawn/terreno/equipamento iniciais são fixtures declaradas; depois a aproximação ocorre por input. O perfil existe somente na memória de revisão; o manifesto normal é restaurado e o save pessoal não é acessado. Perfil/fontes/código permanecem estáveis em cada execução. São provas de integração controlada, não playtest humano, campanha, performance/dispositivos ou aprovação artística.

Um ledger independente prevê energia/repouso/fome/buff/teto antes de cada passo, com regeneração6/s ou2,5/s conforme condição e custo3 só no primeiro efeito válido. O segundo gesto no mesmo solo, vazio e incompatível continuam sem custo/efeito extra. Não zerar repouso ou desligar regeneração para fazer o teste passar. Grip mantém2px somente para ferramenta visível; segunda mão exige também `secondary_active`. Flags e medidas, inclusive não aplicáveis, são registradas.

A correção real no relógio genérico elimina apenas resíduos positivos≤1ns. Os limites209999/210000µs e419999/420000µs permanecem literais; não se antecipou contato nem se alteraram fases. Pausa, cancelamentos, slot/direção/tier capturados e baixa energia mantêm guards próprios.

## Próximo gate

Revisar visualmente os936frames/pares e12endpoints, com crops fixos incluindo ator, ferramenta e tile. Conferir contato210ms, pernas, pegas, oclusão e retorno ao idle nos12combos. As15 poses são decodificadas separadamente; a última fase1.0 de E não precisa ser fabricada como um frame ativo em cada taxa. Verificar precisão adicional em47/56 e posições fracionárias antes da expansão dependente. Somente depois produzir W/NE/NW/SE/SW; publicar a família inteira após revisão das oito vistas e quatro materiais.


## Bloqueio de seleção detectado e corrigido

A [revisão integral02](qa_capture02_review.md) encontrou80 chaves atrasadas:72 na matriz e8 nos guards. Aos150/300ms de60Hz e300ms de30Hz, a expressão `1 - timer / duration` podia ficar poucos ulps abaixo do início autorado. Portanto o gate técnico02 acima não bastava para aceitar o ciclo. Não era atraso observado no contato210ms ou no fim420ms.

O teste puro reproduziu5falhas em347checks, guardadas em `semantic_boundaries01_rejected.json` e seu log. A comparação do índice em `SemanticMotion.decode_sample` agora admite somente ruído de1e-14 da fase (4,2femtossegundos em420ms). Fase retornada, fontes, starts, duração e contato permanecem iguais. As347verificações passaram depois, incluindo1µs antes/exato/depois de cada limite de30ms e o relógio subtrativo nas três taxas. A [revisão independente do decoder](qa_decoder_roundoff01.md) também reproduziu as5falhas/0após em187comparações. Isso é diferente do snap≤1ns do encerramento genérico.

`current03` repete os108casos/6guards/10.955estados sem falhas. `capture03` repete os36casos/936originais60Hz/12cards separados, também sem falhas técnicas. A [revisão gráfica03](qa_capture03_review.md) aceita **somente o lote E/S/N×quatro materiais**:12pranchas/380recortes,48PNGs mudados exatamente nas fronteiras corrigidas,12endpoints idênticos aos02; auditoria12.767/0 e oráculo lógico independente29.919/0. Não publica família parcial nem aprova cinco direções ausentes. [Arquivos03 e precisão preservados](archives02/index.json).

A precisão finita `precision02_02` passou9.094.953checks/901.176preparações/360grupos:15poses×3vistas×4tiers×47/56 em frações e quadrantes positivos/negativos, com probes dos arredondamentos. Os limites continuam2px conforme flags; nenhuma origem é ajustada. A tentativa02_01 reteve3 preflights antes de preparar poses: comparava arrays JSON de númerosfloat a arraysint. A correção compara componentes e declara canvas64, fonte E64×64/SN96×112 e os recortes64×64 próprios; arte/runtime não mudaram. Não confundir célula fonte com canvas da animação. Não é prova universal de posições nem desempenho. A revisão independente da precisão está em andamento.

Estado atual: fonte02, ciclo integrado03 e precisão técnica favoráveis; aguardam fechamento da revisão de precisão e regressão ampla na nova fonte antes de liberar as cinco vistas faltantes. Não houve geraçãoAI/custo novo ou publicação.


O [parecer de precisão](qa_precision02_review.md) aceita o estudo finito:9.493checks independentes/0,360identidades,901.176preparações recalculadas e69fontes exatas. Máximos aplicáveis de pega:1,431px primária/1,482px secundária; diagnósticos de mãos inativas/ocultas ficam separados. Não houve replay de todas as preparações nem prova universal de origens. O primeiro auditor reteve uma comparação decimal deJSON versusVector2float32; a saída metodológica anterior e o sibling corrigido foram preservados. Falta a regressão ampla corrente para liberar a produção das cinco vistas; a família continua parcial e não publicada.


A regressão ampla corrente [Full02](../e1_tile_alignment_20261022/full02_gate.json) passou67suítes+importação,0falhas/avisos e17.093fontes estáveis após a correção do decoder e do launcher. Configuração pessoal permaneceSHA256`5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06`. Catálogos normais não foram trocados; E1 continua aberta e nenhuma exportação foi produzida. A autoria ativa das diagonais não está incluída nesse snapshot; cada novo perfil exigirá seu gate opt-in próprio.
