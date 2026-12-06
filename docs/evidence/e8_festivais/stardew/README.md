# Duas festas em Pelican Town

Pesquisa jogada no Stardew Valley 1.6.15 (build 24356), com SMAPI 4.5.2, em 5 de dezembro de 2026 para o [BL-105.01](../../../21_backlog_producao.md). [Diário da etapa](../README.md) · [Primeira visita à caça no dia 13 da campanha contínua](../../e7_comparativo_20_dias/stardew/diario.md)

A caça aos ovos e a feira resolvem problemas diferentes de ritmo. Na primavera, o prefeito espera a fazendeira terminar o passeio, reúne os moradores, anuncia uma única corrida e entrega o prêmio em público. No outono, escolhemos como passar a manhã, entre mostrar um produto da fazenda, pescar, gastar fichas e visitar os expositores. A mesma praça se presta a ambas as festas porque mudam a disposição dos objetos, os assuntos entre os moradores e a decisão que encerra a visita.

## Condições da partida

Lina, da Fazenda Rosa, veio da manhã 21 da [campanha de referência](../../e7_comparativo_20_dias/stardew/diario.md). Dupliquei o save em perfis de teste, ajustei o calendário para o primeiro ano (13 da primavera e 16 do outono) e estabeleci saldo inicial de 3.500 ouros. O progresso e o inventário herdados são os da campanha de primavera. A feira foi vivida por uma iniciante com poucos produtos para expor. O ensaio inicial herdou a chuva do dia 21. Nos percursos de confirmação ajustei também o clima para ensolarado e usei a tradução brasileira. As alterações de calendário, clima e saldo foram feitas antes de carregar. O próprio jogo calculou os preços, pontuações, deslocamentos, prêmios e horários depois do carregamento.

As cópias rodaram em monitores virtuais Xvfb independentes no Linux, sem manipular a janela Steam nem o save da pessoa que joga. SMAPI observou os campos do jogo a cada quatro atualizações e, no ensaio de precisão da feira, a cada duas. O controlador consultou a posição, o mapa de colisões e os menus para caminhar com WASD, falar com alguém e clicar em uma escolha. Na pesca e na atividade de alvos, também leu pixels da tela para decidir quando agir. Os mapas de passagem e as posições dos ovos ajudaram a preparar a rota da caça. A captura da imagem e a amostragem do estado ocorreram em sequência, com diferença possível de alguns quadros. As imagens locais mostram a janela real do jogo em 1280 × 720. As linhas de diálogo abaixo são resumos nossos. Os resultados são de um agente com instrumentos de observação. Servem para comparar regras e situações, sem estimar a dificuldade que uma pessoa encontrará em uma primeira visita.

## Festival do Ovo, 13 da primavera

### Caminho da casa até a largada

| Momento | O que fizemos e o que aconteceu |
| --- | --- |
| Antes da abertura | Saímos de casa às 6h. No primeiro ensaio, a divisa leste do ponto de ônibus às 6h40 avisou que os moradores preparavam a festa. Lina continuou do mesmo lado. Usamos a lixeira da mochila para deixar três espaços para compras e recompensa. |
| Abertura | Esperamos o relógio passar até 9h e atravessamos o mesmo trecho. A praça temporária recebeu Lina no quadro (12, 54). Passeamos, compramos e começamos a cerimônia com o relógio ainda nas 9h. |
| Primeiro contato | O caminho chega perto da barraca e dos canteiros. A praça central usa duas mesas compridas com louças e comida, cestas pintadas, bancos, vasos floridos e um espaço aberto para as crianças. Os moradores ficam em grupos e também isolados nas beiradas. A mesma área aberta vira a largada. |
| Barraca | Chegando por trás do balcão, Pierre estranhou nos ver ali. Falar de frente abriu a loja. Conferimos flamingo de jardim (400), coelho de pelúcia (2.000), sementes de morango (100) e planta sazonal (350). A descrição da semente diz quando produzirá e que continuará dando frutos. |
| Compra | Compramos três pacotes de sementes de morango e um coelho. A mochila recebeu a pilha e o objeto decorativo. O saldo foi de 3.500 para 1.200, exatamente os 2.300 ouros gastos. A compra é independente do resultado da caça. |
| Adiamento | Falar com Lewis em (31, 66) abriu a pergunta sobre a prontidão de todos. Recusamos, continuamos livres na praça e pudemos aceitar falando com ele de novo. |
| Largada | A cena reposicionou o grupo no centro. Lewis anunciou a caça, explicou a tarefa e esperou o início. Ao devolver o controle, o jogo substituiu a espera por dois números no canto da tela, o tempo restante e os ovos recolhidos. O primeiro quadro observado mostrava 51 segundos e zero ovos. |

