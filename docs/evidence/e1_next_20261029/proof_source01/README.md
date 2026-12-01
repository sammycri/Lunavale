# Sessão isolada de piso V2 com arquivo real

29/10/2026. Incremento autorizado de BL-012.03 após a conclusão da mineração BL-011.05. Não altera Game, World, Main, DungeonPersistence, SAVE_VERSION, gerador ativo ou catálogo mineral. O codec e o dispatcher puros já receberam aceite independente em 22/10, em `generation_codec_gate01.md` e `qa_generation_codec01.md`; esta entrega acrescenta um consumidor de prova explícito, sem homologar integração normal.

Fontes novas:

- `scripts/generation/dungeon_proof_session.gd`: sessão V2 com contexto externo obrigatório e persistência isolada.
- `tests/test_dungeon_proof_session.gd`: percurso de arquivos reais e contraprovas transacionais.

## API para o consumidor opt-in

```gdscript
var session = Proof.new()
session.create(generated.spec, day)
var snapshot: Dictionary = session.snapshot()
# O contexto acompanha o piso e deve ser capturado antes de associar deltas.
session.replace_deltas(snapshot.context, resource_hp, removed)
session.save_file("user://tests/dungeon_v2_proof/<sessao-exclusiva>/floor.json")

var reopened = Proof.new()
reopened.load_file(path, expected_spec, expected_day)
var restored: Dictionary = reopened.snapshot()
```

`make_context(spec, day)` é estático e devolve o contexto JSON canônico após gerar/codificar pela especificação fornecida. `snapshot()` entrega cópias profundas de `data`, `spec`, `day`, `context`, `resource_hp` e `removed`. `data` e `spec` mantêm os tipos nativos. `context` inclui a especificação **inteira**, dia, namespace e digest do layout; a identidade textual e o ordinal sozinhos não estabelecem pertencimento. Inclusive capacidades conhecidas mas não solicitadas fazem parte do contexto.

O módulo não causa dano, executa gesto, libera navegação ou entrega recompensa. Um consumidor de prova no runtime deve produzir os deltas pelo fluxo real e depois entregá-los à sessão com o contexto do piso correspondente. Nenhuma geometria simbólica `copper/2x2` aprova arte grande de cobre.

## Validação e propriedade do arquivo

O caminho deve ficar no prefixo `user://tests/dungeon_v2_proof/`, com componentes limitados e extensão JSON. Leitura usa limite de 4 MiB. Um envelope próprio inclui o envelope completo do codec; o load compara o contexto esperado regenerado com os contextos externo e interno, verifica o codec e o hash antes de substituir a sessão. Uma recusa não aplica parte dos deltas nem repara o arquivo de origem.

Arquivo novo é exclusivo. Um arquivo existente só pode ser substituído pela instância que o salvou ou carregou com sucesso, se seus bytes continuarem iguais ao SHA adquirido naquele momento. A gravação valida o JSON em `.pending` por leitura real, renomeia o anterior para `.previous`, faz a troca e verifica o resultado. Sidecars anteriores não são apagados para permitir uma nova tentativa. Erros detectados durante o caminho de rename preservam ou tentam restaurar o anterior; um anterior retido é identificado no erro. A cópia anterior verificada é removida somente após sucesso.

Esse protocolo pressupõe o namespace exclusivo da sessão de prova. Não promete lock multiprocesso, resistência a mudança maliciosa de symlink, fsync de diretório, power loss, disco cheio ou recuperação automática pós-crash. O teste identifica erros controlados de aplicação; não os apresenta como simulação desses eventos de sistema operacional.

## Teste preparado para execução da coordenação

`tests/test_dungeon_proof_session.gd` usa seed efetiva `82424`, dia 1, story/andar 1, capacidades explícitas `copper/1x1,copper/2x2` e tamanhos `1x1,2x2`. Seleciona o ID grande que o gerador realmente produz; não insere um minério extra para utilizar a arte de pedra existente.

O teste fornece delta válido HP2→1, grava arquivo real, abre em uma nova instância e confere a mesma entidade pela célula diagonalmente oposta. Depois fornece remoção, grava/reabre e confere um ID, quatro células logicamente liberadas e vizinho preservado. Esse é um teste de persistência de deltas, **não** um golpe de ferramenta ou caminhada no World. O relatório diz isso explicitamente.

Contraprovas: envelope estrangeiro internamente válido com o mesmo namespace textual e capacidade extra não utilizada; seed/dia esperados diferentes; contexto externo adulterado; contexto interno de outro dia; esquema/versão desconhecidos; deltas alheios, limites e conflitos; snapshot sem alias; JSON inválido/arquivo ausente; caminho fora do namespace; instância antiga, arquivo alterado, sidecar preexistente e diretório ocupando o destino. Fonte e arquivo ativo devem permanecer invariantes nas recusas.

O agente preparou as fontes sem executar Godot. A coordenação executou `test-results/e1_next_20261029/session01/report.json`: **81 verificações, zero falhas**, com todas as 13 fontes observadas estáveis. A entidade real `ore:1:1:false:1`, origem `[29,11]`, reserva 2×2 e digest `2694afa55888d05463fcb2b5c5821a4cb44edb7a41089221082ef1c3fcbe9805` preservou HP2→1→removido nas duas idas e voltas de arquivo. O recibo em `execution_receipt01.json` pina os resultados lidos e os bytes das fontes.

Incremento independente da coordenação, `world02/report.json`: **1585 verificações, zero falhas**, 18 casos V1 preservados e 44 passos reais por `World.move_actor`, com projeção versionada e navegação/colisão. Esse teste fornece os deltas diretamente: ainda não é mineração por Main/InputEvents, recompensa ou save normal. O primeiro ensaio `world01` e sua correção de harness são do registro da coordenação, sem aprovar retroativamente uma tentativa retida.

QA independente revisará fontes e resultados antes de qualquer aceite final. Os módulos puros aprovados permanecem intocados; não houve exportação ou publicação V2/mineral. Não foi realizada injeção de falha nos renames pós-backup, power loss, disco cheio, concorrência ou symlink. Guardas controladas de sidecar/diretório/CAS não substituem essas provas.

A [proposta de consumidor normal e compatibilidade Save5](normal_consumer_save5_proposal01.md) detalha o incremento futuro sem alterar o código normal nesta entrega.
