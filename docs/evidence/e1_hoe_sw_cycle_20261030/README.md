# Enxada SW: ciclo starter01 para revisão

Onze poses próprias420ms, contatoK6 aos210ms. PreparoK2 e contatoK6 preservam literalmente os três layers dos stillsSW02 aceitos. A ferramentaSW01 é independente do corpo e permanece rígida. Não foi espelhado o corpo SE; bolsa/alça, rosto, vestuário e apoio usam o idleSW original.

- [Prancha nativa](../../../assets/art/action_v6/hoe_southwest_pose01/cycle_sw01/full.png), [GIF420ms](../../../assets/art/action_v6/hoe_southwest_pose01/cycle_sw01/animation.gif), [NPZ](../../../assets/art/action_v6/hoe_southwest_pose01/cycle_sw01/layers.npz), [recibo](../../../assets/art/action_v6/hoe_southwest_pose01/cycle_sw01/receipt01.json).
- [Fixture opt-in](../../../assets/art/action_v6/hoe_southwest_pose01/rig_cycle01/fixture.json), [testemunho literal](../../../assets/art/action_v6/hoe_southwest_pose01/rig_cycle01/native_witness01.json), [identidade complementar](identity_additional_audit01.json), [galeria47](../../../tests/review_hoe_southwest_cycle.gd).
- [Receita](cycle01_recipe.json), [plano de rig/tempos](cycle01_rig.json), [construção](build_cycle01.py), [codificação dos atlases](export_cycle01.py).

K0idle, K1reunir, K2preparo aceito, K3elevar, K4descida, K5baixar, K6contato aceito, K7puxar, K8recolher, K9soltar e K10idle original. Durações30/40/40/40/30/30/40/40/50/40/40ms. A puxada move ferramenta e palmas[+2.474873734,−2.474873734] nativos em direção aos pés, distância3,5px. K9 oculta a ferramenta, libera explicitamente a mão secundária, devolve o braço distante à própria fonte e baixa a palma próxima para o idle. K0/K9/K10 não afirmam duas pegas em uma ferramenta guardada.

Canvas80×96, pivô40,60, registro0, fonte56→47. Cabeça/rosto480pixels e pés138pixels preservados em todos os quadros, nas translações declaradas. Bolsa central24pixels e alça42pixels permanecem literais na camada corporal nos onze quadros; podem ser ocluídos pelos braços de acordo com a pose. Nenhum pixel corporal adicional nas linhas49–95. Primeiro/último quadros têm alpha e RGBA visível exatos do idle. Duas palmas opacas reais acompanham os oito quadros de ferramenta visível. As camadas se sobrepõem na ordem artística; três atlases são só composição/codificação literal do NPZ, sem pintura local.

A receita usa a máscara equivalente dos stills02 para impedir o reaparecimento dos cinco resíduos de contorno do braço antigo. As comparações de K2/K6 com os atlases aceitos passam exatamente. Fonte e fonte anterior, ferramenta, rig e normais são imutáveis nesta etapa. Uma operação Workbench nativa gratuita `b079e639-c0e4-49ca-845a-8b492cf328d3`, zero geraçãoIA/US$0. O serviço retorna `needs_visual_review`; não é aprovação artística. Nenhum Godot/janela foi executado pelo autor.

## Execução pela coordenação

Importar os três PNGs novos de `rig_cycle01`; ferramentaSW01 já importada. Usar diretório novo:

```text
--headless --path <original> --script res://tests/review_hoe_southwest_cycle.gd -- --evidence-root=res://test-results/e1_hoe_sw_cycle_20261030/headless01/native
```

GPU: retirar `--headless`, adicionar `--capture`, saída nova `res://test-results/e1_hoe_sw_cycle_20261030/gpu01/native`. A galeria grava onze poses reais47 e seus recortes2× literais; altura56 é preparação numérica. Amostragem30/60/144 verifica seleção de fase, sem provar controlador/input ou reprodução em tempo real. Julgar arco/descida, duas pegas, lâmina e puxada, bolsa/roupa e recuperaçãoK8→K9→K10/idle. Só após revisão independente avançar aos materiais/MainSW. Nenhuma publicação antes do gate conjunto8×4 completo.
