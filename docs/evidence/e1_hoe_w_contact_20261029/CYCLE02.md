# Enxada W: ciclo starter02 para revisão

Autoria completa de11 quadros em420ms, contatoK5 iniciando em210ms. O gesto prepara, ergue, desce, toca o chão, puxa a cabeça da enxada no chão, recolhe e termina no idle original. A preparação04 e o contato02 previamente aceitos permaneceram literais. A ferramenta própria04 continua separada do corpo/palmas e rígida; seu cabo termina junto à mão. Os tiers ainda não foram ampliados.

## Arte e rig

- Fonte nativa: [prancha transparente480×128](../../../assets/art/action_v6/hoe_west_pose01/cycle_w02/full.png), [GIF420ms](../../../assets/art/action_v6/hoe_west_pose01/cycle_w02/animation.gif), [camadas NPZ](../../../assets/art/action_v6/hoe_west_pose01/cycle_w02/layers.npz).
- [Fixture opt-in](../../../assets/art/action_v6/hoe_west_pose01/rig_cycle02/fixture.json): três atlases literais880×64, corpo/antebraço/palmas, sem pré-compor a ferramenta. Os mesmos quadros corporais poderão servir aos quatro tiers após aceite do corpo.
- [Harness opt-in](../../../tests/review_hoe_west_cycle.gd): compositor normal inalterado, onze quadros47/56 e preparação numérica56; sem Main, Game, input, terreno, save ou publicação. O próprio harness explicita esses limites.
- [Receita01](cycle01_recipe.json), [revisão02](cycle02_changes.json), [receita02 resolvida](cycle02_recipe.json), [geometria/tempos02](cycle02_rig.json), [exportação literal](../../../assets/art/action_v6/hoe_west_pose01/rig_cycle02/export_receipt02.json).

Todos os quadros: canvas80×64, pivot40,60, registro0,0, densidade nativa56, jogo47. Tempos nativos50/40/40/40/40/30/30/40/40/40/30ms; soma420ms. Nenhum bitmap é esticado por quadro. Pés visíveis originais preservados em todas as poses. Fonte final idle preserva alpha e RGBA visível; o serviço zera RGB invisível dos pixels transparentes.

## Tentativas e custo

01: drawing `13e7f365-b743-4f58-8b68-dac82ca2dab7`. Primeiro ciclo revelou lâmina na borda esquerda em dois quadros e mangas quadradas. Arquivos em `cycle_w01` preservados como reprovados.

02: drawing `37870da3-a3e2-4dbd-bef4-c78b54ba2025`, revisão de01. Vinte e três alterações limitadas arredondam/afinam mangas e mantêm palmas e ferramenta juntas ao dar margem nos quadros intermediários. Estado do serviço: `needs_visual_review`; borda técnica já passou. Não é um aceite independente de anatomia ou playback.

Foram duas operações nativas gratuitas do Workbench, zero geração IA, custo reportadoUS$0. Nenhuma execução Godot, janela ou publicação por este agente.

O primeiro exportador parou antes da fixture ao comparar RGB invisível do idle com o original. Alpha e todos os pixels visíveis eram exatos; a comparação foi corrigida para declarar esse limite, sem editar a arte. Os atlases literais permaneceram os mesmos.

## Validação pela coordenação

1. Importar apenas os três novos PNGs em `rig_cycle02`, além da ferramenta04 já importada.
2. Rodar primeiro o harness headless em diretório novo:

```text
--headless --path <pasta original do projeto> --script res://tests/review_hoe_west_cycle.gd -- --evidence-root=res://test-results/e1_hoe_w_cycle_20261029/headless01/native
```

3. CapturaGPU: retirar `--headless`, usar `--capture` e outro diretório novo. Saídas: `cycle_starter_1x.png`, `cycle_actual47_crop2x.png` e `report01.json`. O zoom vem dos pixels reais do primeiro viewport, sem renderização do ator em outra escala. Foco precisa permanecer estável.
4. Revisar todos os quadros e playback; julgar braços/cintura, empunhadura e continuidade da descida/puxada/recolhimento. Confirmar o idle no controle normal em etapa própria: este harness só amostra a fonte e não executa o controlador de ação.
5. Somente após aceite corporal47: criar cabeças próprias cobre/ferro/lunar com geometria canônica igual; revisar W×4. As outras sete direções/família completa continuam dependências para publicação normal.

Os12 pares E/S/N×4 aceitos, a família mineral, o renderer, os catálogos/pointers e o backlog não foram editados nesta frente. A coordenação mantém o backlog e decide aceite/publicação.
