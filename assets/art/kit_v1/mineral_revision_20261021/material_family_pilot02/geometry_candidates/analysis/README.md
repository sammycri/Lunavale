# Faixas de contato perto da base — análise de quatro perfis congelados

21/10/2026. **Ferro02 tem bloqueio de perfil/arte nas abordagens canônicas SW e NE:** toda a face fica fora da banda transversal da cabeça, por cerca de 0,48 px. Não existe alcance longitudinal reto que resolva nesses casos. Não será corrigido movendo ator/mira por alvo. Cristal02 também perde alinhamento em E/W nos casos fixos de desvio de 2,5 px descritos abaixo. Nenhum perfil, solver, origem de produção ou trajetória foi alterado.

As entradas estão congeladas em `inputs/`, com caminhos/revisões/hashes de origem em `input_manifest.json`. `approach_ranges.json` contém os 96 casos, coordenadas completas e hipóteses; `approach_ranges.csv` permite comparar valores. O script somente lê esses quatro JSONs e escreve esta análise. Não chama Godot, ResourceGeometry, Workbench, World, input ou GPU.

## Referencial e significado dos intervalos

B é o centroide de área da base. Em cada direção fixa h, o ator vem pelo raio centrado em B até 0,25 px antes da primeira colisão de seu corpo AABB de meias dimensões 9×5 com a base. Essa distância é ao longo do raio, não uma margem euclidiana uniforme. E significa ator voltado à direita (aproximação pelo oeste); o eixo Y cresce para baixo. Os oito h ficam fixos e nunca miram Qsolo.

Qsolo é o centroide de área da face projetado por (0,12). Para um ponto p dessa face projetada e origem O do ator: s=(p-O)·h, l=(p-O)·n, com n=(-hy,hx). As coordenadas B/Qsolo abaixo são relativas a resource.pos, em pixels lógicos. O volume usa **meias extensões 2 longitudinal e 3 transversal**, como o contrato atual: retângulo completo 4×6. Um centro da cabeça a alcance r na linha l=0 só encontra material se houver área da face dentro de |l|<3 e |s-r|<2.

A tabela mostra a extensão da face inteira em s/l e a união exata dos intervalos de r após cortar a face pela banda transversal e incluir a meia extensão 2. Os limites são de primeiro/último toque; contato com área positiva exige estar **no interior**, não depender da igualdade nos extremos. As tabelas arredondam para duas casas; JSON/CSV guardam precisão completa. Não é necessário percorrer a janela inteira ou atingir seu limite distante: a trajetória global precisa cruzar alguma parte interior de uma janela. Não foi escolhida trajetória por alvo.

| Material | B (centro da base) | Qsolo | Qsolo - B |
| --- | --- | --- | --- |
| Pedra01 | [-1,00; -4,33] | [-1,23; -2,98] | [-0,23; 1,35] |
| Cobre03b | [-0,71; -4,21] | [-0,71; -2,95] | [0,00; 1,26] |
| Ferro02 | [-0,74; -3,93] | [3,78; -2,32] | [4,52; 1,61] |
| Cristal02 | [-0,17; -4,19] | [0,32; -1,48] | [0,49; 2,70] |

## Pedra01

| Direção de frente do ator | Face s | Face l | r admissível do centro da cabeça |
| --- | --- | --- | --- |
| E | [13,45; 22,68] | [-0,46; 2,90] | [11,45; 24,68] |
| SE | [9,30; 16,42] | [-1,63; 4,31] | [7,37; 18,42] |
| S | [8,02; 11,38] | [-4,36; 4,87] | [6,02; 13,38] |
| SW | [9,84; 15,77] | [-4,54; 2,58] | [7,84; 17,77] |
| W | [15,12; 24,36] | [-2,90; 0,46] | [13,12; 26,36] |
| NW | [8,31; 15,43] | [-4,31; 1,63] | [6,31; 17,36] |
| N | [6,26; 9,62] | [-4,87; 4,36] | [4,26; 11,62] |
| NE | [8,54; 14,47] | [-2,58; 4,54] | [6,54; 16,47] |

