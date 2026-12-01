# Cobre 2×2 — candidata take02

Fonte nativa PixelLab Workbench `8a3972af-3285-439f-b98c-262a7d4c95fc`, sibling de take01. A revisão substitui somente dois nodes de mineral: faixas em S viraram bolsões/nódulos desiguais separados por host. O pequeno veio frontal e as quatro outras camadas permanecem byte a byte iguais. Não há redimensionamento de fonte pequena ou recoloração da pedra grande.

`source.png` e `layers.npz` foram baixados intactos. Canvas 80×80, 3032 pixels opacos, um componente conectado, alpha 0/255, 12 cores opacas. A reconstrução das cinco camadas do NPZ coincide exatamente com o PNG. Receitas, requisição e recibos preservam a autoria.

Metadados autorados, **ainda pending**: chão `[40,45]`, suporte com centro `[40,45]`, face superior opaca, sort `[40,67]`, impacto `[40,32]` e altura própria 10,8875 world (13 nativos no raster 67/80). `measured02.json` e `base_support_witness01.json` distinguem medições, intenção e limites: 794 centros de pixels da face e 672 amostras das bordas do suporte são opacos. Alfa e base ficam dentro da reserva 64×64 nos transforms estáticos medidos. O suporte não é a caixa alta inteira de alpha e não redefine o collider lógico do mundo.

`comparison_native01.png` compara os PNGs literalmente em 1×; `comparison_nearest4x01.png` amplia essa prancha por nearest. `world_grid_context1x01.png` é **diagrama CPU**, com a escala aprovada, grid32 e ponto de chão explícito. Não é captura do jogo, teste de colisão ou prova de contato. Seus overlays são análise; não alteram os sprites.

Parecer artístico independente, compilação Geometry2D, contato/oclusão/faísca/input no Main e o piso gerado continuam gates separados. Não há publicação de mineral, catálogo normal ou distribuição V2. A coordenação só deve liberar o próximo piloto em Main após aceitar fonte e geometria.