### Gente que dá sentido ao passeio

Interagimos com os 29 moradores presentes, contando Pierre na barraca e Lewis na organização. Os outros 27 têm uma fala individual confirmada em captura com o nome de quem falou. Cada linha abaixo corresponde a falantes identificados em jogo. Anotamos o conteúdo pelo que revela sobre o personagem ou a relação com o espaço. Os moradores conhecidos do trabalho aparecem como parentes, vizinhos e competidores.

| Quem | O que aprendemos na conversa |
| --- | --- |
| Penny, Jodi, Vincent, Jas | Penny percebeu semanas de expectativa, Jodi vê a alegria do filho, Vincent quer largar logo e Jas quer chegar antes dele. Os quatro descrevem a mesma expectativa por ângulos distintos. |
| Caroline, Abigail | Caroline lembra da filha pequena, Abigail ainda vive a busca como um tesouro. No desfecho em que perdemos, a vencedora tem nome, passado e uma motivação que já conhecíamos antes da largada. |
| Shane, Marnie | Ambos reconhecem as galinhas por trás dos ovos. Shane lembra o trabalho, Marnie apresenta a festa quase como anfitriã. |
| Pam, Leah | Pam comenta um ingrediente que acrescentou ao ponche. Leah aprecia a bebida e percebe a diferença. São duas metades de uma história que o jogador junta sozinho. |
| Gus, Clint, Linus | Gus preparou a comida ao longo de vários dias. Clint procura mais. Linus fala do isolamento e do prato que o traz à praça. A comida revela três relações com a comunidade. |
| Maru, Robin, Elliott, Marlon | Maru valoriza o pertencimento, Robin aproveita a folga para conversar, Elliott pensa em descansar do trabalho e Marlon faz questão de comparecer apesar da perna. |
| Evelyn, George, Haley | Evelyn recorda a tradição de muitos anos, George resmunga sobre o entusiasmo coletivo, Haley antecipa a Dança das Flores. Uma festa também pode anunciar a próxima pela voz de alguém. |
| Emily, Willy, Harvey | Emily conta que começou a pintar os ovos cedo, Willy admite que alguns esconderijos são bons demais, Harvey associa o produto à alimentação. Há trabalho antes da chegada da fazendeira. |
| Demetrius, Alex, Sam, Sebastian | Aparecem uma curiosidade sobre comer ovos, uma rotina alimentar, a alergia ao pólen e a lembrança de uma brincadeira com ovos podres. São comentários curtos que dificilmente seriam intercambiáveis. |

### Percursos e desfechos

