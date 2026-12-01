# Regressão mínima para a publicação normal V3

Esta lista define o corte de regressão, sem aprovar ou publicar. A root também executará as70 suítes do runner atual, substituindo somente o teste normal de publicação pelo sucessor schema-aware; os outros oráculos e flags continuam intactos.

1. Parse dos três novos testes e do catálogo V1/V3 revisado. `test_mining_family_publication_v3.gd` valida o ponteiro normal realmente instalado, seus negativos atômicos históricos e o leitor exato. O candidato opcional exige caminho+SHA e obtém o family_id do JSON real. Não usar perfil pending como approved.
2. Compatibilidade V1 explícita: `test_mining_v3_catalog_candidate.gd` conserva o LEGACY literal (profile_approved01.json, SHAee1f568d…) e compara read_pointer via normal e candidato. `test_mining_family.gd` e `test_mining_family_source_integrity.gd` conservam os contratos V1 de captura/clock e integridade/importação; os testes sintéticos não aprovam arte. O teste antigo test_mining_family_publication.gd permanece histórico intacto, sem reinterpretar seu gate V1 como V3.
3. V3: positivo32 do `test_mining_family_v3.gd` e34 negativas específicas do `test_mining_family_v3_full_negatives.gd`, com perfil/pin reais e outputs novos. Já há recibos da root nesta revisão; repetir somente se catálogo/perfil final alterar o contrato ou houver novo defeito, sem mascarar expectativas.
4. Prova decisiva do consumo normal: `test_mining_family_v3_production_flow.gd` carrega scenes/main.tscn. Exige o id/path/SHA publicado indicado pelos argumentos e reviewnull; não chama fábrica de review. Default8×4×empty/ore×60Hz=64 casos CPU. Após instalação, GPU focal8direções×lunar×ore confirma o caminho normal, contato/custo/clock/partição e quadro original. Não reapresenta isso como matriz visual inédita32.
5. Entrada real ao redor da mineração: `test_tools_input_flow.gd` (mapa/pausa/menus e ferramentas) e `test_tile_tool_flow.gd`/`test_native_resource_flow.gd` (célula ocupada/vazia, espaço/ponteiro, geometria e contato). Seus NormalClock usam o ponteiro normal e literais de tempo, não o helper de tempo do reader.
6. Utilidade de revisão: `test_mining_v3_human_tiers.gd`, gráfico, exercita o helper F1–F4 real, recusa do título/modal, borda/tecla segurada, tier capturado versus próxima seleção e próximo gesto. Usa slot e encerramento herdados. Não há espelho CPU nem falso foco; o launcher humano continua recusando headless.

Comandos de produção (substituir caminhos/SHA por publicação final real, sempre output novo):

```text
--script tests/test_mining_family_v3_production_flow.gd -- --family-profile=res://<perfil_publicado>.json --family-profile-sha=<sha_final> --evidence-root=res://test-results/<novo_CPU>
--script tests/test_mining_family_v3_production_flow.gd -- --family-profile=res://<perfil_publicado>.json --family-profile-sha=<sha_final> --evidence-root=res://test-results/<novo_GPU> --directions=right,down_right,down,down_left,left,up_left,up,up_right --tiers=lunar --rates=60 --conditions=ore --capture
```

O teste humano aceita somente os dois argumentos herdados family-profile/family-profile-sha e imprime seu diretório de evidências PID/USEC. timeline.json contém a prova dos controles; review_session.json no slot exclusivo contém freeze/teardown/restauração finais. O autor destes novos testes não executou Godot; os recibos da root e QA externa devem ser adicionados separadamente.
