# Esquilo no Bosque no dia 3

A partida entrou pelo caminho da missão, sem preparar a aparição do esquilo. Entre 7h45 e 7h51, o animal emergiu, procurou alimento, percebeu a aproximação, alcançou a base do carvalho e subiu. A leitura das posições foi registrada na campanha. Dois quadros naturais foram reproduzidos com os mesmos pixels em um perfil novo. [Diário da partida](../diario.md#reteste-da-versão-integrada)

| Quadro | O que realmente aparece | Imagens e registro |
| --- | --- | --- |
| 07h47, procura no chão | A figura fica atrás da figueira opaca. Projetar a máscara da figueira sobre o animal cobre toda a silhueta das quatro poses possíveis de solo, nos dois sentidos. Desligar só a figura deixa zero pixels diferentes. | [Partida](../dia-03-fauna-forest-esquilo-forage.png) · [Com a figura desligada](forage-sem.png) · [Posição e camadas](forage.json) |
| 07h51, subida | O apoio é o carvalho em (624, 336), com o pé em (509, 220) na tela. A figueira está à frente do herói e do esquilo. Ela fica translúcida ao encobrir o primeiro. A figura do esquilo altera 152 pixels no retângulo de 16 × 22 que começa em (492, 182). Nenhum pixel de fora muda. | [Partida](../dia-03-fauna-forest-esquilo-climb.png) · [Com a figura desligada](climb-sem.png) · [Árvore e projeção](climb.json) |

O [roteiro de contraste](reprise.gd) avança por controles do jogo até a visita a Lia no terceiro dia. Em cada quadro congela o condutor, captura a cena e repete o desenho com a opacidade do esquilo zerada. O tronco, o recorte de copa que oculta a subida, o relógio e a câmera ficam nas mesmas posições. Essa medida separa estar dentro da câmera de estar efetivamente visível. Ela mostra cobertura legítima em solo e visibilidade parcial na subida. O teste dirigido de posição das patas continua cobrindo os cinco sprites de árvore do vale. [Rastros de apoio ao tronco](../../../e7_woodland/README.md#revisão-da-fauna-em-25112026)
