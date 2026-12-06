extends RefCounted
## The pause changes who gets to take a breath. Each listener describes it differently.
const VOICES = {
	"mara":{
		"setup":"Tô separando pelo ouvido. A maior pedra é a que faz o som mais fino, acredita?",
		"first":"Peguei uma lasca que sobrou do corte. Ela demora tanto pra se calar que deu tempo de alguém responder.",
		"late":"Emprestei uma lasca pra um vizinho e ela voltou tocando outra música. Hoje vou começar por essa.",
		"annual":"Tinha gente batendo sua frase na porta da oficina. Aprendi a saber quem era pela pausa.",
		"done":"Fiquei esperando você tocar outra vez. A minha mão tava aqui, pronta pra responder.",
		"ask":"Que som foi o primeiro?",
		"aside":"Uma lasquinha caiu na soleira da oficina. Fui bater de novo, só pra ver se o som voltava. Vieram três pessoas ouvir.",
		"other":"Conversar sobre a lapidação","cue":"facet",
	},
	"rui":{
		"setup":"Desembrulho uma de cada vez. Se eu soltar as três juntas, a roda já vai querer começar.",
		"first":"Trouxe a pedra fina no colo. A carroça ia tocar a música toda antes da hora.",
		"annual":"Guardei o cobertor onde veio a pedra da sua cantiga. Tem um furinho bem no lugar da nota.",
		"done":"Sabe a parte em que você esperou? É a que eu consigo tocar com perfeição.",
		"piece":"O sino que você levou pode ir deitado no cobertor. Todos os meus viajam assim.",
		"ask":"A carroça sabe tocar?",
		"aside":"Roda esquerda chia em ré. A direita… bom, eu tô tentando convencer que a gente tá no mesmo tom.",
		"other":"Perguntar pela estrada","cue":"freight",
	},
	"bento":{
		"setup":"Trouxe cortiça. Bota um pedaço aqui debaixo pra ver se a nota fica solta.",
		"first":"Apertei demais. Matei a nota. Me dá um instante, vou soltar um quarto de volta.",
		"annual":"Deixei uma marca de carvão no apoio, bem onde ele tava quando você tocou.",
		"done":"Vou deixar na altura que a sua mão escolheu. A pedra já sabe onde fica.",
		"ask":"Quanto você soltou?",
		"aside":"Acabei tirando o parafuso. Agora tá em cima de uma rolha. Vai ficar entre nós, tá?",
		"other":"Falar da ferraria","cue":"greet",
	},
	"otavio":{
		"setup":"A pedra saiu inteira da caixa? Vou segurar a outra ponta enquanto ela ajeita.",
		"first":"Lá embaixo, quando a pedra estala, a gente avisa o resto da turma. É bom ouvir esse som com o céu em cima.",
		"annual":"Da outra vez, você parou um tempo no meio da música. Foi quando tirei a mão do bolso.",
		"done":"Esperei o som acabar antes de bater palma. É bom poder esperar.",
		"ask":"Dá para ouvir lá de baixo?",
		"aside":"Na primeira curva, sim. Um dia parei pra ouvir. Quando vi, tinha mais quatro atrás de mim, todos de ouvido pra cima.",
		"other":"Perguntar pelas galerias","cue":"survey",
	},
	"clovis":{
		"setup":"Tenho três sons guardados. Falta achar um lugar para o silêncio.",
		"first":"Pode tocar de novo a parte em que todo mundo espera? Gostei de esperar junto.",
		"annual":"Ainda consigo contar a duração da sua pausa. Tentei entrar nela com um som meu. Preferi escutar.",
		"done":"Você fez uma pausa e ninguém foi embora. Quero guardar essa parte.",
		"ask":"O que você ouviu nela?",
		"aside":"Alguém puxou o ar. Depois, a roda inteira. Tentei fazer igual e o meu peito fez um clique.",
		"other":"Conversar com Clóvis","cue":"awakening",
	},
}
const REST = [
	"Um instante quieto. A roda espera a sua mão levantar.",
	"Um toque chama a roda. A pausa dá tempo de responder.",
	"Dois toques ficam no ar. A última nota chega sozinha.",
	"Três toques. A roda guarda o quarto tempo em silêncio.",
]
const MEMORY = [
	"Fui tocar sua frase na oficina. Comecei com a mão no alto, como você. Fez silêncio até na sala ao lado.",
	"Bati na mesa uma vez só. Enquanto esperava o resto da sua música, ouvi dois toques da sala ao lado.",
	"Fiquei com aqueles dois toques na cabeça. Minha mão parou antes do terceiro, do jeitinho que você fez.",
	"Uma pessoa bateu três vezes na porta da oficina. Fiquei esperando o silêncio da sua cantiga antes de abrir.",
]
const LISTEN = [
	"Você esperou primeiro. Coube todo mundo naquele tempo.",
	"Depois da primeira nota, achei que ia ter que responder sozinho. Ouvi a roda comigo.",
	"Na hora em que faltava uma nota, pude esperar junto com todo mundo.",
	"Quando o som acabou, ninguém se mexeu. Deu pra ouvir meu peito fazendo clique.",
]

