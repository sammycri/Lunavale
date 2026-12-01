# Enxada SE: ciclo starter02 para revisão

Onze poses próprias de420ms, contatoK6 aos210ms, sobre o corpo SE original. PreparoK2 e contatoK6 são literalmente os três layers dos stills02 aceitos pela coordenação. A ferramenta02 continua separada e rígida. Não há espelhamento de corpo, tiers, Main ou publicação.

- [Prancha fonte02](../../../assets/art/action_v6/hoe_southeast_pose01/cycle_se02/full.png), [GIF420ms](../../../assets/art/action_v6/hoe_southeast_pose01/cycle_se02/animation.gif), [NPZ nativo](../../../assets/art/action_v6/hoe_southeast_pose01/cycle_se02/layers.npz), [recibo02](../../../assets/art/action_v6/hoe_southeast_pose01/cycle_se02/receipt01.json).
- [Fixture opt-in](../../../assets/art/action_v6/hoe_southeast_pose01/rig_cycle02/fixture.json), [testemunho literal](../../../assets/art/action_v6/hoe_southeast_pose01/rig_cycle02/native_witness02.json), [galeria47](../../../tests/review_hoe_southeast_cycle.gd).
- [Receita01](cycle01_recipe.json), [alterações02](cycle02_changes.json), [receita02](cycle02_recipe.json), [rig/tempos02](cycle02_rig.json), [exportação literal02](export_cycle02.py).

K0idle, K1reunir, K2preparo aceito, K3elevar, K4descida, K5baixar, K6contato aceito, K7puxada, K8recolher, K9soltar e K10idle original. Durações30/40/40/40/30/30/40/40/50/40/40ms. A puxada desloca o conjunto rígido[−2.474873734,−2.474873734] nativos em direção aos pés, distância3,5px. K9 oculta a ferramenta, desativa a mão secundária e devolve o braço distante à fonte própria; a palma próxima baixa para o idle. Não são afirmadas pegas em uma ferramenta já guardada.

Canvas80×96, pivô40,60, registro0, fonte56→47. Todos os460pixels de cabeça/rosto e145dos pés permanecem RGBA exatos em cada pose nas translações declaradas. Nenhum pixel corporal adicional nas linhas49–95. Primeiro e último quadros têm alpha e RGBA visível exatos do idleSE. A ferramenta não foi desenhada no corpo; três atlases são codificações literais das camadas nativas, com sobreposição ordenada intencional. Duas palmas efetivas acompanham os sockets nos oito quadros de ferramenta visível.

## Tentativas preservadas

Fonte01 `ad511f3a-075e-44bf-b84a-ec714921970d`: inspeção do exportador identificou uma palma de gather abaixo da linha48. A exportação recusou antes de criar atlases; [registro da recusa](source01_audit_failure.json), fonte01 e exportador01 preservados. Isso era uma mão próxima aos pés, não um defeito de física ou colisão.

Fonte02 `866aa3f1-791f-4388-9a47-76744b74e52c`: cinco alterações apenas no gather levantam ferramenta/palmas3px e religam os braços aos sockets. Ainda11poses/420/210; os dois stills aceitos e todos os demais quadros permanecem iguais. A auditoria inteira passa sem tolerância enfraquecida. Duas operações nativas gratuitas, zero geraçãoIA/US$0. O serviço retorna `needs_visual_review`, sem aceite artístico automático. Nenhum Godot/janela executado pelo autor.

## Execução pela coordenação

Importar os três PNGs novos de `rig_cycle02`; ferramentaSE02 já importada. Usar diretório novo:

```text
--headless --path <original> --script res://tests/review_hoe_southeast_cycle.gd -- --evidence-root=res://test-results/e1_hoe_se_cycle_20261030/headless01/native
```

GPU: retirar `--headless`, adicionar `--capture`, usar saída nova `res://test-results/e1_hoe_se_cycle_20261030/gpu01/native`. A galeria grava onze poses reais47 e seus recortes2× literais. Altura56 serve somente à preparação numérica;30/60/144 são amostragens da fase, não prova de controlador/input ou reprodução em tempo real. Julgar arco, lâmina rígida e sua perspectiva, duas pegas, força/puxada, recuperação e retorno. Só após revisão independente do ciclo avançar para quatro materiais/Main SE. Fontes NW4, SEstills02 e normais preservadas; sem publicação antes de8×4 completo.
