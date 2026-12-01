# BL-011.05 — cobre, ferro, lunar e família8×4

24/10/2026. Execução autorizada por Sammy: aplicar as correções aos três upgrades, coordenar agentes e validar a família completa antes de publicar no jogo normal. Este registro preserva resultados; prioridades e conclusão permanecem no [backlog único](../../21_backlog_producao.md).

Base de partida: [master visual dos oito starters](../e1_closure_20261023/starter_family_review02/GPU_QA01/review01.json), `17b7fe418395c182c7e3cc7a90ca833c14b6594b6fd759e822b467616554a66c`. E02/S03 corrigidos e seus Main focais aceitos. Os estudos de materiais01/02 são históricos; seus colares/identidade retidos não são base para expansão.

## Estado final — 24/10/2026

**BL-011.05 concluído. A família inteira está publicada no jogo normal: oito vistas × inicial/cobre/ferro/lunar, 32 pares e 160 vínculos reais de ferramenta.** O [gate independente final](full_family_matrix_QA01/RELEASE_gate01.json) aprovou arte, rig, matrizes afetadas e release, conferindo 1718 vínculos de integridade sem falhas. Este estado final supera os estados incrementais descritos no histórico abaixo; os registros de falha e pareceres anteriores permanecem intactos.

O comando canônico concluiu importação e 70 suítes sem erros ou avisos. Foram preservadas 729 fontes e restaurados os 24 relatórios anteriores. [Integridade final](full_family_matrix_QA01/RELEASE_final_integrity01.json), [cobertura final](full_family_matrix_QA01/RELEASE_final_coverage01.json) e [recibos da execução canônica](full_family_matrix_QA01/canonical_final_records01.json) identificam fontes, resultados, equivalências e limites. O arquivo recuperável da execução está no [índice dos 39 arquivos de evidência](runtime_archives01/index01.json); os resultados originais também continuam em `test-results/mining_v3_canonical04_01/`.

Perfil ativo: `assets/art/action_v6/mining_lunavale_family02/full_approved01/profile_approved01.json`, SHA256 `fca2d75ca6387a7f968bec3388907cdaf00d1b24a3a83be9cc3dcb16c85682ae`. Ponteiro normal: `assets/art/action_v6/mining_publication.json`, SHA256 `e46c98092b182a75236f8a2d9e4a115b513317e1b04c7dc45bd36726174ec30b`. Publicação e rollback foram exercitados como troca da família inteira.

Para jogar, execute `./tools/play.ps1`. Para comparar rapidamente os quatro equipamentos com progresso separado, use `./tools/review-mining-tiers-v3.ps1`: F1 inicial, F2 cobre, F3 ferro, F4 lunar. A sessão passou 95 verificações e 13 capturas; o jogo normal já usa a mesma família aprovada.

Comando canônico utilizado, preservado para reprodução (escolher uma pasta de evidência nova ao repetir):

```powershell
./tools/test.ps1 -GodotPath 'C:\Users\Sammy\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe' -EvidenceRoot res://test-results/mining_v3_canonical04_01
```

**E1 continua aberta; E2 não foi iniciada.** BL-011.02 e BL-012.03 estão Pronto, com dependências concluídas: as outras ações e o padrão mineral/piso/save ainda exigem suas entregas e gates próprios. Locomoção, cenário e pipeline também permanecem abertos. Não houve exportação, push ou cópia de arte/código da referência.

## Frentes coordenadas e dependências