## Cobre03b

| Direção de frente do ator | Face s | Face l | r admissível do centro da cabeça |
| --- | --- | --- | --- |
| E | [14,29; 23,52] | [-0,58; 2,78] | [12,29; 25,52] |
| SE | [9,18; 16,89] | [-2,10; 4,43] | [7,32; 18,89] |
| S | [8,02; 11,38] | [-4,91; 4,33] | [6,02; 13,38] |
| SW | [9,70; 16,23] | [-4,84; 2,87] | [7,70; 18,23] |
| W | [14,29; 23,52] | [-2,78; 0,58] | [12,29; 25,52] |
| NW | [8,19; 15,91] | [-4,43; 2,10] | [6,19; 17,76] |
| N | [6,68; 10,04] | [-4,33; 4,91] | [4,68; 12,04] |
| NE | [8,84; 15,37] | [-2,87; 4,84] | [6,84; 17,37] |

## Ferro02

| Direção de frente do ator | Face s | Face l | r admissível do centro da cabeça |
| --- | --- | --- | --- |
| E | [21,00; 25,20] | [-0,02; 3,34] | [19,34; 27,20] |
| SE | [14,74; 16,22] | [-4,54; 0,65] | [12,74; 18,22] |
| S | [8,02; 11,38] | [-6,62; -2,42] | [8,64; 13,38] |
| SW | [6,72; 11,91] | [-4,96; -3,48] | **sem alinhamento transversal** |
| W | [11,77; 15,96] | [-3,34; 0,02] | [9,77; 17,62] |
| NW | [7,32; 8,80] | [-0,65; 4,54] | [5,32; 10,80] |
| N | [5,42; 8,78] | [2,42; 6,62] | [3,42; 8,16] |
| NE | [11,64; 16,83] | [3,48; 4,96] | **sem alinhamento transversal** |

## Cristal02

| Direção de frente do ator | Face s | Face l | r admissível do centro da cabeça |
| --- | --- | --- | --- |
| E | [15,12; 21,00] | [1,50; 3,60] | [13,12; 23,00] |
| SE | [12,37; 16,53] | [-0,54; 3,61] | [10,37; 18,53] |
| S | [10,12; 12,21] | [-3,53; 2,35] | [8,12; 14,21] |
| SW | [11,27; 15,42] | [-4,44; -0,29] | [9,75; 17,42] |
| W | [13,45; 19,32] | [-3,60; -1,50] | [11,45; 21,32] |
| NW | [8,20; 12,36] | [-3,61; 0,54] | [6,20; 14,36] |
| N | [5,42; 7,52] | [-2,35; 3,53] | [3,42; 9,52] |
| NE | [9,04; 13,19] | [0,29; 4,44] | [7,04; 14,71] |

## Sensibilidade fixa de aproximação

| Perfil | Direção | Deslocamento do raio em n | Face l | Separação da banda [-3;3] |
| --- | --- | --- | --- | --- |
| Ferro02 | S | 2,50 | [-9,12; -4,92] | 1,92 |
| Ferro02 | SW | 2,50 | [-7,46; -5,98] | 2,98 |
| Ferro02 | N | -2,50 | [4,92; 9,12] | 1,92 |
| Ferro02 | NE | -2,50 | [5,98; 7,46] | 2,98 |
| Cristal02 | E | -2,50 | [4,00; 6,10] | 1,00 |
| Cristal02 | W | 2,50 | [-6,10; -4,00] | 1,00 |

Os 64 casos de sensibilidade usam raios fixos B ± 2,5n, sem otimizar para a face. A tabela destaca somente os sem alinhamento; os demais casos estão no JSON/CSV. Deslocamentos com sinal oposto podem alinhar uma face, mas isso **não** autoriza mover o ator/mira por mineral nem transformar esse desvio em correção escondida.

## O que os números demonstram

