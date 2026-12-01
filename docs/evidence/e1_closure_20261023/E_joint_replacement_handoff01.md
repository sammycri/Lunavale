# Troca limitada da entrada E — plano para manifesto03/inventário02

23/10/2026. **Preparação somente. Não foram escritos manifesto ready, inventário02, novos aceites ou código.** E nova concluiu a captura de bancada cycle03; MainE nova ainda não foi executado neste corte. O master conjunto anterior segue retido por `STARTER-VOLUME-001`. Os gates focaisE antigos continuam válidos exclusivamente para sua fonte/fixture antiga.

## Pins que identificam a troca

| Objeto | Antigo preservado | Candidato novo, sem herança de aceite |
|---|---|---|
| FixtureE | `assets/art/action_v6/mining_east_retention01/fixture_pending02.json` — `cf60959baaff41cb1666cb629ed44fc5c10ca18458737d7060e1c2eb874de729` | `assets/art/action_v6/mining_east_projection01/fixture_pending01.json` — `21dd2049d8c1a1544783e72283d7df16042859de33c97a6cb3a1ba95a51c5cfd` |
| FonteE | `assets/art/action_v5/equipment/pickaxe_short_tail01/east.png` — `744523ff5662e4f86061f6d92c19c74649e1ea528d3c28f460d4c19de66db215` | `assets/art/action_v6/mining_east_projection01/tool01/source01.png` — `2747b36c27e895ccdd0572be11bcd7b3d68d3708981dd45e916195a6faa25820` |
| Main gateE | `docs/evidence/e1_tile_alignment_20261022/qa_E_Main01_review.json` — `ed9e1937113479e716cf4ed51205a7e320d5818afcd3869f28e41b7a448e1015` | **Ainda inexistente para este fixture novo.** Fixar path/SHA somente depois de execução e parecer independente |

Base imutável de manifesto: [manifest_ready02.json](starter_family_review01/manifest_ready02.json), SHA `a0e9c53dc1501281945987c020bde732d2f93fdba27ba82e1d6d92c409497f87`. Base de inventário: [Starter_family_tiers_inventory01.json](Starter_family_tiers_inventory01.json), SHA `759e8c17c1169eb6869c06e57205322bb22100d78baa21c4273010d936f095b4`.

Proveniência nova já disponível em `mining_east_projection01/tool01`: `source_receipt01.json` SHA `fd19672cf5cc799ac86b839a0cfc9560f711ace4fd6e850577e5fa3ac02444ea`; adapter `receipt01.json` SHA `dc54e0d4a8ef5d075a22bb3bf7716edc163c494c6214908493e300d5bba23aa9`; `fixture_pending01_build_receipt.json` SHA `37a6be5ae9ba0000ea5a1bab063491ccd0cc1a2ddc68110974e6e3ebc1f2ba30`. O relatório real `test-results/east_lunavale_cycle03/report01.json`, SHA `8e1a669eb42c8e263651dac01b0ebe8c32b79c26b74b5aad7a112857af2dfab9`, vincula a captura ao fixture21dd. Seu `artistic_approval=false` não deve ser convertido em aceite por ter73PNG ou processo encerrado0.

## Sete entradas que não podem mudar

Os paths e hashes **integrais** de fixture/gate permanecem exatamente os objetos de entrada do manifesto02 pinado acima, na mesma ordem e com `tier=starter`. Os prefixos abaixo servem para leitura humana, não para validação por prefixo. A conferência desta preparação verificou os arquivos atuais contra os pins completos.

| Direção preservada | SHA fixture / Main gate, prefixos |
|---|---|
| SE/down_right |557819987202 / a12e3c34b508 |
| S/down |f18c4dfdbd7d / 7d5b5698f92b |
| SW/down_left |49b8b9b5db5f / 90c269681c2b |
| W/left |4affd61bea06 / 4a2dbbf5c8b7 |
| NW/up_left |51d3d61fec12 / 8a776ff8bbf4 |
| N/up |8cd00919eb4e / 741be4337f09 |
| NE/up_right |297ab11a29bd / 951a83017d27 |

Preservar também todos os PNGs/transforms/pegas/recibos desses sete fixtures. Nenhum ajuste de tamanho, canvas, relógio, ordenação ou ID em outra direção acompanha a trocaE. A igualdade esperada é estrutural integral dos sete objetos e seus pins, não apenas quantidade de entradas/direções.

## Dependências e ordem sem aceite circular

