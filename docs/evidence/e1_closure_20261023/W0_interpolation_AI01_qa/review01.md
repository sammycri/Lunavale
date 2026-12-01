# QA independente — fonte AI W0 → idle

**RETIDA para avançar a timing/controller.** Esta decisão avalia a sequência literal de seis estados `W0 registrado → AI1 → AI2 → AI3 → AI4 → idle literal`, todos no registro0,0 predeclarado. Não aprova outra seleção/ordem de frames, não autoriza geração adicional e não altera as retenções manuais A/B anteriores.

Li as seis poses na prancha própria nativa1×, na ilustração CPU47/56 e no recorte fixo de cabeça/torso8×; também li as pranchas nativa/CPU ampliadas e de cabeça/peito preparadas pelo autor. Os PNGs estão disponíveis localmente e foram abertos/medidos. Não executei engine/desktop nem serviço de arte. As pranchas próprias apenas compõem/cortam/ampliam evidências em diretório de QA; nenhum PNG de jogo foi editado, encaixado por bbox, quantizado ou retocado. A ilustração CPU usa canvas64→54 nearest e não reivindica equivalência com GPU.

O problema determinante é **o percurso de orientação da cabeça e do tórax**, não a existência de alguma pose colorida intermediária. W0 começa lateral; AI1 abre rosto/peito. AI2/AI3 avançam para um rosto quase frontal, com os dois olhos dominantes e nariz mais central, acompanhado de peito frontal mais largo, alça diagonal e braço/manga próximos da frente. AI4 retorna à leitura3/4/lateral que o idle mantém. Assim, AI3→AI4 muda o plano do rosto, a frente da camisa e a relação ombro/cuff de volta, em vez de terminar a recepção no plano do destino. A reversão fica legível no tamanho nativo e na ilustração47/56; o zoom apenas localiza o defeito. Não é necessário impor monotonicidade a cada pixel, mas esta abertura de frente inteira é um giro excedente, não uma pequena recuperação anatômica.

Os membros continuam reconhecíveis/conectados, e a área de apoio inferior fica no mesmo chão. Isso é melhor do que uma peça de braço destacada, porém não corrige o salto de plano. As contagens de opacidade/cores não foram usadas como aceite artístico. Não há recomendação de ajustar holds, registros ou fazer um salto mais rápido para esconder AI2/AI3; qualquer rota diferente precisaria ser proposta e julgada separadamente. O limite de duas renderizações B manuais não é reaberto por este parecer.

A integridade documental e os contratos básicos de raster passaram nas **37 verificações independentes**: cinco exports64×64 (input mais quatro gerados), hashes/bytes do recibo03, PNG00 e RGBA00 exatamente iguais ao W0 registrado e todos os4096RGBA da normalização correspondentes à fórmula fixa `(0,+1)`. W0 e idle originais continuam com seus hashes previstos. A linha opaca mais baixa é59 em todos os exports; linhas60…63 sem alfa, sem alfa parcial. Apoio de inputx27…31 e dos geradosx27…32. Não se aplicam as antigas máscaras1130/2966 ou os cinco pins manuais: o contrato AI não os prometia.

| Export | Paleta opaca | Cores fora da união dos bookends / pixels | Diferenças RGBA até idle | Diferenças visíveis ou de alfa | Somente RGB com ambos alfa0 |
| --- | ---: | ---: | ---: | ---: | ---: |
| Input0 | 67 | 0 / 0 | 3968 | 770 | 3198 |
| AI1 | 65 | 11 / 39 | 3878 | 683 | 3195 |
| AI2 | 64 | 9 / 41 | 3877 | 756 | 3121 |
| AI3 | 64 | 13 / 48 | 3886 | 812 | 3074 |
| AI4 | 61 | 1 / 4 | 3287 | 90 | 3197 |

Essas medidas distinguem alfa e aparência: os3197pixels com RGB diferente e alfa0 nos dois lados de AI4→idle são invisíveis e não demonstram um enorme salto de silhueta. Há, ainda assim,90pixels visíveis/de alfa diferentes no último seam, sobretudo detalhe/material da camisa/peito, mão e contorno de apoio. AI4 aproxima-se do idle, mas não é seu endpoint literal; o contrato nunca prometeu que o último gerado fosse cópia exata. Não rejeito a fonte por ter milhares de diferenças brutas ou algumas cores novas. A retenção decorre principalmente da excursão frontal AI2/AI3 e da volta AI3→AI4, observadas nas poses.

Recibo real registra um job concluído com uma geração cobrada. Esta QA não consumiu geração nem executou novo pedido. Fontes brutas, normalização, recibos, plano02 e endpoints foram preservados; gate JSON fixa as referências lidas. Nenhum candidate/controller/timing/coverage/publicação foi criado ou aprovado por este parecer.
