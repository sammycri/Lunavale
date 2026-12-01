# Executor focal reutilizável — entrega para parse/QA pelo root

Somente três fontes novos, sem engine. N/S congelados, produção e PNGs preservados. A direção e heading vêm da fixture validada; tier0 somente. O gate independente deve autorizar exatamente essa direção/fixture. N/S não são aceitos por este executor novo.

| Arquivo | SHA256 |
|---|---|
| `tests/fixtures/directional_human_playtest_main.gd` | `7b178f07768bd1db2017c81769a47e81bf56a967a136aae4b5452a26c3943262` |
| `tests/playtest_directional_human_main.gd` | `e52a12002be617e1a4c4014950ea296f05855b7663e968f7754d50a93c120f02` |
| `tests/capture_directional_human_main.gd` | `b1e76aef8d87d1ffae273505ab362e80c33267333f1bab42ce0e3b390119cc7c` |

O launcher reutiliza monitor/teardown N; bootstrap e leitor de opções são compartilhados pelo launcher/capturador novo. O adaptador reutiliza desenho/textura/quit N. O capturador é único para SE/SW/NE/NW/W/E, quatro casos e352originais. Negativos por starts normais UP/starter e direção candidata/copper exigem pose normal válida; idle/NPC/outra ferramenta excluídos. Refusals pré-Main ficam para processos separados do root.

Aproximação diagonal usa InputEvent real e primeiro delta físico divergente, não reposicionamento. Spawn calculado por CELL_STEPS, alvo por Grid.target_cell. A partição deriva dos comandos/planos reais; SE/SW não herdam a restrição K2/K3 de S. Recibo inclui fontes/clock antes/depois e hashes de textura nos comandos resolvidos, além de igualdade PNG/readback pré-encoder. Nenhuma publicação/família é aprovada pelo programa.

Próximo ensaio SE, somente após revisão das fontes e processos negativos, com `--script res://tests/capture_directional_human_main.gd --`:

```text
--review-fixture=res://assets/art/action_v6/mining_southeast_projection01/fixture_pending01.json
--review-fixture-sha=557819987202fe6e62cc920893528ca0e3cfaef0269547472ceb954555fe243d
--review-qa=res://docs/evidence/e1_tile_alignment_20261022/qa_SE_Lunavale_cycle01_review.json
--review-qa-sha=47d603c1d04fbaf4a71272820c60f4ae688d4c3e29027f8a9de177f333b94e10
--evidence-root=res://test-results/southeast_lunavale_Main01
```

O output deve estar ausente. Header técnico NORTH no teardown herdado não identifica a direção; snapshot/relatório/escopo e título são explícitos. Estes hashes são fonte entregue para revisão, ainda sem parse/execução certificados. Qualquer correção anterior à captura deve ganhar novos hashes, preservando os bytes efetivamente executados.
