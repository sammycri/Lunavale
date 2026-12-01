# Revisão independente: retomada do codec e consumidor de prova

29/10/2026. Revisão de fonte e evidência, sem executar Godot, editor, importação ou saves pessoais. A coordenação executa os testes nativos e integra as provas separadamente.

## Base pura preservada

O codec e o dispatcher **já receberam aceite independente em 22/10**: [parecer original](../../e1_tile_alignment_20261022/qa_generation_codec01.md), [gate](../../e1_tile_alignment_20261022/generation_codec_gate01.md). Não reabrir autoria nem repetir toda a suíte sem defeito concreto. A [auditoria atual](pure_baseline01.json), reproduzível por [script](audit_pure_baseline01.py), passou 31 verificações sem falhas: 13 fontes protegidas e os hashes das 18 strings canônicas V1. O codec, dispatcher, geradores V1/V2, teste original, Game, World, Main, Persistence e configuração local coincidem com os bytes da execução aprovada. A única diferença nessa lista é o ponteiro de mineração, alterado intencionalmente na publicação aprovada de 24/10; não afeta o codec puro. O runner antigo está preservado literalmente no fixture `tools/fixtures/test_manifest70_v1.ps1.txt`.

O aceite preservado cobre encode → JSON → decode, tipos nativos, regeneração canônica e deltas autocontidos. **Não cobre associação ao progresso de uma sessão externa.** IDs legados e o texto de identidade não incluem capacidades/política. Duas configurações completas e válidas podem compartilhar a identidade textual e aceitar os mesmos IDs, embora pertençam a layouts distintos.

O novo teste independente [test_dungeon_codec_context_witness.gd](../../../../tests/test_dungeon_codec_context_witness.gd) é focal: cria duas configurações V2 com mesma seed/dia/piso/modo e capacidade conhecida extra não solicitada; exige ambas codec-válidas e espec/digest distintos apesar da mesma identidade. Também verifica isolamento de aliases ao mutar mapas de entrada, resultado decodificado, spec, tiles e entidades. Não é um consumidor substituto nem concede aceite a um consumidor não executado. Seu resultado nativo deve ser anexado pela coordenação antes de qualquer alegação de PASS.

Execução focal pela coordenação em Godot 4.7.2, `context02`: [18 verificações/0 falhas](context02_report.json), dez fontes protegidas estáveis. QA conferiu o JSON e preservou cópia byte a byte do recibo. Os dois envelopes têm identidade `g2:s82424:d3:story:f1` e digests distintos `2694afa5…`/`5d0deeb0…`; a capacidade extra faz diferença real e não é apenas risco inferido. A primeira tentativa parou no parse de declaração inferida Variant, sem executar verificações; o teste recebeu tipo `Dictionary` explícito antes da execução02. Nenhum módulo puro ou runtime foi alterado para esse reparo de harness.

## Menor incremento seguinte e limites

O plano preservado de [integração](../../e1_tile_alignment_20261022/generation_codec_integration_plan03.md) continua válido. Para este incremento, uma sessão de prova em módulo novo recebe spec completa e dia externos, regenera o contexto imutável e só então permite associar deltas. Layout e contexto nunca são inferidos do catálogo corrente ou de ordinais de outro piso. O contexto deve conter spec completa canônica, dia, identidade e digest, incluindo capacidades conhecidas não usadas nesse piso.

O módulo isolado precisa de quatro garantias antes da prova Main:

1. Criação e load validam tudo antes de trocar o estado. Envelope estrangeiro internamente coerente, capacidade extra, seed/dia/piso/modo divergentes e ID estranho recusam sem modificar o estado anterior.
2. Snapshots não expõem aliases do estado vivo. Substituição de deltas exige contexto externo inteiro; mapas de HP/removidos inválidos não deixam metade da transação aplicada.
3. Um arquivo novo nasce em diretório exclusivo de teste. Regravar exige propriedade/CAS dos bytes aceitos na última operação; não sobrescrever slot estrangeiro ou alterado por outro ator. Verificar JSON real, arquivo temporário e rename; falhas preservam primário e estado vivo. Temporários preexistentes também têm dono e não podem ser apagados ou truncados silenciosamente.
4. O teste distingue recusa de permissão/escrita/rename de corrupção lógica e preserva originais. Um roundtrip do envelope isolado **não é** migração do save normal, recompensa ou prova de fluxo Main.

