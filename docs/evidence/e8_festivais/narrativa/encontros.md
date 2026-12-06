# A festa começa antes de o anfitrião chegar

**BL-105.04 · Conversas e presença na campanha · 5 de dezembro de 2026**

Na Feira do Retorno, a cesta já pode ser retirada enquanto Bento ainda está vindo da ferraria. Quando Célia chega, o visitante pode ficar diante dela, apertar E e abrir a mesa comunitária. No Brejo Manso, antes da vitória na Aurora, o caderno atribui a organização da Vigília a Rony. Ele passa toda a festa longe do seu posto. São três situações distintas. A atividade está disponível, o anfitrião pode estar em outro lugar e o jogo pode selecionar algo diferente de quem o jogador vê. Abaixo, medimos cada situação separadamente.

**Resultado principal.** Examinamos as quatro festas já presentes em [release.tscn](../../../../scenes/release.tscn), em 22 combinações de data e progresso, com dois postos por combinação. Em **42 dos 44** casos de anfitrião, a pessoa chegou ao ponto designado. Nos outros dois, havia uma incumbência da campanha concorrendo com a festa. Fizemos **84 caminhadas** da mesa até os moradores presentes, antes e depois de preparar a conclusão da brincadeira. Todas permitiram conversar por pelo menos um lado. Nos **44 pares de conversas**, concluir a atividade deixou **todo o texto e todas as opções exibidas iguais**. Nas quatro festas do segundo ano, os oito postos deram a mesma conversa inicial em progressos com e sem participação anterior.

O [registro consolidado](falas.json) permite localizar cada pessoa pela festa, data e perfil. Cada identificador de fala representa uma sequência inteira de painéis, com o texto e os botões exatamente como apareceram. Os identificadores iguais resultam de comparar o conteúdo capturado. O [caderno do escritor](README.md) trata das propostas de festas futuras. O [índice](../README.md) reúne as outras medições da campanha.

## O que o jogador encontra

Os horários abaixo são do relógio do jogo, arredondados ao minuto, com o guardião da Aurora vencido. O objetivo era acompanhar uma manhã em que **todos os oito postos podiam ser ocupados**. O tempo entre parênteses é o atraso em segundos de simulação, à velocidade normal do relógio. Mede a chegada a até um pixel do ponto designado. O morador pode ser visto a caminho antes disso.

| Festa e abertura | Morador e chegada | Antes de abrir, durante a festa e depois de fechar |
| --- | --- | --- |
| Feira do Retorno, 9h30 | Célia, 9h33 (2,4 s) | Vai passar pela cozinha e pede que olhem a cesta no banco. Na feira oferece pão de canela e promete levar a sobra para Dora. Depois convida o visitante a sentar no banco ainda morno. |
| Feira do Retorno, 9h30 | Bento, 9h47 (12,6 s) | Sai da oficina com medidas. Oferece endireitar uma dobradiça e marcar as peças com giz. Depois reclama com humor do almoço frio. |
| Noite das Luzes, 17h | Iara, 17h11 (7,8 s) | Antes e durante, fala da água escura junto às estacas. Depois comenta como a bota afunda na margem, já no caminho de casa. |
| Noite das Luzes, 17h | Nara, 17h02 (1,4 s) | Antes e durante, ensina a deixar uma volta a mais na amarra. Depois diz que vai por terra. O ponto de Iara fica mais ao fundo do píer. |
| Vigília do Brejo, 16h | Ema, 16h09 (6,9 s) | Antes e durante, explica como dobra a manta para quem chega com as patas molhadas. Depois comenta a tábua que cede. |
| Vigília do Brejo, 16h | Rony, 16h10 (7,2 s) | Antes e durante, diz que registra o achado antes de escolher o título heroico. Depois anuncia que está de passagem e brinca com a poça. |
| Celebração das Raízes, 9h | Célia, 9h01 (1,1 s) | Antes fala da cozinha. Distribuindo mudas, comenta a caneca que deixou para quem chega com sede. Depois fala do banco morno. |
| Celebração das Raízes, 9h | Dora, 9h15 (11,4 s) | Na cozinha antes e depois, oferece a receita do ensopado. Na praça fala do cheiro de cebola. |

