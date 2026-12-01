# Cultivos, itens e móveis — revisão 5

Arte original gerada com o **ImageGen integrado**, em três chamadas separadas.
Não foi usado PixelLab, compra de créditos ou fallback de API. Os prompts exatos
estão em `prompts.json`; tamanhos, alpha e SHA-256 em `provenance.json`.

## Fontes preservadas

| Fonte no projeto | Conteúdo | Original do gerador |
|---|---|---|
| `items_source.png` | 5 sementes, 5 produtos, 3 refeições | `exec-b45237f6-6a76-4973-97a2-481ec53beade.png` |
| `crops_source.png` | 21 estágios das seis culturas | `exec-d0fa7cca-ed3c-4786-8a11-8f30b526bd92.png` |
| `furniture_source.png` | Cama, cozinha, baú, poltrona, estante, janela, tapete e cama de pet | `exec-c80d8537-70b2-4512-8fa0-1f5b18a1ecc4.png` |

Os três originais permanecem também em
`C:/Users/Sammy/.codex/generated_images/01a0e2e2-1e60-7090-b7e8-9b00dff1f85f/`.
Os PNGs do projeto são cópias integrais, sem pintura, recoloração, remoção de
fundo, deformação ou alteração de alpha por script.

## Recortes e escala

`import_atlases.py` mede a silhueta com alpha >16 e inclui 3 px de margem. A
disposição gerada não é uma grade matematicamente perfeita: os intervalos de
busca foram ajustados aos espaços reais entre os desenhos. Não se corta um
vizinho nem se presume a posição pela divisão cega da imagem.

- `items_atlas.json` acrescenta 13 IDs a ItemCatalog. Os ícones são AtlasTexture
  com recorte isolado e `filter_clip`, desenhados em nearest.
- `crops_atlas.json` fornece sprout/growing/mature e, para tomate, milho e baga
  lunar, regrowing. Cada cultura tem uma única escala em todos os estágios;
  o broto conserva sua dimensão pequena. `root_source` registra o pé/tronco
  medido; o renderer usa `size` e `pivot` já convertidos para pixels do mundo.
- Alturas maduras: nabo/cenoura 25 px, tomate 42, milho 51, abóbora 29 e baga
  lunar 32. As folhas da abóbora ocupam cerca de 47 px na horizontal, as do
  milho cerca de 41; o renderer da fazenda deve ordenar plantas e personagens
  por posição da raiz. A terra pertence à camada inferior do mapa.
- `furniture_atlas.json` entrega recortes ao renderer de interiores. O agente
  de interiores definiu seus tamanhos finais e colisões separadamente.

`FarmVisuals.stage(crop_id,stage)` é estático e retorna `{texture,size,pivot}`.
Não decide dias, estação, rega ou colheita. Essas regras pertencem a CropCatalog
e Game. ItemCatalog lê o consumo de RecipeCatalog.food e os dados de plantio
de CropCatalog; todas as sementes indicam `tool_slot=1` (segunda posição da
barra, tecla 2) e seu crop_id.

## Revisão

- Godot: **627 checks de ItemCatalog passaram**, incluindo os 33 itens reais,
  nomes, preços, consumo/restauração/venda e sete posições de ferramenta.
- Os **42 recortes** novos (13 itens +21 plantas +8 móveis) foram verificados:
  alpha real, área útil, margens transparentes, dentro da fonte e sem sobreposição.
- Prancha GPU de itens em 32/64 px:
  `test-results/farm_v5_items.png`. As cinco sementes mantêm distintivos próprios;
  frutas/raízes e os três pratos são distinguíveis no tamanho usado pela UI.
- Prancha GPU de plantas em 1×/2×:
  `test-results/farm_v5_crops.png`. Crescimento, frutos maduros e rebrotas sem
  frutos são distinguíveis; as raízes permanecem no mesmo plano. Não há
  retângulos de terra ou fundos embutidos nos sprites.
- Móveis foram revistos também nas pranchas dos interiores pelo responsável
  por essa integração, mantendo as proporções da fonte.

`review.gd` reproduz as duas pranchas com as texturas exatas dos catálogos, sem
carregar ou alterar saves. Esta revisão de arte não substitui os testes de
plantio, estações, culinária e colisões da integração principal.
