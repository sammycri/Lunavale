# Stardew Valley e Lunavale · análise por sistema

A rodada usou Stardew Valley 1.6.15, Fazenda Padrão, primavera do primeiro ano, partindo de uma partida nova e chegando ao save da manhã do dia 10. A campanha de Lunavale foi observada na cena de distribuição `release.tscn` da `0.8.0-beta.1`, com percursos dirigidos para reproduzir situações específicas. As implicações para produção usam os estágios e cartões existentes da E7. [Diário dos dez dias](rodada-10-dias.md) · [Percurso e medições de Lunavale](medicoes-lunavale.json) · [Guia de implementação](guia-melhorias-lunavale.md) · [Backlog](../../21_backlog_producao.md)

| Procura | Seção |
| --- | --- |
| Ver horários, entradas, fechamento e dias gravados | [Leitura da evidência](#leitura-da-evidência) |
| Rever a abertura, os pedidos e a primeira colheita | [Aprendizado e progressão inicial](#aprendizado-e-progressão-inicial) |
| Trabalhar mapa, colisão, fachadas e ambiente | [Navegação](#navegação-e-leitura-do-mapa) · [Ambientação](#ambientação-por-lugar) |
| Rever diálogos, lojas, interface e dinheiro | [Moradores](#moradores-rotina-e-função) · [Comércio](#menus-comércio-e-inventário) |
| Trabalhar árvores, pesca, mina e espada | [Natureza](#árvores-fauna-e-pesca) · [Mina](#mineração-e-leitura-da-aurora) · [Combate](#combate-e-física-dos-inimigos) |
| Escolher o próximo trabalho e executar o reteste | [Prioridade e critérios](#prioridades-e-critérios-em-lunavale) · [Roteiro de implementação](guia-melhorias-lunavale.md#ordem-de-execução) |

## Leitura da evidência

A bancada Linux reproduziu os comandos normais do jogo. O SMAPI registrou o início e o fim de lotes de movimento, ação ou espera com mapa, hora, posição, vida, energia e item selecionado. Capturas registraram o que aparece na tela. Em combate, o recibo do personagem sustenta afirmações sobre vida, energia e movimento próprio. Reação, deslocamento e morte do inimigo foram verificados nas imagens.

Dos recibos preservados da sessão Linux, **125 sequências distintas** somam **32.498 atualizações processadas**. São 78 com término normal, 29 interrompidas por mudança de menu e 18 por travessia de mapa. A amostra inclui espera neutra, caminhada e ações. Os IDs saltam porque o operador guardou parte dos recibos. As atualizações não equivalem a apertos de tecla, tempo de jogo ou duração de exploração. [Índice dos 125 recibos](indice-recibos-stardew.csv)

| Dia inicial do lote | Recibos distintos preservados | Principal atividade do dia |
| --- | ---: | --- |
| 1 | 13 | Presente inicial, ferramentas, primeira lavoura, rota da vila e loja de Pierre |
| 2 | 3 | Praia, apresentação de Willy e vara |
| 3 | 2 | Chuva, coleta e armazém fechado |
| 4 | 2 | Rega e inspeção do crescimento |
| 5 | 15 | Colheita, entrada na mina, primeira descida, fuga e regresso |
| 6 | 16 | Segunda incursão, geodo, cobre, gravações de combate e abate |
| 7 | 40 | Visita de Clint, floresta, rancho, mercadora, Jas e volta por outra saída |
| 8 | 22 | Ferraria, bigorna, museu e recompensa |
| 9 | 12 | Queda de árvore, coleta e apresentação do Centro Comunitário |
| 10 | — | Abertura da manhã gravada depois do último pernoite |

O marcador `map_changed` indica que o adaptador detectou uma troca durante o lote. Algumas travessias terminaram após o último comando ou foram feitas pela interface e só ficaram confirmadas no quadro seguinte. O recibo do dia 7 nomeado como soleira ainda termina em `Forest`. A imagem seguinte confirma a chegada à Fazenda. Na aproximação à mina do dia 5, o último lote da ponte ainda termina em `Mountain`. A cena de Marlon e o saguão documentam a entrada. [Aproximação da Fazenda](wsl-d7-floresta-fazenda-soleira.json) · [Chegada à Fazenda](capturas-rodada/wsl-d7-fazenda-sul-chegada.png) · [Aproximação da mina](stardew-entrada-mina.json) · [Marlon](capturas-rodada/wsl-d5-marlon.png)

Na caminhada, o operador usou a carta em jogo, um roteiro conhecido e, em alguns trechos, coordenadas de passagem lidas nos mapas da instalação. A execução comprova a travessia por caminhada. Uma pessoa sem roteiro ainda precisa testar a descoberta de locais em Lunavale. A janela de 960 × 540 recortou alguns textos e controles de Stardew, sobretudo em telas comerciais ou narrativas. Os testes Linux rodaram com áudio silenciado.

O arquivo nativo `Ensaio_455324530` registrou o dia 10, primavera, ano 1 e Fazenda Ensaio. Seu SHA-256 é `c81aa1bf04c24c22bd8b1637c193186dfd6afe020889a4063a15294a374823ce`. A imagem do mesmo período confirma 815 ouros. Os 35 arquivos de saves pessoais ficaram idênticos na conferência por SHA-256. [Metadados](wsl-d10-save-metadados.json) · [Manhã do dia 10](capturas-rodada/wsl-d10-manha-save.png)

## Aprendizado e progressão inicial

### A primeira ação faz parte da história

1. **A carta do avô pede uma ação na cena.** O prólogo levou Luna ao escritório, onde o envelope na gaveta foi aberto pelo jogador. O clique marcou a passagem da vida anterior para a mudança de fazenda. Robin aparece na recepção e situa o local antes da primeira manhã. [Primeira sessão](README.md#stardew-valley)
2. **O presente tem corpo, autoria e resultado.** No quarto, um clique direito perto da caixa abriu a embalagem, entregou 15 sementes, mostrou o aviso de entrada no Diário e abriu o bilhete de Lewis. Um jogador pode ver o que recebeu e quem deixou o pacote. [Caixa e bilhete](capturas-rodada/02-d1-presente-sementes.jpg)
3. **O ambiente muda a próxima pergunta.** Depois da soleira, a câmera já apresenta degraus, correio e caixa de vendas. Na rodada Windows, as dicas de ferramenta e menu ainda apareciam às 07h40 e desapareceram antes do primeiro cultivo, depois de uma tentativa de seleção de ferramenta. O ensaio não isolou o comando que as dispensou. [Primeira saída](capturas-rodada/03-d1-primeira-saida.jpg)
4. **O Diário aparece no ponto de necessidade.** Na primeira manhã, o ícone de exclamação abriu a lista e permitiu ler o objetivo de cultivar. Na retomada Linux, abrir a mochila interrompeu o lote assim que o menu apareceu. A pausa da interface também permitiu consultar a rota sem gastar o tempo da fazenda. [Diário](capturas-rodada/wsl-d1-diario.png) · [Objetivo de cultivo](capturas-rodada/wsl-d1-missao-cultivo.png) · [Mochila](capturas-rodada/wsl-d1-0620-bolsa.png)

**Em Lunavale**, a campanha inicia na Casa do Recomeço, leva à enxada do baú e vincula as sementes e o regador ao aceite com Célia. Na sessão comparativa, entrar em casa já mudou o objetivo para ligar o computador, mas a dica ainda mandava entrar. Clicar no equipamento de longe também deixou a próxima ação ambígua. O ajuste deve trocar a dica ao cruzar a soleira e usar uma reação própria do computador como confirmação de aproximação e descoberta. Verificar na mesma Nova história a ida até a lembrança, a leitura do item no baú e o aceite separado com Célia. [Comparativo jogado](README.md#lunavale) · [BL-075](../../21_backlog_producao.md#bl-075-guiar-a-primeira-interação-na-casa-do-recomeço)

### O avanço mostra a origem e o próximo destino

| Gatilho praticado | Resposta imediata | Desdobramento observado |
| --- | --- | --- |
| Ler a carta de Willy na manhã do dia 2 | O texto convida a ir à praia | A chegada pela ponte inicia uma cena no cais, entrega a vara de bambu e permite testar o lançamento |
| Colher a primeira chirívia no dia 5 | A cultura sai do solo e a missão fica marcada como concluída | A recompensa de 100 ouros é resgatada pelo jogador no Diário |
| Ler a correspondência do dia 5 | A carta indica que o deslizamento junto ao lago foi removido | Na entrada da mina, Marlon aparece e entrega a espada inicial |
| Encontrar cobre numa incursão | O minério entra no percurso rural | No dia seguinte, Clint aborda Luna à porta de casa, relaciona a visita à mineração e apresenta a receita de fundição |
| Quebrar a primeira rocha que rendeu geodo | Uma dica aponta a ferraria | O processamento na bigorna devolve um mineral, cujo texto indica Gunther |
| Entregar Jamborite a Gunther | O mineral ocupa uma casa escolhida e sai da Mochila | O Diário reconhece a conclusão e oferece o resgate de 250 ouros |
| Entrar na vila pelo ponto no dia 9, cerca de 09h20 | Lewis apresenta o Centro Comunitário em uma cena contextual | O Diário registra uma investigação ligada ao lugar que acabou de ser apresentado |

O prêmio da colheita e o do museu foram clicados. A presença do cartão concluído antes do resgate faz diferença para a interpretação. Em Lunavale, os pedidos de morador preservam a volta ao solicitante. A colheita dos três nabos deve anunciar a entrega que ainda falta. Depois de Célia responder, preservar no histórico o que foi entregue, o valor pago e o próximo destino. No percurso dirigido, o saldo passou de 180 para 220 após o relato. [Prêmio da colheita](capturas-rodada/wsl-d5-cultivo-premio-100.png) · [Prêmio do museu](capturas-rodada/wsl-d8-museu-250g-depois.png) · [BL-020.01](../../21_backlog_producao.md#bl-02001-tornar-aceitação-entrega-e-recompensa-das-missões-explícitas)

No percurso dia 6 → dia 8, a dica do item ajudou a ligar duas instalações distintas. A primeira referência apareceu junto ao geodo, a próxima no mineral final, e a coleção tornou a entrega espacial. O paralelo em Lunavale é testar se o cobre, a conversa com Bento e o reparo no poço se entendem como uma sequência. Esperar que o próximo lugar apareça junto à ação que o desbloqueia e que o reparo seja visível para quem passa pela praça. [Geodo](capturas-rodada/wsl-d6-geodo.png) · [Jamborite na coleção](capturas-rodada/wsl-d8-museu-jamborite-exposto.png) · [BL-029](../../21_backlog_producao.md#bl-029-dar-variedade-e-consequência-às-missões-secundárias)

### Cultivo e custo da ação

| Estado praticado | Sinal na referência | Dados e consequência |
| --- | --- | --- |
| Chão cru | Textura contínua e objetos espalhados pela faixa de trabalho | A ferramenta precisa tratar o alvo como parte do chão, mesmo junto de outros objetos |
| Chão arado | Limite da célula e textura do preparo mudam | Em uma sequência Linux que usou a enxada, a energia passou de 270 para 268 e depois para 266. São dois gastos observados, com outras pressões no mesmo lote |
| Semente no solo | Semente visível na mesma célula | Uma semeadura válida reduziu a pilha de 15 para 14. Durante a tentativa instrumentada, a seleção e a pressão com a semente não gastaram energia |
| Solo regado | Jato e solo de tom mais escuro | Com o regador equipado, a energia passou de 266 para 264 naquele lote. A imagem isola o escurecimento no alvo |
| Crescimento | Folhagem aparece antes da colheita | Dia 4 registrou a planta com outra silhueta. Dia 5 confirmou a cultura madura e sua coleta |
| Preservação | Sono na cama abre confirmação e grava a manhã seguinte | Regas e cultivo persistiram até a colheita. A chirívia depois virou alimento na mina e recuperou vida |

[Solo arado](capturas-rodada/04-d1-solo-arado.jpg) · [Semente](capturas-rodada/05-d1-semeado.jpg) · [Regado](capturas-rodada/06-d1-regado.jpg) · [Recibo da enxada](recibos-adicionais/wsl-d1-cultivo.json) · [Recibo do plantio e rega](recibos-adicionais/wsl-d1-plantar-regar.json) · [Planta no dia 4](capturas-rodada/wsl-d4-planta.png)

O problema reproduzido em Lunavale é um descompasso entre informação e efeito, em três casos concretos:

| Caso em Lunavale | Sinal observado | Reteste |
| --- | --- | --- |
| Grama crua cultivável na célula `(13,19)` | Aparece ação de plantar. A tentativa é recusada e conserva as oito sementes | Antes do gesto, a mesma célula deve mostrar a necessidade de arar. A recusa conserva sementes, energia e terra |
| Ponteiro longe em `(13,16)`, vizinha em `(13,19)` | A enxada operou na célula vizinha prevista pelo contrato direcional | Confirmar que a prévia mostra a célula vizinha, que só ela muda e que o gesto alcança o mesmo alvo com teclado, controle, toque ou mouse |
| Pátio protegido `(25,14)` | A recusa orienta procurar um canteiro, embora existam outras áreas livres cultiváveis | A mensagem deve identificar o pátio protegido e manter clara a possibilidade de plantar em terra livre |
| Nabo seco e regado | A régua de interação permaneceu igual depois da rega no ensaio | A crosta, a silhueta e a indicação contextual devem preservar a leitura com o cursor afastado e sob o clima |

A amostra de Stardew mostra o resultado da ação válida. A janela de alcance e o gesto fora da célula vêm da reprodução controlada de Lunavale. A mudança proposta em BL-073 liga a indicação ao alvo escolhido pela mesma regra do efeito. A composição de BL-078 pode então mostrar áreas úteis sem apresentar o canteiro decorativo como fronteira do cultivo. [Medições de Lunavale](medicoes-lunavale.json) · [BL-073](../../21_backlog_producao.md#bl-073-alinhar-a-indicação-e-o-efeito-do-cultivo) · [BL-078](../../21_backlog_producao.md#bl-078-ligar-a-casa-à-caixa-de-vendas-e-à-terra-livre)

## Navegação e leitura do mapa

### Percursos com mudança de cenário

| Percurso | O que orientou antes da passagem | O que confirmou a passagem |
| --- | --- | --- |
| Casa → Fazenda | Abertura no contorno do cômodo, piso de madeira e alpendre alinhado à escada | Luna apareceu diante da porta, no alpendre, depois de atravessar a abertura interna |
| Fazenda → Ponto → Vila | A faixa de terra percorre a frente da fazenda, perto do correio e da caixa de vendas. Fora dela, cerca e vegetação estabilizam o caminho | O recibo 10 terminou no Ponto, e o 11 saiu do Ponto às 08h e chegou à Vila às 08h10 |
| Vila → Ponto → Fazenda | O corredor que havia conduzido ao comércio foi percorrido no sentido inverso | Os recibos 19–20 terminam no Ponto e na Fazenda, às 10h e 10h10 |
| Vila → Praia | A ponte ao sul cria um corredor definido e troca piso e margem de água | O recibo 42 termina na Praia às 09h40 e a cena de Willy começa no cais |
| Fazenda → Bosques → Montanha | A subida da Fazenda encontra trilha estreita entre copas. Na Montanha, o lago força descer e procurar a ponte | O recibo 111 termina nos Bosques às 09h50 e o 114 na Montanha às 10h40. A captura seguinte mostra a chegada à mina perto das 15h |
| Vila → Floresta → Fazenda | A entrada leste da floresta retoma a trilha com placa, cerca e raízes. Na volta, uma trilha ao norte abriu o acesso sul da Fazenda | A imagem de chegada confirma a mudança de cenário e o HUD deslocado para cima. O entulho em seguida obriga a contornar o lago e as pedras |
| Praça → Ferraria → Museu | A ponte da vila e a fachada do ferreiro distinguem margem e oficina. Livro e lupa indicam a função do museu | Vimos a porta da ferraria antes de abrir, reentramos às 09h e depois atravessamos a soleira do museu |

[Travessia Ponto–Vila](stardew-passagem-ponto-vila.json) · [Recibo da Praia](recibos-adicionais/wsl-d2-chegada-praia.json) · [Bosques](recibos-adicionais/wsl-d5-trilha-norte.json) · [Montanha](recibos-adicionais/wsl-d5-backwoods-montanha.json) · [Volta pela Floresta](capturas-rodada/wsl-d7-fazenda-sul-chegada.png) · [Ponte leste](capturas-rodada/wsl-d8-ponte-leste-cena.png)

O mapa acessível no primeiro dia distingue fazenda, parada de ônibus e núcleo urbano por formas próprias e caminhos visíveis. A saída do jogo é comunicada pela estrada e pela mudança de piso no destino. Uma margem ocupada por cerca e relevo reduz saídas aparentes. As transições de fronteira funcionam por caminhada. Casas e lojas dependem da interação com a porta. Uma escada de saída da mina oferece confirmação porque pode desfazer a descida recente. [Mapa](capturas-rodada/wsl-d1-mapa-padrao.png) · [Ponto](capturas-rodada/wsl-d1-ponto.png) · [Entrada da vila](capturas-rodada/wsl-d1-entrada-vila.png) · [Escolha de retorno](capturas-rodada/wsl-d5-opcao-de-saida.png)

No retorno pela floresta, a barra de atalhos apareceu no alto quando a personagem surgiu perto do rodapé. É uma resposta concreta a um problema de oclusão de interface. Em Lunavale, BL-060 já validou travessias e cantos em quatro formatos. O próximo teste pode colocar o jogador junto ao rodapé durante uma interação importante e observar se a barra atrapalha ação ou leitura antes de propor outra posição. [Retorno observado](capturas-rodada/wsl-d7-fazenda-sul-chegada.png) · [Reteste das bordas de Lunavale](../e7_viewport_edges/README.md)

### A carta precisa caber e corresponder ao lugar

Na reprodução de Lunavale a 960 × 540, o painel da ficha acabava em Y=505. Depois de selecionar Lunavale, o último destino chegou a Y=548 e o rodapé a Y=614. O problema é a perda de acesso aos destinos do sul e aos controles. O critério é demonstrar a mesma lista completa a 960 × 540 e 640 × 360 lógicos, com descrição longa, texto ampliado, toque e controles. A rolagem pertence ao trecho variável da ficha. Os comandos de navegação precisam continuar alcançáveis no fim do texto.

Em um segundo plano está a correspondência entre carta e cenário. Na passagem jogada pelo Ponto de Ônibus, o ícone e a função do lugar caminham juntos. No mapa de Lunavale, o poço de Pedra Clara já aparece como um círculo pequeno junto ao desenho de uma casa. Na revisão artística, pedir ao jogador para localizar o poço a partir da carta e indicar o caminho de volta depois de atravessar a praça de dia e ao anoitecer. O contorno octogonal do poço é uma possibilidade se a relação se mostrar difícil de ler. [Corte da ficha](README.md#lunavale) · [Mapa de Pedra Clara](../e3_bl023_praca01/08_mapa.png) · [BL-076](../../21_backlog_producao.md#bl-076-conter-as-fichas-dos-destinos-no-mapa-do-vale)

## Ambientação por lugar

### Exteriores e transições

| Lugar observado | Composição da cena | Aplicação original a verificar em Lunavale |
| --- | --- | --- |
| Casa e Fazenda | Porta, alpendre e degraus compartilham eixo. A faixa limpa de terra molda o gramado e alcança o correio e a caixa. Pedras, ramos e folhas ficam mais densos fora do trajeto imediato. | Na Fazenda do Recomeço, conservar a escala e aplicar margens menores e agrupamentos por uso. A estrada deve ligar serviços e solo livre sem um tapete de elementos iguais ao longo de toda a borda. |
| Ponto e Vila | Terra gasta, cerca e vegetação acompanham a aproximação. Na vila, a calçada se torna uma superfície contínua para serviços. A diferença de material marca a mudança de função antes de ler a placa. | Testar o corredor de chegada a Pedra Clara e o poço como ponto de reconhecimento. A sinalização já existente pode reforçar uma transição que o material e o desenho do chão já sugerem. |
| Floresta | Na chegada leste, trilha, cerca, toco, raízes, vegetação rasteira e flores aparecem em grupos. O recorte do caminho muda em escala menor que sua largura. O trecho continua legível quando a copa se torna translúcida. | Usar a figueira e a bifurcação do Bosque como referência próxima. Costurar a margem da trilha até as raízes, separar corredores de clareiras e conservar zonas abertas onde existe passagem. |
| Praia e peixaria | Madeira, postes, apoios, sombra e itens de pesca ligam fachada, píer e água. A borda das tábuas é legível junto à linha e à boia. | No Remanso, testar três faixas de solo com função visível e apoios que encontrem o terreno. Conferir onde a boia aparece às duas margens, em tempo claro e com os efeitos de clima ligados. |
| Ponte e acesso à mina | A ponte estreita resolve a travessia do lago e a trilha seguinte sobe para uma entrada escurecida. Na chegada interna, a escada encosta à parede com espessura e uma luminária ajuda a memorizá-la no piso 1. | Usar a gramática própria da Aurora. Dar profundidade à parede e usar a luz como referência de retorno, conservando passagem, minério e leitura de combate. |
| Fazenda ao anoitecer e sob chuva | Em duas passagens pela mesma fachada, escuridão e banho frio mudaram o lugar sem ocultar soleira e caixa. A luz da janela, a chuva inclinada e os respingos têm funções diferentes. | Comparar o mesmo enquadramento e trajeto sob seco, chuva, vento e neve. Verificar se cada condição altera materiais e vegetação sem encobrir a peça que o jogador precisa localizar. |

[Fazenda seca](capturas-rodada/03-d1-primeira-saida.jpg) · [Anoitecer](capturas-rodada/07-d1-fazenda-anoitecer.jpg) · [Chuva](capturas-rodada/wsl-d3-chuva-fazenda.png) · [Floresta](capturas-rodada/wsl-d7-forest-paisagem.png) · [Figueira de Lunavale](../e7_revisao_2511/bosque-figueira.png) · [Cais](capturas-rodada/wsl-d2-vara-boia.png) · [Remanso](../e7_revisao_2511/vento-brejo-2.png)

Na comparação do Bosque, a figueira de Lunavale já é um marco grande e reconhecível. O ponto a trabalhar é o entorno. O caminho forma degraus longos ao redor das faixas de grama, com miudezas de densidade semelhante em espaços de funções diferentes. Na referência jogada, marcas pequenas e grupos de vegetação fazem a transição próxima à trilha. A proposta é editar a margem e a distribuição de poucos trechos, com a mesma grade lógica e a figueira como centro visual. A comparação de imagens não demonstra sozinha que a rota foi descoberta sem placas.

A revisão do Remanso deve testar a vista a partir do caminho e da água, com a linha da vara e a boia sobre o fundo real. Evitar uma faixa homogênea de sombra ou espuma no ponto onde a boia precisa se distinguir. Em Lunavale, chuva, neve e vento já têm cenas e registradores específicos. Os ajustes de contraste e contorno têm reteste no clima que já existe. [Evidências de clima e circulação](../e7_revisao_2511/README.md)

### Interiores com função e escala

**Rancho de Marnie.** O piso de madeira e o balcão alinhado à entrada conduzem à área de atendimento. Feno, arranjos e objetos de balcão tornam o contexto rural visível antes de abrir as opções. A primeira vista é de um negócio em funcionamento, com serviços diferentes ligados ao mesmo posto. [Entrada e interior](capturas-rodada/wsl-d7-rancho-interior.png)

**Ferraria.** A soleira leva a uma faixa de circulação. Madeira marca a sala e a área de trabalho tem piso e materiais distintos, com minério e local de atendimento próximos. Abrir o geodo nessa instalação mostra a ação sobre a bigorna. O serviço usa um gesto que reforça o lugar. [Fachada](capturas-rodada/wsl-d8-ferraria-fachada.png) · [Interior](capturas-rodada/wsl-d8-ferraria-aberta-interior.png) · [Bigorna](capturas-rodada/wsl-d8-geodo-martelo.png)

**Museu.** Livro e lupa anunciam a função no exterior. No interior, a coleção ocupa casas visíveis e a doação preenche uma célula escolhida. Isso dá continuidade entre fachada, instrumento do serviço, ação e efeito persistente. [Fachada](capturas-rodada/wsl-d8-museu-fachada.png) · [Exposição](capturas-rodada/wsl-d8-museu-jamborite-exposto.png)

**Centro Comunitário.** A deterioração aparece no piso com tábuas interrompidas, manchas de terra e vegetação dentro. As fontes de luz sobre a madeira ajudam a ler as superfícies. A sala apresenta o problema da missão antes de o Diário formalizar a investigação. [Sala](capturas-rodada/wsl-d9-centro-cena-sala.png) · [Objetivo](capturas-rodada/wsl-d9-centro-objetivo-contexto.png)

**Casa da fazenda ao anoitecer.** A janela, a cama e a lareira continuam localizáveis embora a cor ambiente mude. O corredor do quarto ainda leva à porta. A transição entre exterior e interior evita um salto para uma sala visualmente diurna quando o relógio registra noite. [Interior à noite](capturas-rodada/08-d1-interior-noite.jpg)

Em Lunavale, os interiores de Ema e Amélia já têm conjuntos de móveis próprios. Nas capturas, as duas plantas ainda se leem de maneira parecida. Cama à esquerda, miolo de circulação e mobília de ofício distribuída em peças à direita. A casa de Iara e Nara faz outra composição com quartos e sala comum. Na revisão, começar pelos agrupamentos que revelam o morador na entrada. Ajustar a posição e a relação das peças de uso, manter as bases sólidas e passagem livre e conferir a luz da janela de manhã e à noite na mesma posição. As imagens de Amélia e Ema mostram céu claro depois das 20h. Falta a captura pareada para avaliar a mudança de luz no tempo. [Amélia](../e7_bl065_066_casas/amelia-interior.png) · [Ema](../e7_bl065_066_casas/ema-interior.png) · [Iara e Nara](../e7_bl065_066_casas/irmas-interior.png) · [Proporções e percursos](../e7_bl065_066_casas/README.md)

Para o parecer de BL-022.04, usar quadros do momento de entrar e alguns passos adiante. Conferir se a função do ambiente é reconhecível antes de ler o HUD, se o personagem cabe na aproximação da porta e se é possível cruzar o cômodo até o posto do morador. Quadros de residência, comércio e oficina ajudam a separar defeitos de planta, de escala e de iluminação. [BL-022.04](../../21_backlog_producao.md#bl-02204-registrar-o-aceite-artístico-da-fatia)

## Moradores, rotina e função

| Pessoa ou serviço | Encontro confirmado | O que o contexto mudou |
| --- | --- | --- |
| Robin, chegada | Recebeu a personagem no prólogo da Fazenda | Apresentou local e situação no início. Visita ao balcão da carpintaria ficou pendente |
| Pierre, vila | Atendimento na primeira manhã e porta fechada às 16h40 de quarta | A porta informa restrição do dia. No dia 1, agir diante do caixa abriu o estoque |
| Willy, praia | Carta, cena do cais, entrega da vara e peixaria às 11h20 | A pessoa aparece primeiro como quem introduz pesca e depois no posto de serviço. Uma oferta acima do saldo continua consultável |
| Marlon, mina | Cena no saguão entregou a espada após a subida pela Montanha | O equipamento surge ao ingressar no lugar que pede combate |
| Clint, Fazenda e ferraria | Visitou a soleira depois do cobre. Na ferraria, apareceu no balcão após a abertura | A visita interpreta um fato da partida. O atendimento separa comércio, melhoria e geodo |
| Marnie, rancho | Atendimento no caixa no dia 7 | Abriu escolhas de suprimentos e animais no lugar onde o cenário já indica a atividade |
| Mercadora, Floresta | Carroça junto à trilha no domingo | Um serviço aparece como parte temporária do cenário, com estoque e acesso pela janela do carro |
| Jas, Floresta | Vista em deslocamento às 11h40 e reencontrada junto à árvore rosa perto das 13h | A fala de contagem e o retrato aparecem durante uma atividade local, sem menu comercial |
| Gunther, museu | Apresentação da coleção, balcão e doação | A presença organiza um serviço no interior e a doação coloca o objeto no espaço |
| Lewis, Centro Comunitário | Apresentação externa e interna no dia 9 | A missão apareceu ligada a uma cena e a um local já vistos |

O exemplo de Jas permite falar sobre um encontro e uma mudança de posição observados. Uma rodada só não mostra a agenda semanal completa. O percurso de Clint estabelece o par mais forte entre postura em história e posto de trabalho. Em Lunavale, repetir essa observação com Célia e Bento em dois horários. Conferir se fala, postura e opções mudam com o local e se o jogador distingue conversar, aceitar pedido e negociar. Conferir também a ausência no balcão em hora realmente testada. [Jas](capturas-rodada/wsl-d7-jas-fala-completa.png) · [Clint à soleira](capturas-rodada/wsl-d7-clint-cobre-segunda-fala.png) · [Clint no serviço](capturas-rodada/wsl-d8-ferreiro-servicos.png) · [BL-026](../../21_backlog_producao.md#bl-026-expandir-o-ciclo-de-vida-para-o-elenco-completo)

A visita de Clint não precisa virar um novo sistema de entrega em Lunavale. O achado é a clareza da causa. Vale testá-la em um gatilho que o jogo já tem. Quando um marco de história libera uma fala ou interação, a primeira linha ou o espaço deve dar o contexto que antes faltava. O personagem pode contar o que soube ou viu, e o Diário pode então registrar de onde veio o próximo objetivo. [Receita apresentada](capturas-rodada/wsl-d7-clint-receita-toast.png) · [BL-067](../../21_backlog_producao.md#bl-067-contextualizar-revelações-e-interações-pela-história)

## Menus, comércio e inventário

### A interface responde de maneira diferente a cada condição

| Situação jogada | Resposta do jogo | Dado que a resposta disponibilizou |
| --- | --- | --- |
| Compra válida em Pierre | A semente foi ao cursor e, após posicionar, entrou na pilha | Preço, quantidade e saldo. A pilha passou de 15 a 16 e o saldo de 500 a 480 |
| Venda válida em Pierre | Clique direito na pilha vendeu uma unidade na própria janela | Quantidade 16 → 15 e saldo 480 → 490. Não foi preciso voltar ao cenário para outra operação |
| Preço acima do saldo em Willy | A oferta do defumador ficou esmaecida e ainda mostrou a descrição | Preço 10.000 diante de 490 disponíveis. A tentativa deixa o saldo estável |
| Porta fechada por dia em Pierre | A mensagem identifica quarta-feira | O bloqueio continua legível às 16h40, em horário que seria comercial em outro dia |
| Porta fechada por horário em Clint | A porta mostrava 09h–16h às 08h10 | Foi possível voltar no mesmo dia e entrar às 09h |
| Requisito de infraestrutura em Marnie | Silhuetas e descrição dizem o que precisa ser construído | Permite ver a condição de compra antes de ter animais |
| Requisito de recursos em Clint | Picareta de cobre indisponível com descrição | Saldo sozinho é insuficiente. Mostra 2.000 ouros e cinco barras de cobre |
| Serviço de geodo em Clint | Escolha do geodo e animação na bigorna | Custa 25, consome o geodo, entrega Jamborite e apresenta o elo para o museu |
| Doação em Gunther | Item é colocado numa casa da exposição, sai da mochila e atualiza o Diário | Permite distinguir aceitar o serviço, entregar e resgatar sua recompensa de 250 |
| Coleta numa mochila cheia | Parte da madeira entra em uma pilha compatível, outro item fica no chão e há aviso | O jogador vê que existe ganho e que há itens pendentes mesmo sem acrescentar outro slot |

[Compra e cursor](capturas-rodada/wsl-d1-pierre-compra.png) · [Pilha](capturas-rodada/wsl-d1-pierre-pilha.png) · [Venda](capturas-rodada/wsl-d1-pierre-venda.png) · [Oferta de Willy](capturas-rodada/wsl-d2-willy-saldo-insuficiente.png) · [Quarta-feira](capturas-rodada/wsl-d3-pierre-quarta.png) · [Porta da ferraria](capturas-rodada/wsl-d8-ferraria-fechada-cena.png) · [Requisito do rancho](capturas-rodada/wsl-d7-rancho-requisito.png)

### Saldo, informação e navegação em Lunavale

O extrato observado da referência fecha sem precisar supor venda de minérios, compra de comida ou saque do lodo. A partida começou com 500. A transação de Pierre fez 500 → 480 → 490. O prêmio da colheita levou a 590, o geodo baixou a 565 e o Museu elevou a 815. A manhã do dia 10 mostra 815. [Manhã do dia 10](capturas-rodada/wsl-d10-manha-save.png)

No ensaio de Lunavale, Nilo ofereceu comércio separado da conversa. Compramos quatro sementes por 48, passando de 140 para 92. Outra compra deixou 44 ouros e oito sementes. A oferta de 48 ficou desabilitada sem novo motivo textual ao clicar. Em «Vender produtos», a Mochila abriu na Caixa de venda, e a venda de uma semente levou 44 → 52 e oito → sete. Fechar com Esc voltou ao cenário. A operação funcionou e foi persistida. O ponto de revisão é a continuidade para quem quer negociar de novo e a leitura do motivo da recusa. [Ensaio da loja de Nilo](comercio-lunavale.json)

Três verificações podem ser feitas na rodada econômica já prevista. Alguém chega cedo e recebe instrução de horário. Alguém tenta comprar sem saldo ou sem requisito e identifica o motivo. Alguém vende apenas uma unidade e consegue voltar ao balcão ou sair, com saldo e seleção compreensíveis. Testar primeiro por teclado e controle. Repetir com toque em resolução pequena e texto ampliado. [BL-045.01](../../21_backlog_producao.md#bl-04501-observar-caminhos-econômicos-com-jogadores)

O recorte da janela de Stardew é um achado de sua configuração de teste. Menu de loja, inventário, Diário e relógio foram usados, com descrições parcialmente recortadas em alguns momentos. Em Lunavale, a prova a 640 × 360 e o foco das ações continuam critérios próprios. O primeiro teste em janela de Lunavale já confirmou arrastar cinco ervas ao atalho e que clicar no próximo slot vazio deixa o HUD silencioso. [Percurso em janela](README.md#lunavale) · [BL-069](../../21_backlog_producao.md#bl-069-unificar-a-organização-da-mochila)

## Árvores, fauna e pesca

### Corte, queda e coleta

O corte do dia 9 foi feito com o machado básico a partir da face acessível do tronco. Os golpes provocaram balanço antes da queda. O quadro 030 do trecho de 60 quadros mostra a árvore ainda sustentada no início da queda. No 039, a copa está inclinada e a base passa a ter leitura própria. Depois há um toco distinto, partículas e recursos no chão. A aproximação levou a pilha de madeira de seis a doze. A mensagem de Mochila cheia coexistiu com pelo menos outro item pendente no solo. [Início da queda](capturas-rodada/wsl-d9-arvore-inicio-queda.png) · [Copa em movimento](capturas-rodada/wsl-d9-arvore-copa-caindo.png) · [Toco](capturas-rodada/wsl-d9-arvore-toco-chao.png) · [Madeira](capturas-rodada/wsl-d9-arvore-madeira-distante.png) · [Tempos da sequência](arvore-d9-tempos.csv)

| Momento | Pergunta visual para a revisão |
| --- | --- |
| Antes do primeiro golpe | Pela relação entre pés, tronco e ferramenta, é possível saber qual árvore vai receber o golpe? |
| Depois de um golpe válido | O movimento aparece no tronco e na copa, com uma reação curta que não confunde a árvore com o chão? |
| Durante a queda | A base se mantém na célula e a copa segue um arco legível, inclusive perto de outra árvore? |
| Depois do impacto | Toco, madeira e semente se distinguem e a coleta aparece quando se chega ao item? |
| Mochila parcialmente livre | Item empilhável e item sem espaço recebem retornos independentes? O que sobra continua visível? |

Lunavale já tem prova técnica do corte em quatro vistas, queda, lascas, saque, toco e retomada por Save5. A captura da referência acrescenta um caso visual de capacidade parcial. No reteste integrado, vale usar uma pilha de madeira com espaço e reservar os demais slots, verificar o que entra e o que permanece no chão, depois sair e retornar. Manter a arte e a duração próprias do machado e das árvores de Lunavale. A rodada de Stardew não testou plantio de árvore nem a persistência de um save gravado durante a queda. [Árvores e Save5 em Lunavale](../e7_woodland/README.md) · [BL-062](../../21_backlog_producao.md#bl-062-cortar-e-plantar-árvores-na-fazenda)

### Copa, fluxo e animais

No dia 7, Luna percorreu a faixa atrás de uma copa que ficou translúcida. A imagem mostra o personagem legível sob folhas, enquanto o volume do tronco conserva a leitura do objeto. No mesmo circuito, apareceram dois pássaros próximos à trilha. Na aproximação seguinte já não estavam no ponto inicial. O intervalo ficou sem gravação contínua. O encontro confirma presença e distribuição na cena. Frequência, gatilho, trajetória e reação específica permanecem indeterminados.

As provas atuais de Lunavale medem oportunidade por habitat, horário e clima e rastreiam o esquilo da base do tronco à copa e ao retorno. Essa evidência cobre a execução audiovisual do trajeto melhor que uma imagem isolada. O parecer artístico pode aproximar o jogador pelo lado e por trás de uma árvore, verificar se pés, base sólida e recorte das folhas dão a impressão de profundidade e observar o animal apenas quando houver encontro real. [Copa na Floresta](capturas-rodada/wsl-d7-floresta-copa-transparente.png) · [Captura com fauna em Lunavale](../e7_woodland/fauna/bosque-pata-no-tronco.png) · [BL-063](../../21_backlog_producao.md#bl-063-animar-fauna-selvagem-nos-habitats)

### Pesca e leitura do alvo

A vara foi recebida após a visita ao cais. O agente escolheu a posição na extremidade das tábuas, lançou segurando o comando de ferramenta e viu respingo, linha e boia na água. O recolhimento terminou sem peixe. O conjunto dá base para comparar a posição da mão, a origem da linha, a boia e o contraste do respingo. Captura, fisgada e minijogo ainda precisam de outra partida.

Lunavale pretende usar um gesto de fisgada próprio. Aplicar a comparação ao enquadramento e à leitura do estado que antecede a fisgada. Testar água clara, chuva e vegetação próxima à margem. O jogador deve distinguir o primeiro respingo, a espera e o sinal de recolher usando a boia e o efeito na água. A passarela não deve esconder a linha quando o personagem se aproxima da borda. [Lançamento](recibos-adicionais/wsl-d2-lancamento.json) · [Boia no cais](capturas-rodada/wsl-d2-vara-boia.png) · [BL-077](../../21_backlog_producao.md#bl-077-tratar-a-margem-e-a-passarela-do-remanso)

## Mineração e leitura da Aurora

### Acesso, piso e saída

| Etapa da incursão | Evidência | Decisão de design |
| --- | --- | --- |
| Abertura da rota | Carta no dia 5, caminho real pelo alto da Fazenda e ponte, entrada no saguão | Bloqueio e liberação precisam ter pista específica no lugar e continuidade com o Diário |
| Primeiro equipamento | Marlon entrega espada no ambiente de uso | A aquisição fica legível quando personagem, objeto e função aparecem na mesma cena |
| Entrada no piso 1 | Lado interno da parede, escada e luz próxima, com rochas no chão | A chegada deve comunicar onde voltar e quais volumes têm colisão ou são mineráveis |
| Quebra e descida | Uma rocha comum quebrou e revelou a escada para o segundo piso | Mostrar diferença entre ação executada, quebra, recurso e nova passagem |
| Nova visita | Geodo e cobre apareceram numa distribuição diferente de pedras entre as incursões | Validar variedade em mais de uma visita e preservar rotas de retorno legíveis. O algoritmo de distribuição ficou fora da amostra |
| Retorno sob pressão | A escada norte ofereceu sair ou permanecer. A confirmação devolveu ao saguão e a saída do saguão levou à Montanha | Posicionar saída em lugar reconhecível, mostrar o destino da ação e preservar a escolha de cancelar |

[Carta](capturas-rodada/wsl-d5-carta-mina.png) · [Entrada](capturas-rodada/wsl-d5-entrada-mina.png) · [Saguão](capturas-rodada/wsl-d5-saguao-mina.png) · [Rocha quebrada](capturas-rodada/wsl-d5-rocha-quebrada.png) · [Piso 1 no dia 6](capturas-rodada/wsl-d6-piso1.png) · [Confirmação](capturas-rodada/wsl-d5-opcao-de-saida.png)

Na Fazenda, o recibo da picareta básica registra gastos de 268 → 266 → 264 nas duas aplicações observadas. Na mina, a tela e o percurso registram pedra quebrada, nova escada e, em outra visita, o geodo e o cobre. Uma tentativa do dia 7 com a mesma picareta diante de uma rocha grande abriu um aviso. A leitura do save isolado confirmou obstáculos grandes com dimensões de 2 × 2 células. A imagem da rocha informa sua escala diante de pedras menores. A extensão lógica veio dos dados gravados. [Recibo da picareta](recibos-adicionais/wsl-d5-picareta-fazenda.json) · [Rocha grande](capturas-rodada/wsl-d7-rocha-grande-requisito.png)

No primeiro piso da Aurora documentado, a parede do retorno é uma faixa fina em relação à superfície do piso. Atrás dela, o fundo escuro ocupa grande área da tela. A revisão deve diferenciar massa da parede, piso caminhável, escada e rocha solta, com contraste legível na vizinhança do personagem. A intervenção pode começar no ponto de chegada com material e luz da Aurora. Retestar a primeira exploração, o cancelamento do retorno e a passagem real, em vez de avaliar o bloco de arte isolado. [Aurora antes do piloto](../e4_bl033_elevador_terreno01/04_terreno_piso_01.png) · [BL-079](../../21_backlog_producao.md#bl-079-dar-relevo-e-luz-à-chegada-da-aurora)

No piso 4 de Lunavale, a reprodução mostrou um problema separado da ambientação. A aproximadamente 29 unidades da descida, o HUD orientava caminhar até a escada, a planta dizia fechada, e o gatilho recusou a passagem por causa do guardião. Na E7, a fonte da regra deve alimentar a indicação da aproximação, a planta e o acionamento. Verificar antes e depois do guardião e realizar o retorno pela escada norte sem mudar o comportamento da confirmação. Stardew forneceu um exemplo de retorno legível na área inicial. O defeito do guardião foi reproduzido em Lunavale. [Falha reproduzida](README.md#melhorias-priorizadas) · [BL-074](../../21_backlog_producao.md#bl-074-explicar-a-descida-fechada-antes-da-escada)

## Combate e física dos inimigos

### O que cada tomada mostrou

| Condição | Ação e comportamento | Resultado que a evidência sustenta |
| --- | --- | --- |
| Piso 2 D5, arma inicial e espaço sem alvo | Duas pressões de ataque, voltadas ao norte | Vida e energia ficaram em 100 e 254. O recibo não mede alcance, colisão ou recuo de alvo |
| Piso 2 D5, aproximação com pedra | Contorno, três pressões de ataque e lodo encostado | Vida 100 → 95 antes da primeira pressão de ataque e 95 → 91 até o fim. O efeito verde apareceu. A amostra registra dano recebido; sem dano causado identificável |
| Piso 2 D5, nova troca e recuo | Ataque, tentativa de afastamento, efeito verde e pausa | Vida chegou a 21 na troca e a 12 na retirada. Durante 65 atualizações de retirada, a personagem avançou cerca de 69 px. Cenário, contato e efeito estão presentes, sem separar sua contribuição para a velocidade |
| Piso 2 D5, saída | Nabo usado para recuperar vida, escada alcançada sob pressão | Nabo elevou vida de 12 a 23 e energia de 254 a 270. A confirmação de retorno foi usada com 15 PV |
| Piso 2 D6, alvo numa bolsa de rochas | Quatro arcos sul após alinhar a direção e enviar pressões separadas | Quadros a 10 Hz mostram os arcos, com vida e energia de Luna estáveis. Lodo permanece no trecho entre pedras, sem dano ou recuo confirmados nessa posição |
| Piso 2 D6, alinhamento ao sul | Golpe de frente, segundo arco quando o lodo já está distante, avanço curto e novo golpe | Dois contatos com 4 de dano cada, com confirmação visual do primeiro recuo e de um arco que passa acima do alvo entre eles |
| Piso 2 D6, encerramento da troca | Série de pressões até um contato final de 3 | Lodo fica achatado, se desfaz em partículas e deixa de aparecer. A vida de Luna passa de 96 a 80. A mochila mantém ícones e quantidades na amostra |

[Ataque no vazio](wsl-d5-espada-no-vazio.json) · [Primeira troca](wsl-d5-combate-intervalos.json) · [Segunda troca](wsl-d5-combate-fase2.json) · [Retirada](wsl-d5-recuo.json) · [Recibo D6 entre pedras](combate-d6/combate-D6-01-after.json) · [Recibo D6 em aberto](combate-d6/sul/combate-D6-sul-after.json) · [Recibo do abate](combate-d6/abate/combate-D6-final1-after.json)

### O lodo se move e muda o próximo gesto

| Instante do vídeo D6 em aberto | Quadro | Leitura |
| ---: | --- | --- |
| 0,584 s | [007](combate-d6/sul/007.png) | Lodo está ao sul, alinhado perto dos pés de Luna |
| 0,668 s | [008](combate-d6/sul/008.png) | Lodo pisca em vermelho e aparece o 4 amarelo |
| 0,751 s | [009](combate-d6/sul/009.png) | O alvo se desloca para baixo frente às mesmas pedras, com Luna praticamente imóvel |
| 1,251 s | [015](combate-d6/sul/015.png) | O arco seguinte aparece acima do lodo afastado. O número anterior continua desbotando durante esse trecho |
| 1,668 s | [020](combate-d6/sul/020.png) | Depois da reaproximação, novo vermelho e outro 4 amarelo identificam o contato |

Tempos do vídeo indicam a posição na captura. A taxa de 12 quadros por segundo não resolve em qual atualização o contato ocorreu. O recuo foi reconhecido pelo deslocamento em relação a pedras fixas, com a posição de Luna conferida pelo recibo. A parede sólida está à esquerda, fora da direção do golpe. Portanto esse trecho mostra reação e afastamento em espaço livre. Não mede recuo contra parede ou o limite exato do volume de ataque. [Tempos](combate-d6/sul/frames.csv) · [Passos e estado](combate-d6/sul/combate-D6-sul-after.json)

| Instante do vídeo do abate | Quadro | Leitura |
| ---: | --- | --- |
| 3,667 s | [044](combate-d6/abate/044.png) | O lodo está inteiro junto à personagem |
| 3,751 s | [045](combate-d6/abate/045.png) | Um golpe mostra 3 e o corpo achatado |
| 3,917 s | [047](combate-d6/abate/047.png) | Partículas verdes ocupam o lugar do corpo |
| 4,584 s | [055](combate-d6/abate/055.png) | O corpo não está mais na cena |
| 4,668 s | [056](combate-d6/abate/056.png) | Mochila mostra os mesmos ícones e quantidades da abertura |

Um objeto bege já estava no chão antes do contato. Sem novo item identificado ou mudança da mochila, o resultado verificável é o abate. A amostra não estabelece regra de geração de saque. A energia de Luna permaneceu igual durante as trocas instrumentadas com a espada. Não extrapolar esse valor a todas as armas e condições do jogo. [Início com a mochila](combate-d6/abate/000.png) · [Tempos](combate-d6/abate/frames.csv)

### Comparação com a Aurora e casos para reteste

| Caso em Lunavale | Recuo e efeito medidos | O que observar junto a um jogador |
| --- | --- | --- |
| Alvo a 40 px em linha limpa | Golpe dá 14 de dano e empurra 12 px. Nova pressão no intervalo livre volta a acertar sem mover o herói | O segundo golpe pode funcionar do mesmo ponto. Avaliar se a pose indica a recuperação |
| Novo toque aos 333 ms, com 7 ms de recuperação | Sem nova ação nem débito, mesmo segurando até 467 ms. Uma nova pressão aos 500 ms acerta | Se a pessoa interpretar como falha de alcance, testar uma fila de um único toque no fim da recuperação |
| Alvo inicialmente a 60 px | O primeiro acerta e leva o alvo a 72 px. O segundo sai no intervalo livre, gasta cinco de energia e passa vazio | Mostrar que o golpe foi executado, mas o alvo saiu do alcance. Avaliar a reaproximação sem exigir que o jogador recue antes |
| Parede atrás do lodo | Recuo de 12 px em aberto, 4 px com folga de 6 px e 0 com folga de 2 px. O primeiro dano é preservado | Observar se o bloqueio do deslocamento parece contato com a parede e se é possível continuar atacando quando o alvo fica perto |
| Parede entre herói e alvo | A matriz de oito direções de mira e quatro níveis impede dano através da parede | Conferir com arte e colisão coincidentes em canto e parede fina, sem confundir esse caso com parede atrás do alvo |

A diferença de referência aparece em energia e cadência, mas os números de alcance e velocidade pertencem a cada sistema. Em Stardew houve um caso visível em que o recuo fez o arco seguinte perder o alvo. Em Lunavale, a ferramenta de ensaio reproduziu tanto essa situação quanto a pressão que chega antes do fim da recuperação. Ainda é preciso observar esses dois resultados em luta normal de Lunavale. Uma fila de entrada só tem propósito se o jogador confundir a pressão precoce com erro de alcance. [Cadência em Lunavale](combate-lunavale.json) · [Recuo contra parede em Lunavale](recuo-parede-lunavale.json) · [BL-022.03](../../21_backlog_producao.md#bl-02203-observar-o-playtest-da-fatia)

## Prioridades e critérios em Lunavale

| Cartão | Evidência que sustenta a prioridade | Resultado a conferir |
| --- | --- | --- |
| BL-073 · P1 | Dica de plantar em terra crua, indicação igual após regar e efeito em célula vizinha para clique distante | Prévia e ação consultam a mesma célula. Distinguir solo cru, arado, seco, regado e protegido. Recusa preserva os recursos |
| BL-074 · P1 | O HUD convida a descer e a planta avisa descida fechada no mesmo caso | Explicar a condição antes da escada. Fazer indicação, planta e travessia concordarem antes e depois do guardião |
| BL-076 · P1 | Ficha de Lunavale perde parte dos destinos e comandos em 960 × 540 | Controle e destinos ficam inteiros e alcançáveis em 960 × 540 e 640 × 360, com toque e texto ampliado |
| BL-075 · P2 | A pista para entrar permanece na casa. A referência mostra uma ação ligada ao próximo passo | Diferenciar pista exterior e interior, aproximar-se do computador e reconhecer que a lembrança foi encontrada |
| BL-077 · P2, triagem | A passarela da referência oferece apoio e sombra. A margem de Lunavale é mais uniforme na captura | Reunir trilha, margem e tábuas num trecho antes/depois, com boia legível e colisão preservada |
| BL-078 · P2, triagem | Passagem, serviços e terra livre ficam visualmente claros na saída da referência | Mostrar o caminho Casa do Recomeço → caixa → terra livre, mantendo pomar, clima e contrato de cultivo |
| BL-079 · P2, triagem | Parede e escada na entrada da referência têm relação visual clara. A chegada da Aurora tem faixa reta junto ao vazio | Pilotar parede, luz, escada e minério com arte própria. Conferir chegada, combate e retorno |
| BL-022.03 e BL-034.01 · Observação | Os testes controlados distinguem pressão cedo, arco no vazio e parede. O combate jogado mostrou reaproximação após recuo | Registrar o entendimento durante uma luta natural. Manter os percursos Aurora e Abismo com seus objetivos de aceite |
| BL-022.04 · Parecer artístico | A carta, as transições e os interiores têm papéis de orientação. Em Ema e Amélia as composições se leem de forma parecida | Conferir reconhecimento do poço, agrupamento de móveis e luz. Comparar o mesmo local de dia e à noite |
| BL-045.01 · Comércio | Pierre mantém venda e compra no mesmo menu. Nilo volta ao cenário depois da venda, e a oferta sem saldo não explica o motivo | Observar primeira compra, requisito, venda e volta. Testar toque, foco e texto de preço e saldo dentro da interface |

Trabalhar primeiro os três P1 reproduzidos na distribuição. O piloto da área livre da Fazenda depende de BL-073, preserva a grade e não precisa esperar a alteração do Remanso. O piloto da Aurora pode avançar em arte e luz com a saída, a colisão e a rota já validadas. Para publicar, revisar cada piloto na cena de distribuição e anexar as capturas comparáveis e o resultado do percurso ao cartão. [Backlog e dependências](../../21_backlog_producao.md)

### Dados que ainda faltam

- **Descoberta espontânea.** Chegada à Aurora, caminho de volta, leitura de rotas e localização do computador por alguém sem roteiro.
- **Rotina.** Uma observação com moradores diferentes em clima e horários alternados. Na referência a carpintaria e outros interiores públicos ficaram fora da rodada.
- **Mina.** O piso 5 e o elevador da referência ficaram fora. Falta um lodo recuando contra a parede com o mesmo enquadramento de contato em aberto e um saque de combate identificado.
- **Minijogo.** Houve lançamento e recolhimento na praia. Falta pescar até acertar a fisgada e concluir a captura.
- **Áreas secundárias.** A rota principal cobriu Fazenda, vila, praia, floresta, Bosques, Montanha e mina. Túnel, caverna, torre, pedreira, poças de maré e outras portas citadas no roteiro não foram visitados neste save até a manhã do dia 10.
- **Comparação perceptiva.** As telas foram rodadas a 960 × 540 no WSL, alguns menus ficaram recortados e o áudio foi silenciado. Visibilidade em outra resolução, resposta sonora e tempo de reação humano precisam de outra amostra.

[Cobertura e diário](rodada-10-dias.md#cobertura-ao-encerrar-a-sessão) · [Comparativo inicial](README.md)
