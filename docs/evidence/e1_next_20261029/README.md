# E1 — retomada das ferramentas e do piso versionado

29/10/2026. Próximas frentes de BL-011.02 e BL-012.03 após a publicação integral da mineração de 24/10. O [backlog único](../../21_backlog_producao.md) mantém prioridades, dependências e conclusão. Nenhuma etapa de E2 foi iniciada.

## Resultado entregue

**O piso de prova agora conserva layout e HP/removidos em arquivo real e os reconstrói com contexto externo completo.** A projeção validada adapta minério, baú e inimigo para instâncias, preservando o layout original e os IDs. O ensaio usa a navegação, colisão e movimento reais de World para verificar uma reserva 2×2 antes e depois de salvar/reabrir. Todos os valores de HP deste teste são fornecidos pelo harness; não se apresenta isso como golpe do jogador ou recompensa real.

Dois módulos novos, sem alteração dos consumidores normais:

- [DungeonProofSession](../../../scripts/generation/dungeon_proof_session.gd): criação, snapshot desvinculado, associação de deltas ao contexto completo, leitura e gravação em arquivo exclusivo `user://tests/dungeon_v2_proof/`, com verificação dos bytes aceitos antes de regravar.
- [DungeonFloorView](../../../scripts/generation/dungeon_floor_view.gd): regenera/valida o envelope, compara especificação/dia/digest esperados e prepara as três famílias de entidades V1/V2. A pedra grande conserva um ID/HP e ocupa suas quatro células; removidos não reaparecem na projeção.

A [revisão independente](codec_review01/README.md) aprovou o incremento isolado com [158 verificações/0 falhas](codec_review01/session_and_view_QA01.json). As capacidades e os tamanhos são simbólicos nesta prova: ela não certifica arte de cobre 2×2, save normal ou nova distribuição de minérios.

## Verificação executada

Godot 4.7.2, sem exportação ou janela de jogo:

| Execução | Resultado | Alcance |
| --- | --- | --- |
| `context02` | 18 verificações, zero falhas | Dois envelopes válidos com mesma identidade textual e configurações/digests diferentes; isolamento de aliases |
| `session01` | 81, zero falhas | Arquivo real, instância nova, HP parcial e removido, contexto estrangeiro, deltas inválidos, arquivo alterado e controles de escrita sem mutação parcial |
| `world02` | 1585, zero falhas | 18 layouts V1 preservados; 44 passos reais de `World.move_actor`; colisão/AStar e quatro células liberadas após reabrir |
| `roster01` | 69, zero falhas | V1/V2 com HP parcial de minério e remoções simultâneas de minério/baú/inimigo; roster, tipos e aliases |
| Importação nativa | Código 0, console sem erros ou avisos | Importação/editor headless dos módulos/testes novos, anterior ao render da ferramenta W; não é exportação ou nova regressão integral das 70 suítes |

[Manifesto das cópias literais](runtime_records01/manifest01.json), [recibo do autor](proof_source01/execution_receipt01.json) e [consoles World/roster/importação](world_review01/) preservam o resultado. Os 16 arquivos copiados incluem relatórios e fixtures finais; o arquivo World intermediário sobrescrito está representado por seu SHA observado, sem alegação de possuir seus bytes anteriores. O comando abaixo reproduz um teste; escolher sempre uma pasta de evidência nova:

```powershell
& 'C:\Users\Sammy\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe' --headless --path . --script tests/test_dungeon_floor_view.gd -- --evidence-root=res://test-results/e1_next_20261029/world_novo
```

A [tentativa World01 foi retida](world_review01/world01_rejection.md), apesar de relatório e exit code aparentemente favoráveis, por erros reais de compilação no console. Apenas World02 sustenta a prova World. A primeira tentativa do testemunho de contexto também parou no parse, antes dos checks; recebeu uma declaração de tipo explícita no harness. As correções não modificaram os módulos normais para obter aprovação.

## Ferramentas e trabalho seguinte

O agente de animação recuperou a enxada existente: **12 combinações E/S/N × quatro materiais aceitas; faltam 20 nas cinco outras vistas**. [Inventário e contrato W](hoe_plan01/README.md) passaram 150 verificações de arquivo com 75 fontes pinadas. O próximo piloto precisa de projeção, duas pegas e poses próprias W; não é um espelho do corpo E nem uma cópia do golpe de mineração. A duração da enxada permanece 420 ms, contato aos 210 ms.

O [sibling W](hoe_plan01/west_draft02/README.md) acrescentou quatro keyposes e dois requests propostos, sem executar skeleton. Sua ferramenta própria foi renderizada no Workbench gratuito como uma still independente e recebeu [aceite estático de insumo conceitual](tool_W_source_QA01/review01.json), 26 verificações/0. [PNG/NPZ/receita e recibos originais](../../../assets/art/action_v6/hoe_west_projection01/tool_draft02/download_receipt01.json) permanecem preservados; saldo medido de 783 gerações e US$0 antes/depois. Nenhum corpo/mãos/ciclo foi produzido ou aprovado. A possível sobreposição da mão secundária com a cabeça na preparação permanece explícita e deve ser resolvida antes de qualquer geração de corpo. Os metadados PROPOSED não são um vínculo aprovado de runtime.

Para o piso, a próxima integração é [Save5/schema2 e consumidor versionado](proof_source01/normal_consumer_save5_proposal01.md): Game conserva uma versão por exploração, inclusive andares ainda não visitados; World/Main consomem a projeção; fluxo real de ferramenta e recompensa passa por salvar/reabrir, e V4/V1 carrega/regrava sem perder deltas, inventário, RNG ou recibos. Essa integração deve preceder a publicação de minerais/geração V2. O módulo de prova não pode virar o save normal por simples troca de constante.

Mineração normal 8×4, Game/World/Main, gerador ativo, save V4, catálogo mineral e configuração pessoal permaneceram com os bytes anteriores. `./tools/play.ps1` continua abrindo a versão normal já aprovada. Nenhum progresso pessoal foi acessado e nenhum asset foi publicado por este incremento. BL-011.02, BL-012.03 e E1 continuam abertos.