1. **Fechar o cicloE novo.** QA independente lê fonte/fixture exatos,73originais e sequência em1×, grips/retirada e volume. Arestas novas são factuais [24,16]/[23,17]/[20,6]/[20,6]/[20,12]; não há transferência do gate antigo ou autorização de fitting. Se retiver a fonte, parar esta atualização.
2. **Executar e aceitar MainE novo.** Somente com o gate de bancada exato, usar driver/capturador aprovados em pasta/coorte novas. Conferir seleção exclusivaE/starter, entrada livre, alvo normal/registrado, custo/evento/HP/clock475/140, contato visual conforme grade, mãos/oclusão, retorno e teardown/foco. O parecer independente deve declarar `approved_focal_Main=true`, `direction=right`, `tier=starter` e fixture21dd, com evidências atuais. Resultado lógico ou print de encerramento não substitui esse gate. Não transformar pendências de rig oculto/matriz em aprovação pelo Main.
3. **Preparar a troca de dados e revisá-la.** Depois dos gatesE acima, criar em caminhos novos `starter_family_review01/manifest_ready03.json` e `Starter_family_tiers_inventory02.json`. No manifesto, substituir **somente a entrada direction=right** por fixture21dd e novo Main gate+pins; manter schema/scope, oito posições e os sete outros objetos literalmente equivalentes ao02. Um recibo externo documenta os hashes antigo/novo e o diff de uma entrada. Não editar02 nem atualizar seu gate para apontar03.
4. **Revalidar dados novos com source03 da bancada preservado.** Conferir os novos pins, fontes e referências de evidência dos gates externamente. O loader da bancada valida a ligação direta de gate/fixture/fontes; ele não promete validação transitiva de todos os `evidence_refs`. O parecersource03 antigo está ligado ao manifesto02: conservar seus bytes/limites e registrar review de dados03 separado, sem fingir que já homologou a combinação nova.
5. **Nova captura e QA conjunto dos oito starters.** O manifesto03 serve de entrada para essa captura; portanto não exige um aceite conjunto que só poderá existir depois dela. Produzir nova pasta GPU, snapshots/code pins, fontes antes/depois e QA artístico conjunto, comparando particularmenteE/W no preparo/contato/recolhimento e os demais ângulos em1×/2×. Preservar a coorte visual01 e sua retenção. Só o novo parecer pode resolver `STARTER-VOLUME-001`; caso contrário,03 permanece candidato e não se avança aos tiers/reader.

Inventário02 pode retratar a nova coleção como **pendente de master conjunto** depois de MainE; não é um gate. Seu único registro de vista substituído seráE: dataset novo `BL01105_E_Lunavale_starter01`, atlas200×56, crops40×56 nas posições0/40/80/120/160, mesmos `e_load/e_advance/e_contact/e_settle/e_recover`, P14,32/S14,24 e segmentos literais. Atualizar source/hash/arestas/proveniência e fato de quatro desenhos/cinco slots/cauda2; não apresentar a antiga PNG40×56 repetida como fonte atual nem apagar seu histórico. Copiar os outros sete registros do inventário01 sem alteração. Os totais continuam8vistas,8PNG de ferramenta e40IDs; isso não certifica32combinações de tier.

## Source03 e recusas que devem acompanhar a atualização

Preservar `tests/playtest_starter_mining_family.gd` SHA `21c50040a4c57b6c765283a6bca356bd7f780b2a52572077ddf5c2d147ff0f4f` e o [parecer source03](starter_family_review01/Starter_family_bench_source03.json) SHA `ed1b6bf277d4d2e6695f3b9cc5a65e7006cd2678c9129674c818048ce26cc36c`. Não alterar painel/clock/renderer ou apagar snapshots para a nova E parecer menor. O script aceita manifesto por parâmetro; a troca limitada de entrada não exige novo compositor.

Testes futuros, em entradas negativas próprias e sem tocar os originais aprovados:

- **GateE antigo com fixture21dd:** deve recusar antes de abrir/capturar a bancada por divergência de vínculo, mesmo se o gate antigo traz `approved_focal_Main=true`. Um path/hash válido de outro candidato não basta.
- **Nova fonteE divergente:** montar somente em artefato negativo separado um índice apontando a bytes/SHA diferentes; deve recusar. Nunca modificar source01 aprovada em disco para testar isto. A asserção verifica recusa por fonte/pin, não por um arquivo ausente conveniente.
- **Sete entradas/fontes preservadas:** exigir igualdade integral02→03 dos sete objetos e arquivos atuais contra os hashes pinados, antes/depois; alteração deliberada em um objeto negativo ou pin deve ser detectada. Não aceitar uma trocaE que incidentalmente promova outra vista/tier.
- **GateE incompleto/errado e faltas:** recusar sem Main gate novo, `approved_focal_Main=false`, direção/tier/fixture incorretos, direção duplicada/ausente e manifesto incompleto. Um arquivo denominado ready não contorna essas verificações.
- **Positivo limitado:** os oito bindings válidos carregam a coleção nova, com o source03 original e a E nova, sem fallback para744523. Fonte atual, não só nome/contador, deve aparecer nos comandos/snapshot. Esta carga não aprova arte, contato ou publicação.

Esta tarefa não executou essas recusas nem o positivo; são critérios de conclusão para a atualização autorizada posteriormente.

## Lacunas que permanecem

O [plano de família/tiers](Starter_family_tiers_plan01.md) e [handoff de materiais](Pickaxe_tier_handoff02.md) continuam: aceitar master starter conjunto antes de desenhar cobre/ferro/lunar próprios, depois32combinações. Recolorações antigas não completam os três tiers. O reader familiar histórico ainda exige quatro tiers e projeções/IDs/arestas legados; a coleção source03 não o substitui. Reader/adapter familiar novo e perfil completo continuam **sem implementação**, bloqueados pelo novo aceite conjunto e contratos reais dos tiers. Não duplicar starter para simular quatro mapas, esticar N48×64 ou crops menores, editar fixtures congelados ou promover flags por planejamento.

Sem motor, serviço, PNG novo, aceite, manifesto pronto ou publicação nesta preparação. A atualização03/02 terá recibo e revisão próprios; não fecha BL-011.05 ou E1 por existir este documento.