static func invitation(tomorrow:bool)->String:
	return "%s vou tocar as lascas que sobraram da lapidação. Se alguém me responder, temos uma cantoria. Traga os ouvidos."%("Amanhã" if tomorrow else "Hoje")

static func introduction(public:Dictionary)->String:
	if public.get("had_previous",false):
		return "O som da sua frase ficou na roda. Escute a pedra, repita o que ouviu e, depois, escolha a próxima pausa."
	return "Ouça os quatro tempos e repita a frase. Depois, escolha onde deixar silêncio e três notas pra fazer sua resposta."

static func stall(public:Dictionary)->String:
	return VOICES.rui.piece if public.get("piece",false) else "Se quiser ouvir o sino, tire do pano. O cobertor é bom pra estrada."

static func rest(work:Dictionary)->int:
	var notes:Array=work.get("notes",[])
	for index:int in range(mini(notes.size(),4)):
		if int(notes[index])==0:return index
	return 0

static func result(work:Dictionary,_repeat:bool=false)->String:
	return REST[rest(work)]

static func dialogue(npc:String,public:Dictionary,role:Dictionary)->Dictionary:
	if public.get("setup",false):return role
	var people:Array=public.get("on_duty",[])
	var txt:String=role.line
	if public.get("participated",false):
		var work:Dictionary=public.current_work
		var where:=rest(work)
		if npc=="clovis":
			txt=LISTEN[where]
		if npc=="mara":
			if work.notes[0]==work.notes[-1]:
				txt="Você terminou na pedra em que começou. Dá vontade de deixar a roda girando."
			elif work.echo==4:
				txt="Você me respondeu até no silêncio. Vou aprender a sua agora."
			elif where==0:
				txt="A roda toda tava pronta pra tocar, e você fez a gente esperar um tempo. O primeiro som veio redondo."
		if npc=="otavio" and where==3:
			txt="O último tempo ficou aberto. Prendi a respiração e saiu uma palma."
	elif public.get("had_previous",false):
		if npc=="mara":
			var where:=rest(public.previous_work)
			if where==0:txt="Na outra roda você começou esperando. Minha mão aprendeu. Hoje ficou no alto sozinha."
			if where==3:txt="Você fechou a última cantiga com uma pausa. Deixei a primeira nota de hoje pra depois dela."
	elif npc=="mara" and int(public.get("year",1))>1:
		txt=VOICES.mara.late
	if npc=="otavio" and "clovis" in people:
		role.aside="Clóvis fica esperando a pausa. Pode reparar, ele ergue a cabeça quando ela chega. Eu também."
	if npc=="rui" and public.get("piece",false):
		txt=VOICES.rui.piece
	role.line=txt
	return role

static func echo(_npc:String,work:Dictionary)->String:
	return MEMORY[rest(work)]
