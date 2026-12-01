# Picareta norte com inclinação do quadril

**Decisão da bancada** · conservar a animação em uso para a aproximação NE distante do cobre 2×2. A rotação rígida do atlas original com os pés fixos alcança a pedra. A leitura do golpe exige uma pose desenhada com duas mãos visíveis e apoiadas no cabo.

[Prancha a 4×](quadril_contato.png) · [Sonda Godot](sonda.gd) · [Cálculo de alcance](envelope.py) · [Composição da prancha](prancha.py)

## Amostra

A sonda abriu uma partida isolada na prévia E5, equipou a picareta inicial e mirou o cobre 2×2 da Pedreira. O personagem estava em (898, 670), a 14 px em cada eixo do centro da célula de origem. A escuta de contato usou a pose norte aos 140 ms, a célula real (29, 19), a máscara assinada do aço e o mineral original rasterizado a 67 px. A ponta norte original ficou fora da silhueta da pedra nessa aproximação. O setor da célula contém 470 pixels de rocha e seu ponto mais próximo no eixo horizontal fica a 34 px dos pés.

| Configuração de bancada | Maior distância ombro–mão | Leitura |
| --- | ---: | --- |
| Tronco fixo e busca por sobreposição da ponta | 33,09 px | A mão mais distante fica fora da extensão observada na arte. |
| Quadril a 28° e ferramenta a 60° | 24,89 px | A ponta sobrepõe a rocha em (935,5, 617,5). Os ombros ficam separados por 6,51 px na vertical. |
| Quadril a 28° e ferramenta a 60°, cede um pixel à aresta | 24,15 px | A ponta toca a rocha em (935,5, 618). Os braços precisariam sair das mangas incorporadas ao torso. |
| Quadril a 40° e ferramenta a 60°, busca usando toda a máscara de aço | 23,79 px | O Godot confirmou um contato por aresta em (941, 624,5). O desnível de 8,48 px entre os ombros deita a cabeça junto com o torso. |

O estudo usa 24 px como referência comparativa de anatomia, estimada no sprite da enxada. Os pivôs, os pontos de pega de 3,36 px entre si e os incrementos de 2° também são aproximações. O critério artístico observável na prancha é a silhueta: a cabeça gira como parte do torso, as articulações das mangas ficam no gesto original e as duas linhas de alcance saltam da figura até a haste oblíqua. As linhas marcam os caminhos entre ombros e mãos e servem para desenhar a pose. O Godot verificou o contato do equipamento modificado com o ator original; a composição inclinada só existe na prancha.

## Próxima pose

Desenhar uma nova pose norte de impacto com quadril e pernas registrados, cabeça orientada para a pedra, ombros articulados separadamente e as duas mãos encaixadas na ferramenta em sua escala original. Usar o ponto verificado (935,5, 618) para desenhar primeiro a empunhadura e a saída dos braços. Depois, ligar preparação, impacto e recuperação na mesma vista, checando a ponta e a oclusão a 1× nos quatro materiais antes de promover qualquer arte da bancada.