1. Arte prepara nove pilotos E/S/N×cobre/ferro/lunar nas receitas nativas atuais. Revisão de fonte antecede as três operações PixelLab gratuitas; composição e avaliação independente antecedem expansão. Sem novos corpos, alcance, pegas ou cauda longa.
2. Integração prepara reader completo versionado e montagem metadata-only, preservando os readersv1/v2. Tiers ausentes ou duplicados não passam como família completa. Corpo e relógio permanecem comuns ao trocar equipamento.
3. QA independente confere material/forja/ângulo no tamanho real, fontes e contratos; depois o conjunto32 e as provas de runtime/rig/contato afetadas. Integridade de bytes não concede aprovação visual.
4. Depois dos pilotos, autoria nas cinco vistas restantes e montagem dos32pares reais. A família completa passa por leitura, troca, relógios30/60/144, vazio/aproximação, oclusão, retorno e matrizes exigidas no cartão. Reuso de provas depende de equivalência explícita, sem transferir aceite de pixels novos.
5. Publicação única e reversível somente após os pareceres da família/matriz e regressão apropriada. Exportações continuam fora desta etapa.

Root executa PixelLab e Godot; agentes não operam janelas. Capturas são serializadas com as demais ferramentas pausadas. O jogo normal e a configuração local permanecem protegidos durante a produção.

Consumo antes dos pilotos: assinatura ativa,783gerações restantes,USD0; a produção nativa planejada usa operações gratuitas, sem geraçãoAI ou compra de créditos.

Estado inicial desta execução: pilotos em preparação; reader em desenvolvimento isolado; publicação normal ainda na família histórica. E1 aberta, E2 não iniciada.

## Fontes piloto produzidas

Três operações nativas autorizadas pela [QA de receitas](tier_pipeline_qa01/recipe_source_review01.json) entregaram nove ferramentas: E`741cb82b-6c11-40aa-82e9-8dd26cbc801b`, S`d4f84f2e-19a6-4219-aa55-9125d242b420`, N`2339e7a3-4578-4749-84f9-412911d8be97`. Os30originais foram baixados sem edição para [tiers03](../../../assets/art/action_v6/mining_lunavale_tiers03/PLAN01.md), com recibos separados. Saldo antes/depois783gerações/USD0: nenhum débito ou geraçãoAI.

O [witness nativo](../../../assets/art/action_v6/mining_lunavale_tiers03/native_witness01.json),808verificações/0falhas, registra45bindings e igualdade real de alpha, madeira e ink com os starters, além de PNG/NPZ. [Handoff de produção](../../../assets/art/action_v6/mining_lunavale_tiers03/production_handoff01.json) e contratos E/S/N pinam os dados e corpos. Isso é integridade da fonte; não aprova material, composição, expansão ou família.

## Composição e revisão de integração

O [gate independente dos nove materiais](tier_pipeline_qa01/material_bytes_gate01.json) liberou apenas a composição diagnóstica. O preflight Godot aceitou12painéis/60chaves/62fontes; o [lote GPU](pilot_composition03_GPU01_root/report01.json), SHA`0d5aef3132575d9b10ef2bb807d0e7c3c393a8b6af6bbc78d5b108a7e63a76d7`, completou73PNG e duas repetições sem mudança nas fontes. Foco amostrado antes/depois de cada quadro, sem latch contínuo. Originais preservados; a avaliação independente de leitura/identidade/ângulos está em andamento. Nenhuma expansão ou publicação decorre só desse resultado.

A revisão de fonte do readerv3 encontrou comparação incorreta entre tamanho total do atlas e tamanho de crop, além de teste temporal que usava a mesma função como resultado e expectativa. O integrador prepara sucessor com validação real de atlas/retângulos e oráculo baseado diretamente nas fixtures. A primeira entrega permanece preservada. Ponteiro normal e`project.godot` conferidos intactos depois da captura.

## Aceite dos pilotos e teste dos17pares

A [QA visual independente dos nove pilotos](pilot_composition03_GPU_QA01/review_portable01.json), SHA`d3f8544c169110615a61bbaae5ccfdba1c62b06fb6d3d6c0a26957119764de00`, aceitou identidade e projeções para autoria nas outras cinco vistas. Não aceita antecipadamente as15fontes nem família32/rig/mundo/publicação. O autor separado preparou [receitas de expansão](../../../assets/art/action_v6/mining_lunavale_tiers03_expansion01/PLAN01.md), preservando recortes menores de SW/W/NW/NE e settle próprio de NE.