**A Feira aproveita falas de outra ocasião.** As mensagens sobre pão e dobradiça vêm dos turnos do mercado semanal. Elas têm textura e voz, mas não respondem à montagem das cestas. Nas outras três festas, a rotina anuncia corretamente “Cuidando das lanternas do píer”, “Observando a vida na passarela” ou “Distribuindo mudas na praça”. Ao conversar, aparece o assunto habitual da pessoa. A rotina já oferece informação suficiente para escolher uma fala específica. O jogador perde esse contexto justamente ao abrir a conversa. [Prioridade da rotina](../../../../scripts/e3_resident_campaign.gd) · [Falas das estações de trabalho](../../../../scripts/vertical_slice_dialogue.gd) · [Seleção dos encontros comuns](../../../../scripts/e3_resident_dialogue.gd)

**As pessoas não teleportam.** No perfil da tabela, o maior atraso foi de Bento. Na abertura ele estava na ferraria. Na Celebração, Dora ainda estava na cozinha. Caminhar até o posto faz sentido na vila. O efeito estranho vem de a montagem da festa surgir pronta antes de qualquer morador designado estar no seu lugar. Para os próximos eventos, testar uma rotina de preparação que comece antes da abertura. Aproveitar o percurso para mostrar uma pessoa trazendo a peça que aparecerá na mesa. Medir o deslocamento com a rota e o clima finais, antes de decidir quanto tempo antecipar.

## Quando a história muda a festa

| Situação preparada | Efeito observado | Consequência para o projeto |
| --- | --- | --- |
| Início da campanha, sem apresentações | Célia fala da porta emperrada na Feira e nas Raízes. Bento oferece reparos e menciona o cristal. A conversa do evento ainda não se distingue da apresentação. | Uma pessoa pode se apresentar pelo gesto que está fazendo. Dar acesso voluntário ao assunto da campanha sem exigir que a pessoa tenha ido à feira por causa dele. |
| Iara antes de obter a vara | Iara chega ao píer. Em E, conta primeiro o rumor das luzes e das pegadas. As opções “Continuar” e “Responder” levam ao painel com “Pegar a vara de pesca”. O quadro do evento indica procurar Iara. | O empréstimo está disponível e cabe no contexto. Experimentar oferecer a vara na primeira fala do píer, com menção à pescaria da noite, preservando a conversa do rumor para quem a escolher. A prova aqui termina na opção visível. |
| Rony antes de vencer o guardião | Rony jamais chega ao ponto da Vigília. O mais perto que passa dele no brejo são 304,64 px. No meio da festa, está no abrigo e fala dos trilhos da mina. Ema chega ao posto. O caderno diz que Rony marcou os lugares. | Ema pode abrir o caderno com uma fala sua e mencionar que alguém deixou as marcas, sem prometer a presença de Rony ou antecipar sua apresentação. Manter Rony no caminho da história. A escolta ativa é uma condição do código que este ensaio não acionou. |
| Refeição comunitária pendente | Dora mantém o preparo na cozinha. Passa a 58,19 px do posto da Celebração em algum momento da janela, sem ocupá-lo. No meio, ao procurá-la na cozinha, fala das três porções. Célia permanece na praça. | Célia pode apresentar as mudas. Um gesto breve pode ligar as festas à cozinha, como uma cesta vazia que Dora mandou. Evitar chamar o jogador para falar com alguém ausente. |
| Célia com a conclusão da história pendente | Na Feira, Célia está com os pães, mas oferece a conversa final sobre a água e a janela da cozinha. No mesmo perfil, Bento volta a falar das peças da oficina. | Proteger a escolha de encerrar a campanha. Tornar a conversa da festa acessível em separado, sem misturar uma entrega recreativa ao final da história. |
| Materiais de pedidos prontos | Nas Luzes, Iara e Nara perguntam pelos peixes e fibras. Na Vigília, Ema e Rony perguntam por madeira e ensopados. Nas Raízes, Célia pede os nabos. Em todos aparece “Entregar materiais”. Na Feira, Célia e Bento mantêm as falas de pão e dobradiça, com “Perguntar por pedidos” depois. | Definir a prioridade de propósito. Preservar a entrega, mostrar primeiro a presença do morador na festa e separar a decisão de entregar. Evitar abrir um pedido só porque o visitante veio brincar. |
| Atividade concluída, mesmo dia | Comparando no mesmo minuto, 44 de 44 pares têm a mesma sequência de painéis. O quadro pode reconhecer o resultado, mas o morador não o reconheceu em nenhuma conversa medida. | Separar primeira visita, tentativa e participação concluída. Uma linha sobre o resultado basta quando já existe um objeto visível que a sustente. |
| Segundo ano, com e sem recibo anterior | No meio da festa, o texto e as opções dos oito postos são os mesmos do primeiro ano em ambas as variantes. | Uma frase de reencontro depende de um recibo real. No mesmo ano, quem chega pela primeira vez continua merecendo uma apresentação. |

