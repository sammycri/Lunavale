# Árvores e animais silvestres

Na campanha da expansão, Bento vende o machado de lenhador. Nilo e Flora vendem bolotas. Mova o item para a barra, selecione e use. O machado golpeia nas quatro vistas e atinge o tronco adulto na célula adjacente escolhida. Três golpes liberam a base. A copa cai, parte em lascas e deixa madeira e uma bolota no chão. Macieiras do pomar e árvores de marco conservam suas funções. [Itens](../../../scripts/item_catalog.gd) · [Regra de acerto, preparo e corte](../../../scripts/main.gd)

Plante bolotas em solo livre da fazenda, com espaço para a copa, e aguarde nove dias. O jogo guarda o dia de plantio, o dano, o toco e a recompensa no Save5. Quando o progresso foi gravado durante a queda, a árvore continua derrubada e o saque continua disponível. [Estado e validação](../../../scripts/game_state.gd) · [Colisão e instalação](../../../scripts/world_expansion.gd)

Esquilos, lebres e patos selvagens aparecem em janelas curtas, escolhidas por semente, região, dia e clima. Há no máximo uma oportunidade por região em cada dia, em um ponto específico do habitat. Retornar à região preserva a janela e o local. O jogo grava a fuga para que o animal continue recolhido depois de carregar o mesmo dia. Na chuva, apenas patos podem aparecer. Na neve, a janela é reservada a lebres com chance menor. Animais se recolhem com vento forte. [Sprites autorais](../../../assets/art/woodland/fauna.png) · [Comportamento](../../../scripts/woodland_wildlife.gd)

O esquilo corre até um ponto caminhável junto ao pé da árvore, encosta as patas na casca e sobe por um trajeto registrado no sprite. As folhas cobrem o corpo conforme entra na copa. Se a árvore cai durante a subida, o esquilo solta, volta ao solo e corre. A lebre foge pelo chão. Patos ficam junto ao píer, na água e fora das tábuas, e batem as asas ao se afastar. [Pinheiro novo](fauna/esquilo-pinheiro.webp) · [Árvore anterior](fauna/esquilo-arvore-antecessora.webp) · [Tronco cortado durante a subida](fauna/esquilo-tronco-cortado.webp)

## Verificações técnicas

| Ensaio | Resultado |
| --- | --- |
| Perfil isolado, campanha da expansão | Save5 sem o campo de árvores carregou. Machado e bolota entraram na barra após compra. O golpe vazio animou sem gasto de energia. Os três golpes mantiveram HP antes do contato e aplicaram dano no contato. |
| Queda e saque | O último golpe liberou a base. O recibo existia durante a queda e o saque apareceu no chão depois dela. Salvar e reler preservou o toco e o saque. A caminhada sobre o ponto recolheu cinco madeiras e uma bolota uma vez. |
| Plantio | A bolota entrou em solo sem arar, consumiu um item, marcou a base, persistiu ao recarregar e amadureceu no nono dia. |
| Fauna no habitat | O mesmo dia e janela preservaram o habitat ao trocar de região. A fuga persistiu no Save5 e o animal ficou recolhido ao entrar novamente. Três percursos gráficos registraram chegada ao pé, pegada, subida, ocultação e retorno ao chão quando o tronco caiu. |
| Lebre e pato | A lebre fugiu pelo solo livre. O pato ganhou altura partindo da água. |
| Regressões existentes | Pomar passou em 497 quadros, cultivo fora dos canteiros em 2.315 e composto e aspersores em 2.338. |

Roteiros de reprodução no projeto-fonte com Godot 4.7.2, usando pasta de dados temporária própria. [Árvores e fauna](../../../tests/test_e7_woodland.gd) · [Regressões de fazenda](../../../tests/test_e3_exteriors.gd)

## Revisão da fauna em 25/11/2026

A matriz percorreu 224 dias do calendário corrente. As proporções indicam as janelas previstas para quem está no habitat durante o período jogável de 07h00 a 23h59. [Log do teste nativo](fauna/rodada-nativa.txt)

| Região | Dias com janela possível | Parcela do tempo jogável |
| --- | ---: | ---: |
| Fazenda do Recomeço | 43 de 224 | 1,27% |
| Bosque dos Sussurros | 57 de 224 | 1,76% |
| Lago Sereno | 73 de 224 | 2,22% |
| Brejo Manso | 47 de 224 | 1,44% |
| Verdelume | 48 de 224 | 1,48% |

A rodada gráfica rodou o cenário da expansão em 960 × 540 no Windows com RTX 3060 Ti e registrou 57 quadros da fauna. As três sequências acima preservam os pixels do jogo e recortam o trecho observado. A amostragem do caminho das patas conferiu os pontos intermediários e finais dos cinco sprites de árvore disponíveis, com 277 pontos opacos contínuos. [Cena inteira](fauna/bosque-pata-no-tronco.png) · [Rastro do pinheiro](fauna/fauna-live.json) · [Rastro do tronco anterior](fauna/fauna-legacy.json) · [Rastro da queda durante a fuga](fauna/fauna-cut.json) · [Lebre em fuga](fauna/lebre.png) · [Pato em voo](fauna/pato.png)

A passagem gráfica a 960 × 540 conferiu o machado no contato, a copa em queda e a madeira no chão. A copa conserva a transparência inicial quando o jogador está atrás dela. O impacto da lâmina e a chegada da copa ao chão têm sons próprios. [Contato](machado-contato.png) · [Queda](copa-caindo.png) · [Madeira no chão](madeira-no-chao.png)
