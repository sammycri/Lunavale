# Semear S — ciclo próprio01

11 poses em320ms, mão abrindo aos160ms. K0 eK10 são idle original literal; K4 eK5 conservam TODAS as quatro camadas RGBA dos dois stills02 aprovados. As demais poses buscam a bolsa/cintura, pinçam e levantam o grão, acompanham a soltura e recolhem o braço até o repouso. Cabeça, rosto, pescoço central, pés e mão esquerda permanecem iguais ao idle em todos os quadros. Nenhuma mineração, rotação de ferramenta ou equipamento fictício.

Canvas64×64, pivô32,60, registro0, densidade47/56. Fonte criativa e paleta próprias, Workbench manual gratuito `b1ac89c6-e146-4c3b-8892-a72f3b125fea`; sem jobs pagos ou pintura Pillow. `export_cycle01.py` somente empacota arrays literais NPZ.87 verificações do autor passaram. Não é aprovação independente.

O grão segurado aparece apenas emK3/K4. O grão mundial permanece fonte separada própria2×3. Metadados descrevem saída da palmaK5 para Q25,160→250ms; o voo não foi incorporado às camadas do corpo. VFX só apresenta a ação: evento, espécie, custo e plantio continuam autoridades nativas. Nenhum código de gameplay foi alterado.

## Revisar antes de integrar

`tests/review_seed_south_cycle.gd` é compositor body-only isolado, sem invocar o sampler/Core que ainda exige gear. Mostra os11 quadros em1×/2×, nearest, expressão de retângulo canônico, escala/câmera fixas e viewport original960×540. Preserva foco e hashes antes/depois. Verifica a tabela literal de tempos e existência das texturas importadas. Não é teste funcional de Main, amostragem de Core, playback da engine, save ou publicação. O GIF da fonte é evidência auxiliar e não substitui revisão de todos os quadros.

Coordenação executa após importação:

```
--path . --headless --script res://tests/review_seed_south_cycle.gd -- --evidence-root=res://test-results/e1_seed_s_cycle_20261030/headless01/native
--path . --script res://tests/review_seed_south_cycle.gd -- --capture --evidence-root=res://test-results/e1_seed_s_cycle_20261030/gpu01/native
```

Não executei Godot. Próximo gate: nativo + aprovação independente do ciclo completo. Depois a coordenação pode promover `equipment_mode:none` explicitamente e realizar o gate funcional em Main. As outras sete vistas e a família completa permanecem dependentes, sem publicação parcial.

Os hashes atuais dos normais são observações desta entrega: o manifesto de enxada8×4 já foi ativado legitimamente pela coordenação. Não se substitui nem invalida o baseline histórico dos stills anteriores.