Os casos de Rony e Dora são exceções explícitas no [destino dos moradores](../../../../scripts/e3_resident_campaign.gd). A seleção de conversa também passa pelas [condições da história](../../../../scripts/vertical_slice_main.gd). As falas de apresentação, de encerramento e de pedidos têm valor fora da festa. Dar-lhes contexto preserva esse valor. Usar a mesma linha em toda ocasião reduz a sensação de que a vila reservou aquele dia para algo especial.

### Na manhã seguinte, o recibo existe e ninguém o menciona

Fizemos um [ensaio separado da manhã seguinte](manha.gd) para distinguir a ausência de fala de uma perda de progresso. Para cada festa, avançamos o calendário pela transição normal de sono a partir do primeiro dia. Um progresso termina a atividade e recebe o recibo. O outro passa a data sem participar. Os dois dormem, gravam e recarregam arquivos separados. Em cada visita posterior, verificamos que o recibo está presente ou ausente conforme a escolha. Mantivemos o perfil com a Aurora vencida e ouvimos cada um dos dois anfitriões às 10h da manhã seguinte, no local em que a rotina o deixou. A aproximação do visitante foi preparada, e a conversa usou E.

O recibo persistiu nas **quatro festas concluídas**. Nenhum dos quatro controles recebeu um recibo indevido. Nos **oito pares de interlocutores**, falas e opções foram idênticas entre participar e faltar. A campanha já conserva a informação de que a festa aconteceu para o jogador. Falta transformá-la em um reencontro. O [registro das 16 conversas](manha.json) fica separado das 176 interações da série principal. As conclusões se limitam à primeira conversa às 10h e às opções abertas por “Continuar” e “Responder”.

## Célia e a mesa que responde por ela

No meio da Feira, Célia está em (927, 563), junto à mesa de refeições. Na verificação a 60 atualizações por segundo, medimos a seleção do jogo em uma malha de 4 px. Entre os 113 pontos a até 24 px do pé dela, 28 eram intransitáveis, 42 selecionavam Célia e **43 selecionavam a mesa comunitária**. De frente, 20 px ao sul, pressionar E abriu o painel da mesa com esta fala.

> A mesa será posta quando o pacto dos zeladores estiver registrado no Diário. Cada ensopado leva 1 nabo e 1 erva.

A campanha estava no índice 6, anterior ao pacto. Vemos aqui a mesma classe de problema apontada no playtest do altar. Além de a interação atingir o objeto vizinho, ele explica uma etapa que a pessoa ainda não conhece. O caminho pela esquerda permite falar com Célia, por isso um teste que procura qualquer aproximação válida passa. O teste deve incluir a direção mais óbvia ao olhar a cena.

