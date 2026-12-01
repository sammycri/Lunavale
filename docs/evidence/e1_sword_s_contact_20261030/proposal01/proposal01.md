# Proposta S: lâmina própria no contato120

Somente dados, aguardando o gate nativo do ciclo. Nenhum helper/Main instalado,
engine ou nova arte executados. Perfil inicial proposto `family.S.impact01`,
revisão1, vista `down`, material0; os outros materiais dependem da própria fonte.

Na fonte aprovada, corpo64/P(32,60)/REG0 e densidade56→47; palma direita(26,44),
pega da projeção40 em(12,7), início do aço(14,14), ponta(20,35), centro(17,24.5).
O eixo é o centro longitudinal do aço; não inclui o cabo como área ofensiva.

| Coeficiente relativo aos pés | Valor ideal em unidades do mundo |
| --- | --- |
| A, início da lâmina | (-47/14, -423/56) = (-3.357143, -7.553571) |
| B, ponta | (47/28, 141/14) = (1.678571, 10.071429) |
| Centro do eixo | (-0.839286, 1.258929) |
| Pega | (-5.035714, -13.428571) |
| Raio fixo | 4native×47/56 =47/14 =3.357143 |

Conversão fixa: `(palma−pivot + ponto_da_lâmina−pega)×47/56`. A/B devem ser
construídos uma vez como Vector2F32 a partir dos quocientes acima. O evento soma
a origem real para formar o eixo público mundialF32 e usa esse mesmo eixo e o
Rect2mundial do inimigo no predicado e no witness. As intermediárias continuam
escalaresfloat64, sem epsilon; apenas o witness visual final é Vector2F32.

O raio não foi herdado de E nem calibrado por inimigos: os vértices do contorno
autorado do aço têm desvio perpendicular máximo3.708735native desse eixo.
Escolhe-se um envelope fixo4native, pequena margem artística de0.291265native.
É um envelope jogável estável, não promete equivalência cirúrgica à silhueta.
Não há leitura de alfa no evento. A rasterização arredondada pode diferir
subpixel do eixo ideal; isso deve aparecer na revisão visual futura, nunca
ser compensado movendo a arma, o ator, o inimigo ou o volume por quadro.

E usa A(17,-18)→B(33,-6), raio3 e comprimento20. S é uma projeção frontal
encurtada, eixo inclinado junto ao centro do herói, comprimento18.330276.
Girar E90° daria(18,17)→(6,33), muito além do aço S e espacialmente diferente.
Não é a proposta. O limite frontal ideal para slime é pésY31.428571: pés(0,32)
e o antigo positivo distante(0,60) ficam FORA. Não salvar esses positivos
ampliando o raio. A integração futura deverá mostrar os resultados reais.

Backend recomendado: chamar literalmente `melee_contact_e05.segment_rectangle`
e `enemy_body_candidates01.body`; não editar ou reescrever a matemática já
validada. Permanecem os quatro envelopes próprios: slime(-10,-18,20,16),
bat(-7,-25,14,18), machine(-12,-24,24,18), guardian(-29,-56,58,54).

`proposal01.json` contém13casos de dados, classificados offline por oráculo
racional sobre os inputs públicosF32. Há um positivo e um excesso frontal por
espécie, borda lateral interna/externa, costas,32e60. Não são execuções nativas.
O próximo ensaio deve incluir tangência/±ULP, translação mundial, witness antes
do recuo, perfil/vista/tier inválidos e entradas não finitas. Limites racionais
ideais não devem ser rotulados como tangênciasF32 sem construir o Rect2 real.
Custos, dano, pausa, cancelamento e idempotência continuam transações nativas;
esta proposta não altera nenhuma delas nem certifica contato/ciclo/Main.