Readerv3 corrigido para dimensão real do atlas, com retângulos locais literais e teste temporal independente da fixture. A primeira compilação encontrou uma inferência de tipo inválida no teste (`outward`); [delta03](mining_family_v3_source03/delta03.json) preserva a fonte anterior e corrige só a anotação. Nova compilação dos seis scripts passou. O [CPU dos17pares reais](mining_v3_pilots_CPU01_root/report01.json), SHA`50d783ea53ec1273eaabc05a2795a8c32141bd7af1891aecd0e54f9583b82752`, passou4386checks/0falhas em30/60/144Hz, limites de chave/contato e mutantes de relógio. Parcial continua recusando uso como família completa. Teste completo32 ainda depende das15fontes restantes e do gate de fonte correspondente.

## Expansão produzida e montagem real32

Depois da [QA das cinco receitas](expansion_pipeline_QA01/recipe_source_gate01.json), root executou SE`07dca29e-ba6a-4fdc-b084-bfab98befcb0`, SW`d5fb2cbc-67c3-4789-ba87-bfcec1a04550`, W`75f39e8e-8e6d-4c06-bca8-e71714baa790`, NW`e89f0193-7a73-44de-9479-e60d65c4ff2a`, NE`c5ce5b88-22a5-4112-ba92-d868e2652305`. Os50originais foram salvos verbatim com recibos. Auditor nativo:1679checks/0falhas,15fontes/75bindings. [QA independente dos bytes15](expansion_pipeline_QA01/material_bytes_gate01.json), SHA`94ce11f9c991a32a54b74ac291312933108a095c335e209ec1ba760545c10d2c`, permite composição diagnóstica; materiais finais e publicação ainda não foram aprovados. Saldo783gerações/USD0 antes/depois: zero débitos e zero geraçõesAI.

O builder montou32pares reais/160bindings em`assets/art/action_v6/mining_lunavale_family02/full_unreviewed01`; authority SHA`49fe89493a45f4d43e40fed88e8b70649552f2a8a926872dd1f91c8fafa0376d`. O perfil deliberadamente não tem gate de família até a revisão independente de fonte. Nenhum starter foi duplicado como tier. A importação Godot das novas texturas terminou exit0, sem erros/avisos no [log](native_import01/import.log); não houve exportação, alteração de`project.godot` ou do ponteiro normal. Novo teste de34negativas exige baseline32real antes de gerar envelopes artificiais exclusivos para testar guards; eles nunca são aprovação de arte. Board e matrizes novas reutilizam o reader, compositor e efeitos reais.

## Gates atuais da família completa

- M1 fonte/reader: [QA final](full_family_source_QA01/review_final01.json), perfil gated`full_review01/profile_pending01.json` SHA`a634958f236c29af19edfa7b1456ba6e685544bdf5c1a4d6a87419599ca2934e`, authority49fe idêntica. CPU32:8225checks/0; negativas06:34casos/70checks/0. Tentativas negativas01/02 preservadas: roundtrip de número e novas chavesStringName do próprio envelope de teste foram corrigidos sem enfraquecer reader ou os motivos esperados.
- M2 apresentação32: [QA visual](full_family_GPU_QA01/review_portable01.json) SHA`8d238c01c7c2ae9eb3e6fb1f868baf9df2933c61e7f2492255503da74e1f2c73`,292PNG,160IDs/crops/alpha/contratos e113pins por board. Leitura dos192estadosK0..4/idle em1×/2×; sem blocker visual. Isso não é publicação ou aceite de mundo.
- M3 lógica: [ledger independente](full_family_matrix_QA01/logical_coverage01.json) SHA`fb3c89fce35d063ec872edc2b91a986a75c4be14e07c1164b5dc467924bc2719`,1536fresh/0lacunas lógicas,3072contatos,619900checks/0. O guard de mineral1×1 no harness foi corrigido para comparar númerosJSON por valor; a execução atual02 usa o sucessor3cdc nos oito lotes. Original de280,9MB preservado em [arquivo lossless](runtime_archives01/logic_matrix02.zip),7,7MB, com [recibo de todos os bytes](runtime_archives01/logic_matrix02.receipt.json). O plano GPU108 mantém os grupos de projeção/oclusão, catálogos/sort, cobre×cobre, ferro×ferro e lunar×cristal; empties não são replicados por minerais/catálogos porque a equivalência foi medida.
- M4 perímetro: [QA visual](full_family_large_GPU_QA01/review_portable01.json) SHA`f741495d1640b93a2c012a468706e8567e7d8c29d7dc6cabfcd2ee2d26b4c5c2`,32casos/2816PNG/86298checks/0. Headless32:69399checks/0, com mina/depleção/navegação. O filme de depleção e área liberada continua separado e pendente.
- M5: fonte de guards novos e helper humano pronta para testes; tentativa inicialM5 CPU01 detectou apenas expectativa de energia sem regeneração (HP correto, energia92,5 em vez de92), em correção por oráculo independente. Pausa/troca/cancelamento e observação gráfica ainda precisam fechar.
- Release: normalpointer`dc0e…` e configuração local`5bb2…` preservados. Nenhum gate acima autoriza antecipar publicação. Depois de M3GPU/M4depleção/M5 vêm decisão independente final, dispatch/ponteiro atômicos e regressão normal. E1 permanece aberta para os demais cartões.