- No primeiro ensaio entramos em conversa com Maru logo após a largada. O cronômetro chegou ao fim antes de conseguirmos retomar a coleta. Foi uma dificuldade do controlador ao tentar usar a mesma tecla para correr a prova e conversar. Em Lunavale, uma ação da prova que coincide com a interação social precisa ter prioridade explícita.
- Usamos um segundo percurso para inspecionar o cenário com pausas técnicas. Encontramos um ovo no quadro (21, 58) e o contador foi a um. Lewis reuniu todos, fez uma brincadeira sobre a velocidade das crianças e anunciou Abigail. Ela recebeu o prêmio. Lina voltou à fazenda sem chapéu.
- No terceiro percurso inspecionamos as posições dos objetos da prova numa pausa técnica inicial. A partir daí houve deslocamento e coleta por entradas normais dentro do tempo restante. A sequência de doze alvos saiu pelo oeste da praça, atravessou o sul, o cemitério e a margem do rio. O placar chegou a doze. Lewis fez o mesmo anúncio e chamou Lina. O chapéu de palha passou a ocupar um espaço da mochila e continuou lá depois de voltar à fazenda.
- No quarto percurso repetimos a compra e a caça inteira sem nenhuma pausa técnica. Seguindo o trajeto estudado, levamos doze ovos e restavam 5.248 ms no relógio após a última coleta. Às 22h, na fazenda, havia chapéu, pelúcia, três sementes e os mesmos 1.200 ouros. Colocamos o coelho ao lado da cama, vestimos o chapéu e dormimos. Às 6h do dia 14, a pelúcia continuava no quarto, o chapéu no personagem e as sementes na mochila. As três recompensas saíram da festa de formas diferentes, decoração, vestuário e material para cultivo. Não plantamos as sementes neste ensaio.
- A reprise da cerimônia nas duas condições torna a consequência inequívoca. Quem perde presencia o anúncio, encontra um rival que conheceu antes, mantém as compras e pode acompanhar o encerramento inteiro.

## Feira do Vale do Orvalho, 16 do outono

### Organização da praça

Às 6h20 vimos a mensagem de preparação na divisa. Entramos pelo mesmo caminho às 9h. As conversas e a troca de prêmios continuaram marcando 9h, mesmo depois de várias provas com cronômetros próprios. O trajeto se divide logo na entrada. A barraca de troca fica junto ao caminho de chegada. Antes das tendas, a máquina de força ocupa o meio-fio perto da área das exposições. As bancadas de produtores ficam lado a lado, diretamente diante de seus donos. Abaixo, as tendas listradas e a roda colorida cercam o centro de encontro dos moradores. A churrascaria fica ao norte, os animais ao leste e a vidente no cemitério ao sul. Os lugares afastados são anunciados por conversas durante o percurso. No canto superior esquerdo, a ficha com estrela distingue o saldo da feira do dinheiro comum à direita.

| Quem | O que a conversa faz pelo lugar |
| --- | --- |
| Caroline, Pierre, Marnie, Willy, Lewis | Caroline sabe o esforço de semanas do marido. Pierre elogia a própria exposição. Marnie duvida da sua. Willy chama nossa fazenda pelo nome e sugere usar o evento para apresentar seus produtos. Lewis explica onde montar a nossa e espera o aviso. |
| Robin, Demetrius, Leah, Clint, Marlon | Robin fala da tradição da carpintaria. Demetrius gostaria de vê-la reconhecida. Leah relaciona o ofício às próprias técnicas. Clint confessa orgulho pelo trabalho, Marlon percebeu a melhora das facas ao longo dos anos. Os estandes funcionam como retratos de quem já conhecemos. |
| Haley, Mago | Haley indica o cemitério e a vidente. O Mago, perto dela, fala de sua amizade com Welwick. A primeira fala dá direção e a segunda explica a relação da convidada com a vila. |
| Alex, Pam, Penny | Alex sente o braço depois do teste de força. Pam provoca quem vai pescar. Penny conta uma sequência de vitórias na roda. Os moradores parecem já ter experimentado aquilo que estamos prestes a jogar. |
| Gus, Elliott, George, Evelyn | Gus explica quem pagou o banquete. Elliott tenta conseguir a receita. George se anima com a carne, Evelyn sugere uma opção vegetariana. A churrasqueira tem uma história própria e até uma crítica. |
| Shane, Vincent, Linus | Shane comenta a docilidade dos animais, Vincent imita uma vaca, Linus se sente mais aceito entre eles. |
| Abigail, Maru, Jas, Harvey | Abigail procura o que fazer depois de ganhar os jogos, Maru comenta o molho, Jas levou uma bicada, Harvey percebe o contraste entre a criação de animais e a carne servida perto dali. Concluímos assim as conversas com os trinta moradores identificados na chegada. |
| Jodi, Emily, Sebastian, Sam | Jodi observa o palhaço com preocupação, Emily pensa em seguir a profissão, Sebastian sente a movimentação e Sam pergunta se a protagonista está se divertindo. |

