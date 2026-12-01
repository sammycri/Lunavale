# Piloto norte da rede

A rede publicada passa da primeira elevação ao topo com um salto de 31,94 px a 30 Hz. A mão percorre 26,03 px no mesmo trecho. A pose original de 40 ms cai entre duas atualizações a 30 Hz. A 60 Hz, o maior salto do aro ainda chega a 22,68 px.

O piloto preserva o topo de 65 ms e a descida no mesmo eixo até 160 ms. As poses de 16 e 32 ms levantam a mão em dois estágios. A atualização de 33 ms já mostra a abertura acima da cabeça, e a de 67 ms mostra o fim da preparação. As poses de 224 e 268 ms levantam e recolhem o aro ao lado da nuca. O cabo continua encaixado na mão em todas as quatro poses redesenhadas.

| Taxa | Maior salto do aro, atual → piloto | Maior salto da mão, atual → piloto |
| --- | --- | --- |
| 30 Hz | 31,94 → 10,07 px | 26,03 → 7,60 px |
| 60 Hz | 22,68 → 10,94 px | 21,82 → 10,07 px |

A abertura de captura, sua posição e os pixels das dez camadas no contato de 160 ms são iguais aos do perfil publicado. As sete outras vistas ficam literais. A recuperação ainda usa a grade comum do controlador, inclusive o passo de 268 ms.

A [prancha em 30 Hz](north_30fps_readback_2x01.png) compara os quadros efetivamente visíveis. Os GIFs [1×](north_antes_depois_1x01.gif) e [2×](north_antes_depois_2x01.gif) usam a mesma sequência. A [medição](north_flow_receipt01.json) discrimina os deslocamentos de cada atualização. Os dois desenhos do Workbench são manuais.

O perfil privado é `res://assets/art/net_actions_v1/north_flow_candidate01.json`, SHA `6f15ea53db7389c7adf3ca424a2416854de7d03d3cf1fee8a449febc38eafea9`. O teste nativo deve tratar o topo do norte como quadro 3, aos 65 ms. O quadro 2, agora aos 32 ms, é preparação. O [teste no bosque](native_review01.json) passou a 30, 60 e 144 Hz. A primeira execução sem importar os novos PNGs foi retida. O reteste com importação confirmou o quadro 3, a captura e o erro junto à abertura. [Prévia no bosque](bosque_2x01.gif).
