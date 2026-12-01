# Construção visual: referência estrutural, arte própria

21/10/2026. Inspeção somente leitura de `C:/Program Files (x86)/Steam/steamapps/common/Stardew Valley/Content` e da documentação/XML/metadados fornecidos com a instalação1.6.15.24356. Nenhum jogo/save foi aberto, nenhuma imagem foi copiada para Lunavale, nenhuma geração ou Godot foi executada. Notas, hashes e scripts de leitura ficam exclusivamente em `.local-checkpoints/stardew-reference/`, fora do Git.

## Observado na instalação

- Leitura de **metadados PE**, sem executar/carregar o código do jogo: `Game1.smallestTileSize=16`, `pixelZoom=4`, `tileSize=64`. A documentação local `StardewValley.GameData.xml`, campo `GiantCropData.TileSize`, também descreve16 pixels de sprite por tile e uma altura visual adicional além da área ocupada. Assim, desenho maior que o footprint não é exceção a corrigir pelo bbox.
- O mesmo XML separa `BuildingData.Size` em tiles de `SourceRect`/`DrawOffset` em pixels. `CollisionMap` declara células bloqueadas/passáveis; seu exemplo textual4×2 contém duas células frontais transitáveis. `AdditionalPlacementTiles` pode reservar espaço de colocação extra. **São contratos documentados, não medição do mapa Town.**
- `FadeWhenBehind`, `BuildingDrawLayer.DrawInBackground` e `SortTileOffset` tratam transparência/ordem de desenho separadamente da ocupação. Isso confirma uma construção por camadas e bases explícitas, sem concluir que toda árvore/pedra usa a mesma regra específica.
- Town, Farm e spring_outdoorsTileSheet são XNBv5, flags0x81; o bit0x80 indica LZX no [leitor oficial MonoGame](https://github.com/MonoGame/MonoGame/blob/develop/MonoGame.Framework/Content/ContentManager.cs). Não localizei extrator XNB no PATH. **Não houve unpack**, visualização desses tilesets ou confirmação do footprint de um minério/tronco/arco concreto. Não extrapolo dimensões do cabeçalho para arte/colisão.

## Escala e requisito próprio de Lunavale

`docs/05`, `23`, `24` e `scripts/visual_space.gd` já fixam corpo56→47, escala compartilhada47/56, fachadas voltadas ao sul e perspectiva superior oblíqua baixa. A grade lógica32 está em `World.TILE`; a coordenação decidiu **mantê-la**. Não adotar16/64 ou zoom4 de Stardew. Um tile de arte32 nativo teria26,86 unidades antes da quantização nesse perfil; não confundir pixels de fonte com células de gameplay nem reescalar objetos individualmente para fazê-los caber.

| Requisito aprovado para nosso incremento | Contrato visual/espacial |
| --- | --- |
| Pedra normal1×1 | Origem top-left explícita; footprint32×32 lógico. Base física cabe nele; canvas/sombra/oclusão não determinam células adicionais. |
| Pedra grande2×2 | Uma entidade, origem top-left e quatro células ocupadas; footprint64×64 lógico. Massa própria na mesma densidade, sem ampliar o PNG da pequena. |
| Casas/arcos | Podem reservar várias células com máscara de ocupação e vãos livres. Telhado/lintel não vira bloco sólido pelo bbox; pilares/bases definem contato. |
| Árvores | Tronco com base autorada; copa e ordenação/oclusão separadas. Alpha não mede altura3D nem autoriza colisão na copa. |

A seleção de ferramenta passa a visar um dos oito vizinhos da célula dos pés; **Q25 é apresentação e dano mineral considera a célula ocupada inteira**, conforme decisão da coordenação. Isso não transforma automaticamente toda célula de dano em um collider retangular: base, ocupação e desenho têm contratos próprios. Este estudo registra o requisito, sem atestar sua implementação.

## Critérios para assinatura própria

Comparar a1×, com herói47, terreno, casa/arco, árvore e pedras pequenas/grandes na mesma câmera: planos superiores e fachadas coerentes; caminhos/vãos realmente legíveis; base apoiada no chão, sombra sem parecer plataforma; telhado/copa capazes de ocultar sem bloquear passagem inexistente. Preservar paleta/material/silhuetas de Lunavale e diferenciar os minérios pela massa, não só pela cor. A referência fornece organização modular, não seus pixels, motivos ou paleta.

`docs/10` e `12` registram o princípio histórico de base/tronco/pilares e os limites do acervo misturado; seus testes antigos não aprovam a composição atual. `docs/13` reforça que bbox/pivô não consertam identidade/volume por frame. O acabamento precisa de revisão visual e contato reais próprios, sem usar contagem de checks como aprovação artística. Nenhum tamanho de tile novo, arte grande, perfil ou PNG foi criado; o plano W0 de cinco arquivos permanece preservado.
