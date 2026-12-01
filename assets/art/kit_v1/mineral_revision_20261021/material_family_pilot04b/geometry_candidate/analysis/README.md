# Cristal03b — raios canônicos e sensibilidades fixas

Estudo matemático isolado: ator de meias dimensões9×5 se aproxima em oito rumos fixos pelo centroide de área B da base até0,25px antes da primeira colisão, ao longo do raio. Sensibilidades usam o mesmo raio deslocado por±2,5n, n=(-hy,hx), sem otimizar para alvo. Qsolo é o centroide da face+(0,12); cabeça de meias extensões2 longitudinal e3 transversal (completa4×6), centro eml=0. Y cresce para baixo; E é ator orientado à direita.

A tabela mostra extensão da face relativa à origem do ator e janelas do alcance r do centro da cabeça. Limites são primeiro/último toque; área positiva exige interior da janela. Não é preciso atingir o limite distante ou percorrer toda a janela. Janela não vazia não prova gesto global, tolerância real ou caminhada natural.

| Frente do ator | Face s | Face l | Janela r |
| --- | --- | --- | --- |
| E | [14,705; 21,420] | [-0,927; 3,018] | [12,705; 23,420] |
| SE | [9,310; 15,660] | [-1,457; 3,291] | [7,310; 17,660] |
| S | [7,011; 10,955] | [-3,820; 2,895] | [5,011; 12,955] |
| SW | [9,665; 14,412] | [-4,538; 1,812] | [7,665; 16,412] |
| W | [12,188; 18,902] | [-3,018; 0,927] | [10,188; 20,902] |
| NW | [8,478; 14,828] | [-3,291; 1,457] | [6,478; 16,828] |
| N | [6,259; 10,204] | [-2,895; 3,820] | [4,259; 12,204] |
| NE | [9,107; 13,855] | [-1,812; 4,538] | [7,107; 15,855] |

B=[-0,043; -4,027], Qsolo=[0,183; -2,748], Qsolo−B=[0,226; 1,279] em pixels lógicos. O antigo cristal02 tinha deslocamento aproximado(+0,49;+2,70), mas isso não transfere uma prova física ao novo candidato.

As oito canônicas e dezesseis sensibilidades têm intervalos não vazios. Os casos transversais mais estreitos são E com−2,5n e W com+2,5n: somente1,427px da extensão transversal inteira da face atravessa a banda. É sobreposição de extensões, não área de contato garantida, margem do controlador ou aceitação de aproximação natural.

Não há uma distância fixa comum a todas as canônicas: E começa emr≈12,705, N termina emr≈12,204. A trajetória global autoral precisa ser avaliada separadamente, sem aumento do alcance25 ou seleção de gesto/origem por mineral.

O método enumera contatos AABB/base sem inflar hull convexo e mantém concavidades da face por triangulação/corte/união de intervalos. Três controles conhecidos verificam contato retangular, janela conhecida e ausência de alinhamento por desvio transversal. A entrada congelada permanece idêntica à metadata compilada. Não chama Godot, World, solver de contato, GPU ou Workbench; não faz busca de origem ideal.
