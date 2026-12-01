# Pose próxima E / fase0,35 — anatomia e limite

Uma candidata gratuita, pendente de revisão independente. Fonte literal E/11: cabeça/rosto/cabelo completos no retângulo`x0..44/y0..27` e pernas`y41..63` preservados pixel a pixel, incluindo a margem transparente da cabeça. As mudanças locais redesenham mangas, braços e palmas; não deslocam ou esticam um bloco corporal. O avanço dos ombros é desenho da pose, nunca movimento do ator ou compensação de registro.

| Cadeia | Ombro nativo | Cotovelo | Palma no cabo |
|---|---|---|---|
|Próxima|`(37,5;30,5)`|`(43,689;27,191)`|`(48,224;19,592)`|
|Distante|`(38,5;31,5)`|`(46,552;31,101)`|`(52,224;26,520)`|

As cadeias usam os comprimentos da revisão02, com cotovelos internos≈149°/144°: braços elevados quase estendidos, sem ficar completamente retos. O braço próximo sobe da manga para o cotovelo e depois para a palma superior; o distante avança abaixo dele e flexiona para a palma inferior/direita. O contorno próximo permanece à frente da manga distante na origem. Os punhos recebem tecido, cuff e pele, e não apenas um pixel de pele colocado no socket. A revisão visual ainda precisa confirmar volume, articulações e pegada.

Os dois sockets caem em pele real da PNG: primária e secundária têm RGBA`(250,200,145,255)` na amostra floor. A primária também mantém essa pele no round; a secundária round encontra o tom de pele`(255,163,108,255)`. A cabeça protegida fica à esquerda dos novos punhos; a cauda da ferramenta passa atrás dela e não exige apagar cabelo ou desenhar cabo sobre o rosto.

`contact_foreground.png` contém exatamente160pixels copiados de `contact_body.png`: braço próximo mais antebraço/cuff/palma distantes. A manga superior distante continua no corpo de profundidade0. Corpo0, ferramenta útil10, braços/palmas frontais20 e cauda−10 usam a mesma fonte rígida; não há duplicação de corpo inteiro na camada frontal.

## Esta pose não resolve o primeiro contato

O perfil03 coloca a ponta em`(16,-13)`/150° nesta fase. O near60Hz do pilot05 atingiu antes, em0,135726607s, aproximadamente fase0,3231586. Nessa fase, os punhos corretos ainda ficam mais à esquerda/altos. A diferença é maior que a tolerância2px do renderer: não se pode congelar ou emprestar esta pose0,35 para esse impacto e reposicionar ferramenta ou mãos para encaixar.

O ciclo futuro precisa autorar a passagem/poses de contato anterior e o hold/retorno correspondentes. Esta entrega não escolhe interpolação de pixels nem fixa quantos quadros serão necessários; a decisão depende de uma prova temporal posterior. Preparo/ciclo e novas gerações continuam fora deste gate.

## Prova estática

`evidence/near_contact_phase035/contact_clean_1x.png` mostra fonte original, novo corpo desarmado, composição pelo Main/SemanticRenderer e contexto mineral em fila correta. Erros de arredondamento medidos: primária0,615px, secundária0,634px e working-edge contra a ponta dinâmica0,362px. A metadata canônica M25 da futura família permanece intacta; seu erro8,967px é esperado nesta pose próxima e não foi declarado zero.

218pixels locais mudados,0cores novas; fonte e receita preservadas. Workbench corpo`c099f783-2d63-4853-ac2a-13d0d4102ac6`, frontal`f184f27a-8049-427d-ba48-c094a6e63876`;0incluídas/US$0. Sem publicação, tier novo, mudança de normal runtime ou outro quadro autorizado por esta candidata.