## Capturas finais concluídas; revisão independente em andamento

O [manifesto GPU de mundo](../../../test-results/mining_v3_M3_visual_manifest01/manifest01.json) registra108casos/10784PNG, oito lotes sem falhas: lunar sobre pedra30/144Hz, cobre no catálogo registrado e cobre/cobre, ferro/ferro, lunar/cristal nos dois catálogos60Hz. Contraplanos E/W usam offsets declarados, sem ajustar o gesto ao alvo. Os96grupos vazios equivalentes e a ponte geométrica dos24upgrades permanecem medidos no ledger independente; não são aceites implícitos de material novo.

O M5 corrigido preservou a regeneração real: CPU418checks/0 e GPU611checks/3casos/48PNG/0. Pausa, seleção real de equipamento durante gesto, tier seguinte, cancelamento por API pública e retorno ao controle foram exercitados. A primeira tentativa e seu erro de expectativa92 versus92,5 continuam preservados. Depleção GPU:2×2 com554checks/20PNG;2×1 e1×2 com472checks/16PNG cada, sem falhas. São controles exclusivos de quebra/vazio/passagem, sem recontar os32perímetros já aceitos. Não representam desgaste artístico ou loot no chão de BL-019.

QA técnica e QA visual retomadas após encerrar todas as janelas de captura. Elas decidirão o fechamento de M3/M4/M5 e rig; nenhuma publicação foi feita. O catálogo candidato isolado passou18checks de compatibilidadev1 e recusa de leitor desconhecido/perfil32 ainda não aprovado. O teste positivo exige o gate final verdadeiro; nenhum envelope de aprovação artificial foi criado. Checkpoint local`7e5e997` preservou905arquivos/51,6MB, conferidos byte a byte com Git; configuração local de Sammy e ponteiro normal não foram incluídos ou alterados.

## Família completa aceita para o preflight real

A [decisão visual e de rig independente](full_family_final_visual_QA01/review_portable01.json), SHA`4bf0acbb0c4de278123b5839d52219ae6af5bae7ac1a37757ddda8bdf324b3af`, aceitou32pares, M3/M4 e integração M5 após648estados de mundo1×,96estados ampliados2×,48guards,52depleção e contextos completos. A [QA técnica final](full_family_matrix_QA01/technical_gate02.json), SHA`271bbc8e6e90a63b314ab1b172b2fbe690dd6014638395a7a2538173f841dac9`, conferiu244pins e10884originais decodificados contra readback, sem falhas. [Ledger por critério](full_family_matrix_QA01/criteria_coverage02.json) declara o reuso geométrico medido; contato oculto, aparelhos físicos e filme dos upgrades em pedras grandes não foram inventados. `publication_ready` significa elegibilidade ao perfil/preflight, não que o ponteiro já foi trocado.

