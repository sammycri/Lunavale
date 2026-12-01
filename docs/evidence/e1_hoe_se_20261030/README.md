# Enxada SE: preparação e contato próprios02

Duas poses estáticas sobre o idle SE original, com cabeça/rosto, roupa, apoio e ferramenta de perspectiva próprios. Não são espelhamento ou troca de nome do NE/NW. A ferramenta e as mãos são camadas separadas. O autor não executou Godot, não criou ciclo/tiers e não alterou Main, catálogos normais, backlog ou fontes NW congeladas.

- [Fonte02 nativa](../../../assets/art/action_v6/hoe_southeast_pose01/stills02/full.png), [GIF de inspeção](../../../assets/art/action_v6/hoe_southeast_pose01/stills02/animation.gif), [camadas NPZ](../../../assets/art/action_v6/hoe_southeast_pose01/stills02/layers.npz), [ferramenta02](../../../assets/art/action_v6/hoe_southeast_pose01/tool02/full.png).
- [Fixture opt-in](../../../assets/art/action_v6/hoe_southeast_pose01/rig_stills02/fixture.json), [testemunho literal](../../../assets/art/action_v6/hoe_southeast_pose01/rig_stills02/native_witness01.json), [auditoria complementar](additional_audit01.json), [galeria47](../../../tests/review_hoe_southeast_stills.gd).
- [Plano](stills01_plan.json), [construção01](build_stills01.py), [receita01](stills01_recipe.json), [refinamento02 da lâmina](stills02_changes.json), [refinamento02 da ferramenta](tool02_changes.json), [codificação literal dos atlases02](export_stills02.py).

Canvas80×96, pivô40,60, registro0,0, fonte56 e destino47. A margem inferior amplia o canvas sem escalar o personagem: Q25SE nativo é[61.062755184,81.062755184]. O contato usa origem rígida[48.062755184,45.062755184], ângulo0; preparo usa[40,37], ângulo−105°. Pegas próprias da ferramenta[14,24]/[10,14], aresta[27,60]. O cabo termina perto da mão secundária, sem uma cauda longa solta. A lâmina é achatada no plano do chão e tem tang distinto, preservando um único componente opaco8conectado.

Cabeça/face460pixels por pose,145pixels dos pés e108pixels da região declarada de detalhe do torso são RGBA literais da fonte própria, nas translações declaradas. Pés fixos no mesmo suporte; nenhum pixel corporal abaixo do canvas64 original. As máscaras removem as antigas palmas do idle e não deixam pele residual nas linhas35–48 do corpo. As duas palmas efetivas são desenhadas sobre sockets rígidos e se mantêm independentes da ferramenta. Layers se sobrepõem na ordem artística, como nas outras fontes aceitas.

Fonte01 inicial e ferramenta01 ficam preservadas. A primeira inspeção mostrou lâmina arredondada demais; revisão02 achatou somente o plano metálico, sem alterar corpo, braços, mãos, sockets, origem, ângulo ou aresta. As quatro camadas corporais da fonte02 são byte/RGBA iguais às da fonte01. Não há pintura local: NPZ nativo vira três atlases por composição/codificação literal. Pillow foi usado para leitura, verificação, codificação e ampliação diagnóstica do idle, sem desenhar ou corrigir sprites.

Quatro operações Workbench gratuitas, zero geraçãoIA/US$0: fonte01 `d7cbcaf6-b5ac-4ae6-9abe-7acfd2e2eeb8`, ferramenta01 `e0764a46-e671-4ea4-ada0-aab0fbf8d9a5`, fonte02 `3c9f4ffa-3166-49f9-b53a-f64c891ab3cd`, ferramenta02 `2b683914-d4b2-494c-8f7e-108f03f6f2c0`. Estado do serviço `needs_visual_review`; não é aprovação artística.

## Execução pela coordenação

Importar quatro PNGs novos: três de `rig_stills02` e `tool02/full.png`. Sempre usar diretório novo:

```text
--headless --path <original> --script res://tests/review_hoe_southeast_stills.gd -- --evidence-root=res://test-results/e1_hoe_se_stills_20261030/headless01/native
```

GPU: remover `--headless`, adicionar `--capture`, saída nova `res://test-results/e1_hoe_se_stills_20261030/gpu01/native`. Galeria desenha preparo/contato reais47 e um recorte3× literal do contato. As duas poses de100ms do GIF são somente inspeção; o futuro relógio420/210 ainda não foi executado. Julgar anatomia, duas pegas, plano da lâmina, perspectiva SE e contato no Q25. Sem aprovação destes stills, não iniciar ciclo, materiais ou Main SE. Nenhuma publicação antes da família8×4 inteira.
