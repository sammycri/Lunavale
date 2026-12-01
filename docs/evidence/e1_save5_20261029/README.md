# BL-012.03 — integração de exploração e Save5

29/10/2026. Continuação autorizada após `db474b74`. Este registro é evidência de execução; o [backlog único](../../21_backlog_producao.md) mantém prioridades e conclusão. **Estado final deste incremento: Save5/Game/World/Main integrados e aprovados no checkout normal; importação + 80 suítes concluídas sem falhas e gate independente final com 1.770 verificações/0. BL-012.03 e E1 continuam abertos para seus demais critérios.**

## Promoção e confirmação corrente

O [QA independente do candidato](compatibility_source01/candidate_QA01.json), SHA `249a258d…`, aprovou o snapshot isolado com975 verificações/0, campanha80,757 fontes e auditoria dos relatórios. O [recibo de promoção](publication_source01/promotion01.json), `211469a0…`, confirma cópia exata de42 fontes/UIDs e45 evidências para o checkout original. Save5 está ativo, V1 continua a geração padrão, o catálogo mineral permanece kit_v1 e a configuração pessoal foi preservada. O comando normal foi encaminhado ao [contrato80/V6 selado](runner_source02/README.md).

A campanha `normal_release80_01` concluiu importação e 80 suítes pelo comando canônico no checkout normal: wrapper `Passed=true`, worker80/80, zero falhas, 755 fontes antes/depois iguais e 25 estados de relatórios fixos preservados. SHA do wrapper report: `45b9e559…`; do worker report: `ddb1b87d…`. Os [dois arquivos lossless e recibos](archives01/README.md) preservam 492 arquivos do checkout isolado e 268 do normal, inclusive tentativas rejeitadas. O [gate independente final](compatibility_source01/normal_publication_QA01.json), SHA `29ab0011…`, aprovou a publicação normal com 1.770 verificações/0, conferindo bytes promovidos, recibos/logs, restauração, protocolo do shim e membros dos arquivos recuperáveis.

O [shim canônico recebeu um ajuste após a rodada](publication_source01/shim_exit_repair02.json), de `798a2309…` para `3fe233ed…`, somente para inicializar/encaminhar o status do subprocesso. Não houve mudança de Game ou dos argumentos das suítes. O [protocolo focal independente](compatibility_source01/shim_protocol_QA01.json) aprovou os oito casos sem falhas; a rodada80 anterior continua vinculada aos seus bytes reais, sem ser apresentada como execução do shim posterior. O [plano documental](publication_plan01.md) mantém a ordem dos próximos pilotos visuais.

Checkpoint local `869033ac8fe1f9a83cc71be999b9068b0a8a8427`: os [187 arquivos do incremento foram comparados byte a byte com os objetos Git](publication_source01/checkpoint_verification01.json). A configuração pessoal foi excluída do commit e mantém seu hash anterior. O [estado dos dois diretórios de trabalho](publication_source01/workspace_status01.json) orienta a retomada pela pasta original; o checkout isolado permanece preservado porque o aplicativo recusou remover o checkout principal anexado.

## Referência anterior preservada

Antes de modificar os consumidores, `capture_save_v4_compatibility.gd` executou no Game4 original. O [save V4 literal](legacy_v4_fixture01/legacy_v4.json), SHA `2cbb5767…`, e as [expectativas anteriores](legacy_v4_fixture01/expected_progress.json), `ada0df6d…`, preservam dois pisos com HP parcial, recursos/baús/inimigos removidos, campanha, social, inventário, RNG e recibos pagos/pendentes. O [recibo](legacy_v4_fixture01/capture_report.json) tem 22 checks anteriores à escrita e o console confirmou o 23º check de escrita. Não é uma expectativa regenerada depois da implementação nova.

[Oito fontes anteriores congeladas](baseline01/manifest01.json) e o checkpoint `db474b74` permitem recuperar o contrato anterior. A configuração pessoal permanece em `5bb294f9…`. O desenvolvimento e a primeira campanha nativa ocorreram no checkout gerenciado `C:/Users/Sammy/.codex/worktrees/e1-save5-consumers/Lunavale Game`; os agentes escrevem novas fontes e os pareceres no checkout original, sem executar o motor.

## Integração preparada

- A facade [versionada](state_source01/README.md) fixa gerador, seed efetiva, dia, modo, capacidades e tamanhos por exploração, antes de interpretar ordinais. V1 continua o padrão, inclusive em andares ainda não visitados de um save antigo. Records V1 conservam os sete campos; V2 usa o codec com contexto completo.
- O Game candidato aceita Save1–5, migra V4 estruturalmente para Save5/schema2 e conserva o fluxo de JSON real, temporário validado, backup e rename. A recuperação legada com retorno à superfície fica restrita aos formatos antigos; formatos novos desconhecidos recusam sem reaplicar ordinais.
- World recebe minério/baú e Main recebe inimigos pela projeção validada. O layout nativo V2 permanece intacto, sem campos `cell` artificiais. Uma entidade 2×2 conserva um ID/HP e sua reserva integral.
- Dano, energia, remoção e recompensa continuam nas transações reais existentes. Um cache privado liga cada piso ao contexto completo; uma cópia privada atesta o estado antes de usar o caminho rápido. Mudança pública exige validação integral e invalida os vínculos. Carregar/salvar continuam validando o estado inteiro.