### Colocar algo nosso na feira

1. Falamos com Lewis e ele explicou que separou uma bancada. Na praça, a bancada vazia no meio das exposições cheias serve como convite visual. Aproximar-se e interagir abriu uma grade de nove espaços e a mochila logo abaixo. Colocamos uma única chirívia no centro da grade.
2. Fechamos o menu. A chirívia apareceu também no centro da bancada de madeira no próprio cenário. Pierre e Marnie comentaram a expectativa de suas exibições. Lewis perguntou se já tínhamos terminado, com opção de esperar.
3. Após aceitar, vimos o prefeito circular entre os produtores. Ainda podíamos andar. Um aviso pediu para procurá-lo quando a avaliação terminou. A nota foi 14, quarto lugar. O saldo subiu de uma para 51 fichas. O prefeito lembrou que os produtos deveriam ser recolhidos.
4. Voltamos ao mesmo balcão, reabrimos a grade, transferimos a chirívia de volta à mochila e verificamos o item no inventário. O procedimento separa claramente emprestar um produto para mostrar, receber a recompensa e levar a exposição para casa.

### Barracas

| Atividade | O que ocorreu |
| --- | --- |
| Força | A placa e a barra estão ao lado de um funcionário que convida a testar a força. O cursor da barra oscila até o clique. O jogo classificou as tentativas com comparações como papelão, argila endurecida, javali e cenoura. Acertar exatamente o mínimo rendeu uma reação divertida e uma ficha. O jogo reconhece um resultado curioso até na extremidade mais fraca. |
| Pesca | A entrada custa 50 ouros, com confirmação. Um tanque cercado, adornado com pedras, algas e vitórias-régias, isola o desafio do movimento da praça. O relógio próprio começa próximo a 1min40. No ensaio sem capturas, a tela final apresentou pontuação, quantidade de peixes, bônus de perfeição e ausência de recompensa. |
| Alvos | A entrada custa 50 ouros. Os alvos são coloridos e cruzam o campo em alturas diferentes. Pontuação, tempo e precisão ficam na tela durante a rodada. O resultado final reapresenta precisão e acertos, calcula o bônus e só depois entrega as fichas. |
| Roda | Falar com o responsável permite escolher laranja, verde ou desistir. A pergunta seguinte é a quantidade de fichas, ajustável por setas ou digitando. A animação mantém a tenda ao fundo. A primeira aposta, 26 das 51 fichas no verde, deixou 25. Prosseguimos pelo mesmo lado, arriscando aproximadamente metade do saldo. Em doze giros foram dez ganhos e duas perdas, com 808 fichas ao fim. É o resultado dessa sequência, sem inferência de probabilidade. |
| Vidente | Seguindo a dica de Haley, chegamos a Welwick, ao lado do Mago em uma tenda no cemitério. A leitura custa 100 ouros. A previsão passou de uma sala luxuosa e solitária à imagem de uma família vista de fora e, depois, à tranquilidade de pescar. A vidente encerrou afirmando que as escolhas podem mudar esse futuro. A visita foi opcional e não alterou as fichas. Não variamos a amizade para verificar se outra relação mudaria a previsão. |
| Comida | A churrasqueira fica fora do núcleo de provas, perto de mesas postas e moradores comentando a comida. Gus explica que é gratuita. Após a interação, Lina ergueu um hambúrguer na rua. No mesmo momento, o dinheiro permaneceu em 3.100 e as fichas em 808. |
| Animais | O recinto tem duas galinhas, vaca e bezerro, porco e leitão. Crianças circulam nos corredores entre os cercados. Jas, Vincent, Shane, Linus e Harvey falam dos animais por motivos diferentes. A reação específica de cada bicho ao toque ficou sem confirmação. |

