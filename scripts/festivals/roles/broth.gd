extends RefCounted
## The last serving is for the neighbour who usually serves everybody else.
const VOICES = {
	"dora":{
		"setup":"Tá pegando no fundo? Deixa eu passar a concha. Eu sei pelo barulho.",
		"first":"Eu passo a concha pra quem chega. A última porção tem dona. Quando vir a Joana, chama pra mim?",
		"late":"A última porção tem nome escrito no pano. A Joana já passou aqui três vezes sem ler.",
		"annual":"Reservei o lugar que a Joana sentou quando você serviu. Preciso de alguém que saiba segurar a concha até ela chegar.",
		"done":"Você serviu a Joana. Eu sentei também. Tinha esquecido que as tábuas desse banco eram largas.",
		"ask":"Por que guardar a última?",
		"aside":"A Joana vai dando a vez dela pra cada um que chega com frio. A gente teve que inventar uma vez que não dá pra passar.",
		"other":"Conversar sobre a cozinha","cue":"ladle",
	},
	"ema":{
		"setup":"Vou pôr um trançado embaixo de cada tigela. Mesa molhada fica ligeira.",
		"first":"Senta aqui. O vento passa por baixo da tábua e o calor da panela vem por cima.",
		"annual":"Trancei um descanso pra sua primeira porção. A tigela da Joana deixou o tamanho no meu colo.",
		"done":"Pus a sua porção bem no meio do trançado. Ficou uma roda escura na fibra. Gosto quando fica.",
		"piece":"Se o seu descanso tomar chuva, põe de lado pra secar. Ele aprende o peso da tigela de novo.",
		"ask":"Esse lugar está guardado?",
		"aside":"Apontei esse lugar pra Joana e ela foi buscar uma manta pra quem ia sentar. Pus a manta aqui, também.",
		"other":"Falar da casa da margem","cue":"linen",
	},
	"joana":{
		"setup":"Trouxe as tigelas que sobraram no posto. Tem uma com uma asa meio torta. Deixa pra mim.",
		"first":"Depois eu como. Primeiro vou ver quem tá com as duas mãos ocupadas.",
		"annual":"Deixaram um lugar pra mim de novo. Desta vez já pus a bolsa no banco.",
		"done":"Eu ia passar essa tigela pra frente. Aí você largou a concha. Entendi.",
		"ask":"Quem vai levar a sua?",
		"aside":"Olha, eu tô com as duas mãos livres. Isso aqui vai durar pouco. Se vier uma porção agora, é minha.",
		"other":"Perguntar pelo posto","cue":"herbs",
	},
	"davi":{
		"setup":"Um pé tá curto. Vou pôr uma lasca por baixo e aí já dá pra chamar o povo.",
		"first":"Toda vez que a Joana chega perto, alguém levanta e o banco manca. Vou dar um jeito.",
		"annual":"Passei no banco onde a Joana tomou o seu caldo. A lasca que pus embaixo ainda tava lá.",
		"done":"Seu caldo chegou inteiro. Banco firme. Vou deixar do jeito que tá.",
		"ask":"O banco tem conserto?",
		"aside":"Já tem. Tive que sentar pra ver se deu certo. Se eu ficar um pouco, é por causa da vistoria.",
		"other":"Falar da passarela","cue":"joinery",
	},
	"rony":{
		"setup":"Dizem que a primeira concha dá sorte. Estou aqui pra zelar pela sorte da vila.",
		"first":"Preparei umas palavras. Tinha uma parte sobre coragem. Aí levantaram a tampa da panela.",
		"annual":"Na outra vez, você pôs uma porção na mão da Joana bem no meio do meu discurso. Foi a parte que a vila aplaudiu.",
		"done":"Na hora da última concha, fiquei quieto. Uma honra pra mim, pode perguntar à Ema.",
		"ask":"E o discurso?",
		"aside":"Em nome de todos os presentes… com licença, pode passar a tigela?",
		"other":"Ouvir o relato de Rony","cue":"warning",
	},
}
const VESSELS = ["caneca","tigela","pote"]
const PLACE = ["A caneca","A tigela","O pote"]
const MEASURES = [
	"Uma concha. Puxei o banco e segurei até esquentar a mão. Quem chegou depois se sentou do meu lado.",
	"Duas conchas. Na segunda, minha bolsa já tava no chão. Decidi ficar mais um pouco.",
	"Três conchas. Fiquei contando quantas pessoas dava pra servir. Aí provei, e perdi a conta.",
	"Quatro conchas. Tive que ficar quietinha pra não derramar. Acabou que gostei de ficar quieta.",
]

