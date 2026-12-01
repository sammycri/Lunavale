# Save5 — plano de promoção e próximos gates

29/10/2026. Preparação documental solicitada pela coordenação. **Plano, não aceite:** este documento foi escrito enquanto a campanha80 isolada ainda rodava; os textos condicionais abaixo preservam aquela decisão, sem substituir um parecer técnico. Atualização posterior: a campanha isolada foi aprovada no [QA975/0](compatibility_source01/candidate_QA01.json) e a [promoção exata](publication_source01/promotion01.json) integrou Save5/Game/World/Main no checkout original. Atualização seguinte: `normal_release80_01` concluiu importação + 80 suítes sem falhas; os arquivos recuperáveis estão em [archives01](archives01/README.md). Atualização final: o [gate pós-promoção](compatibility_source01/normal_publication_QA01.json), `29ab0011…`, aprovou a publicação normal com 1.770 verificações/0 e protocolo focal do shim aceito. Os blocos condicionais abaixo permanecem como histórico da decisão; o estado corrente aprovado está no README/backlog e no dossiê. README/backlog foram reconciliados somente nesse estado comprovado, a pedido da coordenação; nenhum motor, arquivo de jogo, runner ou inventário selado foi alterado nesta tarefa.

O [dossiê de execução](README.md) registra os resultados focais e as tentativas retidas. O [contrato06](runner_source02/README.md) estabelece 70 posições históricas mais dez focais, três sucessores explícitos Save5/social e os pins do snapshot. Este plano não concede aprovação aos scripts ou aos minérios por já existir um teste ou um arquivo.

## Condições antes de publicar ao jogo normal

| Gate | Evidência necessária para considerar concluído |
| --- | --- |
| Campanha80 | Importação e **80/80 suítes** concluídas no snapshot final, exit codes favoráveis e console sem `SCRIPT ERROR`, `ERROR`, `FAIL` ou `WARNING`. Interrupção/rodada parcial e o gate73 anterior permanecem históricos. |
| Integridade e relatórios | Fontes antes/depois estáveis; todos os 24 relatórios efetivamente transacionados restaurados à presença/bytes anteriores; união dos 25 caminhos fixos auditada. Inventário06 finalizado deve corresponder aos 13 harnesses dinâmicos e dois arquivos de runner realmente executados. |
| Revisão independente | Parecer sobre consumidores, migração V4→V5, contexto/ordinais, cache privado e recusas de versões/tipos desconhecidos. Conferir os relatórios completos e o console, não apenas a linha PASS. Se a fonte mudar após o parecer, reavaliar a mudança e sua cobertura. |
| Save e seleção padrão | V4/V1 preservam HP, removidos, ordinais, andares não visitados e progresso; load não regrava o original; backup V4 literal existe ao salvar V5. V1 continua o padrão de nova exploração; nenhuma migração silenciosa para distribuição V2. |
| Caminho real | Main normal comprovou HP2→1, Pausa/Salvar, destruir/reabrir/Continuar, outra célula HP1→0, +1 cobre/+8XP uma vez, gesto vazio e quatro células livres. A fixture de geometria legada e a reabertura no mesmo processo ficam explícitas. |
| Pacote e promoção | Lista exata de arquivos e SHA, checkpoint de recuperação, cópia dos bytes aprovados para o checkout original e conferência posterior. Preservar configuração pessoal, progresso e fontes históricas; não copiar caches/imports como se fossem código. |
| Comando normal | Somente após os gates anteriores, preparar/revisar o encaminhamento do comando canônico para o contrato80. Validar que o comando normal resolve o worker/wrapper/inventário aceitos, sem perder os logs/restauração. Um wrapper opt-in aprovado não ativa automaticamente `tools/test.ps1`. |

O gate final precisa apontar para caminhos e hashes existentes. Os blocos abaixo são textos prontos, mas os marcadores de gate/checkpoint só podem ser preenchidos depois da evidência real. Não reabrir fases concluídas da mineração nem encerrar BL-012.03/E1 para acomodar a promoção de persistência.

## Bloco para README enquanto a campanha80 roda