### Evoluir dentro de uma mesma visita

| Barraca e condição | O que o placar mostrou | Mudança na carteira |
| --- | --- | --- |
| Pesca sem capturas | Zero pontos, zero peixes, sem bônus de perfeição. O custo de entrada já havia sido descontado. | 0 fichas |
| Pesca com uma captura | Houve pontuação durante a rodada, e o saldo foi confirmado após a volta à praça. | +24 fichas |
| Pesca com cinco capturas | 127 pontos, cinco peixes e 20 pontos de bônus de perfeição. A soma apareceu como 147 antes da recompensa. | +180 fichas, de 24 a 204 |
| Alvos, primeiro ensaio | 14 pontos e 10 acertos em 34. O jogo mostrou 30% e nenhum bônus. | 0 fichas |
| Alvos, percurso de confirmação | 38 acertos em 52. O jogo mostrou 75%, multiplicador de 1,5 e pontuação final 93. | +74 fichas, de 204 a 278 |

Nas cinco primeiras entradas de pesca da visita principal, o agente aprendeu onde se posicionar, como lançar no tanque, perceber a fisgada e abrir a barra. Terminou a sequência sem fichas novas. Em outra cópia com os mesmos atributos, acrescentamos observação do avanço e do movimento do peixe para corrigir o controle. Houve uma captura na primeira rodada e cinco na seguinte. Na segunda rodada de alvos, acompanhamos o movimento das figuras na tela. O resultado foi melhor. As confirmações ocorreram com entradas de mouse no jogo, sem alterar o placar. As porcentagens de precisão na tabela são as que a interface exibiu.

Os resultados ensinam algo que um simples total esconde. Quando a tela enumera cada parcela, o jogador entende o que teria de fazer para melhorar. A métrica da tarefa e o bônus de habilidade têm papéis claros. Essa distinção também permite manter uma recompensa de participação mesmo quando a pessoa não consegue o bônus.

### Dois balcões, duas moedas

1. O vendedor de fichas no centro pede 50 ouros pela unidade. Compramos três. O dinheiro caiu de 3.100 para 2.950 e as fichas subiram de 808 para 811. A presença dos dois saldos durante a feira ajuda a entender qual operação ocorreu.
2. O balcão de chegada, em (17, 52), troca fichas por produtos. Percorremos a lista completa dessa visita, inclusive as linhas abaixo da dobra.

| Produto | Fichas |
| --- | ---: |
| Girassóis secos | 100 |
| Fedora | 500 |
| Espantalho raro | 800 |
| Fruta-estrela | 2.000 |
| Ticket de prêmio | 1.000 |
| Tapete verde claro | 500 |
| Café expresso triplo | 400 |

3. Tentamos comprar a fruta com 811 fichas. O preço estava apagado, os dois saldos e a mochila permaneceram iguais. Compramos o espantalho, que custou 800. A mochila recebeu uma unidade e sobraram onze fichas. Esses preços e produtos pertencem ao primeiro ano dessa visita. Não examinamos o estoque dos demais anos nem todas as lojas do jogo para verificar exclusividade absoluta.

### Saída e dia seguinte

Ao tocar a borda oeste da praça, a confirmação avisou que sair encerraria a feira. Cancelamos e voltamos a andar com onze fichas, ainda às 9h. Ao aceitar na segunda aproximação, voltamos diretamente à fazenda às 22h, com a chirívia recolhida, o espantalho e os 2.950 ouros. As onze fichas ainda estavam no estado interno nessa noite, sem contador de feira na tela. Depois de dormir, o estado registrou zero fichas e o espantalho continuava na mochila. No dia 17 instalamos o objeto em (62, 17) na fazenda. O prêmio sobreviveu à saída e à virada do dia, a moeda temporária expirou.

A primeira tentativa de colocar o espantalho em área ocupada no escuro manteve o item na mochila. Com luz, foi possível escolher um quadro livre. Para Lunavale, uma lembrança de festa que pode ser usada no dia seguinte dá sentido ao retorno à rotina, sobretudo se houver uma indicação visual clara da área de colocação.

