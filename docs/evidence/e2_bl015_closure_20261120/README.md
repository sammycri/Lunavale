# Aceite da rota da fatia vertical

A rota do BL-015 cobre a Fazenda do Recomeço, a praça de Lunavale, o Bosque dos Sussurros, o Brejo Manso e a chegada à Mina da Aurora em Pedra Clara. As capturas foram feitas no viewport real do Godot 4.7.2 Compatibility a partir da prévia com progresso separado.

| Trecho | Capturas |
| --- | --- |
| Fazenda e área de plantio | [Casa, galinheiro e poço](01_fazenda.png) · [Interior e baú](02_casa_do_recomeco.png) |
| Praça de Lunavale | [Travessia da praça](03_praca.png) · [Fachada leste](04_casa_da_praca.png) · [Casa de Célia](05_casa_de_celia.png) · [Ferraria de Bento](06_ferraria.png) |
| Bosque dos Sussurros | [Arco, trilha e sinal da saída leste](07_bosque.png) |
| Brejo Manso | [Rony e passadiço](08_brejo.png) · [Abrigo oeste](abrigo_brejo.png) · [Soleira da Casa das Marés](soleira_casa_das_mares.png) |
| Pedra Clara | [Chegada pelo sul](09_pedra_clara.png) · [Estação de Otávio](estacao_pedra_clara.png) · [Pedra 1×1 e cobre 2×2](10_pedras.png) · [Trilhos e entrada aberta da Aurora](11_aurora.png) |

Os trilhos, as placas e as soleiras foram conferidas com o personagem na cena. Os prédios de apoio têm arte frontal na escala da rota. As bases colidem nos apoios e preservam a passagem atrás dos telhados. A forja, a bigorna e o piso de pedra definem a área de trabalho de Bento. [Procedência e contatos da ferraria](../../../assets/art/e2_route/bento_furnishings.provenance.json)

O teste conduziu a partida com eventos de teclado desde **Nova história**. Entrou nos três interiores do trecho principal, falou com Rony, entrou no piso 1, voltou à superfície e voltou a cruzar os cinco mapas com Shift. Foram 74 verificações e 9.018 quadros de simulação tanto na execução com capturas quanto na execução sem janela. O ensaio usa a geometria para planejar a navegação. A observação humana da descoberta continua na E7. [Teste da rota](../../../tests/test_e2_route_closure.gd) · [Log da captura](godot_route.txt)

O teste focal da pedreira golpeou a pedra de 1×1 e o cobre de 2×2 com os controles de jogo. A pedra quebrou e o cobre perdeu 1 HP. Ervas, flores e fibras têm imagem própria e centro na sua célula. As reservas e os contatos dos prédios de apoio passaram 44 verificações na fazenda e na praça, e 37 no Brejo e em Pedra Clara. A regressão de fazenda e praça passou 120 verificações, a de entrada e retorno da mina passou 48 e a do terreno passou 24.778.

A Casa do Recomeço mantém a mesma fachada para os três níveis da prévia. Os interiores continuam variando por nível. O interior do piso 1 e o ciclo de combate e recompensas serão tratados no BL-019.
