# Loader/coorte03 — controle dos nove materiais01

Fonte congelada para QA externa, **sem motor ou desktop executados pelo autor**. Os snapshots521d/f690 antecedem as alterações. O mesmo loader agora resolve uma coorte pinada; não há segundo loader/compositor. A única alteração na bancada é o rodapé784/798→780/794. Source, Actor, Semantic e Renderer permanecem iguais aos da GPU02.

- Loader: `tests/mining_tier_pilot_review_source.gd`, SHA `c733e028e461c3e60c3914cef84a6fb6fb00bca49fc9a94a49e06fb5d4105dd9`.
- Bancada: `tests/playtest_mining_tier_pilots.gd`, SHA `0c763fa8778a2f5f20432f9d42d3609d8e4d173a891472d8af49d9a52530602a`.
- Teste: `tests/test_mining_tier_pilot_cohort.gd`, SHA `a63efab2b0558c89cc5884dc936f46551137842d9e0d35cefcd0bc66912f5100`.
- Coorte: `cohort_control03.json`, SHA `c5ba3cb559649b960da13cdcf68b9ae236947c6d89a8f9ef6b8ee64598b2f814`.
- **Usar** manifesto `../tier_pilot_composition01/manifest_ready03.json`, SHA `0290ff2de4bf0115fcc07d651f727235b0ce5a16967763a2a2ac11446be7ea5f`.
- Recibo fonte: `source_handoff03.json`, SHA `e88caf9a5cd87b8afd90ef99eb3bf05bbcc32ed029828c0ee3e5fe5b997999d0`.

`manifest_pending03.json` e `metadata_preflight03.json` preservam a preparação anterior ao último guard de identidade. Não executar o pending: ele pina o rascunho do loader. O ready03 é o corte final. A reconstrução Python dos60 equipamentos contra o manifesto executado na GPU02 é exata; verificou também os45crops RGBA originais e seus refs reais. É prova de metadados, ainda não parse/CPU/viewport/foco/layout. Os nove PNGs são os originais01; cobre legível permanece diagnóstico e ferro/lunar retidos. Não há fonte positiva02.

## CLI para root, somente depois de QA de fonte

Prefixar cada linha pelos argumentos habituais do executável Godot e `--path` do projeto. Os outputs abaixo precisam ser novos.

```
--headless --script res://tests/test_mining_tier_pilot_cohort.gd -- --manifest=res://docs/evidence/e1_closure_20261023/tier_pilot_composition01/manifest_ready03.json --manifest-sha=0290ff2de4bf0115fcc07d651f727235b0ce5a16967763a2a2ac11446be7ea5f --baseline=res://docs/evidence/e1_closure_20261023/tier_pilot_composition01/manifest_pending02.json --baseline-sha=a3adbc237faa33be2b4b275cbe8d68c63fc00a80becfc56ee3e080cffd9736f5 --output=res://test-results/tier_pilot_cohort03_CPU01

--headless --script res://tests/playtest_mining_tier_pilots.gd -- --manifest=res://docs/evidence/e1_closure_20261023/tier_pilot_composition01/manifest_ready03.json --manifest-sha=0290ff2de4bf0115fcc07d651f727235b0ce5a16967763a2a2ac11446be7ea5f --validate-only

--script res://tests/playtest_mining_tier_pilots.gd -- --manifest=res://docs/evidence/e1_closure_20261023/tier_pilot_composition01/manifest_ready03.json --manifest-sha=0290ff2de4bf0115fcc07d651f727235b0ce5a16967763a2a2ac11446be7ea5f --capture-cycle --evidence-root=res://test-results/tier_pilot_composition03_control_GPU01
```

O teste compara12identidades,60equipamentos e60preparações do Renderer com o manifesto histórico, e recusa17metadados negativos: par ausente/duplicado/tierstarter, revisão fracionária/bool/revision2+gatelegacy, body/contract/view cruzados, hashPNG, chave ausente/viewerrada/IDduplicado, overridegeométrico, Ncanvaserrado, gatehash e datasetmaterialigualcorporal. As recusas não criam PNG, contrato, witness ou gate positivo. Após uma configuração válida, cada falha deve retornar sem entries, impedindo fallback da coleção anterior. O teste não executa via positiva do gate futuro sem bytes reais.

## Contrato futuro já alinhado

`NATIVE_CONTRACT03.md` SHA `22a5dc34409da86f39356c731c9659e24b579d6e9bdd3e64ee6b0f4cff529ed2` foi enviado ao artista e à coordenação antes do freeze das receitas02. As futuras coortes misturam cobre01 e seis revisões apenas por metadados pinados, depois de PNG/contrato/witness/receita/receipt/handoff/gate reais. Gate `mining_material_bytes_QA01` liga cada fonte explicitamente à direção, tier, revisão, fixture, datasets corporal/material, dimensões e cinco chaves/crops. Esse ramo ainda não tem positivo real e não recebe aceite por existir código. A validação é direta, sem auditoria recursiva de todas as refs do handoff/gate.

Não há APIs8×4, perfil completo, Main, catalog/pointer ou publicação novos. Root precisa de QA externa antes de parse e de nova captura para equivalência dos12painéis e margens do rodapé; nada amplia o gate material4443 da GPU02.