### Quando a compra muda a personagem

Na visita de confirmação, partimos das 278 fichas obtidas na pesca e nos alvos. Mais 22 giros levaram o saldo a 2.000. No meio da sequência, ele caiu de 715 até 41 após oscilações. A mesma estratégia que havia permitido comprar o espantalho em doze giros custou bem mais tempo nesta visita. Esse contraste recomenda cuidado ao atrelar uma recompensa essencial a uma atividade de sorte.

Com o saldo exato, compramos a fruta-estrela. A loja fechou, Lina ergueu a fruta, o jogo citou a preferência pessoal cadastrada como Chuva e anunciou o aumento de energia. Ao reabrir o balcão, a fruta já havia saído da lista. Voltamos à fazenda, dormimos e conferimos o arquivo salvo. A energia máxima passou de 270 para 304, ganho de 34 preservado no dia seguinte. [Valores e identificação dos saves](energia.jsonl). Uma recompensa especial pode mudar a personagem e evocar algo que ela própria escolheu no começo da história. Em Lunavale, a estante pode refletir o desenho feito pelo jogador sem tornar essa memória obrigatória para quem perdeu a edição.

## O que vale construir em Lunavale

As propostas abaixo partem das situações jogadas. São decisões de desenho a testar, sem reproduzir os jogos ou diálogos de Pelican Town.

| Situação observada | Aplicação própria | Como conferir na campanha |
| --- | --- | --- |
| A divisa reage à montagem, depois se abre | Anunciar a festa na rotina e permitir perguntar sobre horário, local e atividade. Se a montagem bloquear uma passagem, indicar quando abre e manter as outras rotas úteis. | Chegar cedo, durante a festa e tarde pelo mesmo caminho. Na véspera, conferir uma fala ou sinal da preparação. |
| O cenário muda de arranjo conforme a vocação da festa | Reservar um marco visível já na chegada, um caminho contínuo até a atividade e espaços de descanso entre grupos. A cor distintiva pode repetir-se em tecidos, luminárias, produtos e embalagem do prêmio. | Com o HUD oculto, observar a entrada e o centro. Deve ser possível apontar a atração e percorrer a passagem com a colisão normal. |
| A primeira fala de um morador pode anunciar outro lugar | Escrever pelo menos uma dupla de falas ligadas por um objeto ou acontecimento. Quem precisa de um material comenta isso perto da oficina, quem o forneceu conta de onde veio. | Ouvir as duas na ordem inversa, com a história no começo e avançada. A sequência deve funcionar sem pressupor que já vimos a outra conversa. |
| Um duelo pode resolver uma história que começou numa fala opcional | Se o jogador perder, permitir que o morador mais interessado conquiste algo em cena. Quem participou leva uma memória da festa. Um resultado melhor pode revelar outra reação ou acabamento. | Completar com zero e com boa pontuação. Ver quem recebeu o prêmio, o que entrou na mochila e qual fala muda depois. |
| O prefeito aguarda o consentimento antes de reunir a praça | Separar a opção de conversar da decisão de começar uma prova que encerra a visita. Na pergunta, deixar claro o que ficará indisponível. | Cancelar, comprar, voltar, começar. A recusa preserva estoque, interlocutores, progresso e movimento. |
| A grade da exposição tem correspondência exata com a rua | Quando a pessoa escolhe um objeto ou define um arranjo, mostrá-lo no mundo. Um detalhe criado pelo jogador pode ficar na vila após a festa de história, quando fizer sentido para a campanha. | Escolher duas variações em saves distintos e comparar o cenário depois de fechar o menu. Garantir que o empréstimo seja devolvido ou que o consumo seja explícito. |
| A caça é uma corrida única, a feira oferece atividades independentes | Variar a ordem e a duração. Uma festa pode ter cerimônia curta, outra pode deixar a pessoa circular entre barracas. A atividade sazonal deve envolver uma decisão ligada ao ofício local. | Repetir o minijogo quando a regra permitir, sair sem jogar e tentar voltar. Nenhuma rota deve duplicar o prêmio anual por acidente. |
| Uma semente e um brinquedo dão utilidades diferentes à compra | Oferecer algo que mude a rotina e uma lembrança reconhecível fora da praça. Especificar preço, efeito, moeda e quantidade antes de confirmar. | Entrar com saldo exato, sem dinheiro e com mochila cheia. Confirmar a compra uma vez, ver o desconto e a entrega, conferir o item depois de dormir e carregar. |
| O relógio social e o da prova têm funções distintas | Deixar o passeio sem a pressão de uma contagem regressiva. Mostrar o tempo só quando ele for uma regra da atividade. Usar aviso visual junto de qualquer sinal sonoro relevante. | Abrir conversa longa, trocar de dispositivo, pausar e voltar. A largada deve devolver o controle antes de iniciar a contagem. |
| A festa devolve o jogador a uma hora e lugar previsíveis | Anunciar a volta ao confirmar a saída. Diferenciar abandonar o passeio, cancelar e concluir uma atividade. Restituir as rotinas e registrar a consequência narrativa uma vez. | Sair por cancelamento e por conclusão. Conferir local de retorno, hora, moradores, mochila e diário. Testar a passagem de ano para distinguir lembrança permanente de estoque anual. |