Os [três sucessores de teste](full_family_matrix_QA01/release_successors_source_QA01.json) receberam revisão independente. O helper humano executou95checks/13PNG/0, incluindo F1–F4, captura imutável, próximo tier, tecla mantida e bloqueio em modal; o [recibo herdado](release_transaction01/human_session01.json) registra fontes estáveis, slot exclusivo e teardown. A cópia é byte-exata do recibo em `user://`; o relatório anterior ao teardown não foi usado como substituto desse fechamento.

O [novo perfil aprovado](../../../assets/art/action_v6/mining_lunavale_family02/full_approved01/profile_approved01.json), SHA`fca2d75ca6387a7f968bec3388907cdaf00d1b24a3a83be9cc3dcb16c85682ae`, conserva a authority49fe e todo o payload, alterando apenas o vínculo do gate. O envelope do reader deriva flags das decisões independentes reais, sem criar uma aprovação sintética. Positivo real do seletor:51checks/32captures aprovados/0falhas, mantendo também os18checks de legado/recusas. A publicação normal ainda aguarda revisão do envelope, instalação do dispatch exato, transação/rollback e regressões no Main real.

## Transação e Main normal conferidos

O [preflight independente](full_family_matrix_QA01/release_preflight_gate02.json) autorizou instalar o catálogo exato`f101` mantendo o ponteiro antigo. O teste de publicação com o novo catálogo passou159checks/0: perfil antigo real e candidato aprovado por path/SHA explícitos. O [recibo da instalação](release_transaction01/catalog_install01.json) conserva catálogo/pointer anteriores e hashes de Main/renderer/configuração intactos.

A [transação real](release_transaction01/atomic_journal01.json) usou arquivo temporário exclusivo, fsync, os.replace e conferência dos bytes, com teste em cada estágio: nova família → rollback antigo → nova família. Cada estágio passou89checks/0; todos selecionaram uma família inteira. O ponteiro final`e46c98092b182a75236f8a2d9e4a115b513317e1b04c7dc45bd36726174ec30b` seleciona o perfil32`fca2`. O histórico não foi substituído por um teste de cópia simulada; as referências antigas continuam recuperáveis.

O Main real `scenes/main.tscn`, sem adaptador ou configure de família de revisão, passou64casos CPU/20208checks e8casos GPU/4651checks/704PNG, sem falhas. [QA técnica da transação e normal](full_family_matrix_QA01/normal_transaction_QA01.json), SHA`04ffc83e88d1ec2edecb4b2fe49886054e555c100327f4a859ccb93f8d27aba2`, auditou136pins e originais/readbacks. A [QA visual normal](normal_publication_GPU_QA01/review_portable01.json), SHA`b6823a2e3faa0fefe7902006ee32a8e1e6d9dd65341381a414e265f738a46189`, aceitou48estados1× nas oito vistas lunares, contextos e ponte literal de corpo/ferramenta com as provas anteriores. A troca apenas do gate entre perfis não alterou os32materiais.

Release definitiva ainda depende da regressão70 e da decisão final correspondente. A revisão do primeiro roteiro reteve a execução porque22suítes gravam24relatórios fixos. O sucessor preserva esses bytes, guarda resultados novos e restaura presença/SHA em finally, inclusive em falha ou timeout; inventário explícito e controles Python100/0 estão preservados em [revision02](mining_release_tools_source_revision02/source_handoff02.json). Nenhuma suíte antiga ou expectativa foi simplificada para obter um passe.

## Retenção da primeira regressão e rollback

O lote `mining_v3_release70_01` executou28suítes:27 passaram, e a precisão parou em `invalid_schema` antes da varredura. O roteiro antigo carrega o perfil normal V3 corretamente pelo catálogo, mas chama `Family.validate_profile` do leitor V1. As727fontes permaneceram estáveis e todos os relatórios fixos foram restaurados. A [restauração do ponteiro anterior](release_transaction01/rollback_after_release70_01.json) conserva a família antiga ativa até reparar essa premissa de versão e repetir o lote.

