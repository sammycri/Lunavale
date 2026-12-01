# BL-007.08 — preparação NE e o contorno do minério 1×1

A bancada reproduz as aproximações naturais NE/+7 por tecla, com o [manifesto pendente](../../fixture_surfaces01.json). Ela compara a preparação admitida com a preparação livre já desenhada, à mesma posição e com o mesmo K2 admitido. O minério, seleção, janela de impacto, equipamento, fontes e transação permanecem com o Main candidato congelado em `01e4dbc9`. A avaliação calcula o raster da composição sem abrir janela. O cobre 2×2 usa o gerador V2 em outro save privado, escolhido antes da primeira entrada.

## Preparação livre existente

| Controle, quatro níveis por linha | K0, pixels visíveis da ferramenta | K1, pixels visíveis da ferramenta |
| --- | ---: | ---: |
| Ferro 1×1, piso 5, célula (15,14) | 2 → 7 | 10 → 15 |
| Cristal 1×1, piso 9, célula (17,15) | 0 → 11 | 1 → 19 |
| Cobre 1×1, piso 1, célula (8,19) | 1 → 8 | 7 → 15 |
| Cobre 2×2, piso 1, célula (29,11) | 0 → 0 | 0 → 0 |

No cobre 2×2, a preparação livre sobrepõe 49 px da ferramenta em K0 e 45 px em K1 atrás da superfície. A base não tem esses pixels e a troca muda a sola em K1. Nos três 1×1, a sola K0/K1 permanece idêntica. Em 1×1 o ângulo entre K1 e K2 aumenta de 8,13° para 51,94°, embora a distância da ponta caia de 11,14 para 6,48 px no ferro. A preparação livre amplia o pré-toque nos 1×1. Os quatro K2 continuam com o testemunho de contato original em cada controle.

## Limite do ajuste rígido

Em ferro inicial, os 272 candidatos por quadro usaram a mesma arte, rotação relativa −20° a +20° em passos de 2° e origem até 2 px do pivô original. Os dois segmentos da ferramenta mantiveram o mesmo pivô, ângulo e escala. A bancada comparou a distância da empunhadura à paleta da pele e a distância da ponta em relação à posição K2. O limite diagnóstico exigiu até 2 px adicionais no deslocamento da ponta, até 20° de rotação entre K1 e K2 e no máximo 2 px de deslocamento de cada pega. A proximidade de pixels de pele é uma medida comparativa. A referência de pegas vem do recorte de impacto e não constitui validação anatômica absoluta da preparação.

- Em K0, 125 candidatos eliminam a sobreposição. Quatorze passam também na comparação das pegas e da transição. Um deles gira −4° e desloca o pivô 1 px à direita. As duas pegas não ficam mais distantes da pele na amostra.
- Em K1, 53 candidatos eliminam a sobreposição visível. Nenhum cumpre o limite da transição e das pegas. O menor ajuste no raster gira −12° em torno do pivô original. A pega principal permanece fixa e a secundária sobe 1 px. Sua distância ao pixel de pele mais próximo sobe de 2,24 para 3,16 px. A ponta até K2 sobe de 11,14 para 13,70 px e a diferença de ângulo cai para 3,87°.

Um piloto autoral pode usar esse giro como ponto de partida, redesenhando somente a mão de apoio e a junção da manga em K1, com os pés e a mão principal no mesmo lugar. A diferença de 2,56 px no trajeto pede conferir também a passagem até K2 e, se necessário, um quadro intermediário. O experimento não confirma esse desenho nem altera a preparação publicada. O primeiro ensaio foi retido porque V2 recusou alteração da geração depois da exploração V1. Os ensaios finais executaram os dois controles de cobre em seus slots adequados.

- [Recibo de comparação](receipt01.json)
- [Prova nativa e fontes privadas](native01.zip), 180795 bytes, SHA-256 `f77478cf0b53b454e50daa1c3a4edb520672f4da1b5d1bddb550ffc6b8b178fb`

