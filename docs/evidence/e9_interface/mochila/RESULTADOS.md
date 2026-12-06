# Resultados do estojo de viagem

A série regular usou a campanha normal do Lunavale em Godot 4.7.2-stable (official), com NVIDIA GeForce RTX 3060 Ti no Windows. Cada execução teve uma área de trabalho e um perfil descartáveis. Os horários e códigos de saída estão no [registro da execução](registro/execucao-regular.json).

## O que passou pelo jogo

| Percurso | Evidência |
| --- | --- |
| [Mochila, casa e caderno](registro/acoes.json) | 219 verificações, 368 gestos programados e 0 falhas. Inclui teclado, controle, dois toques, arrasto, leitura, equipamento, cozinha, mudança de baú, limite do saldo e recarga do progresso. |
| [Comércio](registro/balcao.json) | 55 verificações e 0 falhas. Uma partida vai da abertura à loja de Nilo pelo mapa, compra, cancela, vende e volta à caixa da fazenda. Cenários adicionais cobrem catálogo fechado, ferraria e isca. |
| [Disposição](registro/tamanhos.json) | 261 estados, 29 situações em 9 perfis incluindo mudanças de tamanho durante o uso. 24.165 condições geométricas verificadas e 0 estados com falha. |
| [Capturas](registro/depois.json) | 69 imagens de referência e 69 atuais. O rodapé ultrapassava a moldura em 6 imagens anteriores. O registro atual tem 0 ocorrências. |

A matriz abre as páginas em 960×540, 1036×450, 816×612, 640×360, 568×320 e 480×270. Inclui recortes laterais, texto ampliado e organização em toque. Também reduz uma página já aberta e volta a ampliá-la. Verifica a posição do foco, os limites dos botões e dos textos, a área segura, a altura útil de rolagem e as ações fixas. Em índices estreitos, um nome longo pode terminar em reticências. A ficha o mostra por extenso.

## Comparação visual

| Situação | Interface anterior | Estojo |
| --- | --- | --- |
| Mochila com alimento selecionado | [Abrir](registro/antes/normal-mochila.png) | [Abrir](registro/depois/normal-mochila.png) |
| Dois recipientes no baú compacto | [Abrir](registro/antes/pequena-bau.png) | [Abrir](registro/depois/pequena-bau.png) |
| Preparo em tela pequena | [Abrir](registro/antes/pequena-cozinha.png) | [Abrir](registro/depois/pequena-cozinha.png) |
| Enxada da família | [Abrir](registro/antes/normal-enxada.png) | [Abrir](registro/depois/normal-enxada.png) |
| Primeira prancha do caderno | [Abrir](registro/antes/normal-colecao.png) | [Abrir](registro/depois/normal-colecao.png) |
| Entregas em reserva | [Abrir](registro/antes/ampliada-reserva.png) | [Abrir](registro/depois/ampliada-reserva.png) |
| Caixa de venda | [Abrir](registro/antes/normal-venda.png) | [Abrir](registro/depois/normal-venda.png) |
| Balcão de Nilo | [Abrir](registro/antes/ampliada-loja.png) | [Abrir](registro/depois/ampliada-loja.png) |
| Revisão da compra | [Abrir](registro/antes/ampliada-confirma.png) | [Abrir](registro/depois/ampliada-confirma.png) |
| Catálogo de ícones | [Abrir](registro/antes/catalogo.png) | [Abrir](registro/depois/catalogo.png) |

A pasta [depois](registro/depois/) também contém o [inseto da praça](registro/depois/normal-vitral.png), o [peixe do poço](registro/depois/ampliada-opala.png), a [ficha de mineração](registro/depois/normal-oficio.png) e a [troca em andamento](registro/depois/normal-movendo.png). Os [cinco quadros do balcão](registro/comercio/) vêm da partida percorrida por eventos de entrada.

## Custo observado

O [ensaio pareado](registro/custo.json) usou 56 posições e todos os itens disponíveis. Alternou a interface anterior e o estojo na ordem A, B, B, A. As amostras abaixo medem o trabalho síncrono na chamada após aquecimento. A medição de mover inclui o salvamento. Os tempos variam com o dispositivo e a carga da máquina.

| Operação | Anterior, mediana / p95 | Estojo, mediana / p95 |
| --- | --- | --- |
| Abrir a mochila cheia | 53,37 / 59,69 ms | 23,56 / 32,97 ms |
| Escolher outra célula | 2,72 / 4,25 ms | 0,50 / 0,99 ms |
| Mover uma pilha e salvar | 47,03 / 55,82 ms | 11,99 / 14,00 ms |
| Abrir o baú | 27,74 / 30,98 ms | 20,55 / 26,56 ms |
| Abrir o caderno completo | 26,97 / 35,10 ms | 26,91 / 30,84 ms |
| Abrir a cozinha | 9,03 / 10,96 ms | 11,53 / 13,62 ms |
| Abrir a ferraria | 8,31 / 11,82 ms | 18,60 / 20,79 ms |

A mochila cheia passou de 249 para 150 nós na página. As chamadas de desenho do quadro completo passaram de 275 para 306. O encerramento da última rodada do estojo deixou 93 nós na cena e 0 órfãos. A quantidade de nós pertence à árvore da mochila. As chamadas de desenho incluem o mundo atrás dela.

A inspeção e a troca aproveitam os controles que já estão montados. A ferraria e a cozinha ilustradas exigem mais trabalho na abertura. O tempo de abertura de páginas cheias pode ultrapassar o intervalo de um quadro a 60 Hz. Essa medição justifica repetir o perfil no dispositivo de destino e observar a primeira abertura a frio. Ela não estabelece uma taxa de quadros para toda a campanha.

## Uso prolongado e limites

O [ensaio prolongado](registro/uso.json) rodou na campanha normal por 193 s. Completou 7 rodadas, 637 verificações e 2.086 eventos. O processo registrou 5.767 quadros desenhados e 0 falhas. Os tempos de entrada, a memória e os hashes por arquivo estão no relatório.

A geometria de tela pequena e os eventos de toque foram exercitados em janela do Windows. A observação por jogadores, o leitor de tela e a execução em aparelho físico continuam avaliações separadas. O teste de uso destas páginas cobre as transações sob condições conhecidas. Ele não determina a causa de um congelamento observado fora desse percurso.
