extends RefCounted
## The grown sisters still roll their sleeves together when a hull runs aground.
const VOICES = {
	"nara":{
		"setup":"Dá um nó curto. Na primeira volta o pano ainda encolhe quando molha.",
		"first":"Olha a fita primeiro. Quando a vela mexe, o vento já chegou.",
		"late":"Mudaram as boias de lugar. Demorei a acostumar. Minha mão ainda procura a curva antiga.",
		"annual":"Deixei uma palma a mais entre as boias. Lembrei da volta que você fez.",
		"done":"Vi seu barco no remanso. Dá uma vontade de ir buscar, mesmo sabendo que ele volta sozinho.",
		"ask":"E se encalhar?",
		"aside":"Pega o casco pelo meio, põe na água e solta de novo. Se pegar pela vela, ele senta na areia outra vez.",
		"other":"Falar da oficina","cue":"knot",
	},
	"iara":{
		"setup":"A Nara amarrou a fita do lado que desfia. Vou cortar em duas pontas pra disfarçar.",
		"first":"Meu barquinho tem marca de dente. Eu abria os nós assim. Eu achava que escondia bem.",
		"annual":"A fita que pus no seu barco parecia maior que a vela. Hoje trouxe a tesoura.",
		"done":"Se eu botar uma flâmula no teu barco, consigo reconhecer ele da outra margem.",
		"piece":"As duas pontas da sua flâmula se encontram quando o vento para. Parece uma fita só.",
		"ask":"A Nara nunca viu a marca?",
		"aside":"Viu. Disse que também era um jeito de assinar o casco.",
		"other":"Conversar sobre o lago","cue":"listen",
	},
	"gaspar":{
		"setup":"Boia tem que ser ímpar? Eu disse que sim, mas só porque perdi uma no caminho.",
		"first":"Naquele tempo a travessia dava meio lago. Tá, duas boias. A gente era menor.",
		"annual":"Andei contando da viagem do seu casco. Se te perguntarem, a onda era da altura da minha mão.",
		"done":"Já tô contando a viagem. Prometo que desse tamanho aqui minha onda não passa.",
		"ask":"Você torcia pra quem?",
		"aside":"Eu empurrava um de cada vez. A primeira brisa torcia pela Nara. A de volta, pela Iara. Elas sabiam direitinho.",
		"other":"Perguntar pelos barcos","cue":"knots",
	},
	"sora":{
		"setup":"Ainda não mexeu. Se eu levar a fita um pouquinho pra água, deve dar pra ver o que o vento faz.",
		"first":"Anotei a hora da primeira rajada. Tiveram três gritos de torcida antes dela.",
		"annual":"Guardei um rabisco do seu caminho junto dos meus gráficos. Alguém escreveu ‘vento bom’ embaixo.",
		"done":"Faltou papel pra desenhar o caminho de volta da sua esteira. Usei a dobra do caderno.",
		"ask":"Anota até a torcida?",
		"aside":"Precisava separar os gritos de ‘vai’ dos de ‘foi’. Um mede a esperança. O outro mede o vento.",
		"other":"Falar do observatório","cue":"waves",
	},
}

static func invitation(tomorrow:bool)->String:
	return "%s vou pôr um barquinho na água do lago, perto do píer. Cabe na mão e já conhece a volta toda. Quer guiar um?"%("Amanhã" if tomorrow else "Hoje")

static func introduction(public:Dictionary)->String:
	return ("As boias mudaram. " if int(public.get("year",1))>1 else "")+"Olhe a fita antes da curva e acerte a vela. Se encalhar, solte o barco de volta na corrente."

static func stall(public:Dictionary)->String:
	return VOICES.iara.piece if public.get("piece",false) else "Cortei duas pontas na flâmula. Uma sente a rajada primeiro e avisa a outra."

static func crossed(gates:int)->int:
	var passed:=0
	for i in range(4):
		if (gates & (1<<i))!=0: passed+=1
	return passed

