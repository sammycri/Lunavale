# Parecer nativo das vistas de costas

A [comparação em escala do jogo](native_rear_release_compare01.png) mostra a nova pose aos 233, 250 e 267 ms. Em N, a ponta passa de baixo à direita para cima à direita antes da soltura acima da cabeça. Em NE e NW, a haste curta aparece quase horizontal ao lado do personagem, com a pega legível. A boia continua junto à ponta antes da soltura e segue o arco nativo depois dela. As três vistas mantêm a direção do alvo e a postura de costas.

A coordenação executou o Main privado completo em 30, 60 e 144 Hz, com 43.302 verificações sem falhas, 96 sessões e 32 gestos secos. A captura das oito vistas passou 16.175 verificações, com 32 sessões, 32 gestos secos, sete cancelamentos na pose intermediária e 200 imagens. Os cancelamentos mantiveram a entrada visível e completaram os passos de guarda. Os alvos e origens do ensaio anterior coincidem. O [recibo de comparação](native_rear_comparison01.json) confirma os hashes de 376 imagens das duas versões.

O aceite cobre a nova transição e o cancelamento no ensaio privado. O [pacote para jogo normal](../e1_rod_normal_support_20261111/README.md) continua seguindo a validação de integração.