Animação, arte, geometria ou tolerâncias não foram alteradas para contornar o resultado. O sucessor preservará literalmente a varredura de160chaves, alturas47/56, frações e ambos os lados dos limiares de arredondamento, usando o validador da versão declarada. Integração e QA independentes confirmaram que somente publicação e precisão, entre as70suítes, fazem essa revalidação de raw normal com o leitor antigo. O primeiro resultado permanece preservado, sem ser rotulado como regressão verde.

A [QA03 do sucessor e runner](full_family_matrix_QA01/runner_precision_source_QA03.json), SHA`bd84ea402d79be9ef528b90d09c601f49a9d5db94e0169d01d8b854b4577283c`, confirmou o delta exato e os focais reais:257160preparações legadas e256984V3,160linhas cada, alturas47/56 e zero falhas. As12funções de transação/freeze continuam literais. A [reativação03](release_transaction01/reactivation03.json) restabeleceu o mesmo ponteiro `e46c` e passou89checks de publicação. O reuso dos64casosCPU/8GPU é explícito: os136pins de produção anteriores voltam a coincidir; só os roteiros de teste mudaram. O novo lote `mining_v3_release70_02` usa inventário03 com exatamente duas substituições de versão, preservando68suítes originais, CLI e restauração dos24relatórios. Está em execução, sem alegação antecipada de release verde.

## Regressão verde e comando padrão compatível

O lote70_02 terminou com70/70 suítes sem falhas,728fontes estáveis e24estados originais restaurados. A [auditoria independente](full_family_matrix_QA01/release70_green_intermediate_QA02.json), SHA`1955bed034ff42a6ee2dc4b5f3346b14beebe93024068ba288550933ddd62081`, conferiu991pins, cada comando/log/recibo e campanha18/18 sem injeção de progresso. Esse resultado é verde, mas o comando padrão `tools/test.ps1` ainda chamava os dois validadores V1; deixá-lo quebrado foi tratado como pendência de entrega.

O [estágio04](mining_release_tools_source_revision04/source_handoff04.json) preserva o manifesto anterior96e como dado textual em `tools/fixtures/test_manifest70_v1.ps1.txt`. O comando padrão agora delega ao worker versionado após importação, mantendo `-GodotPath`/`GODOT_BIN`, com saída fresh e sem exportação. O inventário muda apenas a referência desse mesmo manifesto;68suítes originais e os dois sucessores conservam seus oráculos. O rascunho f014 foi retido quando um controle nativo Python revelou dois executáveis concatenados; o sucessor77e seleciona somente o primeiro comando e passou protocolo real de argv/stdout/stderr/aviso/falha. Não houve mudança de arte ou gameplay.

A [QA04](full_family_matrix_QA01/canonical_source_QA04.json), SHA`dc109e864969ed762b8c6c7a15492359bc1914b37a3a4eb0c9c20fb2318ebd6c`, liberou instalação exata77e/2606, registrada em [canonical_install04](release_transaction01/canonical_install04.json). O comando padrão real foi iniciado com `-EvidenceRoot res://test-results/mining_v3_canonical04_01`; importação já terminou sem erros/avisos e configuração local permaneceu intacta. [Adendo de instalação/importação](full_family_matrix_QA01/canonical_install_import_intermediate_QA01.json) não consultou os24arquivos fixos durante a execução. O lote final70 e o recibo posterior do wrapper ainda precisam terminar antes do gate de release.

## Encerramento desta execução

Família normal 8×4 e BL-011.05 aprovados no [gate final independente](full_family_matrix_QA01/RELEASE_gate01.json). Importação e 70 suítes canônicas concluídas; documentação e dependências atualizadas no backlog único. Os estados intermediários acima são históricos. A próxima execução retoma BL-011.02 e BL-012.03, sem antecipar E2.
