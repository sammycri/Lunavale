# O que uma festa oferece hoje em Lunavale

A campanha normal já permite participar de quatro festas distintas. O calendário informa o dia, o local e a hora. Na praça, porém, a mesa da Feira do Retorno quase se confunde com um móvel comum. O visitante que consulta o calendário sabe o nome da festa. Quem chega pela estrada encontra poucos sinais de que o povoado está ocupado com algo especial.

[Estudo dos locais](largos.md) · [Medições na placa de vídeo](medicoes.md) · [Enquadramentos das referências](composicao.md) · [Presença e conversas](../narrativa/encontros.md) · [10 imagens das festas](festas/quadros.json) · [Chegadas e locais](viagens/quadros.json) · [Resultados dos percursos gráficos](percursos_graficos.json)

## O percurso do visitante

Os [cinco percursos](percursos.json) passaram em 05/12/2026, em Godot 4.7.2, na cena de distribuição. O [adaptador](festas_atuais.gd) abre “Nova história” e aproveita as [rotas de campanha](../../../../tests/test_e3_exteriors.gd). Teclas, cliques e botões percorrem a interface normal. O controlador conhece a geometria, prepara os dias pelo método de dormir e posiciona o relógio perto das aberturas e dos encerramentos. A evidência diz respeito a acesso, participação e persistência. A facilidade de descoberta por uma pessoa continua sendo uma questão de design.

| Festa | O que fizemos no local | O que ficou depois | Questão de design |
| --- | --- | --- | --- |
| Feira do Retorno, primavera 7, 9h30–13h | Levamos três cestas às bancas na ordem morango, nabo, cenoura. Erramos uma entrega e recebemos uma pista. Voltamos pelo menu com a cesta ainda em mãos. | As cestas continuam expostas, o capítulo permanece e recebemos quatro sementes de nabo. A feira seguinte começa vazia. | As quatro sementes semanais que Célia manda pela manhã são iguais às quatro sementes do prêmio. Precisa ficar claro de qual ação veio cada entrega. |
| Noite das Luzes, verão 9, 17h–22h | Pegamos a vara emprestada, acendemos a luz, recolhemos cedo, lançamos no reflexo e esperamos a boia. | A fisgada rendeu 45 ouros. A segunda fisgada não repetiu o bônus. | A água e o relógio sustentam a proposta, mas às 17h23 o reflexo é discreto e a luz quase não alcança o píer. Vale marcar a superfície onde a atividade acontece. |
| Vigília do Brejo, outono 11, 16h–21h | Entramos pelo caderno. Sair do ponto durante a espera espantou o inseto. Permanecemos 1,6 s em cada uma das três marcas, recarregando após a primeira. | O caderno preservou o registro. A recompensa anunciada foi de duas ervas e 20 ouros. | A pausa tem sentido porque o inseto se esconde. À distância, as marcas são parecidas e o visitante depende dos rótulos. |
| Celebração das Raízes, inverno 13, 9h–13h30 | Tentamos plantar antes de buscar as mudas. A indicação nos levou à mesa. Plantamos nos três viveiros e repetimos a interação num deles. | Recebemos seis sementes. A missão principal não avançou. | O texto diz que as mudas seguirão para os jardins. O retorno ao lugar em outra data deveria permitir reconhecer alguma consequência. |

A navegação do calendário foi exercitada pelas quatro estações. Foram conferidos abertura, último minuto e encerramento nos anos 1, 2 e 6. As quatro atividades receberam no total 9.446 quadros simulados e 10.485 eventos de entrada, além de 216 eventos para o calendário. Cada estação dura 14 dias. O ano tem 56 dias. O calendário já comporta mais de uma festa na mesma estação, embora o catálogo original entregue apenas uma.

## Quanto custa ir a pé

No [ensaio de deslocamento](viagens.gd), cada percurso começou no caminho da casa da fazenda em (790, 546), no instante da abertura. Os deslocamentos entre mapas também passaram pelo controle normal. Medimos segundos de simulação a 60 passos por segundo. O relógio de Lunavale avança 1,35 minuto por segundo em movimento. A orientação do controle conhece o caminho e evita desvios. Um jogador pode levar mais tempo. [Medidas e regiões percorridas](viagens.json)

| Destino | Tempo de caminhada | Minutos do vale gastos | Minutos restantes da festa |
| --- | ---: | ---: | ---: |
| Mesa da Feira do Retorno | 17,10 s | 23,09 | 186,91 |
| Primeira luz do píer | 35,00 s | 47,25 | 252,75 |
| Caderno da Vigília | 36,20 s | 48,87 | 251,13 |
| Mudas junto ao poço | 15,50 s | 20,93 | 249,07 |
| Clareira de Verdelume, estudo de local | 33,28 s | 44,93 | — |
| Centro de Pedra Clara, estudo de local | 20,88 s | 28,19 | — |

