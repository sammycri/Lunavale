# Preparação N03 com mão secundária livre — proposta atual

**Estado atual:** a opção foi usada nos quatro marcos0/0,08/0,20/0,28945, com palmas reais e Main/binder real. O conjunto está **RETIDO pelo cabelo/identidade**, não pela mão livre ou ocultação legítima.514preflight/572GPU,62fontes estáveis;0,16overhead ainda não desenhada. As frases abaixo sobre “sem jobs/desenhos/API” pertencem à proposta histórica; entrega atual em `README.md` e no parecer visual. Não foi autorizado lote51 ou ciclo contínuo.

Esta atualização substitui a sugestão anterior de manter as duas mãos obrigatoriamente na haste desde o neutro. **Nenhum job ou desenho foi executado. O lote de51células não está autorizado.** O próximo gate proposto pela coordenação contém somente os desenhos0/0,08/0,20, após alinhamento desta opção; a API real ainda aguarda revisão independente antes da captura.

Proponho manter a mão primária no grip verdadeiro em todas as fases e desenhar a secundária em repouso, depois alcançando a haste por um arco lateral próprio. Não muda a ponta, giro, alcance, escala ou ator. As duas palmas reais continuam sendo fontes de corpo, nunca sockets corrigidos pelo adaptador.

| Intervalo de fase visual | Mão secundária |
| --- | --- |
| 0..0,02 | Repouso inicial; referência nativa(44,40), pixel real de pele do idle N; acompanha a articulação desenhada do torso |
| 0,02..0,16 | Alcança progressivamente o grip verdadeiro passando por fora do ombro, com arco lateral autoral fixo |
| 0,16..<0,20 | Já chega à haste no desenho; fechamento/preparação da pega, `secondary_active=false` |
| 0,20..0,50 | Pega secundária obrigatória, `secondary_active=true`, compositor mede as duas mãos≤2px |

O intervalo livre começa em0 e termina em0,20 exato. A chegada começa aos8,4ms e termina aos67,2ms; a exigência das duas pegas começa aos84ms. Na retirada, o mesmo `visual_phase` percorre esses estados ao contrário: a mão libera abaixo de0,20 e volta ao repouso por0,02. Não existe trajeto novo de ferramenta ou relógio para a mão.

## Caminho corporal estudado

O ponto inicial é um pixel de palma efetivamente presente no idle N(44,40), não uma coordenada no vazio. A futura arte precisa desenhar o repouso completo, sem fingir que esse ponto é uma pega na haste. A mão primária fica no grip da ferramenta durante esse período.

Usei uma única chegada reta como diagnóstico (`secondary_free_study01.json`) e uma continuação autoral lateral (`secondary_free_study02_lateral.json`). A reta remove as317falhas da antiga hipótese de duas mãos presas, mas passa perto demais do ombro: margem mínima de raio interno da cadeia direita0,575px nativos e cotovelo nominal varia rapidamente. A hipótese lateral faz a mão alcançar a haste por fora do ombro, como um gesto de elevar o braço; não foi escolhida por qualquer alvo.

Na hipótese lateral, `u=clamp((fase−0,02)/0,14)` e `w=u²(3−2u)`. A palma vai do repouso que acompanha a inclinação do torso até o grip verdadeiro atual, com excursão lateral adicional **6px nativos ×16u²(1−u)²**. Essa excursão e sua derivada são zero nas duas pontas. A fórmula é apenas guia de autoria dos PNGs futuros: nenhum runtime moverá essa palma ou seu socket matematicamente.

O torso pode voltar à primeira intenção de lean0→5px lógicos até0,08, com cabeça/pescoço/gola/ombros realmente desenhados acompanhando a elevação. A antiga falha da mão direita junto ao ombro deixa de ser pertinente porque ela está livre nesse trecho; o relatório antigo continua preservado como falha do desenho de duas pegas, não convertido em aprovação. O máximo de lean continua5, pés fixos e botas/apoio preservados.

## Alcance das cadeias e limites

São10.001 amostras no prefixo completo, com comprimentos originais e ramos fixos de cotovelo L+/R−. A volta percorre a mesma geometria ao contrário. Não há falhas de comprimento no modelo lateral.

| Cadeia | Menor margem para extensão total | Menor margem para raio interno de dobra |
| --- | --- | --- |
| Primária/esquerda | **0,3006px nativos**, fase0 | **0,2483px nativos**, fase0,28945 |
| Secundária/direita | 0,9543px nativos, fase0,20 | 5,9010px nativos, fase0,10815 |

**As duas margens pequenas da primária continuam sendo riscos anatômicos reais.** A secundária livre melhora a preparação; não resolve automaticamente extensão neutra ou a dobra da primária durante o avanço. Não se alongou braço, mudou comprimento, deslocou ator ou pintou janela. Uma cadeia de dois elos só comprova alcance geométrico; não aprova ombro, cotovelo, cruzamento de braços ou planos de profundidade.

Os cotovelos nominais do arco lateral mantêm o mesmo ramo. A maior diferença entre amostras vizinhas de fase0,00005 é0,01679px nativos para a direita (contra0,07580 da reta). Isso descreve o estudo, não certifica velocidade perceptiva ou fluidez de PNGs inexistentes.

## Os três primeiros desenhos, ainda sem execução

| Fase | Primária nativa | Palma secundária nativa proposta | Papel corporal |
| --- | --- | --- | --- |
| 0 | (38,1959;37,3876) | (44;40), livre | Pronto neutro com torso/cabeça alinhados; revisar extensão cruzada da primária antes de prosseguir |
| 0,08 | (41,0924;26,9765) | Cerca de(53,8739;33,7986), livre | Torso/cabeça em preparação elevada; mão direita alcança por fora do ombro, palmas reais visíveis apenas onde a profundidade permite |
| 0,20 | (32,0375;24,9602) | (35,3747;21,2369), pega obrigatória | Entrada ativa atuada, cabeça/torso transmitem esforço e ambas as mãos sustentam a haste |

O número aproximado da palma0,08 deve ser lido do JSON autoritativo antes de desenhar; não é um socket inventado para o compositor. Na fase0,20 a secundária coincide com o grip exato. Os três quadros precisam mostrar corpo completo coerente e camadas de pele reais; não basta uma linha IK ou recolocar mangas sobre idle.

O renderer poderá continuar usando ferramenta inteira atrás dos braços/core enquanto a profundidade for correta. Se uma parte tiver de cruzar um plano, a partição precisa preservar o bitmap completo, a rigidez e a oclusão verdadeira. Nada de trazer metal inteiro à frente ou trocar a ordem só para ganhar contagem de pixels.

## Densidade e próximos limites

A tabela de51/42/39 é uma estimativa anterior conservadora de mãos presas. A preparação livre muda o conjunto de erros obrigatórios antes de0,20 e exige fontes diferentes; **não se adotou aquela tabela como lote atual**. Após os três desenhos, a cobertura deverá ser recalculada com os sockets reais e a API `MiningPose.bind`/Main estável. O eventual ciclo precisa de células suficientes para conservar primária≤2px sempre e secundária≤2px desde0,20, incluindo intervalos/fronteiras/raster; a palma livre precisa de atuação anatômica própria antes disso.

Continuam abertos a folga do cabo0,331px do piso no fim vazio, a leitura temporal do cabeçote, os dois riscos da primária e o neutro final. Não há garantia de que esta hipótese resolverá todos. O desenho0 será o primeiro teste de possibilidade; se falhar visual/anatomicamente, deve parar para coordenação antes de ampliar arte.

**Custo até aqui:0 incluídas/US$0; sem pedido, recibo, PNG, captura ou publicação normal.**
