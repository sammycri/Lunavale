# Experimento frontal opt-in — fonte para revisão

29/10/2026. Implementação autorizada pela coordenação, **ainda sem compilação/execução ou aceite** deste autor. Não é mudança de alcance/elegibilidade, correção deS/SE, publicação normal ou conclusãoE1. O [parecer de produto](../approach_probe01/art_contract_review01.md) e a [candidata de frente já existente](../approach_probe01/front_surface_candidate01.md) delimitam o experimento.

## Dois arquivos novos

- `tests/fixtures/copper_front_feedback_review_main.gd` estende o Main de produção. A configuração pinada da máscara ocorre antes de entrar na árvore. O único hook é `resolve_resource_hit`: lê a pose semântica real em elapsed/duration do evento e a aresta rígida, confronta o pixel nativo com a faceta310px do mesmo cobre2×2 e, só no contexto E inferior, passa esse ponto ao `super`. Falta de testemunho mantém o ponto original. **Nunca recusaHP, muda força/custo ou busca outro recurso.** Registra ponto antigo/candidato, pose, material, intenção e digest de geometria/entidades antes/depois.
- `tests/probe_copper_front_feedback.gd` herda o probe0a419 e mantém os seis casosSdireita/SE/Einferior×centro/primeira colisão, entrada/caminhada/gesto e guardas de captura. Usa uma fábrica explícita da nova subclass; `main.tscn` contém somente o rootNode2D/script. Setup da fábrica Main02 foi copiado com essa diferença declarada. O finish também é um sucessor explícito para não gravar o escopo enganoso de “Main normal integralmente validado”.

Pais Main0284f, matrizd343 e probe0a419, `scripts/main.gd`, feedback normal, PNGs, variantes, família, clocks e catálogo não foram editados. Nenhum runner canônico inclui este experimento.

## O que o harness exige ao executar

A comparação pinada com `approach_gpu01/native/report01.json` conserva condições, posições, célula/ID/layout, input/traces, fontes da família, HP/custos/recompensas e cronologia. Só admite slot novo, metadados de captura/PNGs, trace da subclass e `contact_marks` de E inferior como diferenças. Nos quatro controlesS/SE até os marcadores devem permanecer iguais. Espera exatamente dois testemunhos frontais e quatro fallbacks originais, comHP2→1 e4energia em todos, e nenhum deslocamento de ator/câmera/minério/outras entidades dentro do callback.

Isso são **assertivas a executar**, não resultados já obtidos. A subclass reutiliza gameplay herdado, mas sua execução não certifica integralmente o Main normal. O vínculo de fontes e comparação funcional não aprova pixels ou contato óptico. Máscara nativa/pose real também não bastam para provar visibilidade: o próximoGPU e outro revisor precisam julgar E inferior emK2.

## Execução pela coordenação

Primeiro, importar/compilar e executar headless com uma pasta nova:

`--headless --path <raiz original> --script res://tests/probe_copper_front_feedback.gd -- --evidence-root=res://test-results/e1_copper2x2_20261029/front_feedback_headless01/native`

Depois de revisão técnica favorável e desktop disponível, o mesmo script aceita `--capture` sem `--headless`, em outra pasta nova. Mantém viewport960×540, foco persistente, hash/readback e PNG round-trip dos pais. O relatório será `report01.json`, sempre `is_gate:false`/`art_accepted:false`, com o escopo da subclass e os snapshots frontais explícitos. Não adicionar esta fonte ao inventário80 nem trocar catálogo normal por causa do piloto.

Se compilar ou executar falhar, preservar a tentativa e revisar a causa antes de um sucessor. A coordenação e outro agente devem revisar o código/resultados antes de qualquer aceite; este autor não executou Godot/GUI nem gerou arte neste incremento.
