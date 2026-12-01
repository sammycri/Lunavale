extends RefCounted
## Ordinary encounters in the expansion. Authored story and station dialogue
## can take precedence. The four lines cover work, a pause, travel and birthdays.
const LINES := {
	"celia": [
		"Se encontrar uma caneca no parapeito da praça, é minha. Deixo água ali para quem chega com sede.",
		"Senta um pouco. Se alguém perguntar pela toalha da mesa, ela está de molho.",
		"Vou passar pela cozinha. Se for à praça primeiro, vê se deixaram a cesta no banco.",
		"Hoje é meu aniversário. A Dora me fez prometer que outra pessoa corta o bolo.",
	],
	"bento": [
		"Quando um cabo afrouxa, a pancada começa a voltar para o pulso. Traz aqui antes de partir.",
		"Deixei o martelo na bancada. Por enquanto, tudo que preciso segurar é a caneca.",
		"Estou levando as medidas comigo. As peças pesadas ficam para depois.",
		"Faço aniversário hoje. Fechei a forja um pouco mais cedo. O ferro aguenta.",
	],
	"iara": [
		"A água escurece primeiro junto às estacas. É por ali que eu começo a procurar a linha.",
		"Hoje já fiz a minha parte. Se algum peixe quiser me ver, sobe por conta própria.",
		"Vou pelo lado de terra. A margem parece firme até você enfiar a bota.",
		"Faço aniversário hoje. Se eu voltar com um peixe pequeno, ele não precisa saber da comemoração.",
	],
	"nilo": [
		"Separei os envelopes de nabo por safra. Os da frente germinaram primeiro no meu teste.",
		"Hoje eu consegui sair sem a lista de estoque. Voltei para buscar a lista de compras.",
		"Preciso deixar estes pacotes longe do sereno. Papel úmido perde a etiqueta primeiro.",
		"É meu aniversário. Eu anotei no calendário do caixa e ainda assim a Célia me pegou de surpresa.",
	],
	"dora": [
		"Se sentir cheiro de cebola, espere mais um pouco. Quando começar a cheirar doce, pode vir provar.",
		"Vou comer enquanto está quente. Passei a manhã dizendo isso aos outros.",
		"Se o Téo perguntar, estou levando a travessa de volta. A colher pode ficar com ele.",
		"Hoje é meu aniversário. O Téo me pediu uma receita que eu pudesse comer sem precisar fazer.",
	],
	"amelia": [
		"A data no canto foi escrita a lápis. A do carimbo é de quando o papel chegou aqui.",
		"Trouxe um livro que posso fechar no meio. Os registros continuam no arquivo até eu voltar.",
		"Estou levando o papel junto ao corpo. Com vento, uma dobra velha abre de uma vez.",
		"Meu aniversário consta em dois registros. Por sorte, os dois concordam.",
	],
	"lia": [
		"Primeiro desenho o contorno das asas. A cor muda conforme o inseto vira para a luz.",
		"Deixei o caderno aberto na última página. Essa vai ficar só para desenhos sem legenda.",
		"Passa devagar por ali. Se uma borboleta pousou na trilha, vale esperar que ela escolha sair.",
		"Faço aniversário hoje. Reservei uma página para desenhar só o que aparecer de surpresa.",
	],
	"teo": [
		"Fiz um desenho da praça. Minha mãe disse que o poço ficou enorme. É que desenhei de perto.",
		"O caso de hoje já acabou. Agora estou decidindo se guardo a pista ou se ela vira brinquedo.",
		"Se você for para a praça, vai pela sombra. É o caminho que eu marquei no meu mapa.",
		"É meu aniversário! Hoje eu posso escolher qual pedaço do bolo vem primeiro.",
	],
	"otavio": [
		"Ouça o cabo desde o posto. Se o guincho perder o ritmo, pare antes de subir.",
		"Estou de folga por alguns minutos. A chamada do turno fica para quem assumiu o livro.",
		"Deixe o meio do caminho livre. Quem carrega pedra não enxerga os pés.",
		"Hoje é meu aniversário. O pessoal do turno lembrou antes de eu abrir o livro.",
	],
	"mara": [
		"Quero ver se a linha muda de azul perto da janela. A pedra molhada engana um pouco.",
		"Guardei o disco. Agora dá para ouvir se algum pássaro se atreve a cantar perto dos trilhos.",
		"Estou levando uma amostra no bolso. Eu embrulho uma por vez, senão elas riscam umas às outras.",
		"Faço aniversário hoje. Separei uma pedra que gostei só da cor. Foi um bom motivo para guardar.",
	],
	"rui": [
		"Escrevo primeiro quem recebe. Se a caixa voltar, pelo menos sei a quem perguntar.",
		"Já deixei a carga no apoio. Agora vou testar quanto tempo eu consigo passar sem contar volumes.",
		"Se ouvir a carroça, dá espaço nas curvas. Do banco eu não consigo ver quem chegou pelo lado.",
		"Hoje é meu aniversário. Aceito que cuidem da entrega. Fico só com a parte de receber.",
	],
	"nara": [
		"Deixo uma volta a mais na amarra quando a água sobe. Ela ainda precisa soltar com a mão molhada.",
		"Se a corda já está firme, eu posso largar a ponta. Estou ficando melhor nisso.",
		"Vou dar a volta pela terra. A ponta do píer pode esperar até a próxima ronda.",
		"Hoje faço aniversário. Combinei com Iara de ficar na margem e deixar os outros escolherem o passeio.",
	],
	"gaspar": [
		"Este nó aprendi com uma vizinha. A versão em que foi no meio da tempestade eu inventei depois.",
		"Faz tempo que o chá está pronto. O que leva uma eternidade mesmo é eu chegar ao fim de um caso.",
		"Vou avisando que a história fica pela metade se você me perguntar enquanto eu ando.",
		"Faço aniversário hoje. O número certo eu sei. O que conto na taverna já passou do dobro.",
	],
	"sora": [
		"Anotei primeiro a direção. Se eu escrever só que a luz era bonita, amanhã não consigo comparar.",
		"Fechei o caderno por enquanto. Quero olhar a água uma vez sem contar nada.",
		"Vou deixar os papéis longe da umidade. O que ainda falta medir fica para depois.",
		"Hoje faço aniversário. Pensei em anotar a hora em que eu ia esquecer de comemorar.",
	],
	"ema": [
		"Deixo a manta com a dobra para cima. Se alguém entrar com as patas molhadas, ainda sobra um lado seco.",
		"Vim tomar ar. Se você precisar de alguma coisa, espera eu terminar de escutar a água.",
		"Estou indo devagar por causa das tábuas. Tem uma que cede perto da borda.",
		"É meu aniversário. Hoje eu aceitei que trouxessem a sopa pronta. Foi difícil ficar fora da cozinha.",
	],
	"davi": [
		"Quando o apoio pega só numa ponta, a tábua bate. Dá para achar o desnível pelo som.",
		"Sem o serrote fica mais fácil ouvir a água. Hoje ela está passando mais perto da margem.",
		"Vou pela trilha larga. Com madeira no ombro, eu preciso ver as duas pontas.",
		"Faço aniversário hoje. Alguém me fez uma cadeira e eu consegui sentar antes de conferir os encaixes.",
	],
	"rony": [
		"Registro primeiro o que encontrei. O título heroico pode esperar a tinta secar.",
		"Em nome da Guarda, declaro um intervalo. Se aparecer ensopado, a decisão já está tomada.",
		"Com licença, cidadão. Estou de passagem. Se eu pisar na poça, finja que fazia parte da patrulha.",
		"Hoje é meu aniversário. Aceito saudações formais, informais e servidas numa tigela.",
	],
	"joana": [
		"As ervas menores ficam na frente. Assim quem chega com a mão ocupada consegue pegar sem derrubar o pote.",
		"Hoje eu fechei a lista antes de escolher quem ainda precisava de ajuda. Agora é a vez da janela.",
		"Vou entregar isto primeiro. Se passar pelo posto, deixa a porta só encostada.",
		"Hoje faço aniversário. Dora me trouxe comida e não me deixou ajudar a pôr a mesa.",
	],
	"flora": [
		"Este broto precisa de sombra na primeira semana. Quando a segunda folha firmar, eu mudo a bandeja.",
		"Parei para olhar as flores que nasceram fora do canteiro. Não fui eu que escolhi onde ficariam.",
		"Vou pelo caminho da sombra. A bandeja seca muito depressa se eu atravessar onde bate sol.",
		"Faço aniversário hoje. Escolhi um vaso só porque gostei dele. A planta eu decido outro dia.",
	],
	"caio": [
		"Se quiser ver a entrada da colmeia, fica um passo de lado. Elas sabem por onde voltar.",
		"Estou ensaiando explicar uma coisa sem começar com vinte detalhes. Posso fazer mais uma tentativa depois?",
		"Vou passar bem devagar. Se eu não me apressar, consigo ver se tem alguém voando baixo.",
		"É meu aniversário. Ensaiar um obrigado foi fácil. Dizer pessoalmente é que demora um pouco.",
	],
	"sol": [
		"Se o desenho e a trilha não concordarem, eu volto ao trecho. O papel fica para corrigir depois.",
		"Estou desenhando um lugar que não preciso visitar. É bom fazer um mapa sem hora de voltar.",
		"Vou conferir a próxima bifurcação. Posso apontar a última que vi se você estiver procurando o caminho.",
		"Hoje faço aniversário. Marquei um ponto para parar no mapa. Pela primeira vez ele não tem seta.",
	],
	"ines": [
		"Colha só as vagens que abrem com o polegar. As outras ainda têm tempo aqui.",
		"Sentei. A cesta pode ficar meio vazia até amanhã.",
		"Vou pelas pedras. Assim sobra lugar na trilha para quem está vindo com a cesta cheia.",
		"Hoje é meu aniversário. Trouxeram uma cadeira para a varanda. Foi o que pedi.",
	],
	"clovis": [
		"Anotei a diferença entre uma ferramenta fora do lugar e uma ferramenta que alguém pretende usar.",
		"O intervalo foi sugestão minha. Estou verificando quanto consigo apreciar a luz sem medir a duração.",
		"Vou liberar a passagem. Meu corpo ocupa mais espaço quando eu calculo errado o giro.",
		"Hoje é a data que escolhi para comemorar. Fico contente que a tenha anotado também.",
	],
	"baltazar": [
		"Quando faltam número e nome, eu pergunto pelo batente. Quase sempre alguém lembra a cor.",
		"Deixei a bolsa no chão. Se alguém trouxer um envelope, eu ainda sei onde o guardar.",
		"Vou pelo caminho de sempre. Se precisar me alcançar, encontro você na próxima parada.",
		"É meu aniversário hoje. Recebi uma carta com meu próprio nome e mesmo assim conferi o endereço.",
	],
}

