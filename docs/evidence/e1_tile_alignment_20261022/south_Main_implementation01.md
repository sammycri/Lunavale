# Piloto Main S/starter — implementação para execução pelo root

Implementação nova, sem executar engine ou abrir janela pelo integrador. O parecer visual de bancada S02 autoriza este próximo ensaio focal; não aprova Main ainda não visto, família ou publicação. Nenhum PNG, catálogo, ponteiro ou arquivo N congelado foi alterado.

## Fontes prontas para revisão estática

| Arquivo | SHA256 |
|---|---|
| `tests/fixtures/south_human_playtest_main.gd` | `03a9bf73b4f53103d1e5c5923192428f0965812122a0b9b8943c20ec58ac8100` |
| `tests/playtest_south_human_main.gd` | `033d129a7d5f472f7927560deaadd892ad1c79d5c1e37b1277271e39172b79ab` |
| `tests/capture_south_human_main.gd` | `4bdc6a4c59df46560c284035c241be9afaba4c3ddb63a448b10feaf399806e83` |

N preservado: adaptador4e75dfa2, launcher6a90a172, driver865e93b1, readerf811a763. Reader de direção bc4feba8 também preservado. A herança reaproveita desenho, texturas, sinais/quit e teardown de N. Nomes internos `_north_*` são compatibilidade técnica; seleção, `source_mode`, snapshot, escopo, slot, título e recibo focal dizem S explicitamente. O print técnico `ISOLATED NORTH PLAYTEST ENDED` do teardown herdado não é evidência de direção.

O adaptador exige `hero/pickaxe/down/starter`, ação capturada de fato e intent DOWN/tier0; usa as oito fontes S e475/190ms. Nas demais rotas chama o comportamento normal. No ramo frontal resolve uma pose candidata completa com suas texturas, depois `world_partition`. Mantém depths−10/−10/+10/+10/−10, palmas/segmentos/registros literais. Uma candidata selecionada inválida aborta, sem fallback silencioso.

O bootstrap exige os quatro argumentos, hashes e referências diretas do gate, além de `direction:down`, `tier:starter` na fixture e no gate. Obtém Game antes de carregar o adaptador. Slot novo `user://playtests/south_projection_<pid>_<usec>/` precede Main; teardown termina antes de restaurar override. Congela também relógio, família, catálogo, perfil aprovado, ponteiro e arquivos herdados antes das ações.

## Execução reservada ao root

Usar renderer gráfico com `--script res://tests/capture_south_human_main.gd --` e estes quatro argumentos literais:

```text
--review-fixture=res://assets/art/action_v6/mining_south_projection01/fixture_pending01.json
--review-fixture-sha=f18c4dfdbd7d302f9507e5b08367f5b71565f57bada4d54b4e85400eacfa8734
--review-qa=res://docs/evidence/e1_tile_alignment_20261022/qa_S_Lunavale_cycle02_review.json
--review-qa-sha=a2e85b84aa5ac664814ff728c923956f2866d382e9937b33eac3ee456b52a22e
```

Destino novo e sem overwrite: `test-results/south_lunavale_Main01`. O driver faz os quatro casos normal/registrado×vazio/pedra,88originais/caso,352total, dois ciclos60Hz. Spawn único816.47,624.47, aproximação DOWN por InputEvent até primeira colisão física, assenta600ms sem relocação. Clock475/190: primeiro contato observado em200ms/tick12, endpoint483.333ms/tick29; sem alegar GPU em190ms. Verifica HP20→19→18, energia100→96→92, ausência de prêmio/quebra, intenção fixa, PNG decodificado igual ao readback pré-encoder e fontes estáveis.

No minério frontal K2/K3 devem produzir partição; K0/K1/K4 mantêm a ordenação original. O recibo registra comandos, fontes próprias, depths, erro das pegas, actor/câmera/target e `world_partition`. A aprovação artística do Main depende de leitura independente dos originais, especialmente contato, botas/mãos, oclusão e K3→K4→idle.

## Negativos e limites

O driver verifica por starts reais a exclusão de N/starter e S/copper, exigindo pose normal válida; não chama esses starts de ciclos aprovados. Também exclui idle, NPC e outra ferramenta. Três verificações de gate são explicitamente **helper-level depois de Main existir**; não são prova independente de recusa pré-Main.

Root deve executar separadamente o launcher S sem gate, com fixture/gate N reais e com fixture adulterada, preservando logs e comparando slots antes/depois. Esperado: exit1 antes do READY/Main/slot, mensagem adequada. A execução positiva do capturador não substitui esses processos negativos. Se root corrigir erro de parser/runtime, congelar novos hashes antes do primeiro ensaio efetivo; não alterar fonte após capturar sem registrar nova versão.

Não ativar `tools/play`, alterar pointer, exportar ou promover família a partir deste ensaio. O gate S02 e os testes deste piloto não autorizam outros materiais/tamanhos/vistas/tiers.