Destino: `README.md`, no resumo de fase. Pode ser usado como atualização de candidato; **não equivale à publicação Save5**:

```markdown
**Save5 em validação — 29/10/2026:** a integração de Game/World/Main está em checkout isolado, com importação + 80 suítes em execução e revisão independente pendente. Os testes focais já exercitaram salvar/Continuar no minério 2×2 gerado e compatibilidade com um save V4 literal. Até a rodada completa verde e o QA final, o checkout normal continua com Save4. V1 permanece a geração padrão; isso não publica novos minérios, distribuição V2 ou uma versão exportada. E1 continua aberta.
```

## Bloco para README depois da promoção comprovada

**Aplicação condicionada aos gates acima**, substituindo o bloco de candidato somente após conferir o jogo normal:

```markdown
**Persistência Save5 integrada — {{DATA_REAL}}:** Game/World/Main agora preservam a versão e o contexto de cada exploração antes de interpretar os IDs dos recursos. Saves V4 mantêm seus pisos V1, HP parcial, removidos e progresso ao migrar; V1 continua a geração padrão, inclusive em andares ainda não visitados. A importação e as 80 suítes passaram no snapshot publicado, com relatórios restaurados e revisão independente favorável: {{GATE_REAL_E_SHA}}. Checkpoint local: {{CHECKPOINT_REAL}}.

A prova funcional usou um minério de cobre 2×2 realmente gerado: HP2→1, salvar/Continuar, outro bloco HP1→0, recompensa uma vez e quatro células liberadas. A geometria mineral legada foi uma fixture declarada; essa prova não publica arte de cobre 2×2, distribuição V2 ou exportação. A mineração 8×4 aprovada permanece ativa. BL-012.03 continua aberto para arte, composição e publicação mineral; E1 continua em execução.
```

O texto deve ligar o gate final e o dossiê com links reais do README. Não conservar os marcadores literais acima na documentação corrente. Evitar afirmar que todos os saves/versões futuras foram homologados: o aceite corresponde aos domínios e controles documentados.

## Blocos para backlog

Destino: `docs/21_backlog_producao.md`. **BL-012.03 permanece Em execução**, tanto durante a campanha quanto após concluir este subincremento de persistência.

Estado de candidato enquanto a campanha80 está em andamento:

```markdown
Situação atual — 29/10/2026: candidato Save5 e consumidores Game/World/Main em checkout isolado; a campanha de importação + 80 suítes e a revisão independente ainda estão em andamento. As provas focais não promovem o candidato. O checkout original permanece com Save4; V1 continua padrão e o catálogo mineral normal continua kit_v1. Arte grande dos materiais, piso de prova visual e publicação mineral mantêm seus próprios gates. BL-012.03 e E1 continuam abertos.
```

Estado após promoção efetivamente conferida:

```markdown
Incremento de persistência concluído — {{DATA_REAL}}: Save5/schema2 e os consumidores Game/World/Main foram promovidos após importação + 80 suítes verdes, integridade/restauração e QA independente {{GATE_REAL_E_SHA}}. V4/V1 preservam ordinais, HP/removidos, futuro piso e progresso; V1 continua padrão. O percurso real no cobre 2×2 confirmou dano parcial, save/Continue, depleção por outra célula, recompensa única e liberação das quatro células. Isso encerra somente a integração funcional de contexto/save deste cartão. Catálogo mineral normal permanece kit_v1; nova arte, composição, piso visual e publicação continuam pendentes. BL-012.03 permanece Em execução; E1 aberta e E2 não iniciada.
```

No resumo superior e na tabela de frentes, trocar “fechar regressão73” por “fechar importação + 80/revisão” enquanto candidato. Após promover, substituir por “persistência aceita; próximo: cobre 2×2 próprio e piso visual”. Não marcar o cartão completo como Concluído. BL-011.02 mantém 12 pares aceitos e 20 faltantes; a ferramenta W está aceita somente como insumo conceitual, sem corpo/ciclo aprovado.

## Lista de arquivos para conferir no pacote real

Esta lista orienta a seleção; **não é instrução para copiar uma pasta inteira**, nem afirma que todo arquivo mudou. A coordenação deve reconciliá-la com seu diff e com o manifesto final do snapshot aprovado:

| Grupo | Arquivos/vínculos a conferir |
| --- | --- |
| Consumidores normais | `scripts/game_state.gd`, `scripts/dungeon_persistence.gd`, `scripts/world.gd`, `scripts/main.gd` |
| Contexto e projeção | `scripts/generation/dungeon_exploration_state.gd`, `scripts/generation/dungeon_layout_codec.gd`, `scripts/generation/dungeon_floor_view.gd`; conferir os consumidores do rename `floor_identity/resolve_floor` em `dungeon_proof_session.gd` e seu teste |
| Sucessores preservando os originais | `tests/test_save_v5.gd`, `tests/test_social_state_v5.gd`, `tests/test_social_flow_v5.gd`; conferir linhagem das mudanças e as fontes V4/social originais ainda intactas |
| Dez focais | Os dez nomes exatos do inventário06, incluindo Main, compatibilidade literal, cache, tipos do codec, escrita não suportada e os quatro módulos de layout/prova/projeção. Fixes finais de harness precisam corresponder aos pins executados. |
| Infraestrutura de validação | `tools/run_save5_release_regressions_v6.py`, `tools/test-save5-v6.ps1`, template06 e sibling final usado. Worker04 e arquivos05 continuam preservados. O eventual shim de `tools/test.ps1` exige conferência própria depois do gate. |
| Evidência | Logs de importação e das 80 suítes, relatório do wrapper/worker, inventário final, journals de restauração, QA e manifesto/arquivos recuperáveis. Preservar as tentativas falhas e os fixtures V4 capturados antes da mudança. |
| Documentação | `README.md`, `docs/21_backlog_producao.md`, dossiê Save5/README e links do gate final. Ajustar estado atual sem reescrever evidências históricas congeladas. |

Geradores V1/V2, pixels da mineração, catálogos de arte e o `project.godot` pessoal não precisam de alteração para promover esta persistência. Qualquer diferença nesses arquivos exige análise própria, não inclusão automática no pacote. Não tocar saves pessoais, exportações antigas ou os templates de runner selados.

O README principal ainda contém estados de mineração de 23/10 que dizem “reaberto/não publicado”, anteriores ao gate32 de24/10. Ao reconciliar a documentação corrente, corrigir esses resumos para a família8×4 já publicada e conservar os links antigos como história. Essa correção documental é distinta da futura aprovação Save5 e não transforma a enxada parcial em família publicada.

## Próximo trabalho concreto após o gate funcional

| Ordem | Cartão e entrega pequena | Gate para passar à entrega seguinte |
| --- | --- | --- |
| 1 | Concluir campanha80, QA e promoção Save5 delimitada | Mesmo snapshot verde e conferido no checkout normal; nenhum status de arte/E1 encerrado por essa promoção |
| 2 | **BL-012.03: fonte própria de cobre 2×2**, coerente com o cobre1×1 já aceito e com a grade/perspectiva aprovadas. O piso funcional que gera cobre2×2 já oferece um destino real para esse piloto. | Fonte nativa, volume/paleta/densidade e alpha/apoio/reserva64×64 revisados; pivô, ocupação, sort, face e pontos por célula vêm do mesmo registro. Não ampliar a pequena nem usar a geometria legada como arte final. |
| 3 | **BL-012.03: piloto visual desse cobre2×2 no piso V2 isolado**, com a mineração publicada e posição/ID gerados | Aproximações acessíveis reais, células distintas do mesmo HP, oito vistas/tiers e taxas pertinentes, contato visível/oclusões explicitadas, save/reload e reserva/liberação coerentes. Validar o novo desenho, sem refazer fontes já aceitas sem defeito. Publicação do catálogo continua sujeita ao conjunto completo. |
| 4, em frente de arte independente | **BL-011.02: resolver a mão/cabeça da preparação W e fechar o endpoint próprio de enxada**, usando a ferramenta W aceita apenas como insumo | Duas pegas anatômicas, lâmina no plano correto e proposta W revisável antes de gerar corpo. Idle não é contato; não espelhar E, reaproveitar corpo de mineração ou adotar seus475ms. Enxada mantém420ms/210ms. |
| 5 | **BL-011.02: probe W → ciclo W → W×4** | Contato inicial aceito antes do ciclo; corpo/mãos/ferramenta separados; input/vazio/guards, precisão e leitura1×. Só depois concluir NE/NW/SE/SW e revisar8×4 antes de publicação atômica da enxada. |
| Depois dos pilotos | Completar materiais/tamanhos e piso visual de BL-012.03; demais famílias de BL-011.02 e locomoção BL-011.03 | Cada cartão conserva seus critérios. Feedback compartilhado BL-011.04 e fechamento do pipeline BL-014 respeitam essas dependências; não avançar E2 para contornar pendências de E1. |

