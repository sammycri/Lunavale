# Mineração SE: ciclo próprio de fonte em revisão

Estado: cinco poses autoradas; aguardam execução nativa e revisão independente. Não há publicação ou alteração do jogo normal.

O ciclo usa 475 ms, contato aos 190 ms e chaves em 0/150/190/230/400 ms, como o contrato atual. A prévia GIF arredonda somente o último repouso de 75 para 80 ms; seus 480 ms não medem o tempo do jogo.

K0 prepara o golpe com braços elevados; K1 leva as mãos à frente; K2 mantém literalmente a pose SE02 aprovada; K3 recolhe os braços e levanta o tronco; K4 devolve o repouso SE atual, sem ferramenta desenhada no corpo. Os quadros intermediários são próprios, desenhados no PixelLab Workbench gratuito, e não enxertos dos quadros normais antigos. A ferramenta continua separada, rígida e com suas projeções próprias existentes.

O quadro K2 usa os PNGs originais SE02 com recorte fixo de metadados X=8, Y=0, largura64 e altura96. `contact_normalization01.json` comprova retenção de todos os pixels opacos e igualdade dos bits dos vetores relativos `Vector2` depois da conversão binária32. Nenhuma imagem aprovada foi alterada ou redimensionada. A altura96 é necessária para preservar os braços abaixo do quadro64.

O repouso exportado conserva exatamente o canal alfa e todos os pixels visíveis do PNG atual. Os 3026 pixels totalmente transparentes têm RGB zerado pelo Workbench, enquanto o original tinha RGB residual; isso está declarado em `source_raster_closure01.json` e não é uma diferença visível. A volta no render nativo ainda precisa de comprovação.

O primeiro pedido foi recusado antes de renderizar por nomes de nós com maiúsculas. O segundo desenho foi retido porque o tronco elevado expunha a cintura e porque a prévia opcional da ferramenta atingia o limite64 do quadro do corpo. O terceiro acrescenta cobertura própria da cintura e exporta somente corpo/mãos, com bordas transparentes verificadas. A ferramenta inteira será composta na galeria Godot, onde pode ultrapassar o retângulo do corpo; não foi encurtada ou esticada para caber na prévia.

`handoff01.json` contém as fontes, hashes e comandos. O helper próprio SE aceita somente cinco chaves, geometria64×96, densidade56, altura47, pés fixos, equipamento rígido e contatoK2. É uma derivação do helper S com somente cabeçalho, esquema, direção e ponto de contato substituídos. Ele não consulta mapa, minério, personagem, Game ou intenção de trabalho.

Faltam: anatomia/oclusão e pegadas da ferramenta na galeria47; reprodução temporal no Main; contato espacial/efeitos; os outros materiais; demais vistas e a revisão do conjunto. O aceite restrito de K2/R2 não aprova nenhum desses itens automaticamente.
