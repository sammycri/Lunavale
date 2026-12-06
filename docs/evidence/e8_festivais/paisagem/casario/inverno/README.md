# O inverno visto dos telhados

A casa da fazenda dá a escala da neve. O telhado largo acumula uma camada espessa. Os planos do alpendre conservam uma camada menor, e o calor deixa uma faixa de telhas visível ao pé da chaminé. No vidro da estufa, a cobertura se concentra nas juntas. A escola conserva o sino à vista e a oficina de Bento tem a água do telhado mais limpa perto da fornalha. O [registro da praça à noite](registro/town-noite.webp) mostra as caixas de luz abaixo das cornijas.

![Casa anterior e atual na mesma manhã](registro/frente.webp)

![O personagem atrás da casa](registro/fundo.webp)

## Como a camada acompanha a câmera

Cada superfície exposta tem uma [área pintada](aguas.json) nas coordenadas da arte da construção. Vãos, janelas, telhas do sótão e bocas de chaminé têm contornos próprios. O recorte guia a direção da luz, o vento e o acúmulo. Beirais receberam pequenos pingentes de gelo feitos a partir de uma [prancha original](../originais/snow_brush.png) de fantasia rural. Os desenhos são preparados em `preparar.py`. O jogo carrega uma única prancha com 40 camadas e desenha cada uma junto de sua construção, com a mesma máscara local que revela o personagem. A mesa de comida da comunidade conserva seu aspecto normal.

O calendário do inverno determina a quantidade retida pela manhã. A neve nova se acumula até o meio da tarde. Chuva, vento e sol reduzem o volume em ritmos diferentes. A data salva reconstitui o efeito ao reabrir o jogo. O cálculo mantém continuidade entre as datas do inverno, inclusive ao dormir e ao viajar. O restante do ano preserva a arte de telhas secas.

## Provas da campanha

O [levantamento da câmera](campo.gd) cobriu sete regiões e as duas ampliações da fazenda. Entrou em cada área no dia 47, de manhã e à noite. A fazenda também recebeu duas vistas, na frente da porta e atrás do telhado, em seis datas da primavera e do inverno. Em paralelo, houve 1.120 dias de cálculo para confirmar continuidade entre datas do inverno, limites de cobertura, resposta ao tempo e reconstituição ao retomar. A primeira rodada encontrou 13 divergências de arredondamento na meia-noite. O cálculo passou a usar os valores exatos nos dois extremos do intervalo e a prova foi repetida.

Os [dados finais](registro/resultados.json) têm 2.824 verificações e zero falhas. A comparação das duas posições na primavera foi idêntica em todos os pixels. As versões usam a mesma semente, câmera e luz. No percurso completo, o material anterior gerou e reteve 8.375.536 bytes de cópias RGBA. A prancha nova ocupa 3.701.376 bytes RGBA e dispensa o recálculo da imagem de cada telhado ao visitar a região. A mediana do primeiro desenho com o mapa inteiro caiu de 37,1 a 33,2 ms nessa amostra. O ensaio ampliado serve para verificar cobertura. [As travessias](../../travessias/README.md) medem a câmera de jogo.

[Praça](registro/town-dia.webp) · [Casa ampliada](registro/farm2-dia.webp) · [Verdelume](registro/grove-dia.webp) · [Lago](registro/lake-noite.webp) · [Pedreira](registro/stone-noite.webp) · [Brejo](registro/marsh-dia.webp) · [Mata](registro/forest-noite.webp)
