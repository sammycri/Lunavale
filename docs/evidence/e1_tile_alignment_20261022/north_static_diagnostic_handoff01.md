# Norte — diagnóstico estático K2, entrega 01

22/10/2026. **Preparado para revisão; nenhum motor executado pelo autor.** O ensaio não aprova composição, rig, palma, contato, animação, ferramenta normal ou publicação. O novo feedback sobre costas mantém a promoção NW retida; os problemas de atuação e da alça em N3/NE3 continuam na revisão artística.

| Novo arquivo | SHA256 |
| --- | --- |
| `tests/fixtures/north_mining_static_main.gd` | `9fe7d42cea6d3fc1f94c8d52f87deb8e0ed07481fc2167472b3881dece68a14c` |
| `tests/render_north_mining_preflight.gd` | `5730ace0937993d50eea43452a7611f2a261d56bb65c3cf6048b8af502ca3851` |

Comando gráfico, somente após revisão e execução pelo coordenador:

```text
--path . --script res://tests/render_north_mining_preflight.gd -- --capture --evidence-root=res://test-results/north_mining_static01
```

Exige pasta de saída nova, perfil literal pending6f953 e GPU real. Não há modo headless de captura ou opção de outro tier/direção. O profile completo mantém cinco corpos distintos e 50 fontes, sem instalar perfil alternativo ou aprovado. A subclasse Main é carregada dinamicamente depois do autoload Game, com guardas de bootstrap e teardown.

São duas arenas: pedra registrada 1×1 original e pedra normal antiga do kit aprovado. A primeira configura a variante real; a segunda limpa a revisão e confirma a geometria normal nativa. Em cada arena, o Driver faz a aproximação N por InputEvents e primeira diferença física, com spawn inicial declarado e assentamento normal da câmera. Não há escrita posterior nos pés, câmera ou alvo. Um Space real captura 475/140 ms; nove ticks de 60 Hz levam ao K2 bruto150 ms com um efeito, HP20→19 e custo4. O Driver e o processador de toast da UI param; três controles compartilham esse estado.

| Controle | Única mudança visual pretendida |
| --- | --- |
| `baseline_off` | Pose N2 literal, ferramenta desativada como no perfil. |
| `short_on` | Mesmo sample e equipamento curto; apenas `tool.visible=true`. |
| `middle_on` | Mesmo corpo/guia/giro/plano; ferramenta ativa com a projeção média existente. View ID emprestado e dataset visual temporariamente vinculado ao sample N. |

A guia primária atual é (33,35), origem (33,35), rotação0, depth−10 e secundária inativa. **Não é uma palma observada.** `palm_provenance` do N2 tem `observed=false`, `rgba=null` e `hidden_primary=true`; N3 também tem guia oculta não certificada. Nenhum pixel de pele, socket novo ou certificado de pega é criado. Os erros numéricos e a aresta calculada são dados de diagnóstico, não prova de mão ou metal visível.

A fonte média é `res://assets/art/action_v5/equipment/pickaxe_short_tail01/north_middle.png`, SHA `98fefe2a7e97d070f173036a01a1523ea4f0374dabaebb742abdd46819f6dd02`, nativa40×44. O equipamento original vem da entrada `up_left_north_middle` do perfil completo. Mantém PNG, retângulo, P17,29/S20,23, aresta, segmentos, escala e demais campos. Só seu `dataset_id` da cópia visual é vinculado ao N, pois o renderer exige igualdade com o dataset corporal. O original e a cópia são registrados separadamente.

Essa textura não pertence ao subconjunto N da captura ativa, que só carrega long/short. Por isso o root autorizou um resolver exclusivo da fixture: no N/K2 `middle_on`, fornece apenas a PNG média pinada; todos os outros paths são delegados à captura original. O override de desenho usa o mesmo SemanticRenderer. Não adiciona textura, view ou hash à captura/família. Um contador confirma o consumo real da textura extra pelo desenho. Falha de recurso, pega ou comando produz erro e reprovação, sem fallback silencioso.

Os seis originais serão960×540 RGBA8, com SHA antes do encoder e igualdade após decodificar o PNG. Cada linha registra sample/equipment original e modificado, comandos/bounds, erros de pega, aresta esperada/calculada, guia/proveniência, pedra/draw/reserva, seleção/intenção/marcador, pés, câmera, HP/energia e estado congelado. A captura ativa e o perfil precisam continuar iguais após os três controles. As fontes antes/depois incluem a textura extra, 50 fontes da família, runtime, ancestors dos helpers, pointer e projeto. O slot temporário é próprio, novo e separado, com remoção limitada aos nomes esperados e restauração do save_override.

Reutilizam-se apenas bootstrap, Driver/aproximação, estado, serialização, apresentação mineral e hashing já existentes; os históricos NW/EW não foram alterados. Main909, perfil6f953, pointerdc0 e projeto5bb permaneceram byte-exatos na conferência do autor. Nenhum parser Godot, import ou execução foi realizado por este agente. Os toggles podem esclarecer supressão versus composição, mas não consertam, por si, postura, peso, alça, punho, recuperação ou contato da animação.
