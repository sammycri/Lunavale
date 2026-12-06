# Interface e estabilidade de Lunavale

[Direção permanente](../../27_direcao_permanente.md) · [Cartões e dependências](../../21_backlog_producao.md#e9--interface-e-estabilidade) · [Referência visual aprovada da E8](../e8_festivais/entrega/README.md)

## Ver a interface no jogo

A interface da E9 está ativa na campanha normal que abre por `tools/play.ps1`. A mudança aparece ao carregar o progresso existente. Na praça, o relógio e o bilhete deixam livre o centro da paisagem. A pausa conserva a vista do lugar. A mochila permite ler a ficha de uma erva enquanto se organiza a bolsa. Quando Célia recebe os nabos, o diário registra a entrega e a horta muda nas manhãs seguintes.

[Assistir a Cinco para a praça](filme/cinco_para_a_praca.mp4) · [Comparar as 31 situações](levantamento/galeria.html) · [Ler a investigação do congelamento](estabilidade/README.md)

[![Capa do curta Cinco para a praça](filme/capa.png)](filme/cinco_para_a_praca.mp4)

O curta foi gravado por comandos no jogo. A galeria funciona diretamente na pasta local e mostra poses preparadas. Abra a [mochila](levantamento/depois/960x540/mochila.webp), a [pausa](levantamento/depois/960x540/pausa.webp), o [diário](levantamento/depois/960x540/diario.webp) ou a [carta](levantamento/depois/960x540/mapa.webp) para avaliar cada página em tamanho original.

## Onde consultar cada decisão

| Situação | O que observar | Registro |
| --- | --- | --- |
| Chegar ao lago | Preparação da próxima paisagem durante a caminhada. A análise preservou o progresso original. | [Causa e prova da correção](estabilidade/README.md) |
| Olhar a praça | Esmalte, couro, papel e latão têm funções distintas. A imagem do mundo continua visível. | [Materiais e tipos](atelier/README.md) · [Instrumentos](hud/README.md) |
| Abrir a pausa | Lugar, estação e próxima ação. O foco retorna à opção usada quando se fecha uma página interna. | [Pausa e controles](opcoes/README.md) |
| Organizar a mochila | Arrastar, trocar, cancelar, consumir, vender e recuperar a posição ao carregar. | [Mochila, compras e coleção](mochila/RESULTADOS.md) |
| Conversar e assumir um pedido | O rosto e a voz dão contexto à proposta. O diário guarda o próximo passo e o resultado da entrega. | [Escrita](escrita/README.md) · [Provas da campanha normal](escrita/publica/resumo.json) |
| Encontrar o caminho | Carta regional, arredores caminháveis e planta dos pisos visitados. A gravura local retrata a primavera. Posição, destinos e obstáculos são atualizados. | [Cartografia](cartografia/README.md) |
| Decidir uma reforma | Planta derivada do próprio cômodo, posição dos móveis e materiais disponíveis. | [Casa e bancada](casa/README.md) |
| Jogar por várias estações | Chegada, consulta matinal, eventos, gastos, noites e permanência das obras. | [Calendário](longevidade/README.md) |
| Iniciar no editor ou pelo comando | Cena de distribuição por padrão e perfil histórico disponível por opção explícita. | [Início e retomada](inicio/README.md) |
| Repetir situações já aprovadas | Reabertura dos perfis, percursos da vila, exploração e narrativa. | [Regressões](regressoes/README.md) |
| Trocar de dispositivo | Tamanhos horizontais, leitura ampliada, foco, toque e restauração na instalação. | [Distribuição](portatil/README.md) |

## Diário de produção

A E9 começou em 05/12/2026 às 22h10 de Brasília, 06/12 às 01h10 UTC. A primeira tarefa foi preservar o estado de uma janela congelada. O outro objetivo é dar aos instrumentos e às páginas da campanha a mesma origem material da paisagem. A equipe trabalha em cópias isoladas até verificar as propostas na cena normal. A meta termina quando a direção artística, a interação e a estabilidade estiverem demonstradas no jogo normal. Não há prazo mínimo de produção. O diário usa UTC.

| Horário UTC | Trabalho e observações |
| --- | --- |
| 06/12 01h10 | A janela do jogo normal estava sem responder. Uma frente investiga o processo em isolamento. Outras duas documentam a HUD, a mochila e seus usos. A coordenação observa as telas da campanha e registra a direção. |
| 06/12 01h13 | Congelada uma cópia de referência da campanha. A gravação de diagnóstico e o progresso pessoal ficam fora do projeto. O último registro legível situa o jogador no lago. |
| 06/12 01h15 | Primeiras 27 capturas. A HUD disputa o espaço com a pausa. O menu da cozinha excede a largura compacta. A lista de ofertas do balcão exige rolagem e tem pouca hierarquia. Início dos estudos de material e tipografia. |
| 06/12 01h19 | O impasse entre o cache de recursos e a fila de renderização foi confirmado nas pilhas do processo e reproduzido duas vezes numa cópia privada com as mesmas duas imagens. Em andamento alternativas de antecipação. |
| 06/12 01h22 | Primeira versão da direção permanente vinculada ao guia de desenvolvimento, ao README e ao backlog. As artes e fontes do piloto continuam fora da campanha normal enquanto são montadas. |
| 06/12 01h35 | O levantamento cobre 30 estados de 3 tamanhos ou modos de leitura. Materiais originais montados em atlas e vistas de região em faixas por estação. |
| 06/12 01h43 | O primeiro piloto de pausa cortava o objetivo em 640 × 360. Um ensaio mediu os eixos das fontes e identificou o peso ignorado. Após a correção, o texto da primeira missão aparece inteiro. |
| 06/12 01h48 | O [reparo do congelamento](estabilidade/README.md) entrou na campanha. As cópias locais do progresso atravessaram as áreas afetadas. A janela original deixou de aparecer entre os processos sem comando de encerramento da equipe. |
| 06/12 01h49 | Começou a campanha de referência com a correção da paisagem e os menus da E8. A cada noite o piloto volta à pausa após consultar cada seção, conferindo relógio e carteira. |
| 06/12 01h52 | A frente de narrativa assumiu conversas e cadernos. HUD em validação com 2.640 configurações, mochila e comércio em revisão. As propostas ficam isoladas da campanha até concluir as provas de apresentação e uso. |
| 06/12 01h59 | Provas de remapeamento e troca de resolução na candidata. O catálogo de materiais distingue a alavanca ativa, o comando selecionado e a alternativa disponível. |
| 06/12 02h01 | Um ajuste automático de altura vinculava os controles de uma folha que já tinha sido fechada. O ensaio gráfico terminou com falha na troca. O ajuste passou a pertencer à própria folha e a medir a margem e o conteúdo. A segunda prova mostrou corte no galinheiro, corrigido ao medir o espaço dos elementos vizinhos em vez da posição do controle. |
| 06/12 02h08 | Tabela das seis culturas e bancada com custo e estoque, indicação de peça ausente. Removemos as figuras humanas decorativas das pequenas ilustrações dos objetos. |
| 06/12 02h13 | As plantas das três reformas da fazenda e da Casa das Marés vêm do desenho real dos cômodos. O roteiro de casa usa 265 entradas e 60 verificações gráficas por tamanho, incluindo seleção do ponto na planta e recuperação do item. |
| 06/12 02h18 | A pausa mudou para duas colunas depois de uma regressão na navegação por direcional. Piloto com 588 casos e 13.145 verificações de encaixe. O roteiro de 30 páginas passou em 480 trocas, incluindo substituições no mesmo quadro. |
| 06/12 02h24 | A resistência completou 100 voltas com 400 chegadas. BL-114 fechado. Refeita a galeria original, com a linha de compra real de Bento e a planta da casa, agora inclui também a edição de comandos. Iniciada a primeira campanha acelerada na candidata, em cópia congelada. |
| 06/12 02h33 | A pausa preserva a seleção na volta. A revisão de cenas com texto ampliado chegou a 1.176 casos. Um resíduo de outra imagem na borda de um botão motivou nova separação do material de origem. |
| 06/12 02h42 | A primeira simulação acelerada na proposta completou os 112 dias do roteiro, com 18 visitas sazonais e 1.554 entradas e saídas de menus. Ainda faltava a nova carta regional. |
| 06/12 02h50 | Comparação com o balcão de Nilo mostrou que Bento debitava a compra direto. Acrescentada a confirmação de mercadorias. Abrimos três fileiras utilizáveis na mochila desde o começo e verificamos a persistência da última posição depois de carregar. |
| 06/12 02h55 | O ensaio com ampliação, redimensionamento, controle em 55 dias e toque em 56 dias nos menus completou os mesmos dois anos. Passaram 6.100 verificações. A primeira distribuição da proposta abriu no Windows, Linux, navegador e Android emulado. |
| 06/12 03h02 | A carta passou pelas 12 entradas rodoviárias e por 36 pisos de três expedições. A revisão de 480 trocas detectou uma ação atrasada que tentava mover o foco em um painel com outra disposição. Agora a seleção confere a qual página o botão pertence e segue a própria coluna. Repetidas as 480 trocas sem o erro. Nova interface ativada em `release.tscn`. |
| 06/12 03h06 | A primeira rodada da versão normal passou nas dez jornadas gerais. Os testes da HUD e da carta, incluindo pescaria, mina, Abismo e formatos diversos, também passaram. |
| 06/12 03h09 | Uma conferência de foco nas capturas identificou que o baú não abria na praça. O levantamento passou a colocar as páginas em seus cômodos e a rejeitar capturas sem menu. Na prova de trocas, verifica também que o painel esteja ativo. |
| 06/12 03h15 | Recapturadas 93 vistas anteriores e 93 atuais. O balcão, a casa, o correio e a mina aparecem no respectivo ambiente. A seleção dos 186 arquivos é exercitada no navegador. As provas gerais e de escrita passaram. O lote de regressões concorrente já registrou um tempo acima do alvo de 60 Hz na figueira. Prevista nova medição em menor carga. |
| 06/12 03h21 | O responsável esclareceu que a E9 termina pelos critérios de qualidade e funcionamento. Retirado o tempo mínimo do guia permanente, do diário e do BL-123. Encerrada a referência privada em ritmo normal no dia 69. O percurso integral com as duas interfaces usa simulação acelerada. O teste de estabilidade repete as travessias em cadência normal. |
| 06/12 03h22 | A comparação de origem da cópia atual encontrou os 18.081 arquivos verificados iguais aos da campanha. O [filme](filme/README.md) acompanha Célia e a horta em cinco manhãs. A rodada de mochila, comércio e escrita passou na versão normal. |
| 06/12 03h28 | A campanha normal completou a primeira prova de dois anos com 6.100 verificações. A mochila passou por 11 rodadas de transferências, 3.278 entradas. A prova com o botão nativo do Android expôs o encerramento indevido na carta e a perda de nitidez em 800 × 480. Iniciada a correção em cópia. |
| 06/12 03h31 | A rota do lago completou 20 voltas na campanha normal com a nova HUD, 80 chegadas e 26.040 quadros. O lote de regressões fechou em 65/65 após repetir a figueira, com p95 de 3,995 ms na primavera. Preservada a medição inicial de 17,100 ms. Identificada e alinhada a cena de início padrão do editor à distribuição, mantendo acesso explícito à cena histórica. |
| 06/12 03h38 | A [prova de entrada](inicio/README.md) verificou a cena carregada sem nome de cena e a correspondência com o lançador. Passaram 54 verificações de configuração, título, chegada e persistência entre perfis. A E1 histórica continua disponível por `-LegacyE1`. |
| 06/12 03h44 | Integrado o ajuste móvel. O piloto Android acionou Voltar pelo sistema na carta, no filme, em compra pendente e na remarcação, com retorno correto e sem transações imprevistas. A tela de 800 × 480 recuperou os traços das letras após o ajuste de resolução lógica. A comparação integral anterior/atual passou e começou a repetição do calendário com a revisão móvel. |
| 06/12 03h51 | Repetidos os dez roteiros gerais e o uso continuado da mochila com os ajustes de início e Android. As 93 capturas PNG do jogo atual no desktop permaneceram idênticas. As sete novas rodadas de mochila passaram. Igualdade de 18.083 arquivos na cópia executada. O guia permanente passa a incluir a conferência da cena de início e da imagem apresentada pelo sistema. |
| 06/12 03h57 | Pacotes definitivos com 781 verificações em Windows, Linux, Web e emulação Android. O APK separado sem roteiro recebeu entradas do sistema em 26 situações. O p95 de construção das páginas e os picos de primeira abertura estão no dossiê. |
| 06/12 04h02 | A partida da revisão definitiva completou os 112 dias. Todos os resultados econômicos, eventos e obras concordaram com a referência de 112 dias. Conferência final sem diferenças nos 18.083 arquivos da cópia. Encerramento dos dez cartões técnicos da E9 por resultado, conforme a correção de escopo do responsável. |

## Alcance da entrega

Os [dez cartões da E9](../../21_backlog_producao.md#e9--interface-e-estabilidade) estão concluídos. A [conferência](conferencia.json) verifica a origem dos materiais de prova, a integridade do curta e os vínculos locais. Os registros de cada lote identificam o que foi exercitado. A regressão de 65 percursos e a prova de 20 voltas foram realizadas depois de ativar a interface. Os ajustes posteriores de abertura e Android foram cobertos por testes próprios, nova galeria completa, dez roteiros gerais, sete rodadas de uso da mochila, [dois anos da campanha](longevidade/RESULTADOS.md) e uma nova distribuição nas quatro plataformas disponíveis.

O resultado de estabilidade vale para o congelamento reproduzido. Atravessar uma porta e abrir um balcão pela primeira vez ainda podem custar vários quadros. Na primeira abertura do comércio, observamos 71 a 120 ms no desktop e navegador sob carga concorrente. O [dossiê](portatil/README.md) separa esse custo das consultas seguintes. A validação em Mac, Android físico e iPhone, assim como as sessões humanas da E7, permanece no backlog. O desenho-base dos arredores corresponde à primavera. Bloqueios, destinos e a posição vêm da partida. A direção artística e a interação foram avaliadas por inspeção de imagens, de movimento e de percursos automatizados. A percepção dos jogadores será avaliada nas sessões humanas. A entrega está na pasta principal de desenvolvimento.