static func wake(work:Dictionary)->String:
	var x:Array=work.get("wake",[])
	if x.size()!=4:return ""
	var delta:int=int(x[-1])-int(x[0])
	var edges:=0
	var side:=0
	for point:Variant in x:
		var turn:=signi(int(point)) if absi(int(point))>=18 else 0
		if turn==0:continue
		if side!=0 and turn!=side:edges+=1
		side=turn
	if edges>1:return "weave"
	if absi(delta)>52:return "across"
	return "ribbon"

static func result(work:Dictionary,_repeat:bool=false)->String:
	var count:=crossed(int(work.get("gates",0)))
	if int(work.get("grounded",0))!=0:
		return "O casco saiu da areia e chegou ao remanso. Veio um grão de areia preso na madeira."
	if count==4:
		return "Quatro passagens. A última boia ainda balança no rastro do casco."
	if count==0:
		return "A corrente levou o casco por fora das boias. Ele voltou com a vela cheia."
	return "O barquinho passou entre as boias %s. O rastro ficou no casco de bolso."%(["","uma vez","duas vezes","três vezes"][count])

static func dialogue(npc:String,public:Dictionary,role:Dictionary)->Dictionary:
	if public.get("setup",false):return role
	var companions:Array=public.get("on_duty",[])
	var txt:String=role.line
	if public.get("participated",false):
		var work:Dictionary=public.current_work
		var snagged:bool=int(work.get("grounded",0))!=0
		if npc=="nara":
			if snagged:
				txt="Arregacei a manga quando encalhou. Você já tava soltando o casco. Nem precisei molhar a mão."
			elif crossed(work.gates)==4:
				txt="Passou na última boia com a vela certa. Vou copiar o nó quando a Iara não estiver olhando."
		if npc=="iara" and snagged and "nara" in companions:
			txt="A Nara arregaçou a manga na mesma hora que eu. A gente faz isso desde pequena."
		if npc=="sora":
			txt={
				"weave":"Fiz sua esteira no papel. Saiu um zigue-zague. Dá pra ver onde a vela esperou a fita.",
				"across":"Você abriu um risco comprido de um lado ao outro. Meu lápis quase saiu da folha.",
				"ribbon":"O seu rastro ficou como uma fita solta. Guardei um pedacinho no papel.",
			}.get(wake(work),txt)
	elif public.get("had_previous",false) and npc=="nara":
		var prev:Dictionary=public.previous_work
		if int(prev.get("grounded",0))!=0:
			txt="Tem um risco no casco que você tirou da areia. Assim eu sei de quem é, mesmo se a vela cair."
		elif crossed(prev.gates)==4:
			txt="Ainda lembro as quatro passagens. Troquei as boias pra ver o que a sua mão faz hoje."
	elif not public.get("had_previous",false) and npc=="nara" and int(public.get("year",1))>1:
		txt=VOICES.nara.late
	if npc=="iara" and public.get("piece",false):
		role.aside=VOICES.iara.aside+" A flâmula que levou vai deixar sua marca também."
	if npc=="iara" and not public.get("rod",false):
		role.other="Perguntar pela vara"
	if npc=="gaspar" and "nara" in companions and "iara" in companions:
		role.aside="Olha as duas. Quando um casco chega perto da areia, elas arregaçam a manga juntas. Desde pequenas."
	role.line=txt
	return role

static func echo(_npc:String,work:Dictionary)->String:
	if int(work.get("grounded",0))!=0:
		return "Achei areia do seu barco no bolso da Nara. Fui esvaziar o meu e caiu mais um punhado."
	if crossed(int(work.get("gates",0)))==4:
		return "A Nara pôs seu casco entre os nossos. Agora tem que tirar um pra mostrar as quatro passagens, apertou a prateleira."
	if crossed(int(work.get("gates",0)))==0:
		return "Passei no píer e vi seu barquinho tomando sol. Ele fez a volta dele, bem por fora das boias."
	if wake(work)=="weave":
		return "Contei do seu zigue-zague pro Gaspar. Ele jurou que conhecia a corrente que fez a curva do meio."
	return "A Nara pôs teu casco pra secar junto dos nossos. Agora a gente precisa de uma prateleira maior."
