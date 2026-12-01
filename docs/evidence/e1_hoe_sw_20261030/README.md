# Enxada SW: duas poses próprias02

Preparação e contato sobre o idle SW original, com rosto, roupa, alça e bolsa do lado correto. Braços/mãos novos e ferramenta de perspectiva SW independente; não há espelhamento da imagem SE. O autor não executou Godot, não criou ciclo/tiers/Main e não alterou normais, backlog ou fontes SE/NW congeladas.

- [Fonte02](../../../assets/art/action_v6/hoe_southwest_pose01/stills02/full.png), [GIF de inspeção](../../../assets/art/action_v6/hoe_southwest_pose01/stills02/animation.gif), [NPZ de camadas](../../../assets/art/action_v6/hoe_southwest_pose01/stills02/layers.npz), [ferramenta01 própria](../../../assets/art/action_v6/hoe_southwest_pose01/tool01/full.png).
- [Fixture opt-in](../../../assets/art/action_v6/hoe_southwest_pose01/rig_stills02/fixture.json), [testemunho literal](../../../assets/art/action_v6/hoe_southwest_pose01/rig_stills02/native_witness01.json), [auditoria complementar](additional_audit01.json), [galeria47](../../../tests/review_hoe_southwest_stills.gd).
- [Plano](stills01_plan.json), [receita01](stills01_recipe.json), [limpeza02 guardada](stills02_changes.json), [máscara equivalente para futura autoria](stills02_equivalent_mask_recipe.json), [exportação literal02](export_stills02.py).

Canvas80×96, pivô40,60, registro0, fonte56→47. Margem inferior acolhe Q25SW nativo[18.937244816,81.062755184] sem aumentar o personagem. Contato usa origem rígida[31.937244816,45.062755184], ângulo0; preparo usa[41,37], ângulo105°. Duas pegas[34,24]/[38,14], aresta[21,60] e lâmina achatada no plano do chão. O cabo termina próximo da mão secundária. Ferramenta348pixels opacos, um só componente8conectado; ambos sockets e working polygon são opacos.

Cabeça/rosto480pixels, pés138pixels, região central de bolsa24pixels e alça42pixels preservados como RGBA literal da fonte SW nas translações declaradas. Pés fixos, sem pixels corporais extras no chão ou abaixo do canvas64 original. Máscaras removem as palmas antigas, com verificação de ausência de pele residual nas duas regiões; as duas palmas efetivas são camadas separadas em sockets rígidos. Sobreposições corporais são intencionais e ordenadas. Atlases são composição/codificação literal de NPZ nativo, sem pintura local.

## Revisão da fonte antes do handoff

Fonte01 `1c606562-84eb-4cbf-b89a-58088c2a6041` e ferramenta01 `8a367396-c3aa-4448-98b3-b3657da6e7ca` preservadas. Inspeção identificou cinco pixels do contorno do braço antigo fora da máscara, por pose. Fonte02 `7fa092a7-4aad-4203-9b1c-c90a58c9e677` remove somente esses pixels com RGBA esperado guardado; ferramenta, braços novos, mãos, rig e poses não mudam. Todas as outras camadas permanecem byte/RGBA iguais.

O retângulo inicial de diagnóstico da alça incluía a linha29 da cabeça/pescoço, que desce1px no contato. O testemunho final usa a região real da alça[29,33,36,39], sem mudar arte ou tolerância da cabeça. A bolsa central usa[34,42,38,48]. Os pontos de identidade são verificados na camada de corpo; podem ficar ocluídos pelos braços no composto, conforme a pose.

Três operações Workbench gratuitas, zero geraçãoIA/US$0. O serviço diz `needs_visual_review`, sem aprovação artística automática. Pillow foi usado somente para leitura, verificações, codificação literal e ampliação diagnóstica do idle; nenhuma correção de sprite por Pillow.

## Execução pela coordenação

Importar quatro PNGs novos: três de `rig_stills02` e `tool01/full.png`. Usar diretório novo:

```text
--headless --path <original> --script res://tests/review_hoe_southwest_stills.gd -- --evidence-root=res://test-results/e1_hoe_sw_stills_20261030/headless01/native
```

GPU: remover `--headless`, adicionar `--capture`, usar `res://test-results/e1_hoe_sw_stills_20261030/gpu01/native`. Galeria mostra preparo/contato47px reais e recorte3× literal do contato. GIF de duas poses100ms é somente inspeção; relógio420/210 ainda não foi executado. Julgar corpo/roupa/bolsa SW, pegas reais, lâmina plana e contato Q25. Só após aprovação destes stills iniciar ciclo; depois materiais/Main e gate conjunto32pares. Sem publicação parcial.
