# Enxada NW: preparo e contato próprios

Primeiro piloto estáticoNW, ainda pendente de ótica47 e revisão independente. Usa o idleNW real, com cabelo/costas/alça/bolsa próprios; não espelha corpoNE nem usa mineração. Há dois braços novos ligados por ombro/cotovelo/cuff a duas palmas. Ambas as mãos antigas do idleNW, incluindo a pequena mão distante visível à direita, foram retiradas da composição para evitar uma terceira mão.

- [Duas poses nativas](../../../assets/art/action_v6/hoe_northwest_pose01/stills01/full.png), [camadas NPZ](../../../assets/art/action_v6/hoe_northwest_pose01/stills01/layers.npz).
- [ProjeçãoNW própria da ferramenta](../../../assets/art/action_v6/hoe_northwest_pose01/tool01/full.png): plano curto, espessura/corte e pescoço curvo. Não deriva de espelhar um PNGNE/W/E.
- [Fixture](../../../assets/art/action_v6/hoe_northwest_pose01/rig_stills01/fixture.json), [testemunho nativo](../../../assets/art/action_v6/hoe_northwest_pose01/rig_stills01/native_witness01.json), [galeria opt-in](../../../tests/review_hoe_northwest_stills.gd).
- [Plano/pegas](stills01_plan.json), [receita corporal](stills01_recipe.json), [receita da ferramenta](tool01_recipe.json), [construtor](build_stills01.py), [exportador literal](export_stills01.py).

Canvas80×64, pivot40,60, registro0,0, densidade56→47. Q25NW de chão `[18.937244816,38.937244816]`; ferramentaP34,36/S24,32 e aresta16,40. Contato tem origemP `[36.937244816,34.937244816]`, segunda pega `[26.937244816,30.937244816]`, rotação0°. Preparo usaP26,35 e rotação+65°, segunda≈25.399,24.246: ficou um pixel à esquerda do plano inicialP27 para dar margem ao cabelo.

No contato, cabeça/torso inclinam um pixelNW, com pés fixos na referência original.401 pixels opacos da cabeça e130 dos pés preservamRGBA por pose. A camada corporal conserva42 pixels na região testemunhada da bolsa e65 da alça; as sobreposições dos braços podem ocultar partes naturalmente. O atlas corporal reúne braço distante/corpo na ordem original. Layers sobrepostos são intencionais, não declarados disjuntos. Ferramenta segue separada; duas palmas e todo o polígono de trabalho têm pixels opacos reais.

Fonte: `assets/art/motion_v3/hero/idle/up_left/00.png`, SHA256 `70542a9ef8b0b7efecded80455e3c86a75b600ac67fd608451f84f13802f36a7`. Workbench corporal `daf168a4-4e1e-4bc9-a5f6-4a4376888cc6`, ferramenta `6c86d07c-5c71-4b1e-b52e-ecaa2d123e41`. Dois renders manuais gratuitos e uma ampliação nearest8× do idle para inspeção; zero geraçãoIA/US$0. PNG/NPZ/GIF/receitas/recibos preservados.

A referência própriaNE02 já aprovada orientou a legibilidade de plano/corte/pescoço, sem transferência de raster. A referência local de Stardew previamente documentada orienta separação corpo/braços/ferramenta e apoio no chão; não foi copiada arte/código. O relógio futuro da enxada continua420/210. O GIF200ms alterna somente duas poses de inspeção e não é um ciclo animado.

## Execução pela coordenação

Importar quatro PNGs novos: `rig_stills01/{body,near_arm,hands}_atlas.png` e `tool01/full.png`. Diretório novo em cada execução:

```text
--headless --path <pasta original do projeto> --script res://tests/review_hoe_northwest_stills.gd -- --evidence-root=res://test-results/e1_hoe_nw_stills_20261030/headless01/native
```

GPU: retirar `--headless`, acrescentar `--capture`, usar `res://test-results/e1_hoe_nw_stills_20261030/gpu01/native` novo. Mostra as duas poses reais47 e3× literal do contato1×;56 continua somente preparação numérica. Julgar identidadeNW, punhos/ombros, pegas, plano/corte da enxada e apoio no Q25NW, mantendo o foco da janela.

O autor não executou Godot/janela. Sem ciclo/tiers/Main/publicação até aprovação ótica dessas duas poses. Famílias anteriores, originais, código normal, renderer, catálogos/pointers e backlog permanecem inalterados nesta frente.
