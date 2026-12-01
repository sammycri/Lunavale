# Contrato de coorte diagnóstica — fonte03

Este documento define dados para o mesmo loader `tests/mining_tier_pilot_review_source.gd`, não um perfil8×4. A coorte de controle contém somente os nove PNGs reais01. Ferro/lunar continuam materialmente retidos. Não há PNG, witness ou gate positivo02 neste corte.

## Vínculos sem geometria editável na coorte

Manifesto `mining_tier_pilot_composition02`: `diagnostic_only:true`, `publication:false`, os dez `script_refs` atuais e `cohort_ref:{path,sha256}`. A coorte `mining_material_pilot_cohort01` tem `cohort_id`, mesmas flags, `refs.master_gate/starter_manifest`, três `body_refs` e nove `materials` únicos E/S/N × copper/iron/lunar. Os três starter são derivados exclusivamente das fixtures reais. Ordem de desenho e relógios não são parâmetros.

Um body_ref contém exatamente `id,direction,fixture:{path,sha256},Main_gate:{path,sha256},body_dataset_id`. Cada material contém exatamente `direction,tier,revision,body_ref,png_path,png_sha256,canvas,material_dataset_id,native_view_id,keys,refs`. `keys` são cinco registros ordenados `{key,view_id,equipment_id}`; não copiam rect/P/S/rotação/segmentos. IDs de equipamentos são explícitos e únicos; nenhum nome de diretório, prefixo ou tier é inferido deles. `material_dataset_id` é proveniência separada; o equipamento permanece com o dataset corporal/compositor literal.

`refs` contém exatamente `handoff,contract,witness,recipe,receipt,gate`, todos `{path,sha256}`. Caminhos na coorte e no gate novo usam `res://`. Handoff.refs deve enumerar os bytes de PNG, contract, witness, recipe e receipt efetivamente consumidos. O gate fica fora do handoff para evitar dependência circular. O loader pina somente essas referências diretas, não audita recursivamente toda a produção ou evidência do gate.

## Subconjunto nativo normalizado explicitamente

Contratos01 históricos são lidos sem reescrita. Contratos02 podem incluir campos adicionais autorais, mas precisam conservar os campos abaixo, com valores reais:

- Header: `direction`, `fixture_sha256`, `keys` (dez para dois tiers ou quinze para três; não há tamanho total hardcoded).
- Cada registro selecionado por `tier,native_view_id,key`: `body_frame_literal` idêntico à fixture.clip.frames[key]; `starter_equipment_literal` com `equipment_id`, **`equipment_dataset_id`**, `source`, `rect`, `grip_primary`, `grip_secondary`, `working_edge`, `scale_height`, `segments_present`, `segments_literal`, todos iguais ao starter original. Exatamente uma correspondência por chave. Não é `dataset_id` simples no contrato.
- Witness: `failed:0` e `views`. Registro selecionado por `view == native_view_id` e `tier`: `PNG_path`, `PNG_sha256`, `frames` com cinco registros ordenados. Cada frame declara `key,view_id,rect,grip_primary,grip_secondary,working_edge,segments_present,crop_RGBA_sha256`. O loader decodifica PNG como RGBA8 e compara SHA dos bytes de cada crop literal, incluindo RGB sob alpha0. Não redesenha nem altera o PNG.

A única normalização de caminhos é acrescentar `res://` a caminhos relativos históricos do handoff/witness; não é busca de pasta nem fitting. O vínculo direction vem do contrato e da fixture, e o vínculo material do native_view/tier/PNG exatos. `revision` e novos IDs são declarados na coorte; contratos antigos não os ganham retroativamente. A igualdade numérica compara valores finitos exatos de JSON; dimensões, índices e revisões exigem números integrais, sem epsilon/truncamento/arredondamento. N continua com crops48×64 e sem segmentos, igual à fixture.

## Gate de bytes futuro (somente depois de rasters reais)

Schema **`mining_material_bytes_QA01`**. Campos obrigatórios: `approved_for_diagnostic_body_composition:true`, `material_identity_final:false`, `tier_expansion:false`, `publication:false` (todos bool estrito), `source_handoff_sha256`, `allowed_sources`. Este é um gate diagnóstico de bytes, distinto de aprovação de receitas, identidade final, expansão, Main ou família. Um gate antigo nunca autoriza revision2.

Cada elemento de `allowed_sources` contém exatamente:

```
direction, tier, revision,
PNG_path, PNG_sha256,
body_fixture_sha256, body_dataset_id, compositor_dataset_id,
material_dataset_id, native_view_id,
canvas, frame_count, layout, keys
```

`PNG_path` é `res://...`, revisão numérica integral, canvas nativo `[W,H]`, `frame_count:5`, `layout:"horizontal_explicit_rects"`. `body_dataset_id == compositor_dataset_id` é o literal da fixture; material_dataset_id é distinto. `keys` são cinco registros ordenados com exatamente `{key,view_id,rect,crop_RGBA_sha256}`. K2 e K3 são dois registros explícitos mesmo quando seus crops/arestas são equivalentes. Metadados adicionais de QA ficam no topo do gate, fora do registro allowed_sources que é comparado integralmente. Deve haver exatamente uma correspondência para cada material consumido.

O gate legacy546de só libera revision1, com seu próprio handoff d069 e PNG/contrato/witness/receita/recibo membros pinados daquele handoff. Não é fallback para outro gate, arquivo ou revisão. Para as seis novas fontes, serão necessários handoff e witness reais, gate novo e nova coorte metadata-only; o algoritmo comum já reconhece esse schema, mas sua via positiva permanece sem evidência até esses bytes existirem.

## Limites e revisão

O loader continua retornando `entries/frozen` e usando os mesmos Source, Actor, Semantic e Renderer. Altera somente path/id do equipamento copiado da fixture; dataset, corpo, origem, rotações, flags, pegadas, relógios e segmentos são literais. Nenhuma API de produção, dispatcher8×4, perfil completo ou publicação foi criada. Próxima captura usa rodapés780/794 e precisa de QA de layout; equivalência técnica de entradas não é aprovação artística nem equivalência do rodapé em pixels.
