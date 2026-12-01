# V3 — entrega de fonte para revisão

Código novo, sem alterar v1/v2, Main normal, Renderer, catálogo ou pointer. O perfil parcial real contém8starters atuais/40bindings e nunca promete32. O factory Main novo herda o tipo v1 e troca apenas a configuração explícita para V3; begin_action/capture/clock/effects/Renderer/world_partition continuam existentes. O launcher herda save exclusivo/teardown e recusa perfil parcial.

A authority JSON é o índice compacto de fontes/dados. Configuração compara o Dictionary integral à authority pinada, corpos à fixture autorizada e geometria dos upgrades ao starter da mesma chave; material usa dataset separado. A edição/extração de equipamento é sempre path/id, não novo corpo ou segundo compositor. Bytes/pixels importados e PNG nativo são conferidos; ausência de textura não passa. O builder lê PNG em memória para hash, nunca escreve raster.

Próximos comandos para ROOT após QA de fonte (não executados pelo autor):

```
Godot --headless --path . --script res://tests/test_mining_family_v3.gd -- --profile=res://assets/art/action_v6/mining_lunavale_family02/starter_partial01/profile_pending01.json --profile-sha=4bbadae3d95f2666ea8bca943893a31b5564f3e61b0a66c67365ee0eeb3efee6 --evidence-root=res://test-results/mining_v3_starter_CPU01
```

Para as9fontes piloto reais: criar lista de materiais no formato do handoff e montar diretório novo via `tools/build_mining_family_v3.py --output=res://assets/art/action_v6/mining_lunavale_family02/<nova-revisao> --materials=res://<lista-real.json>`. Resultado terá17pares, não32. O mesmo teste percorre os pares existentes.

Com24upgrades reais, builder monta authority32. QA externo emite `mining_family_review_gate_v3` vinculado ao SHA da authority; repetir montagem em caminho novo com `--family-gate=res://<gate-real.json>` mantém os dados/bytes da authority e cria perfil gateado. `--require-complete` no teste recusa parcial; só depois de imports e CPU usar `tests/playtest_mining_family_v3.gd -- --family-profile=res://<perfil32> --family-profile-sha=<hash-real>`. Esse launcher é Main livre isolado com32pares, não prova automática de matriz nem captura352PNG. Root reutilizará a infraestrutura de matriz no passo seguinte sem compositor novo.

`source_handoff01.json` inclui pins, campos de material/gate, fronteiras e próximo dispatch normal. Godot/arte/GPU/matriz/publicação permanecem pendentes. Não há gate futuro ou PNG sintético contado como real.
