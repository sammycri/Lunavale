# Parecer das capturas da soltura e do cancelamento

**Aceite restrito ao ensaio privado de W/S/SE/SW.** As poses intermediárias aparecem a 233, 250 e 267 ms nas quatro vistas. A boia continua junto à ponta até a soltura. Em W e SW a vara passa à frente do rosto antes de descer para a margem. Em S e SE ela cruza para a direita e depois termina na direção da água. A mudança é legível à escala do jogo e conserva o gesto rápido de lançamento. [Comparação nativa da soltura](native_release_compare02.png)

O cancelamento durante a nova pose conserva corpo, pega e vara no primeiro quadro após Esc. A linha e a boia saem da cena. O passo M baixa a mão e o passo N esconde a vara junto ao corpo. A bancada confirma o término de cada percurso, sem repetir recompensa ou alterar a espera de 350 ms. [Capturas nativas do cancelamento](native_cancel_compare02.png)

A versão anterior passou 15.835 controles e a sucessora, 16.029, ambas sem falhas, com 32 sessões e 32 gestos secos no modo gráfico. As rotas, posições de lançamento e alvos na água coincidem entre as versões. As 320 imagens originais foram reabertas e conferidas por SHA-256. A bancada oeste da sucessora passou 7.031 controles e verificou a entrada nova em 30, 60 e 144 Hz. A captura verificou a entrada nova em todas as quatro vistas a 60 Hz. [Comparação e hashes](native_comparison02.json)

O recorte acompanha o relógio da simulação. A revisão cobre a transição nova e o cancelamento capturado nessas vistas. E, N, NE e NW seguem com seus perfis anteriores. A família ainda aguarda a decisão de integração e a bateria normal.

