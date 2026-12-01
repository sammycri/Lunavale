# BL-033 — Arenas dos três guardiões

As arenas fazem parte da prévia E3. Marcas no chão levam do acesso do piso a cada área de combate. O guardião começa no centro e enfrenta o jogador dentro da área marcada. Se o jogador recua, o guardião abandona a antecipação, volta para o centro e deixa livre a retirada pela escadaria norte. O contorno do aviso visual acompanha os limites da arena.

| Piso | Arena | Planta em células de 32 px | Captura |
| --- | --- | --- | --- |
| 4 | Câmara das Vigas | Retângulo de 7 × 5, com bordas de madeira e trilhos no centro | [Piso 4](arena_piso_04.png) |
| 8 | Átrio da Câmara Azul | Átrio de até 7 × 7, com cantos recuados e losango de alvenaria | [Piso 8](arena_piso_08.png) |
| 12 | Anel da Raiz | Espaço de até 9 × 7, com cantos recuados e circuito circular | [Piso 12](arena_piso_12.png) |

A [colocação](../../../scripts/aurora_guardian_arena.gd) procura a planta perto de chão já alcançável e projeta a abertura apenas no mapa em uso. A instância registrada preserva o terreno original, os minérios, a posição de chegada, a descida, o identificador do guardião e seus recibos. A cena protege as estações de Clóvis e da Raiz-Mãe, além da parede e da aproximação sul da escadaria. A geometria e a posição inicial do guardião são repetíveis na mesma expedição.

| Ensaio | Cobertura |
| --- | --- |
| [Percurso gráfico com controles](arenas_em_jogo.txt) | Esquivas de 100,8 px nos eixos horizontal e vertical em cada arena, aviso dentro da área, retirada segura, retorno do guardião ao centro, saída, recarga e reentrada por elevador. No piso 4, um último golpe real liberou a descida e deixou o saque no chão. |
| [6.144 layouts V1](amostra_dos_layouts.txt) | 2.048 sementes por piso. As plantas principais couberam em todos os casos. As estações e portais permaneceram livres, com rota da chegada ao centro e do centro à frente da escada. |
| [Descida completa](regressao_descida.txt), [Câmara Azul](regressao_camara_azul.txt) e [Núcleo](regressao_nucleo.txt) | Elevador, travas, resgate, condutos e persistência |
| [Primeira incursão E2](regressao_incursao_e2.txt) | Título, Rony, combate, esquiva, recompensa no chão, mineração, retorno, nova expedição e descida |

O percurso de prova usa `--e3-preview --aurora-arenas` em [test_e3_exteriors.gd](../../../tests/test_e3_exteriors.gd). Ele prepara os marcos de elevador, testa com o guardião ativo e retira os inimigos comuns do ensaio. No piso 4, o teste reduz a vida do guardião antes do último golpe para verificar o recibo, a coleta presencial do saque e a recarga. Os três combates completos, com seus ataques finais e animações, pertencem ao BL-038.

A amostra usa a semente `amostra × 104729 − 15485863` de 0 a 2.047 em cada piso. O primeiro ensaio amplo revelou um layout do piso 8 em que a frente sul da escada só era alcançada passando pelo retorno. A seleção passou a conferir essa aproximação com os dois portais tratados como fechados e o caso foi retestado na amostra inteira. [Busca da escadaria](../../../scripts/vertical_slice_mine_terrain.gd)
