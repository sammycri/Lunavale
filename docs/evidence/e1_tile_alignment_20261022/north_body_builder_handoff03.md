# Builder norte preparado — não executado

Arquivo novo: `assets/art/action_v6/mining_north_body_pilot01/integration01/build_pending_profile01.py`, SHA `b9ccb81e694076a359fa21fb9d86e4707a2752fcefba5b58c9a4f061a0cc6f93`. Somente a AST Python foi analisada. Nenhum perfil/audit JSON foi produzido e nenhum Godot foi executado. O parecer corporal ainda não libera montagem: o próximo gate precisa aprovar explicitamente fonte/camadas e rig experimental.

A base é o perfil experimental6f953, completo8×4/50fontes. A decisão posterior do root/autor fixa **um atlas integral nativo320×64**, sem camada frontal artificial, substituindo os dois atlas N antigos apenas no índice de render. O resultado esperado tem49fontes (48 mantidas+1 nova), família `BL01105_mining_north_body_pilot01`, dataset N `BL01105_north_body_pilot01` e status pendente. Esta decisão atualiza a opção1/2atlas da nota02; não altera essa nota histórica.

## Interface acordada

O builder espera o futuro `res://assets/art/action_v6/mining_north_body_pilot01/source_handoff01.json`, com `profile_source={path,sha256}` fixando6f953 e `clip_patch={path,sha256}`. O fragmento precisa ter a mesma base, `dataset_id` novo, `direction_patches.up` contendo somente `frames` (`"0"` a `"4"`) e `observations={path,sha256}`, além dos mapas `source_hashes_added`/`source_pixel_hashes_added` de um PNG novo.

`observations01.json` descreve direção/dataset/canvas/pivô/registro/altura e cinco `poses` ordenadas. Cada pose fornece `index`, `whole_source`/`whole_source_sha256` (`raw01/00..04.png`), `layers`, `layer_sha256`, `frame_tool` e duas `observed_actual_palms`, nomeadas primary/secondary. A camada única é `{path,rect:[64×índice,0,64,64],depth:0}`. Seu recorte deve ser RGBA idêntico ao raw aceito, sem perda/recolor/transparência alterada; os cinco rasters devem ser distintos.

Uma palma visível usa pixel nativo inteiro e `actual_rgba` conferido no raw. Guia primária oculta usa coordenada autoral, `visible=false`, RGBA nulo e nota explícita; `palm_provenance` mantém `observed=false`/`hidden_primary=true`. Isso não certifica uma mão na camisa. A classificação de pele e a ligação anatômica dependem da leitura visual independente; igualdade RGBA sozinha não as prova. Secundária ativa exige pele visível; inativa mantém socket sentinela `[0,0]`.

O QA futuro precisa da flag **`approved_source_layers_and_experimental_rig:true`** e `evidence_refs` sem duplicatas, com todos os caminhos/SHA atuais do handoff, fragmento, observações, cinco raw e atlas. O CLI exige SHA explícito do handoff e do próprio QA, sem defaults inventados. O builder reconfere todos esses arquivos antes de escrever e recusa saídas preexistentes.

## Delta protegido

Somente os quatro campos visuais de cada frame N (`layers`, `sockets`, `tool`, `palm_provenance`) podem ser substituídos; keyset, `authored_key`, fase literal e qualquer outro campo do frame ficam iguais. O clip recebe dataset/revisão/status/proveniência novos. Total475ms, contato140ms, pivô32/60, registro0, canvas64, altura56 e `contact_native` permanecem literais. Os sete outros clips ficam iguais, inclusive seu histórico de revisão.

Dos64descritores de equipamento, apenas o `dataset_id` de `up_north_long`/`up_north_short` nos quatro tiers muda: oito vínculos. PNGs, grips, escala, segmentos, working edge, IDs e todos os outros campos permanecem iguais. As novas poses só podem escolher essas duas projeções N existentes, com profundidade−10 atrás do corpo. `north_middle` precisaria de autorização/delta próprio; o resolver temporário do diagnóstico não entra na família.

## Próximo passo autorizado ao root

Após fonte+rigQA congelados e autorização explícita, invocar o builder com `--handoff-sha`, `--source-rig-qa res://<parecer-real.json>` e `--qa-sha`, usando os hashes reais; o destino padrão é um **novo** `profile_pending01.json` ao lado do script, acompanhado de `_assembly_audit.json`. Não há hash de perfil futuro nesta entrega.

O root já preparou `.local-checkpoints/run_north_body_pilot01.py`: import→precisão completa160grupos→galeria N4tiers em47/56; a etapa Main separada exige leitura estática antes das duas superfícies/176PNG por superfície. Essa sequência ainda não foi executada para este corpo por esta entrega. Composição, contato/ciclo, demais defeitos de costas e publicação continuam pendentes; o pointer normal permanece EE1.