static func invitation(tomorrow:bool)->String:
	return "%s tem caldo na curva da passarela do brejo. Se vier ajudar, deixe a última tigela perto do banco. A gente tá esperando alguém."%("Amanhã" if tomorrow else "Hoje")

static func introduction(public:Dictionary)->String:
	if public.get("had_previous",false):
		return "O lugar de Joana tá guardado. Confira cada pedido, o tamanho da porção e o que vai por cima."
	return "Escolha o recipiente, conte as conchas e veja o que vai por cima. A última porção tem o nome de Joana."

static func stall(public:Dictionary)->String:
	return VOICES.ema.piece if public.get("piece",false) else "Trancei um descanso com a fibra mais grossa. Aguenta panela quente e mesa molhada."

static func result(work:Dictionary,_repeat:bool=false)->String:
	var vessel:=clampi(int(work.get("vessel",0)),0,2)
	var start:String="Três pedidos certinhos. " if int(work.get("exact",0))==3 else ""
	return start+PLACE[vessel]+" chegou às mãos de Joana. Ela puxou o banco pra perto da panela."

static func dialogue(npc:String,public:Dictionary,role:Dictionary)->Dictionary:
	if public.get("setup",false):return role
	var companions:Array=public.get("on_duty",[])
	var txt:String=role.line
	if public.get("participated",false):
		var work:Dictionary=public.current_work
		if npc=="joana":
			txt=MEASURES[clampi(int(work.level)-1,0,3)]
			role.ask="Ficou do seu gosto?"
			role.aside=[
				"Ouvi o alho estalando lá do posto. Vim pelo cheiro. Agora fico até o último douradinho.",
				"Minha mãe cortava a cebolinha assim, bem miúda. Sempre ficava um pedacinho na ponta do meu nariz.",
				"Deixei um pedacinho de pão boiando. Quando ele afundar eu levanto. Ou peço mais um.",
			][clampi(int(work.get("topping",0)),0,2)]
		if npc=="dora" and int(work.exact)==3:
			txt="Todo mundo recebeu o que pediu. Inclusive uma que jurava que tava sem fome."
		if npc=="rony":
			if "joana" in companions:
				txt="Eu tinha um discurso pronto. Ouvi a Joana puxar o banco e guardei o papel."
	elif public.get("had_previous",false):
		var vessel:=clampi(int(public.previous_work.get("vessel",0)),0,2)
		if npc=="dora":
			txt=[
				"A caneca que você deu pra Joana deixou uma roda no banco. É lá que eu guardo o lugar dela.",
				"A Joana devolveu sua tigela com o nome dela no fundo. Reservei a mesma pra hoje.",
				"No seu pote coube caldo pra uma conversa inteira. Botei ele mais perto do banco hoje.",
			][vessel]
		if npc=="joana":
			txt="Reconheci meu lugar pela marca que ficou da sua porção. Já pus a bolsa no banco."
	elif npc=="dora" and "joana" in companions:
		txt="Joana, senta. Já vi você passar com essa tigela vazia três vezes."
	elif npc=="dora" and int(public.get("year",1))>1:
		txt=VOICES.dora.late
	if npc=="ema":
		if public.get("piece",false):
			txt=VOICES.ema.piece
		elif public.get("meal_pending",false):
			txt="Dora mandou a receita da cozinha. Eu tomo conta da concha e do lugar mais quente do banco."
	if npc=="davi" and "joana" not in companions and not public.get("participated",false):
		txt="O pé tá firme. Quero ver quem vai sentar primeiro. Pode dizer que fui eu que arrumei."
	if npc=="rony" and "ema" in companions:
		role.aside="A Ema quer que eu faça um brinde. Só preciso ensaiar mais um gole."
	role.line=txt
	return role

static func echo(_npc:String,work:Dictionary)->String:
	var vessel:=clampi(int(work.get("vessel",0)),0,2)
	return [
		"Voltei pra devolver a caneca. Minha marca tava no banco, redondinha. Sentei de novo.",
		"Quando fui lavar a tigela, reparei que ela tinha meu nome no fundo. Sei quem escreveu, só pela letra.",
		"O pote esquentou até o meu joelho. Acabei dormindo no banco. Me cobriram com a manta que eu tinha levado.",
	][vessel]