**Correção sugerida.** Reservar um ponto lateral de trabalho para Célia com a frente livre. Deixar a mesa identificável por uma aproximação própria. Antes da revelação, descrever o uso cotidiano da mesa, por exemplo “As marcas das travessas ainda clareiam a madeira.” Depois da revelação, associá-la ao preparo. Conferir com aproximações a partir da entrada, da outra banca e do poço, incluindo o caso de refeição pendente. A análise das posições mais próximas também encontrou concorrência entre marca de observação e morador na Vigília, e entre viveiro e Dora nas Raízes. [Seleção de alvo](../../../../scripts/main.gd) · [Postos e estações sazonais](../../../../scripts/e3_seasonal_festivals.gd) · [Pontos da Feira](../../../../scripts/e3_return_fair.gd)

![Mapa medido dos alvos de interação ao redor dos oito postos](alcance.png)

O diagrama mostra a seleção feita pela campanha em cada posição do chão. A malha usa a colisão do cenário. Ela inclui o ponto central, que coincide com os pés do morador. A fração descreve a geometria dessa amostra e não estima a chance de uma pessoa errar. Nos outros postos, Ema divide espaço com a estaca do píer e a marca do besouro. Rony divide espaço com a marca do vaga-lume e a pescaria do remanso. Dora fica próxima do viveiro do caminho e de Téo. Esses objetos podem fazer sentido no cenário. Dar a cada um uma aproximação natural e manter a indicação do alvo escolhido visível.

### Que posição resolveria a disputa com a mesa?

Num [ensaio de composição](posto_celia.gd) com 12 destinos, substituímos apenas o objetivo de Célia na memória do ensaio. Ela sai da posição em que estava imediatamente antes da abertura e percorre o caminho calculado pela navegação normal, a 60 atualizações por segundo. Os outros moradores permanecem nos lugares registrados no meio da feira. Para cada destino, repetimos a medição do raio de 24 px e pressionamos E a 20 px ao sul. [Registro completo](posto_celia.json) · [Vista da praça atual na abertura](../base/festas/return-fair/01_abertura_feira.webp)

| Posição em pixels | Chegada após a abertura | Pontos transitáveis em que a fala é selecionada | Resultado a 20 px ao sul |
| --- | --- | --- | --- |
| Atual (927, 563) | 2,50 s | 42 de 85 | Mesa comunitária |
| Perto dos pães (862, 584) | 1,22 s | 113 de 113 | Célia |
| À esquerda da distribuição (674, 611) | 3,48 s | 113 de 113 | Célia |
| À direita da distribuição (778, 620) | 1,73 s | 81 de 113 | Marca de balde |

Se a fala dos pães for mantida, o primeiro destino a experimentar na cena é **(862, 584)**, perto da banca. Se ela passar a entregar as cestas, o ponto **(674, 611)** fica a cerca de 49 px da mesa de distribuição. A tentativa do lado direito troca a disputa com a mesa por outra com a marca de balde. Nenhum destino proposto entrou na campanha. Antes de escolher, conferir o enquadramento, a ocupação da banca por outros moradores em movimento e a continuidade do mercado semanal. A rotina atual da feira compartilha uma constante com outros turnos. Alterar apenas o destino da festa evita deslocar a mesa comunitária ou a preparação regular. O comando de reprodução no fim da página aceita `-PostOnly` para fazer este estudo isoladamente.

## Quatro oportunidades de escrita

Estas frases ilustram a passagem de uma decisão de design para uma cena. São rascunhos para uma revisão futura. As festas novas terão sua própria escrita.