A chegada à região ainda deixa entre seis e doze segundos de caminhada até as mesas. Um aviso no calendário precisa ser acompanhado de alguma pista **na entrada da região**, com nome e direção. A primeira atividade deve poder ser concluída mesmo por quem chega tarde. Ao entrar numa partida, manter o horário da vila suspenso até o visitante sair da interface. A confirmação precisa informar se ele ainda poderá passear depois de jogar.

## Datas e economia

O [levantamento de três anos](coexistencia.gd) avançou 167 noites a partir de “Nova história”. O [registro de cada data](coexistencia.json) conserva aniversários, festa vigente, clima nos três anos e ganho semanal de sementes no primeiro ano. O protagonista entrou às 7h na fazenda, com 140 ouros, cinco ervas e três ensopados. Um pacote de nabo vale oito ouros no catálogo. A cada sete dias recebe quatro sementes, mesmo sem participar de uma festa.

| Data em estudo | Clima nos anos 1, 2 e 3 | Implicação |
| --- | --- | --- |
| Primavera 4 | Chuva nos três | O correio precisará de cobertura e de uma exceção explícita à rotina de chuva dos anfitriões. |
| Primavera 12 | Chuva nos três | Um varal ao ar livre com tecido secando perderia o sentido. |
| Primavera 13 | Céu aberto, vento, céu aberto | Alternativa disponível para o varal, com oportunidade de animar os tecidos pelo vento. |
| Verão 5 | Céu aberto, vento, céu aberto | Desenhar sinais de brisa na água que também funcionem no tempo calmo. |
| Outono 5 | Vento, céu aberto, céu aberto | Garantir que o gesto das pedras sonoras permaneça legível durante a rajada. |
| Inverno 4 | Neve, céu aberto, neve | Explorar o contraste entre vapor e frio na chegada à cozinha. |

Nenhuma das datas em estudo coincide com os aniversários dos 24 moradores ou com uma das quatro festas atuais. A definição final depende das partidas de referência. As quatro festas atuais usam recibos vinculados à data absoluta. Convém preservar os recibos existentes, distinguir uma lembrança de uma compra e permitir jogar de novo sem multiplicar os prêmios.

## Paisagem antes da revisão

O [levantamento visual](paisagem.gd) registrou as sete regiões às 10h e às 21h, com a câmera normal e com o mapa inteiro enquadrado. São [28 capturas](paisagem/quadros.json) de posições preparadas, conferidas pixel a pixel após a compressão. O [ensaio inicial de desempenho](medicoes_concorrentes.json) usa renderização por software em tela virtual Linux. Outros processos de pesquisa estavam ativos. Esses números ajudam a localizar cenas caras. A comparação de antes e depois usará uma rodada dedicada nas mesmas condições.

O centro da [praça às 21h](paisagem/town-noite.webp) ainda parece iluminado pelo dia. No horário da captura, o filtro azul existente tem cerca de 10,5% de opacidade. A imagem dos postes já contém a luz clara. Não há um halo coerente no chão ou nos objetos ao lado. A [Pedra Clara](paisagem/stone-dia-mapa.webp) tem grandes trechos de fundo uniforme. O [bosque](paisagem/forest-dia-mapa.webp) e [Verdelume](paisagem/grove-dia-mapa.webp) têm árvores numerosas, mas o solo entre as copas e a estrada parece um gramado contínuo. A [fazenda](paisagem/farm-dia-mapa.webp) já tem variação de cor de fundo. Os caminhos e o acesso ao plantio precisam conservar a legibilidade se a vegetação ganhar volume.

## Critérios que levamos ao design

1. Fotografar cada festa da estrada e do ponto de interação. O elemento animado e a silhueta principal devem ser reconhecíveis sem o rótulo.
2. Encontrar os anfitriões pelo caminho e conversar com eles antes e depois da brincadeira. Conferir o caso de quem está ocupado com a história.
3. Mostrar uma consequência no lugar depois de jogar e uma lembrança consultável fora da data. Separar claramente o que foi ganho do que foi comprado.
4. Testar visita tardia, recusa, nova tentativa, mudança de área, salvamento, ano seguinte e falta de dinheiro. A campanha principal deve continuar pelo mesmo marco.
5. Revisitar cada local com o mesmo enquadramento e o clima da festa. O objeto de interesse precisa manter contraste com o fundo nas duas condições de movimento.