Selecionar V2 continua exigindo uma exploração nova com seleção explícita antes do primeiro piso; o percurso de prova usou slot isolado. Esta entrega não publica arte grande de cobre nem muda a distribuição mineral padrão. O aceite de mineração 8×4, as animações parciais de enxada e os demais gates de E1 mantêm seus escopos próprios.

## Resultados focais já observados no checkout isolado

| Prova focal registrada | Resultado e escopo daquela rodada |
| --- | --- |
| Facade `facade04` | 504 verificações, 19 casos, zero falhas; 18 oráculos V1, 14 upgrades dentro do domínio e quatro recusas de seeds fora do domínio de Game |
| Compatibilidade histórica `compat03` | 131/0; V4 real → load sem reescrever → Save5 com backup V4 literal → nova instância; campos de progresso e futuro piso V1 preservados |
| Main real `main04` | 188/0; caminhada e Space, HP2→1, salvar pelo menu, destruir/reabrir/Continuar, outra célula HP1→0, +1 cobre/+8XP uma vez, gesto vazio e quatro células livres |
| Especificação Save5 `save5_03` | 180/0, sem erros no console; mantém os controles anteriores e acrescenta as recusas estritas de schema2 |
| Cache `cache_guards01` | 49/0; corrupção pública e privada controlada recusada sem efeito parcial; aliases e troca legítima de estado exercitados |
| Codec público | 33 tipos inválidos recusados e regressão anterior 33.733/26 casos aprovada; formato/digest dos layouts não alterado |

O Main usou a picareta publicada e todos os inimigos gerados ativos, sem mover ator/minério, injetar dano ou limpar entidades. A geometria mineral legada é uma fixture funcional explícita: **não é aceite visual de cobre 2×2**. Os handoffs de [Main](main_flow_source01/README.md), [compatibilidade](compatibility_source01/README.md) e [runner06](runner_source02/README.md) distinguem fonte proposta, execução e revisão. O [runner05](runner_source01/README.md) e suas rodadas73 permanecem históricos.

O benchmark de transações com 12 pisos registrados encontrou medianas de 58 ms em V1 e 286 ms em V2 no caminho que revalidava tudo por golpe. O caminho com estado atestado e vínculo privado reduziu as medianas para 0,25 ms e 2,02 ms, respectivamente, no mesmo ensaio de oito golpes por caso. Esses números são CPU nesta máquina, sem renderização; não homologam FPS, aparelhos ou todas as sementes. As fontes e medições anterior/posterior são preservadas na execução isolada.

## Falhas que permanecem registradas

O primeiro import/parse identificou `namespace` reservado e chamadas internas de `floor` resolvidas como builtin; as APIs foram renomeadas para `floor_identity`/`resolve_floor`. Um tab ausente também impedia compilação. Nenhuma dessas fontes recebeu aceite de execução. O teste ainda tentou um andar `1000001`, fora do contrato persistido; foi corrigido para provar o andar não visitado `999999` e a recusa explícita do limite excedido.

O Main01 expôs uma falha real: versões numéricas vindas de JSON não passavam na busca tipada `in [1,2]`; “Continuar” sumia apesar de o save ser válido. A guarda agora exige inteiro válido e converte antes da busca. O Main02 detectou uma comparação de inventário no harness entre mapas int/float de valores iguais; o sucessor compara o domínio numérico integral sem perder chaves ou valores.

Controles de corrupção expuseram comparações Variant/string que emitiam SCRIPT ERROR apesar de um relatório aparentemente favorável. Foram acrescentadas guardas de tipo na facade e no codec público; um relatório PASS sem console limpo é retido. A primeira regressão ampla parou em agricultura: a recuperação de uma casa bloqueada havia ficado somente no ramo legado; a regra voltou também ao ramo Save5, e o teste original passou 729 checks.

## Fechamento funcional e próximos gates

Campanha isolada80, QA975/0, cópia exata, importação + 80 normais e gate independente final1.770/0 concluíram este subincremento de persistência e consumidores. O Game e o padrão V1 estão publicados; arte mineral nova não foi publicada. O próximo trabalho de BL-012.03 é a fonte própria de cobre 2×2 e seu piloto visual no piso de prova, depois ferro/cristal grandes e composição do conjunto. Enxada W segue em paralelo após resolver a hipótese mão/cabeça, sem chamar insumo conceitual de ciclo aprovado. E1 continua aberta; não houve exportação.
