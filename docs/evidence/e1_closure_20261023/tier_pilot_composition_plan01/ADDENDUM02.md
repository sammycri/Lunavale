# Correção02 — identidade de material fora do contrato de composição

O plano01 e seu JSON são históricos e permanecem intactos. A root identificou uma incompatibilidade concreta: `SemanticRenderer.prepare` exige `sample.dataset_id == equipment.dataset_id`. O plano01 mudava esse campo para o dataset do material e seria recusado por `dataset_mismatch`.

Na implementação autorizada, **equipment.dataset_id permanece literalmente o dataset corporal**. O overlay altera somente `path` e `id`. O dataset próprio do material existe apenas em `material_dataset_id` no painel/registro e no relatório, junto de `tier` e `tier_index`. Não se modifica sample, clip, body_dataset_id ou Renderer para passar a validação. O starter mantém também path/id originais. Os doze pares direção×material continuam explícitos e nenhum upgrade é apresentado como fixture starter.

QA independente de materiais: `Tier_pilots01_material_qa/review01.json`, SHA `546de54fa2c3f56d2e0fe2b476d528c90c615524064ff0e8c7c006b9e2359ab1`, permite **somente composição diagnóstica**. FerroE/N e lunarN/E não têm identidade final suficientemente legível em1×; expansão e aceites finais continuam retidos. Esse gate deve ser pinado e verificado pela bancada nova.

Precisão de preservação: alpha, tinta, madeira, centrosP/S/aresta e ausência de hardware na vizinhança1px passaram. Isso **não** significa que todos os pixelsRGBA nas vizinhanças3×3 ficaram iguais: a nova rampa metálica muda21 vizinhanças em15 slots. Não há movimento de alpha ou hardware nessas diferenças. A prova de composição reutiliza os bytes exatos do QA, sem declarar igualdade dessas cores nem remediá-las.

`design_contract02.json` corrige apenas esse contrato e acrescenta o gate material. Implementação e revisão de fonte são novas evidências, sem testes de motor/negativas/foco declarados antes de execução real. O desenho de herança,12 painéis960×800 e SemanticRenderer único continua sujeito a parse e QA externo.
