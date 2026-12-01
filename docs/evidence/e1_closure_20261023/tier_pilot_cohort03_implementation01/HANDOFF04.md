# Corte03 final para QA e execução root

**Este handoff substitui HANDOFF03 e seu pin de manifesto.** Nenhum motor havia executado o rascunho. Os drafts anteriores permanecem pinados em `source_handoff04.json`; o último guard apenas recusa uma starter_ref inválida antes de acessar seu conteúdo. Não altera equipamentos, corpo ou composição.

| Arquivo | SHA256 final |
|---|---|
|`tests/mining_tier_pilot_review_source.gd`|`a3ab21ce7dc335b594fa61dfe936ab1d881c93b6cd1eef09b02c6fcf145f83b1`|
|`tests/playtest_mining_tier_pilots.gd`|`0c763fa8778a2f5f20432f9d42d3609d8e4d173a891472d8af49d9a52530602a`|
|`tests/test_mining_tier_pilot_cohort.gd`|`a63efab2b0558c89cc5884dc936f46551137842d9e0d35cefcd0bc66912f5100`|
|`../tier_pilot_composition01/manifest_ready03.json`|`3ed0c638d09954be11d0c6bb19a6da13dc81d31ec73acda12e087472c876bcd1`|
|`cohort_control03.json`|`c5ba3cb559649b960da13cdcf68b9ae236947c6d89a8f9ef6b8ee64598b2f814`|
|`source_handoff04.json`|`5ec27bc40b71e9ae875037e1d5d05411b2b1050312971eb746c54297d716db6c`|

Os snapshots521d/f690 antecedem as edições. A reconstrução Python conferiu os60equipamentos literais contra o manifesto GPU02 e os45crops RGBA dos nove PNGs01; o teste de motor ainda não foi executado. A alteração da bancada é exclusivamente o rodapé780/794. Mesmo Actor/Renderer/Source/Semantic, corpo/dataset/P/S/rect/segmentos/relógios da fixture; overlay altera somente path/id explícitos. O manifesto não duplica60geometrias. Gate legacy somente revision1; nenhum gate positivo02 foi fabricado. Fonte/metadata congelados aguardam QA externa.

## Comandos root depois da QA

Prefixar pelos argumentos habituais do Godot e `--path` deste projeto. Outputs novos:

```
--headless --script res://tests/test_mining_tier_pilot_cohort.gd -- --manifest=res://docs/evidence/e1_closure_20261023/tier_pilot_composition01/manifest_ready03.json --manifest-sha=3ed0c638d09954be11d0c6bb19a6da13dc81d31ec73acda12e087472c876bcd1 --baseline=res://docs/evidence/e1_closure_20261023/tier_pilot_composition01/manifest_pending02.json --baseline-sha=a3adbc237faa33be2b4b275cbe8d68c63fc00a80becfc56ee3e080cffd9736f5 --output=res://test-results/tier_pilot_cohort03_CPU01

--headless --script res://tests/playtest_mining_tier_pilots.gd -- --manifest=res://docs/evidence/e1_closure_20261023/tier_pilot_composition01/manifest_ready03.json --manifest-sha=3ed0c638d09954be11d0c6bb19a6da13dc81d31ec73acda12e087472c876bcd1 --validate-only

--script res://tests/playtest_mining_tier_pilots.gd -- --manifest=res://docs/evidence/e1_closure_20261023/tier_pilot_composition01/manifest_ready03.json --manifest-sha=3ed0c638d09954be11d0c6bb19a6da13dc81d31ec73acda12e087472c876bcd1 --capture-cycle --evidence-root=res://test-results/tier_pilot_composition03_control_GPU01
```

O teste positivo usa somente bytes01 reais. Compara12identidades,60equipamentos e60preparações do Renderer ao manifesto histórico; após validade,17recusas de cópias de metadados não podem retornar entries antigas. Nenhum PNG/gate/contrato é alterado. A via positiva `mining_material_bytes_QA01` permanece sem teste até existirem os seis rasters02 e gate reais. O contrato definitivo `NATIVE_CONTRACT03.md` foi entregue ao artista antes do freeze das receitas02; futuras coortes precisam apenas desses metadados, mantendo código congelado.

Este controle continua **materialmente retido** para ferro/lunar. Cobre legível é diagnóstico. Não há equivalência GPU/layout/foco reivindicada pelo autor, aceite8×4, Main, catálogo/pointer normal ou publicação. Root faz parse, testeCPU/validate e captura somente após QA independente da fonte; margem de rodapé precisa ser lida no viewport novo.
