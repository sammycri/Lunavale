# Enxada NW: ciclo starter01 para revisão

Onze poses de420ms e contatoK6 aos210ms, usando o corpo NW original e a ferramenta NW própria. As poses de preparoK2 e contatoK6 preservam literalmente os três layers das duas poses já aceitas. O autor não executou Godot/janelas e não alterou catálogo normal, Main, renderer, backlog ou famílias aprovadas.

- [Prancha nativa](../../../assets/art/action_v6/hoe_northwest_pose01/cycle_nw01/full.png), [GIF420ms](../../../assets/art/action_v6/hoe_northwest_pose01/cycle_nw01/animation.gif), [NPZ](../../../assets/art/action_v6/hoe_northwest_pose01/cycle_nw01/layers.npz), [recibo](../../../assets/art/action_v6/hoe_northwest_pose01/cycle_nw01/receipt01.json).
- [Fixture opt-in](../../../assets/art/action_v6/hoe_northwest_pose01/rig_cycle01/fixture.json), [testemunho de codificação literal](../../../assets/art/action_v6/hoe_northwest_pose01/rig_cycle01/native_witness01.json), [galeria47](../../../tests/review_hoe_northwest_cycle.gd).
- [Receita](cycle01_recipe.json), [rig/tempos](cycle01_rig.json), [construção da receita](build_cycle01.py), [codificação dos atlases](export_cycle01.py).

K0idle, K1reunir, K2preparo aceito, K3elevar, K4descer, K5baixar, K6contato aceito, K7puxar, K8recolher, K9soltar e K10idle original. Durações30/40/40/40/30/30/40/40/50/40/40ms. A ferramenta e as duas palmas acompanham rigidamente o arco, sem deformação por quadro; a puxada move o conjunto[+2.474873734,+2.474873734] em direção aos pés, distância3,5px. K9 oculta a ferramenta e libera explicitamente a mão secundária; K0/K10 são idle com ferramenta oculta. Não há terceira mão herdada.

Canvas80×64, pivot40,60, registro0, fonte56 e destino47. Cabeça401pixels e pés130pixels preservados literalmente nos onze quadros, incluindo as translações de torso/cabeça declaradas; nenhum pixel extra no chão. Primeiro e último quadro têm alpha e RGBA visível exatamente iguais ao idleNW original. O serviço normaliza RGB invisível, portanto transparências não são comparadas como cor visível. Os layers se sobrepõem na ordem autoral dos stills aceitos; não são uma partição sem overlap. Atlases são apenas a codificação literal das camadas nativas, sem pintura local.

O ciclo usa peças e reconstrução próprias do NW, incluindo ombros/mãos, corpo original e desenho independente da ferramenta. Não é espelhamento da imagem NE. A estrutura de tempos e o harness derivam do NE aceito, preservando os padrões de revisão e o compositor normal.

Uma operação Workbench nativa gratuita, zero geraçãoIA/US$0. ID89371ba4-e09c-4400-901a-4175e8850663; o serviço retorna `needs_visual_review`, que não é aprovação artística. A inspeção da prancha nativa mostrou arco e puxada legíveis, mas a validação47 e a revisão independente ainda são obrigatórias.

## Próxima execução pela coordenação

Importar somente os três PNGs novos de `rig_cycle01`; ferramentaNW01 já existia. Usar sempre diretório novo:

```text
--headless --path <original> --script res://tests/review_hoe_northwest_cycle.gd -- --evidence-root=res://test-results/e1_hoe_nw_cycle_20261030/headless01/native
```

GPU: remover `--headless`, adicionar `--capture` e usar `res://test-results/e1_hoe_nw_cycle_20261030/gpu01/native`. A galeria captura onze poses reais47 e seus recortes2× literais. As amostras30/60/144 são somente seleção de fase; não provam Main/input, mecânica ou fluidez temporal. Julgar arco, planos da lâmina, pegas, contato/puxada, recuperação e retorno ao idle. Só após aceite avançar para quatro materiais e Main NW; nenhuma publicação antes da família completa8×4.