| Festa | Gesto visível | Antes e depois da participação |
| --- | --- | --- |
| Feira | Bento segura uma alça frouxa e Célia a firma antes de receber os nabos. | Célia pode pedir “Segura a cesta por baixo. A alça ficou frouxa de tanto ir e vir.” Depois Bento devolve a cesta. “Troquei a alça. Amanhã ela aguenta a viagem de volta.” |
| Luzes | Nara cobre a chama com a mão enquanto Iara aponta o reflexo na água. | Iara pode oferecer a vara e dizer “Arremessa depois da última luz. É lá que dá pra ver a boia sumir.” Nara observa a chama assentar. “Você puxou a linha, eu segurei a lanterna. Nem uma gota no pavio.” |
| Vigília | Ema enxuga a capa do caderno e abre na página em branco que Rony deixou. | Ema pode dizer “A capa pegou sereno. A página tá seca. Quer fazer o primeiro desenho?” Quando presente, Rony lê o desenho do inseto de cabeça para baixo. “Eu ia declarar uma espécie nova. Obrigado por virar a página.” Sem Rony, Ema cuida do encerramento. |
| Raízes | Célia gira os caixotes para que as etiquetas fiquem voltadas para as casas. | Célia pode dizer “Deixa o nome da rua virado pra fora. Amanhã cada um passa e leva a sua.” Dora, se presente, confere a última etiqueta. “Essa é minha. Já sei onde bate sol na porta da cozinha.” |

**Decisão para a primeira festa nova.** Um anfitrião já a caminho durante a preparação, um posto acessível pelo lado da chegada e uma fala que reage ao objeto recém-produzido resolvem três problemas mensuráveis juntos. Confirmar que o diálogo não expõe capítulos futuros, que a opção de missão continua voluntária, que o resultado aparece depois de salvar e que o segundo ano distingue quem veio de quem faltou. Em dia de chuva, conferir que o posto coberto é ocupado mesmo que o morador normalmente procure a própria casa. [Datas e clima das propostas](../base/coexistencia.json)

## Como foi feita a medição

1. O [adaptador de ensaio](encontros.gd) abre a cena de campanha com Godot 4.7.2, sem janela. Verifica se a pasta efetiva de dados está dentro do perfil isolado informado. Parte de um novo progresso, prepara o dia, o horário e os marcadores de campanha de cada caso. As datas absolutas do primeiro ano são 7, 23, 39 e 55. O ano seguinte soma 56 dias. A preparação do calendário não equivale a jogar esses dias completos.
2. O observador fica em um ponto transitável perto da mesa, com a posição registrada. Desde as 6h, avançamos o relógio e a rotina real de todos os moradores em passos de 0,1 s. Cada segundo de simulação avança 1,35 minuto do relógio. Essa passagem usa apenas a atualização do relógio e das rotinas, sem simular o restante das tarefas da fazenda. Os moradores usam as portas, os caminhos e as colisões da campanha. Nenhum anfitrião é colocado manualmente no posto da festa.
3. Guardamos o estado de todos os moradores dez minutos antes de abrir, na abertura, no meio da festa e vinte minutos depois de fechar. A amostra na abertura mede presença. As conversas ocorrem nas outras três, mais uma cópia do meio com a atividade já concluída. Cada conversa começa da mesma condição da história para impedir que uma apresentação altere a amostra seguinte. Só as opções “Continuar” e “Responder” são ativadas para alcançar o painel de assuntos. A leitura termina antes de entregar materiais, aceitar uma missão, comprar ou confirmar o fim da campanha.
4. No meio da festa, para cada morador presente, partimos da mesa e usamos [o condutor de controles](../../../../tests/real_input_driver.gd) para caminhar por uma rota livre até um ponto em que o jogo seleciona aquela pessoa. A caminhada usa a atualização normal da cena. O condutor verifica o alvo e pressiona E por evento de teclado. O registro inclui início, destino, posição alcançada, duração e quantidade de eventos de tecla. O resultado prova que **existe** um caminho. A malha de interação verifica o que acontece em outras aproximações.
5. Nas conversas anteriores e posteriores à janela e nos dois casos de ausência, o visitante é colocado em um ponto transitável perto do morador, no lugar em que a rotina o deixou. A aproximação nesses casos é preparada. A interação usa E e exige que o jogo selecione a pessoa correta. As 176 interações principais renderam 268 painéis, com 32 sequências diferentes de texto e opções. Houve 84 aproximações com caminhada, 88 posicionamentos antes e depois e quatro posicionamentos fora da festa para os moradores ausentes, com e sem a atividade concluída.
6. Para isolar a resposta ao resultado, registramos a conclusão pela mesma lógica que concede o recibo de cada atividade. A brincadeira em si é objeto do [ensaio das festas](../base/festas_atuais.gd). No perfil de memória, a primeira edição é concluída por essa lógica antes de preparar o dia correspondente do segundo ano. O ensaio de conversa não testa a persistência em disco desse recibo. As conversas dos oito postos foram comparadas no primeiro ano, no ano seguinte sem recibo e no ano seguinte com o recibo anterior.
7. Como controle, repetimos 14 perfis com o visitante colocado diretamente no ponto de conversa. As 28 sequências no meio do evento coincidiram com as obtidas caminhando. Repetimos as quatro festas no perfil com Aurora vencida a 60 atualizações por segundo. Nos oito postos, o maior desvio no horário de chegada foi **0,16 minuto do jogo** (cerca de 0,12 s de simulação). As oito sequências de texto e opções coincidiram. Dessa repetição vem a malha de alvos. A captura de texto comprova o que o painel disponibiliza, sem medir tipografia, animação, descoberta espontânea ou diversão percebida.

