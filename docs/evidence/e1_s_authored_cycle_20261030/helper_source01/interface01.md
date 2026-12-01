# Ciclo S: interface de revisão isolada

Fonte de revisão, ainda sem execução nativa pelo autor. Não publica nem substitui a família normal.

`AuthoredCyclePose.prepare(sample, equipment, feet, contract, source_authority, 47)` produz os mesmos comandos rígidos que `SemanticRenderer.resolve_commands`, `world_partition` e `draw_commands` já consomem. Não chama o `prepare` canônico para disfarçar outro contato. `key_for_elapsed(seconds)` seleciona, sem interpolação, K0/K1/K2/K3/K4 nos instantes 0/150/190/230/400 ms; duração475ms e contato190ms permanecem explícitos. Fora do intervalo, retorna−1.

Contrato exato: schema `authored_native_cycle_review1`, review_id, family `pickaxe`, direction `down`, dataset_id, canvas64×96, pivot32/60, registration_offset0/0, contact_native33.23114374347187/85.52825177494587, contact_frame2, key_starts_ms[0,150,190,230,400], duration_ms475, contact_ms190, height47, feet_policy `fixed`, equipment_policy `rigid`, publicationfalse. Pares de coordenadas JSON e milissegundos inteiros após JSON roundtrip são aceitos.

Sample exato: valid, dataset_id, family, direction, scale_height56, canvas/pivot/registration_offset/contact_native como Vector2, layers, sockets, tool, key_index(int0..4). Layers usam {path, rect:Rect2, depth:int}; sockets usam {primary_hand:Vector2, secondary_hand:Vector2, secondary_active:bool}; tool usa {origin:Vector2, rotation:number, depth:int, visible:bool}. A fixture pode ter metadados externos; não passá-los dentro do sample. Selecionar a vista de equipamento externamente antes de chamar o helper; não inserir view_id no tool.

Equipamento conserva o objeto atual: valid, dataset_id, scale_height56, path, rect:Rect2, grip_primary, grip_secondary, working_edge, segments; id, review_status e working_polygon opcionais. A partição completa e sem sobreposição dos segmentos é conferida pelo utilitário normal. Escala, alvo, translação ou correção de registro por frame são recusados. Corpo/camadas preservam canvas, origem, pés e arredondamento47/56 comuns.

`source_authority` é o mapa path→{sha256:64hexminúsculo,size:[w,h]}. O consumidor confere arquivo/PNG/tamanho reais antes de fornecê-lo; o helper puro confere estrutura e bounds de TODAS as fontes, inclusive ferramenta oculta. O mapa não é prova criptográfica de autenticidade por si só, nem prova que o socket está sobre uma palma real. Autoria e leitura óptica continuam obrigatórias.

Somente K2 exige que a aresta rígida derivada coincida com contact_native (erro nativo≤0.001) e exige ferramenta visível/segunda mão ativa. Nas demais poses a aresta percorre o movimento autorado; não é forçada ao impacto. K0/K4 podem ter ferramenta oculta e segunda mão inativa explicitamente. Qualquer ferramenta visível conserva a pega primária e, se ativa, a secundária no raster real (tolerância normal2px). Retornos não contato têm contact_checkedfalse e erros/contact_expectednull, evitando alegação falsa.

Próximo passo: raiz executa `tests/test_authored_cycle_pose.gd` com `--evidence-root=res://test-results/...` novo. São fontes sintéticas; depois validar a fixture real do agente de arte em cinco poses, sequência completa, contexto e interrupções. Nenhuma aprovação de anatomia, ciclo, alcance ou publicação resulta deste teste puro.