## Registros e repetição

[Quadros e estados](quadros.jsonl) · [Disposição na chegada](disposicao.jsonl) · [Conversas confirmadas](conversas.jsonl) · [Tentativas e saldos](tentativas.jsonl) · [Verificador](conferir.py)

Os identificadores dos quadros são também os nomes dos pares PNG e JSON no arquivo local da máquina da pesquisa, em `%LOCALAPPDATA%\LunavaleQA\estudo-festas-20261205`. O repositório guarda posições, valores observados e impressões SHA-256 dos originais. As imagens, transcrições completas, saves e arquivos do Stardew permanecem locais. Cada linha em `conversas.jsonl` leva a uma captura em que o nome do falante foi lido pelo jogo. Interações de loja ou de escolha sem ator identificado têm registro separado em `quadros.jsonl`. Em `disposicao.jsonl`, a posição é a da chegada, antes dos personagens se deslocarem.

| Identificador | Condição |
| --- | --- |
| `ovo` | Ensaio de entrada, chuva herdada, compra e adiamento |
| `ovo2` | Percurso social e inspeção da caça com pausas, um ovo |
| `ovo3` | Estudo das posições, pausa na largada, doze ovos |
| `ovo4` | Repetição de toda a ação sem pausas, compra, doze ovos, decoração, equipamento e manhã seguinte |
| `feira` | Primeiro reconhecimento da loja. Os preços documentados vêm da repetição em português |
| `feira2` | Passeio, avaliação, força, pesca, alvos, roda, vidente, troca, saída e manhã seguinte |
| `feira3` | Ensaios adicionais de habilidade com melhor controle, contabilizados separadamente |

### Como conferir os resultados

Na raiz do projeto, a primeira chamada confere as relações entre registros sem precisar do Stardew. Na máquina da pesquisa, a segunda também verifica o conteúdo de cada estado original e a identidade das capturas. O teste dos arquivos lê os valores já registrados. Para inspecionar a arte, abra os PNGs pelo identificador.

```powershell
python -X utf8 docs/evidence/e8_festivais/stardew/conferir.py
python -X utf8 docs/evidence/e8_festivais/stardew/conferir.py --originais "$env:LOCALAPPDATA\LunavaleQA\estudo-festas-20261205"
```