World normal ainda chama `Generator.generate` V1; Main lê `enemy.cell`; Game registra V1 e usa Persistence schema1; Save permanece versão4. A prova integrada deve usar adapter novo explícito para todas as entidades V2, com um único ID/HP por footprint, e manter V1 normal intacto. Um piso geométrico de prova com `copper/2x2` não aprova PNG inexistente desse tamanho. Não trocar todo o gerador nem alterar V4 para obter a prova.

Publicar V2 no save normal exige incremento posterior: seleção por exploração, Save5/schema2 com leitor V4 explícito, validação completa antes dos caches, preservação de registros V1/deltas/RNG/recibos e roundtrip sem usar a recuperação que limpa exploração. A ausência desse incremento não pode ser escondida sob o aceite do codec ou do arquivo isolado.

## Aceite independente do incremento isolado

**Aprovados a sessão de prova em arquivo, a projeção canônica das três famílias e o ensaio isolado de World, nos limites abaixo.** O [parecer estruturado](session_and_view_QA01.json), reproduzível pelo [auditor sem motor](audit_session_and_view01.py), passou **158 verificações independentes/0 falhas**. Conferi bytes das fontes atuais contra os recibos nativos, igualdade antes/depois e 11 arquivos de prova mantidos no namespace exclusivo. Snapshots e projeções são desvinculados; contexto externo inteiro precede a aplicação dos deltas. Nenhum consumidor normal foi alterado.

| Execução nativa pela coordenação | Resultado e cobertura aceita |
| --- | --- |
| [context02](context02_report.json) | 18 verificações/0; aliases e dois envelopes coerentes com mesma identidade e capacidades/digests distintos |
| [session01](session01_report.json) | 81/0; JSON real e nova instância, um ID para 2×2, deltas fornecidos 2→1→removido, ownership/CAS e recusas sem mutação |
| [world02](world02_report.json) | 1585/0; 18 layouts V1 preservados, 44 passos por `World.move_actor`, colisão/AStar e quatro células liberadas após reabrir o arquivo |
| [roster01](roster01_report.json) | 69/0; testemunha independente V1/V2 com minério parcialmente danificado, outro minério/baú/inimigo removidos simultaneamente, sem confundir famílias por ordinal |

O módulo de sessão aprovado tem SHA `15cad29fbaa2c2b5b1fab1f5f8fc10ef3796a63fc9acd0e931fac819c7405bde`; a projeção `dungeon_floor_view.gd`, `75e6a772cb4898f0bab3e8a355a0069a48a311079c1d2f6b61c88aee075e28e1`. Os demais hashes estão no parecer. A [execução de importação](../world_review01/import01_console.txt) e os consoles literais de [World02](../world_review01/world02_console.txt)/[roster01](../world_review01/roster01_console.txt) foram inspecionados sem erros de script, parse ou avisos. Isso não é nova regressão integral de 70 suítes nem homologação de dispositivos.

A tentativa [World01](../world_review01/world01_rejected_report.json) foi **retida apesar do relatório 1442/0 e exit0**: um preload estático de World resolvia Game antes do autoload e interrompia a prova; o relatório não contém nenhuma ida/volta de arquivo. [Fonte rejeitada](../world_review01/test_world01_rejected.gd.txt) preservada. World02 mudou somente o harness para carregar World após o início do SceneTree; o consumidor normal e os módulos aprovados não foram alterados para obter o PASS.

Este aceite não comprova golpe de ferramenta, InputEvent, contato visual ou recompensa no Main. Os valores de HP foram fornecidos explicitamente pelo teste ao módulo de deltas, e o World foi preparado com a projeção validada. Também não prova Save4→Save5, migração normal, distribuição V2, arte de cobre 2×2, concorrência multiprocesso, queda de energia, disco cheio ou falha real de rename. **BL-012.03 e E1 continuam abertos**; o próximo gate é a integração opt-in do gesto/células/efeito com persistência de contexto e a evolução versionada do save normal antes de qualquer publicação de minerais/geração.
