# Diagnóstico do índice 26 — revisão corporal legada com produção V4

Análise somente leitura de `test_mining_family_flow`. Nenhum runtime, teste histórico, ponteiro ou backlog foi alterado. A [observação reduzida](publication_flow_legacy_observation01.json) preserva hashes, falhas e três casos do relatório original.

## Evidência executada

O relatório `test-results/e1_mining_broad84_lab01/test-results/mining_targeted_compat02/test_mining_family_flow/timeline.json` pertence ao Main **13b15d81fb3a60cad5bbb6bb21c66bdbd7922a8fa27340539c7513d31c12cbc9**. Registra 86.915 verificações, 216 casos, 24.848 quadros e **24 falhas**, todas na expectativa de ordenação de `ore` comum em E/W, quatro níveis e três clocks. As falhas foram preservadas como falhas.

O ensaio declara `mineral_selection.mode=normal_catalog`, fonte `kit_v1/sources/stone_authored_03.png`. Porém a apresentação efetiva registrada é `tile_resources_v1/pilot_stone01/source.png`, `registered_review`, variante `stone_1x1_tile01`. A revisão explícita de mineral está vazia; a variante veio da publicação V4.

Exemplo `right_starter_60_ore`: pés `(789.8027,688.4700)`, sort da pedra `(816,691.5)`, 58 quadros split e nenhum nosplit. O mesmo ocorre em W. Já o caso `ore_minus4` também fica split. Ambos acertam duas vezes, HP20→18 e energia100→92; isto isola a falha observada na apresentação/ordenação esperada, sem inventar falha de transação.

## Causa e menor correção proposta

As referências abaixo apontam o Main do laboratório lido durante a análise. Ele já havia avançado para **23e81f7805af25e9a3fdcb4c5780ab7d82550b68f7d3cde6373ab7137b0a7c71**; não se afirma que essa leitura seja uma nova execução do hash13b.

- `scripts/main.gd:1014`, `_frame_profile_for`, exclui revisão corporal, piloto ou stroke explícitos. `begin_tool_action`, por volta de1435, seleciona `_mining_family_review` antes da publicação. Portanto a evidência não sustenta substituição do corpo legado por V4.
- `scripts/main.gd:1365`, `tile_resource_pose`, primeiro escolhe variantes minerais explicitamente registradas; quando não há tipo registrado, consulta `_mining_production_variants` sem a mesma exclusão de revisão corporal. É o ponto de mistura demonstrado pelo relatório.
- `mineral_sort_position`, linha1389, e `draw_mineral`, linha2504, consomem esse resultado. Uma guarda nessa seleção central pode corrigir conjuntamente fonte, sort e ponto apresentado, sem adulterar cada consumidor.

Proposta: manter a prioridade de variante mineral explícita. Somente no fallback da produção, uma revisão corporal legada deve retornar `enabled=false`, selecionando o kit nativo `ResourceGeometry` já configurado. Sem revisão, a publicação V4 e sua recusa de superfícies ausentes continuam intactas. Não limpar `_mining_production_variants`, não desabilitar o ponteiro e não relaxar a expectativa do teste.

## Guardas necessárias antes de aceitar

1. O teste chama `clear_mining_family_review` durante o preparo (`tests/test_mining_family_flow.gd:464`), mantendo o corpo capturado. A política mineral também deve permanecer legada até esse golpe terminar; considerar a captura ativa não-V4/piloto ativo evita trocar pedra/sort após o clear. O próximo golpe deve retornar à publicação normal.
2. Uma variante mineral explicitamente registrada continua prioritária durante a revisão corporal. Outro tamanho do mesmo tipo não deve cair silenciosamente para uma fonte pequena.
3. Sem revisão, verificar V4 normal: corpo, fonte, sort, dois ramos e publicação inalterados. A cobertura de publicação do sucessor índice29 não substitui essa integração.
4. Reexecutar o índice26 original no novo hash, sem transformar os 24 casos em aprovação por adaptação do oráculo.

Achado adicional de leitura, **ainda não reproduzido nesta matriz**: `work_intent`, por volta de978, escolhe o cálculo de direção do mouse apenas pelo tipo da publicação V4. A matriz de 216 casos usa teclado. A mesma política de prioridade de revisão deve orientar essa decisão, com um caso de ponteiro explícito, para evitar que um perfil corporal legado herde discretamente a quantização V4.

Nenhum patch runtime foi aplicado por esta análise. O reteste depende da candidata isolada que a coordenação fornecer.