Ferro02 desloca Qsolo cerca de (+4,52; +1,61) em relação a B. Em SW/NE, a face transversal inteira fica, respectivamente, em [-4,96; -3,48] e [3,48; 4,96]; a banda [-3; 3] não a alcança. Em S/N o alinhamento canônico já é parcial, e o desvio fixo de 2,5 px perde também esse contato. É um bloqueio real desta forma/segmentação para abordagem canônica, distinto do problema de Q25 fixo perto da base.

Cristal02 tem Qsolo-B ≈ (+0,49; +2,70). Em E/W canônicos ainda existe contato parcial, mas a margem transversal é assimétrica: E tem l ≈ [1,50; 3,60], W o espelho. Em E com raio -2,5n ou W +2,5n, toda a face fica fora da banda por cerca de 1 px. Isso precisa permanecer como limitação de integração; a face no host exposto não pode ser deslocada artificialmente para uma ponta ou para vazio.

Mesmo entre os casos alinhados, **uma única distância fixa não serve**: ferro/E só começa contato em r ≈ 19,34, enquanto ferro/N termina em r ≈ 8,16. Esses são limites de janelas, não uma proposta de gesto ou pedido para aumentar alcance; por exemplo, o fim 27,20 da janela E não obriga a usar 27,20 para obter algum contato. Uma excursão lateral global autoral pode ter propriedades diferentes, mas não será escolhida por alvo para esconder perfil não utilizável.

## Hipótese autoral de ferro03 — não executada

`iron03_art_revision_hypothesis.json` detalha uma fonte nova, gratuita, ainda sem autorização de desenho. Preservar a crista traseira direita quebrada e o contraforte frontal esquerdo próprios do ferro, mas **desenhar uma placa central ampla realmente exposta** entre eles. Como envelope de arte, topo em torno de x13–25/y12–18 nativos e suporte frontal sólido correspondente em x11–27/y25–33. O plano pode projetar 12 lógicos (14,30 nativos) sobre rocha visível; não se trata de mover o polígono atual sobre a região que hoje é vazio/contorno.

O topo central teria planos de host frio médio/claro com inclusões compactas preenchidas de magnetita e brilhos pequenos do alto/esquerda; frente/lateral mais escuras sustentariam a massa. A crista alta direita ficaria secundária, sem monopolizar a superfície útil. Quinas assimétricas, fraturas oblíquas e o ressalto esquerdo manteriam silhueta própria, sem copiar pedra/cobre ou recriar U/bacia. Sombra estreita somente abaixo/ao redor do apoio. Meta de desenho: projetar o centro da superfície para perto do centro do suporte real, em vez do desvio lateral de 4,52 px atual. Só pixels novos revisados podem sustentar futura metadata nova.

Não há receita executada, novo PNG, perfil alterado, compra ou geração. Proposta de custo: Workbench autoral: 0 incluídas/US$0 se root liberar. Primeiro revisão 1×/8× com a mesma família/fundo; depois segmentação a partir da fonte nova, projeção/alpha e nova tabela canônica sem otimizar origens. Só então caminhada natural/World/input após o trabalho de gesto global.

## Limites e controles

É um estudo isolado de polígonos e corpo estático. Não inclui paredes/vizinhos/LOS, obstáculos da vila/mina, navegação real, tolerância do controlador, grip/gesto/rotação da cabeça por fase, oclusão, humanos ou dispositivos. Não prova inalcançabilidade universal em qualquer posição: a conclusão é para os raios canônicos definidos e para essa cabeça reta centrada. Também não transfere o aceite físico anterior do cobre aos outros três perfis. BL-007.04 continua bloqueando BL-011.02.

O cálculo não amplia a base por hull convexo: enumera eventos de contato vértice/aresta do corpo que se translada e escolhe o primeiro vindo de fora. Triangulação da face, corte pela banda e união de intervalos mantêm concavidades/disjunções. Três controles analíticos independentes verificam parada de AABB em retângulo conhecido, janela de alcance conhecida e ausência de contato por desvio transversal. As quatro entradas ficaram com hashes iguais antes/depois; as snapshots permitem reproduzir sem consumir uma versão futura de runtime/perfil.
