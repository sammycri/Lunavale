# Piloto sul da rede

A palma desce com o cotovelo, enquanto cabeça e quadril acompanham a flexão. No contato, a cabeça baixa seis pixels nativos e o torso baixa quatro em relação ao repouso. Os dois pontos de apoio das botas permanecem plantados nas nove poses. Na recolha, a malha perde altura e se dobra ao lado da perna, com a empunhadura junto do corpo.

O aro usa a mesma peça menor do piloto sudeste. A distância da palma ao centro cai de 23,89 para 19,14 px. A mão termina 7,55 px acima do pivô dos pés. O aro chega em `[34,73]` no espaço do personagem, a 1,68 px para a direita e 10,91 px abaixo do pivô no jogo. A abertura interna de 8,39 × 5,04 px é derivada do mesmo contorno do aro. O raio de 3 px pertence ao inseto e permanece igual.

De 32 a 160 ms, o centro do aro desce pela mesma coluna, com passos de 5,88, 10,07, 12,59 e 12,59 px. A malha se estende acima da abertura durante a descida e cai para o outro lado na recolha. A amostra de 33 ms mostra a abertura elevada e brevemente projetada à frente do rosto, como prevê a vista sul. A transparência da malha permite ler o contorno.

A [prancha a 30 Hz](south_30fps_readback_2x01.png) tem a altura do contato marcada por vista. Os GIFs [1×](south_antes_depois_1x01.gif) e [2×](south_antes_depois_2x01.gif) omitem essas guias. O [recibo](source_receipt01.json) registra as trajetórias a 30, 60 e 144 Hz, o apoio dos pés e os hashes. O corpo saiu de um desenho manual no Workbench. A ferramenta usa o mesmo desenho de aro, cabo e malha do sudeste.

O perfil privado é `res://assets/art/net_actions_v1/south_short_candidate01.json`, SHA `7d2bcf14a3bf10eabf2664acb8bbb8e26ab26365f048b5e0840804d2e6c3e93d`. As outras sete vistas são literais. No teste nativo, a aproximação positiva deve usar o novo centro. Uma posição a 8 px dos pés já toca a abertura nova, então o erro precisa ser guiado por uma posição realmente fora do aro. O [teste no bosque](native_review01.json) passou a 30, 60 e 144 Hz, com 21 PNGs a 30 Hz. A abordagem pelo lado do aro recusou o inseto e a abordagem pela abertura fez a captura uma vez. Norte e sudeste também passaram a 60 Hz nesse perfil. [Prévia no bosque](bosque_2x01.gif).