- **Primavera.** Compare `ovo4-antes` e `ovo4-chegada`, veja `ovo3-banquete` para a distribuição, `ovo4-barraca` e `ovo4-cesta` para a compra. Compare `ovo2-premiacao-3` com `ovo4-premiacao-3`. Termine em `ovo4-retorno`, `ovo4-vestido2` e `ovo4-dia-seguinte`.
- **Outono.** Siga `feira2-chegada`, `feira2-quiosques`, `feira2-animais`, `feira2-prato-0` e `feira2-vidente-vista`. Compare `feira2-exposicao-vazia`, `feira2-exposicao-rua`, `feira2-premio` e `feira2-recolheu`. Para os placares use `feira3-pesca2-janela-35`, `feira3-pesca2-janela-36`, `feira2-alvos-final-15` e `feira3-alvos-placar-9`. A troca e a saída estão em `feira2-troca-loja`, `feira2-troca-espantalho`, `feira2-saida-prompt`, `feira2-retorno` e `feira2-instalado`.

### Como refazer a visita em uma partida própria

Os horários e casos abaixo são um roteiro de repetição para a versão testada. Para usar uma cópia particular do jogo em outra máquina, veja o [ambiente da pesquisa anterior](../../e7_comparativo_20_dias/stardew/README.md) e a [bancada de controles](../../../../tools/stardew_benchmark/README.md). É possível repetir as decisões em partida normal nos dias correspondentes. As datas e o clima aqui foram preparados para isolar cada caso. As coordenadas usam o quadro do chão e têm origem no canto superior esquerdo do mapa, com X para a direita e Y para baixo.

1. Em cada dia, sair pela porta da casa, seguir a leste até o ponto de ônibus, tocar a borda da vila cedo e de novo às 9h. A praça recebe a personagem em (12, 54). Ao comparar imagens, usar dia claro.
2. Na primavera, reservar três espaços na mochila e 2.300 ouros. Comprar os três pacotes e o coelho no balcão (21, 53). Ouvir as famílias e falar com Lewis em (31, 66). Recusar uma vez e voltar para aceitar.
3. Depois do sinal, passar ao lado dos quadros (21, 58), (16, 66), (15, 76), (41, 75), (38, 87), (50, 92), (45, 102), (54, 106), (53, 85), (65, 90), (74, 92) e (70, 96), interagindo com cada ovo. A sequência completa funcionou neste mapa e ano. Em outro ensaio, recolher só um. Anotar o anúncio, mochila e hora em casa em ambos. No caso de vitória, tentar colocar a pelúcia e vestir o prêmio antes de dormir.
4. No outono, levar uma chirívia comum, dois espaços vazios e dinheiro para pagar as barracas. Na máquina junto ao quadro (30, 56), experimentar o mínimo. Em (38, 59), colocar a chirívia no centro do mostrador e avisar Lewis. Esperar o aviso de julgamento, procurar Lewis, recolher o produto.
5. As atividades ficam em (24, 70) para a pesca, (23, 62) para os alvos, (33, 70) para a roda e (47, 87) para a vidente. Comparar uma rodada fraca e outra melhor, anotando os números em cada etapa do placar. Os giros podem produzir outra sequência. Se o saldo for diferente, conferir a mudança de cada jogada sem exigir o mesmo total.
6. Comprar fichas em (35, 65) e verificar o estoque em (17, 52). Tentar uma compra acima do saldo e outra acessível. Sair pela borda oeste, cancelar e então confirmar. Verificar hora, itens e fichas nessa noite e após dormir.

### Limites da leitura

A visita é de primeiro ano, solo, com calendário ajustado em cópias de um save. A preparação deixa de fora a espera entre estações e os convites na véspera. A hora de encerramento da janela de entrada, os eventos de anos seguintes, as mudanças por amizade, o valor exato que separa vitória e derrota na caça e a distribuição probabilística da roda ficaram sem ensaio específico. A conferência após dormir acompanhou a virada do dia em jogo. O desempenho da simulação em monitor virtual variou, por isso a referência de tempo é o relógio da atividade. O som estava desativado. As observações sobre atmosfera dizem respeito à imagem, ao movimento, à escrita e ao uso do espaço. O [estudo de depoimentos](../narrativa/README.md) cobre a experiência descrita pelos jogadores.

