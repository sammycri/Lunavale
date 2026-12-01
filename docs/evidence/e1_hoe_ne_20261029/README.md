# Enxada NE: duas poses próprias para revisão estática

Preparação e contato03 autorados a partir do idleNE real de Lunavale, com cabelo/alça/bolsa próprios e pés originais. FerramentaNE original em projeção3/4, com cabo curto e duas pegas; não é um espelhamento W/E nem um gesto de mineração. São duas poses estáticas; o GIF200ms alterna as poses somente para inspeção e não representa um ciclo420ms.

- [Prancha nativa80×64 por pose](../../../assets/art/action_v6/hoe_northeast_pose01/stills03/full.png), [camadas NPZ](../../../assets/art/action_v6/hoe_northeast_pose01/stills03/layers.npz).
- [FerramentaNE separada48×64](../../../assets/art/action_v6/hoe_northeast_pose01/tool01/full.png).
- [Fixture de duas poses](../../../assets/art/action_v6/hoe_northeast_pose01/rig_stills03/fixture.json), três atlases literais corpo/antebraço/palmas. A ferramenta permanece separada e rígida.
- [Mini galeria opt-in](../../../tests/review_hoe_northeast_stills.gd), derivada da galeria W de duas poses, sem editar o arquivo original.
- [Plano/pegas](stills01_plan.json), [receita](stills01_recipe.json), [receita da ferramenta](tool01_recipe.json), correções limitadas [02](stills02_changes.json) e [03](stills03_changes.json), [testemunho de fonte](../../../assets/art/action_v6/hoe_northeast_pose01/rig_stills03/native_witness03.json).

Canvas80×64, pivot40,60, registro0,0 e densidade nativa56, destino47. Aresta de contato no Q25NE canônico `[61.062755184280135,38.937244815719865]`. A projeção própria reduz a haste aparente para a vista oblíqua; não há escala diferente por pose. Pegas na ferramenta `[12,36]` e `[22,32]`, aresta `[30,40]`; a cauda termina dois pixels junto à mão inferior. Preparo e contato usam os mesmos pixels, com rotação rígida−65°/0°. Braços têm ombro/cotovelo/cuff e palmas desenhadas; sockets são pontos de pele reais.

O preparo ergue a ferramenta à direita da cabeça. No contato, cabeça e torso inclinam um pixelNE; pernas e pés permanecem na mesma referência de chão.418 pixels opacos da cabeça por pose preservam RGBA da fonte;246 pixels na região testemunhada de alça/bolsa permanecem literais na camada do corpo.137 pixels originais de pés nas linhas49–63 permanecem exatos nas duas poses, sem acrescentar pixels nessas linhas. Fonte e camadas recompõem a pranchaRGBA exatamente.

## Tentativas preservadas

01: `8a7a2585-754b-41a9-bd4b-ba63723bc31e`. O contato revelou uma linha transparente nos quadris após o deslocamento de um pixel do torso; não foi aceito.

02: `113e5fa5-f50d-4705-9848-b80996492476`. Restaurou somente a costura literal da calça emy48, com pés fixos. Inspeção das camadas encontrou um pixel preto solto que a seleção da manga antiga carregava em cada pose.

03: `0d734574-8d8d-4905-a99a-c22887dd2709`. Removeu somente esses dois pixels antigos, com guarda de RGBA e sem deslocar corpo/pegas/ferramenta. O pequeno tufo diagonal original do cabelo foi preservado. Estado do Workbench: `needs_visual_review`.

Ferramenta: `b088a6ac-9de6-4b3c-8bf4-0a558746d31d`. Fonte isolada própriaNE, não derivada de outro ângulo. Quatro renders nativos gratuitos de fonte, mais uma ampliação nearest8× diagnóstica do idle; zero geraçãoIA, custo reportadoUS$0. Receitas, recibos, PNGs, NPZs e GIFs de todas as tentativas estão preservados.

## Referências consultadas

Idle próprio: `assets/art/motion_v3/hero/idle/up_right/00.png`, SHA256 `506329335fc53c0d7464e34167c3c2d82c0ffdaaf55165a43392b1f87cf93240`.

Lidos os relatórios locais [corpo/mãos/ferramenta de Stardew](../e1_stardew_mining_motion_20261021/reference_motion.md) e [grade/interação](../e1_tile_reference_20261021/local_mechanics.md), que documentam a instalação autorizada. Orientam separação de camadas, pegas efetivas, leitura de preparação/contato e célula lógica; não fornecem arte/código para este candidato. A pesquisa citada é de mineração e não certifica timing ou oito vistasNE da enxada de Stardew. Nosso relógio futuro da enxada segue420/210, não475ms.

## Execução pela coordenação

Importar os três PNGs `rig_stills03/{body,near_arm,hands}_atlas.png` e `tool01/full.png`. Depois executar em diretório novo:

```text
--headless --path <pasta original do projeto> --script res://tests/review_hoe_northeast_stills.gd -- --evidence-root=res://test-results/e1_hoe_ne_stills_20261030/headless01/native
```

GPU: retirar `--headless`, usar `--capture` e outro diretório novo. A galeria desenha duas poses reais47 pelo compositor inalterado e3× literal do contato1×. Cruzes no chão indicam Q25NE; o quadro é a célula lógica vizinha, não o bbox da lâmina. Também prepara numericamente56, sem afirmar aprovação artística nessa altura.

Nenhum Godot/janela foi executado pelo autor. Ainda faltam raster47 e parecer independente de projeção/anatomia/duas pegas. Não avançar ciclo ou tiers antes desse aceite. Fonte/galeria não equivalem a Main/input, família8×4 ou publicação normal. Não foram alterados W congelado, E/S/N, arquivos normais, renderer, helpers, catálogos/pointers ou backlog.
