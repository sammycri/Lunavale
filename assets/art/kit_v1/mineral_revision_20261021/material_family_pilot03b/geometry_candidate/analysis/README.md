# Ferro03b — oito aproximações canônicas e desvios fixos

Análise matemática isolada da metadata `proposal01`, sem World/LOS/input/solver de contato. B é centroide de área da base; h são oito rumos fixos, Y para baixo. Ator com meias dimensões9×5 vem pelo raio de B (ou B±2,5n) até0,25px antes da primeira colisão AABB/base, ao longo do raio. Qsolo é o centroide da face projetado por(0,12). n=(-hy,hx). Cabeça usa meias extensões2 longitudinal e3 transversal (completa4×6), centro em l=0 e alcance r≥0. Não há origem/gesto escolhido por alvo.

Os intervalos mostram limites de toque; contato com área positiva exige interior da janela. Janela não vazia não certifica gesto global, tolerância real nem aproximação natural. Não é necessário atingir o limite distante nem percorrer a janela inteira. JSON/CSV conservam precisão completa; tabela arredonda a duas casas.

| Direção do ator | Face longitudinal s | Face transversal l | Alcance r do centro da cabeça |
| --- | --- | --- | --- |
| E | [14,71; 22,26] | [-0,32; 3,04] | [12,71; 24,26] |
| SE | [9,14; 15,37] | [-1,47; 4,17] | [7,14; 17,37] |
| S | [7,60; 10,96] | [-3,86; 3,70] | [5,60; 12,96] |
| SW | [9,62; 15,26] | [-4,28; 1,95] | [7,62; 17,26] |
| W | [14,71; 22,26] | [-3,04; 0,32] | [12,71; 24,26] |
| NW | [8,76; 14,99] | [-4,17; 1,47] | [6,76; 16,99] |
| N | [6,26; 9,62] | [-3,70; 3,86] | [4,26; 11,62] |
| NE | [8,68; 14,32] | [-1,95; 4,28] | [6,68; 16,32] |

B=[-0,08; -4,05], Qsolo=[-0,33; -2,66], Qsolo−B=[-0,25; 1,39] pixels lógicos. O deslocamento lateral caiu em relação à face direita do ferro02; os polígonos seguem somente pixels reais da nova arte.

As oito canônicas e dezesseis sensibilidades fixas têm janelas não vazias. Os casos mais estreitos de banda transversal são E com raio−2,5n e W+2,5n: cerca de0,818px da extensão transversal inteira cruza a banda; isso NÃO significa área de contato constante ou tolerância suficiente do controlador. Eles continuam exigindo teste natural.

Não há uma única distância fixa comum a todas as canônicas: E/W começam emr≈12,705 e N termina emr≈11,616. Um gesto global autoral precisa ser avaliado por sua trajetória real; este estudo não escolhe esse gesto e não aumenta o alcance25.

Controles: contato AABB em retângulo conhecido; janela de alcance de face conhecida; ausência de contato com face desviada transversalmente. A entrada congelada em `inputs/iron03b.json` conserva a mesma SHA da proposta compilada. Não houve busca de origem ideal, grade de otimização ou alteração dos quatro perfis históricos.

Cristal02 continua fora deste retrabalho: E(−2,5)/W(+2,5) perdem completamente a banda transversal por aproximadamente1px lógico nos raios fixos anteriores. Nenhuma janela03b prova que o cristal esteja resolvido.
