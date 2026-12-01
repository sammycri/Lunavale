# Revisão independente parcial de locomoção

QA, 20/10/2026. Parecer favorável ao **piloto de idle/andar/correr do herói** no percurso registrado, com os limites abaixo. Não encerra BL-011.03 ou BL-011.04: faltam dash próprio nas oito direções, gestos de ferramentas e sua revisão conjunta.

Fonte revista: `assets/art/motion_v5/evidence/locomotion_route/review.mp4`, 960×540, 30 quadros/s, 723 quadros; SHA `9e3c175e430091379a0b93b75964d3a6fb3786b9cd30f54d4680ad0f86639b9d`. O relatório registra 781 verificações, 80 eventos, simulação de 60 atualizações/s, zero falhas e 152 fontes iguais antes/depois. A revisão conferiu também os 152 hashes contra os arquivos presentes: nenhuma divergência naquele momento.

## Método e observações

Foram extraídas sequências consecutivas dos primeiros 15 quadros de cada direção de andar/correr, mais três quadros finais de movimento e três da parada. As pranchas preservam os pixels lógicos 1× do vídeo; somente o recorte acompanha o pé para comparar as poses. O chão quadriculado permanece no recorte, permitindo comparar o passo com o deslocamento. Índices de cada seleção estão em `extraction.json`; o extrator é reproduzível e não altera sprites.

- Andar: apoio, passagem e apoio oposto aparecem nas oito direções. O movimento para baixo alterna as botas e braços; não permanece numa pose de pernas abertas. A volta à parada compacta os pés. Laterais e diagonais mantêm orientação reconhecível, sem salto ostensivo de altura ou troca de identidade no ciclo examinado.
- Correr: inclinação e amplitude de braços/pernas distinguem a corrida da caminhada. Os ciclos têm retomada do apoio e fase de elevação, sem que o corpo aumente/diminua a cada quadro. As diagonais traseiras preservam mochila/costas e a orientação da cabeça no trecho examinado.
- Emendas e soltura: as sequências incluem mais de um ciclo nas pernas registradas e o retorno ao idle. A transição por quadro continua sendo uma troca de animação de pixel art, sem deformação interpolada. Não foi observado o erro antigo de congelar uma passada aberta como repouso.
- Bloqueio: o still nativo `collision.png` e os registros do percurso mostram parada junto à base do poço, corpo legível e prop esmaecido por oclusão. A grade e a faixa lateral são calibração deliberada, sem aprovação de composição de mapa.
- Pausa/retomada: `pause.png` e os quadros 684–698 mostram o menu real; a posição permanece fixa no intervalo. A caminhada retoma depois do menu, terminando novamente em idle. Não houve recuperação de perda de foco nesta tomada.

Foram vistos também stills integrais 960×540 para conferir porte/enquadramento, incluindo final da caminhada, colisão e pausa. O recorte analítico não serve para aprovar uma imagem de mapa nem substitui o filme original.

## Limites de aceite

Este parecer é uma inspeção visual do piloto e da cadência em 60 atualizações/s. Não certifica aderência de cada pixel da sola em todas as posições subpixel, ausência universal de deslizamento, todos os cenários ou 30/144 atualizações. O percurso usa uma posição inicial e deslocamento por entrada normal; NPCs e combate não estão neste ensaio. Não existe aprovação do dash por esta evidência. A revisão final deve juntar o dash, ferramentas substituíveis e suas colisões/contatos no controlador real.

As tentativas anteriores inválidas continuam no diretório da captura; apenas a tomada limpa descrita acima foi avaliada como percurso válido.
