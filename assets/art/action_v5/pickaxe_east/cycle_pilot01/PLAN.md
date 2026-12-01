# Um ciclo E de picareta h3, ainda opt-in

Coordenação autorizou até40células corporais compostas, Workbench gratuito/0incluídas/US$0. O plano inicial usa **29células:7existentes preservadas e22novas**. O teto conta poses, não PNGs de camadas, conforme confirmação da coordenação. Não há outra direção, tier, job ou publicação normal neste escopo.

| Etapa de autoria | Células totais | Fontes existentes | Novas |
|---|---:|---|---:|
|Preparo0..<.20|10|0 / .08 / .16 / .18|6|
|Descida.20→.35, incluindo o contato próximo|12|.20rev03 / .35|10|
|Golpe até o extremo vazio.50|7|M25/.50|6|

Fases-alvo em ordem:0; .02975; .04425; .06750; .08; .10950; .13425; .16; .18; .19950; .20; .23325; .25425; .27225; .28075; .29650; .305; .31150; **.323**; .333; .34; .35; .37025; .39225; .43350; .463; .47350; .48350; **.50**. Os inícios dos intervalos estão em `plan/schedule.json`; podem ficar entre fases autoradas, mantendo a ordem e a palma fixa de cada desenho. A segunda mão permanece livre antes de20 e presa a partir de20.

## Antes de desenhar

O cronograma usa2.001amostras do `MiningStroke` h3 real em0..50. A seleção dos intervalos é monotônica: nenhum retorno ao frame anterior por oscilação de arredondamento. O cálculo inclui os extremos de arredondamento do corpo64→54 e ferramenta para qualquer origem fracionária independente emX/Y. O pior alvo do plano é1,832px, abaixo do limite2px; o resíduo não é licença para mover socket. Essa estimativa pressupõe as palmas futuras exatamente desenhadas nos pontos-alvo e **não substitui a prova com PNGs reais**.

Os sete desenhos existentes conservam seus pixels e sockets. Os22novos precisam mangas, cotovelos, cuffs e palmas reais, redesenhados quadro a quadro a partir do giro já proposto. Não interpolar bitmap, escalar membro, reduzir cabeça ou alterar o caminho para encaixar. O ombro/cotovelo próximo reorienta em profundidade durante o preparo, abre para35 e retorna ao ramo de M25 no extremo50; a mão livre precisa aparecer/ocultar-se de modo anatômico. A cabeça E11 e os pés/pivô ficam protegidos.

## Fontes e camadas

Reutilizar cabeça e tronco/pernas literais de02. Cada nova célula terá a fonte completa dos braços e subconjuntos exatos de antebraços/cuffs/palmas para profundidade. Estimativa mínima:44novosPNGs de duas camadas; onde a mão emerge à frente da ferramenta útil, poderá haver terceiro subconjunto frontal exato, elevando até66PNGs novos/82únicos no conjunto, sem aumentar as29poses. Isso não duplica o corpo inteiro nem modifica pixels entre cópias; a contagem real ficará no índice.

A mesma PNG rígida de picareta e os mesmos anchors são usados por todas as células. Vistas de profundidade só particionam sua fonte inteira, com recortes sem omissão/sobreposição e uma transformação comum. Palmas ainda atrás do cabelo ficam em camadas traseiras reais; não pintar pele sobre cabelo para satisfazer o renderer. O subconjunto frontal pode conter somente o braço que emerge de forma coerente, preservando sua ligação anatômica.

## Provas e sequência de trabalho

1. Produzir os6desenhos de preparo, conferir fonte/palmas/cuffs e ligação com os extremos aceitos; depois os10de descida, incluindo323; por fim os6até50. Receitas, guardas, retornos e custos salvos por fonte. Nenhum job incluído/pago.
2. Montar fixture exclusiva com `rigid_trajectory` h3, corpos e sockets constantes por célula. `MiningPose.bind`/Main determinam somente a transformação rígida contínua. O tempo não é congelado para evitar desencaixe.
3. Validar intervalos reais densamente pelo Main/binder/renderer: limites de células±epsilon, toda faixa0..50, origens fracionárias e passagem do primeiro contato próximo≈323. Só após todos os frames terem palmas reais, conferir a estimativa e acrescentar células se necessário, respeitando40no total.
4. Capturar animação temporal verdadeira pelo Main: preparação, descida até primeiro toque, hold físico e retorno do prefixo percorrido por `MiningStroke.visual_time`; no vazio, alcançar50e retornar. Não usar os holds parciais anteriores como prova de fluidez.
5. Coordenar piloto por input/contato em30/60/144 e revisão independente. Nada de catálogo normal, outras famílias/direções/tiers ou ampliação antes desse aceite.

As lacunas do piloto parcial continuam abertas até a preflight com fontes reais.29é uma contagem de planejamento, não promessa de que nenhum refinamento será necessário. Fontes01/02 retidas e todos os aceites estáticos anteriores continuam preservados.