### Perfis preparados

| Perfil | Condição usada |
| --- | --- |
| `inicio` | Novo progresso com a regra normal de obtenção de ferramentas. Mudam apenas dia, horário e ponto inicial do observador. |
| `aurora` | Índice de missão 6, guardião vencido, ferramentas disponíveis e apresentações de Célia, Bento, Iara e Rony marcadas. Repetido no segundo ano sem recibo. |
| `refeicao` | Mesmo conjunto de marcadores, índice 14 e linhagem revelada, com a refeição ainda pendente. O adaptador verifica que a condição está ativa. |
| `retorno` | Índice 17, restauração assinalada e regresso ainda por concluir. O teste para na fala de Célia. |
| `memoria` | Mesmo perfil da Aurora no segundo ano, com recibo da primeira edição da festa correspondente. |
| `pedido` | Mesmo perfil da Aurora, com os pedidos s01, s02 e s06–s09 aceitos e materiais suficientes. Examina a prioridade da entrega de cada morador, sem realizá-la. |

Esses perfis isolam condições específicas. Não reconstituem todos os marcadores possíveis de uma campanha jogada até o capítulo indicado. O visitante fica na região da festa desde a manhã. Chegar de outra área, entrar no meio da janela, bloquear um caminho ou carregar um progresso feito no local pode produzir outros tempos. A hora da chegada ao posto e a primeira hora em que o ator está na região são registros separados.

### Reproduzir sem ocupar a tela

Repetimos as séries em pastas temporárias novas no Windows com Godot 4.7.2. Os três relatórios `falas.json`, `manha.json` e `posto_celia.json` tiveram os mesmos dados e o mesmo SHA-256 nas duas execuções. Isso comprova a reprodução das condições preparadas nesse ambiente. O diagrama foi gerado a partir dos dados do relatório consolidado e inspecionado visualmente.

Na raiz de uma cópia do projeto com os recursos importados, execute o [roteiro PowerShell](registrar-encontros.ps1). Ele aceita os caminhos do Godot de console e do Python, restaura as variáveis de ambiente ao terminar e deixa os relatórios em uma pasta temporária nova. O comando abaixo usa os executáveis disponíveis no computador do projeto.

```powershell
.\docs\evidence\e8_festivais\narrativa\registrar-encontros.ps1
```

O roteiro faz o ensaio da manhã seguinte, a série principal, a série de pedidos, o controle de aproximação e o controle de 60 atualizações. Acrescentar `-MorningOnly` executa apenas a comparação da manhã seguinte. A [consolidação](consolidar.py) exige que o painel abra com o interlocutor solicitado, que cada caminhada alcance o alvo e que todas as quatro amostras de conversa estejam presentes. Conserva uma cópia de cada sequência distinta e registra as referências no caso correspondente. Uma nova execução permite comparar diferenças sem escrever no arquivo histórico. Para refazer apenas o diagrama, o [gerador do mapa](alcance.py) aceita os caminhos de entrada e saída como argumentos e usa Matplotlib.