const REQUEST_LINES := {
	"s01": {"accepted": "Ainda falta nabo para a horta da praça. Quando juntar cinco, passa aqui.",
		"ready": "Trouxe os cinco nabos? Eu mostro em que mesa vamos separar as sementes.",
		"completed": "Reabri a horta a leste do poço com a ajuda dos seus nabos. Passe lá para ver os canteiros."},
	"s02": {"accepted": "Preciso dos seis cobres para fazer as peças de reparo. Guarda os minérios secos.",
		"ready": "Se tem os seis cobres, posso conferir e dar baixa no pedido agora.",
		"completed": "Já separei o cobre para os reparos. Tinha duas ferramentas esperando por ele."},
	"s06": {"accepted": "Ainda faltam peixes para o jantar. Três bastam. O tamanho que entrar na panela serve.",
		"ready": "Os três peixes estão aí? Posso receber antes de a Dora esquentar a frigideira.",
		"completed": "A Dora já recebeu os peixes do jantar. Eu fiquei com a tarefa fácil de comer."},
	"s09": {"accepted": "O patrulheiro pede dois ensopados. Um é para depois da volta. Se sobrar.",
		"ready": "Por decreto da minha barriga, posso receber os dois ensopados agora.",
		"completed": "Os dois ensopados foram registrados. Fiz a patrulha toda sem discutir com a barriga."},
	"s12": {"accepted": "Faltam os vaga-lumes para a aula. Depois das seis, dá para observar um de cada vez na margem.",
		"ready": "Você encontrou os três. Posso anotar a observação para mostrar à turma?",
		"completed": "A turma já tem uma página sobre os vaga-lumes. Na próxima aula, vou pedir o desenho antes de dar a explicação."},
}
const TOPICS := {
	"celia": [
		["Ajudar com a mesa", "Pode deixar as canecas juntas. A Dora sempre lava primeiro as que encontra no caminho."],
		["Sentar ao lado dela", "Pode chegar mais para cá. A outra ponta do banco ainda pega vento."],
		["Perguntar da cesta", "É de vime escuro, com a alça remendada. Se achar, deixa na cozinha. Obrigada."],
	],
	"bento": [
		["Perguntar sobre o cabo", "Num encaixe bom, você bate e só sente o golpe uma vez. Se vibrar depois, traga de volta."],
		["Comentar a folga", "O mais difícil foi parar com uma peça pela metade. Amanhã ela ainda vai estar no mesmo lugar."],
		["Perguntar pelas medidas", "São da dobradiça da praça. O buraco de cima é mais estreito. Anotei antes que alguém arredondasse no olho."],
	],
	"iara": [
		["Perguntar sobre as estacas", "Repare de que lado se juntam as folhas. A corrente leva a isca pela mesma faixa."],
		["Ficar um pouco em silêncio", "Pode ficar. Se a gente tiver assunto depois, o silêncio devolve."],
		["Perguntar pelo caminho seco", "Segue um passo atrás da linha escura da margem. O saibro firme tem uma cor mais clara."],
	],
	"nilo": [
		["Entender as safras", "A data está no verso. Guarde o envelope que der certo na sua terra e me conta qual foi."],
		["Perguntar pela lista de compras", "Passei metade da tarde somando grãos que eram para o jantar. Acho que cozinhar é mais rápido."],
		["Comentar as etiquetas", "As de papel pardo mancham menos. Escrevo grande porque nem todo mundo guarda os óculos no bolso."],
	],
	"dora": [
		["Perguntar pelo ponto da cebola", "A primeira cor vem nas bordas. Mexe uma vez e abaixa o fogo. Dá para ouvir a diferença."],
		["Deixar Dora comer em paz", "Obrigada. Se eu levantar para servir alguém, pode me lembrar onde está meu prato."],
		["Perguntar se Téo pode ajudar", "Pode levar a colher e provar depois. Travessa quente ainda é comigo."],
	],
	"amelia": [
		["Comparar as duas datas", "A lápis indica a lembrança de quem escreveu. No catálogo, guardo ambas com a origem de cada uma."],
		["Perguntar pelo livro", "É uma história de viagem. Pulei a lista de cidades e gostei muito mais do viajante."],
		["Abrir espaço para o papel", "Obrigada. Ele já chegou até aqui inteiro. Vou guardá-lo assim antes de tentar ler."],
	],
	"lia": [
		["Perguntar pelo desenho", "Deixo uma margem para traçar de novo. Às vezes confundo a sombra da asa com uma segunda asa."],
		["Olhar a página livre", "Pode desenhar aqui. Assinamos só se quiser. Hoje eu quero guardar a tentativa inteira."],
		["Dar espaço à borboleta", "Isso. Se ela mudar de flor, você vai conseguir ver a parte de baixo das asas."],
	],
	"teo": [
		["Ver o desenho da praça", "Aqui é o poço. Coloquei a corda do lado de fora porque no desenho dá para olhar de cima."],
		["Perguntar pela pista", "É uma pedrinha redonda. Minha mãe disse que vira brinquedo se eu lembrar onde achei."],
		["Perguntar pela sombra", "A sombra muda de lado depois do almoço. Fiz duas setas para ninguém precisar adivinhar."],
	],
	"otavio": [
		["Perguntar pelo ritmo do guincho", "O intervalo entre os estalos tem de ser igual. Se ouvir dois seguidos, espera no chão."],
		["Deixar o livro com o turno", "Já avisei quem pegou. Demorei mais para largar o lápis do que para explicar a chamada."],
		["Dar passagem à carga", "Pela esquerda serve. Mantenha a saída livre. Quem vem atrás pode estar com uma carga maior."],
	],
	"mara": [
		["Perguntar sobre a cor", "Seca ela puxa para cinza. É essa faixa azul que eu quero deixar sem polir."],
		["Escutar perto dos trilhos", "Ouvi dois chamados parecidos. O segundo veio de mais longe. Quero saber se era resposta."],
		["Perguntar pelo embrulho", "Uso dois panos quando tem uma ponta solta. A última amostra chegou inteira por causa do segundo."],
	],
	"rui": [
		["Perguntar pela etiqueta", "Ponho o destino nos dois lados. Depois de uma curva ruim já devolvi uma caixa pelo lado errado."],
		["Arranjar um lugar para a pausa", "Cabe um banco aqui? Pergunto porque, se couber, eu sempre quero levar um."],
		["Dar espaço na curva", "Valeu. No próximo trecho dá para ver a estrada inteira. Se for por lá, eu espero você passar."],
	],
	"nara": [
		["Pedir que mostre a volta", "A alça fica por cima. Assim, quem está no cais pode puxar sem enfiar os dedos entre corda e madeira."],
		["Deixar a corda descansar", "Vou olhar de longe só uma vez. Depois disso, você me lembra que combinei de parar."],
		["Perguntar pela ponta do píer", "As duas últimas tábuas molham quando passa vento forte. Dá para ver dali mesmo."],
	],
	"gaspar": [
		["Ouvir a versão sem tempestade", "Ela estava sentada ao sol. Eu fiquei na sombra e levei três tardes para acertar aquele nó."],
		["Dar tempo para o caso", "Bom. Na versão curta o peixe pesa menos, e eu fico sem saber onde pôr os braços."],
		["Deixar o caso para depois", "Me lembra da vizinha e do novelo vermelho. Se eu começar no barco, já troquei de história."],
	],
	"sora": [
		["Perguntar como ela anota", "Faço uma seta para onde vi primeiro. Se a luz some, deixo a segunda seta em branco."],
		["Observar com ela", "Sem medir quanto dura, combinado? Hoje eu quero saber se gosto mais do começo ou do fim."],
		["Ajudar com os papéis", "Segura o de cima. É o único com a hora legível. O resto posso reescrever."],
	],
	"ema": [
		["Perguntar sobre a manta", "A grossa fica perto da entrada. A outra é para quem já chegou seco e quer ficar."],
		["Escutar o brejo", "Hoje tem uma gota batendo na tábua de baixo. Eu só ouço quando paro de andar."],
		["Perguntar pela tábua que cede", "A terceira depois da curva. Se eu passar pelo Davi, digo a ele de que lado mexe."],
	],
	"davi": [
		["Pedir para ouvir a tábua", "Pisa perto do prego e depois no meio. No lugar que bate, a peça ainda tem espaço para mexer."],
		["Escutar a passarela quieta", "Agora dá para ouvir o vão de baixo. A água já abriu um caminho mais fundo perto dos juncos."],
		["Dar lugar para a madeira", "Obrigado. Se eu girar primeiro, a ponta traseira acerta o corrimão. Passo reto."],
	],
	"rony": [
		["Perguntar pelo registro", "Escrevi poça de profundidade incerta. Descobri o fundo com a bota. A observação está completa."],
		["Guardar o intervalo", "Concordamos, então. Nada de patrulha até eu terminar de mastigar. Recomendo que faça o mesmo."],
		["Passar pela parte firme", "Excelente escolha. O caminho ficou sóbrio demais para a minha entrada, mas fez bem às botas."],
	],
	"joana": [
		["Perguntar pelas ervas", "A que vai para o chá está seca e separada. A outra ainda precisa de um dia sem tampa."],
		["Deixar a lista fechada", "Fica aí comigo. Se eu falar em prateleira, ainda não passou o tempo da pausa."],
		["Perguntar pela entrega", "É para a Ema. Ela deixa o pote no meu degrau quando acaba. Assim nenhum dos dois perde a tampa."],
	],
	"flora": [
		["Olhar a segunda folha", "É a que ainda está dobrada. Quando abrir e ficar firme, pode receber uma hora de sol."],
		["Escolher uma flor para observar", "A menor nasceu entre duas pedras. Vou voltar para ver quanto ela ocupa sem mudar de lugar."],
		["Dar sombra à bandeja", "Pode segurar pelo fundo. Apoiar na borda dobra os brotos mais altos."],
	],
	"caio": [
		["Observar sem tapar a entrada", "Repare nas pernas da que voltou agora. O pólen faz duas bolinhas. Eu falo delas primeiro quando ensino."],
		["Ouvir o ensaio", "Eu queria começar perguntando onde você viu sua última abelha. Depois escolho qual história contar."],
		["Caminhar sem pressa", "Ali, quase rente ao chão. Quando ela pousa, dá tempo de ver se veio da mesma direção."],
	],
	"sol": [
		["Comparar mapa e trilha", "Levo a distância até a curva, depois refaço a partir dali. Um erro pequeno cresce quando se mede tudo de uma vez."],
		["Olhar o mapa imaginário", "Tem três lugares para sentar. A trilha ainda não existe. Foi a primeira parte que decidi."],
		["Perguntar pela bifurcação", "A marca mais segura é o pé da figueira. A sombra muda, mas o tronco fica."],
	],
	"ines": [
		["Conferir a vagem", "Se o dedo faz força e ela não abre, deixe. Amanhã a planta ainda vai estar aqui."],
		["Sentar perto da cesta", "Tenho tempo. Conte uma coisa que viu sem precisar tirar do lugar."],
		["Ceder o caminho", "Pode ir. Entre as duas pedras faz menos barro. Pise no meio."],
	],
	"clovis": [
		["Perguntar sobre a ferramenta", "Pedi licença antes de guardar. Ela estava no chão para marcar uma distância. Atualizei a hipótese."],
		["Observar a luz com ele", "Não preciso registrar a duração. Posso registrar que gostei de ficar, se você estiver de acordo."],
		["Ajudar a calcular o giro", "Mais um palmo, entendido. Obrigado por dizer antes que eu esbarrasse."],
	],
	"baltazar": [
		["Perguntar pelos batentes", "Os de tinta azul contam três endereços diferentes. O que tem uma argola baixa é o que eu procuro."],
		["Deixar a bolsa no chão", "Bom. Posso ouvir uma notícia antes de procurar lugar para encaixar outro envelope."],
		["Perguntar pela próxima parada", "Se eu passar na praça, procuro primeiro a sombra. Tem banco perto do correio e espaço para apoiar a bolsa."],
	],
}
const PAUSE_KEYS := ["break", "leisure", "evening", "rest", "home", "guest", "quarters", "recharge", "meal", "porch", "tea", "front", "lunch"]

static func everyday(id: String, shift: String, moving: bool, birthday: bool) -> Dictionary:
	var moment := 0
	if birthday:
		moment = 3
	elif moving or shift.begins_with("door:") or shift.begins_with("road:"):
		moment = 2
	elif shift in PAUSE_KEYS:
		moment = 1
	return {"line": LINES[id][moment], "topic": TOPICS[id][moment] if moment < 3 else []}