A ordem2–3 prioriza transformar a prova funcional recém-validada em uma melhoria visual concreta da mina. A frente W pode preparar/refinar metadados em paralelo; a autoria de pixels e as capturas precisam de coordenação para não disputar foco/serviço ou misturar versões. A expansão a todos os minerais/grandes e todas as famílias não é declarada pronta por um piloto.

Desgaste/quebra animados e recompensas no chão continuam em BL-019/019.01, e combate/inimigos têm seus gates da fatia. Esta promoção de persistência entrega base para esses sistemas; não os implementa nem adia seu primeiro ciclo para o polimento final.


## Insumos já disponíveis para o próximo lote visual

Inspeção somente de leitura, sem editar ou gerar assets durante o snapshot80:

| Insumo preservado | Uso concreto e limite |
| --- | --- |
| [Pequenos próprios](../../../assets/art/tile_resources_v1/small_family02/README.md), [handoff02](../../../assets/art/tile_resources_v1/small_family02/source_gate_handoff02.json) e variantes copper/take01, iron/take01, crystal/take02 | Identidade de material, câmera/paleta, apoio central e reserva1×1. Os campos pending desse handoff são históricos; usar também os gates de Main e as matrizes posteriores indicados no backlog. Não ampliar esses PNGs para fingir uma massa2×2. |
| [Pedra2×2 take02](../../../assets/art/tile_resources_v1/large_family01/stone_2x2/source_handoff02.json), com receita/NPZ e errata preservados | Referência técnica de registro, reserva e leitura de massa grande; não é autorização para recolorir pedra como cobre/ferro/cristal. |
| Fontes stone2×1/take01 e stone1×2/take02 em `assets/art/tile_resources_v1/large_family01/` | Continuidade dos formatos retangulares já estudados; não exigir refazê-los como pré-requisito de produzir cobre2×2. Seus próprios limites/gates continuam no backlog. |
| Piso canônico V2 efetivo82424, capacidades copper/1×1 e copper/2×2 | Destino funcional do primeiro cobre grande, com umID/HP e quatro células. O piloto já demonstrou save/Continue/recompensa por gesto; agora precisa de fonte visual própria e registro integrado. |
| [Ferramenta W estática](../e1_next_20261029/tool_W_source_QA01/review01.json),26/0, e [keyposes propostos](../e1_next_20261029/hoe_plan01/west_draft02/README.md) | Frente paralela de enxada: corrigir preparação mão/cabeça e aprovar endpoint antes de gerar corpo/ciclo; não voltar a gerar a ferramenta conceitual sem defeito concreto. |

Na pasta `large_family01` observada há pedra2×2,2×1 e1×2; **não há fonte grande própria de cobre/ferro/cristal pronta**. O menor lote útil seguinte é cobre2×2 inicial: uma massa própria/receita editável, PNG/NPZ preservados, registro de apoio/ocupação/face/sort e comparação1× com o cobre pequeno no mesmo chão. Revisão desse insumo precede o piloto visual emMain; não precisa de mais infraestrutura de persistência para começar.

Depois desse piloto, produzir ferro2×2 e cristal2×2 com massas e inclusões próprias e compor o piso com os quatro materiais. Publicação da família mineral continua conjunta conforme o cartão. Desgaste/quebra/drop e arte completa de caverna não são inseridos silenciosamente neste lote de fontes intactas; seguem seus gates já previstos da fatia, sem adiar a melhoria inicial visível.
