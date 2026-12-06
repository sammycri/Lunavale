extends RefCounted
## Pure public festival content. Never pass the ledger or a letter to this module.
## Positions are offsets from the catalogue's game and vendor anchors. Privileges
## which depend on the main campaign are checked by conversations.gd.

const Guests=preload("res://scripts/festivals/roles/guests.gd")
const POST_CAST = ["baltazar","amelia","teo","celia"]
const POST_SHIFTS = {
	"baltazar": {"at":"game_pos","label":"Separando a mala do correio","slots":[
		[530,735,Vector2(-76,20)], [735,815,Vector2(-60,22)], [815,960,Vector2(-76,20)]]},
	"amelia": {"at":"stall_pos","label":"Separando os papéis da banca","slots":[
		[560,690,Vector2(52,17)], [690,850,Vector2(53,-11)], [850,960,Vector2(52,17)]]},
	"teo": {"at":"game_pos","label":"Carimbando o coreto","slots":[
		[566,655,Vector2(64,12)], [655,748,Vector2(71,25)]]},
	"celia": {"at":"game_pos","label":"Cuidando dos panos secos","slots":[
		[730,840,Vector2(64,12)], [840,960,Vector2(70,20)]]},
}
const STAMP_LINES = {
	"roof":"Teu telhado cabe no meu coreto. Até a chuva ficou do lado de fora.",
	"leaf":"Parece que nasceu uma árvore no meio do coreto. Vou deixar crescer.",
	"boat":"O seu barco leva o coreto inteiro. A banda vai ter que tocar sentada.",
}
const STAMP_LABELS = {
	"roof":"Mais um telhado no postal. A banda pode tocar até debaixo de chuva.",
	"leaf":"Uma folha pousou no postal. O coreto do Téo ganhou sombra.",
	"boat":"Com esse barco, a praça de papel pode atravessar o vale.",
}
const STAMP_MEMORIES = {
	"roof":"Dessa vez deixei espaço pro telhado. Gostei do que você pôs na outra vez.",
	"leaf":"Lembra da folha que você carimbou? Tô fazendo outra pra ver se dá uma floresta.",
	"boat":"O coreto já foi de barco com você. Agora queria fazer um porto pra ele.",
}
const STAMP_ECHOES = {
	"roof":"Voltei pra ver o coreto. Teu telhado ficou mais bonito que o de verdade.",
	"leaf":"Mostrei pra Lia onde a sua folha caiu no desenho. Ela quis saber que árvore era. A gente pode inventar uma.",
	"boat":"Minha mãe viu o desenho do seu barco. A primeira coisa que perguntou foi onde a banda ia guardar os instrumentos.",
}
const POST_LINES = {
	"baltazar":{
		"setup":"A mala veio cheia. Assim que eu estender o pano, pode vir separar comigo.",
		"first":"Chegou uma carta pra mim. No endereço, só ‘Baltazar, aos cuidados da praça’. E deu certo.",
		"annual":"Levei a mala que você separou. Hoje trouxe as respostas. Quase não consegui fechar.",
		"done":"Você deixou a mala em ordem. Deu até pra pôr a minha carta por cima, pra eu lembrar de levar pra casa.",
		"ask":"Reconheceu a letra?",
		"aside":"É do Gaspar. Quando a linha começa a subir, sei que ele tá tentando caber outra história no papel. Vou ler em casa.",
		"cue":"mail", "other":"Conversar sobre a estrada",
	},
	"amelia":{
		"setup":"Vou pôr o papel debaixo da lona. Os biscoitos podem chegar depois.",
		"first":"Papel de andorinha e biscoito de selo. Leve em bolsos diferentes. A geleia atravessa o envelope.",
		"annual":"Guardei uma prova da impressão da outra vez. Agora a andorinha fecha as duas asas na dobra.",
		"piece":"Como ficou a dobra no papel que você levou? Passei uma tarde inteira acertando a curva da asa.",
		"done":"O Téo me deixou guardar uma prova do carimbo. Vou escrever o nome dele bem na frente.",
		"ask":"Por que andorinhas?",
		"aside":"Fiz uma asa de cada lado da dobra. Quando a carta fecha, a andorinha começa a voar.",
		"cue":"ledger", "other":"Conversar sobre o arquivo",
	},
	"teo":{
		"setup":"A tinta pegou no meu dedo. Se alguém perguntar, esse é o primeiro carimbo da vila.",
		"first":"Desenhei o coreto certinho. Saiu ao contrário. Será que carimbei a praça pelo avesso?",
		"annual":"Dá pra pôr outra marca no postal. Qual vai ser a sua desta vez?",
		"done":"Eu fiz o coreto e você fez a marca. Dá pra assinar com dois nomes?",
		"ask":"Dá pra endireitar?",
		"aside":"Se olhar o verso contra a luz, ele fica certinho. Vou dizer que foi de propósito.",
		"cue":"draw", "other":"Ouvir as descobertas do Téo",
	},
	"celia":{
		"setup":"Trouxe pano seco. Alguém sempre acaba derrubando tinta na melhor toalha.",
		"first":"Troquei o pano debaixo da mala. O outro já pesava mais que as cartas.",
		"annual":"Trouxe aquele pano que forrou a sua mala da outra vez. Tá com uma folha azul no canto. Foi o Téo.",
		"done":"Você separou tudo? Então já posso devolver os pregadores pra Dora. Lá em casa é a roupa dela que tá no meu varal.",
		"ask":"Esse é o pano bordado?",
		"aside":"É o de domingo. De tanto esperar ocasião, ele tava ficando amarelo na gaveta.",
		"cue":"greet", "other":"Conversar sobre a vila",
	},
}
const DESK_HINT = "Pra escrever, tem uma mesa do outro lado da rua. A caixa vai comigo, fechada."
const NILO_ASIDE = "Cortei barbante pra doze pacotes. Se der treze, o último vai com o laço da minha marmita."

static func invitation(id: String, tomorrow: bool) -> String:
	if id!="post":
		return Guests.invitation(id,tomorrow)
	return "%s abro a mala na entrada da praça, pelo lado da fazenda. Se tiver uma carta esperando sua vez, traz. Eu tenho papel." % ("Amanhã" if tomorrow else "Hoje")

static func introduction(id: String, public_state: Dictionary) -> String:
	if id!="post":
		return Guests.introduction(id,public_state)
	var opening := "A mala da estrada chegou." if not public_state.get("had_previous",false) else "Desta vez, a mala trouxe respostas."
	return opening+" Olhe a marca do destino e ponha cada carta na bolsa com o mesmo desenho. No fim, acrescente seu carimbo ao postal do Téo."

static func stall(id: String, public_state: Dictionary) -> String:
	if id!="post":
		return Guests.stall(id,public_state)
	if public_state.get("piece",false):
		return "Leve o biscoito separado do seu papel de andorinhas. A geleia atravessa o envelope."
	return "Fiz uma asa de cada lado da dobra. Quando a carta fecha, a andorinha começa a voar."

static func result(id: String, work: Dictionary, repeated: bool=false) -> String:
	if id!="post":
		return Guests.result(id,work,repeated)
	var artwork: String = STAMP_LABELS.get(str(work.get("stamp","")), "Dois carimbos no mesmo postal.")
	if repeated:
		return artwork
	return "%s A mesa de escrever fica do outro lado da rua." % artwork

static func cast_members(id: String) -> Array:
	return POST_CAST if id=="post" else Guests.cast_members(id)

static func goal(event: Dictionary, npc: String, minutes: float) -> Dictionary:
	if event.get("id","")!="post":
		return Guests.goal(event,npc,minutes)
	if not POST_SHIFTS.has(npc):
		return {}
	var role: Dictionary=POST_SHIFTS[npc]
	var index := 0
	for shift: Array in role.slots:
		if minutes>=shift[0] and minutes<shift[1]:
			var target:Vector2=event[role.at]+shift[2]
			return {"area":event.region, "key":"festival:post:%s:%d"%[npc,index], "target":target,
				"label":role.label,"face":Vector2(1 if npc=="baltazar" else -1,1).normalized()}
		index+=1
	return {}

static func dialogue(id: String, npc: String, context: Dictionary) -> Dictionary:
	if id!="post":
		return Guests.dialogue(id,npc,context)
	if not POST_LINES.has(npc):
		return {}
	var role: Dictionary=POST_LINES[npc]
	var line: String=role.first
	var aside: String=role.aside
	var others: Array=context.get("on_duty",[])
	if context.get("setup",false):
		line=role.setup
	elif context.get("participated",false):
		line=role.done
		if npc=="teo":
			var current: Dictionary=context.get("current_work",{})
			line=STAMP_LINES.get(current.get("stamp",""),line)
	elif npc=="amelia" and context.get("piece",false):
		line=role.piece
	elif context.get("had_previous",false):
		line=role.annual
		if npc=="teo":
			var previous: Dictionary=context.get("previous_work",{})
			line=STAMP_MEMORIES.get(previous.get("stamp",""),line)
	elif npc=="teo" and "baltazar" in others:
		line="O Baltazar tá fingindo que saiu certinho. Olha a escada do coreto. Ficou pro outro lado."
	elif npc=="amelia" and "teo" in others:
		line="Se o Téo pedir mais papel, eu dou. Mas o primeiro coreto, o que saiu ao contrário, fica comigo."
	elif npc=="amelia" and "celia" in others:
		line="Célia me emprestou um pano seco. Agora dá pra dobrar a asa sem rasgar a ponta."
	if npc=="baltazar" and context.get("lake_mail",false):
		aside="Lembra do envelope que você levou até a caixa do lago? O Gaspar respondeu. Desenhou a caixa no canto."
	if npc=="teo" and context.get("school_drawing",false):
		aside="Vou pendurar do lado do nosso desenho da praça, lá na escola. Um mostra a ida. O outro, a volta."
	if npc=="celia" and context.get("first_crop",false):
		aside="É. Depois que você colheu os primeiros nabos, achei que também devia pôr as minhas coisas pra trabalhar."
	return {"line":line,"ask":role.ask,"aside":aside,"cue":role.cue,"other":role.other}

static func postcard_echo(work: Dictionary) -> String:
	return STAMP_ECHOES.get(str(work.get("stamp","")),POST_LINES.teo.done)

static func arc(npc:String)->Dictionary:
	return Guests.episode(npc)

static func afterword(npc:String,work:Dictionary)->String:
	return postcard_echo(work) if npc=="teo" else Guests.echo(npc,work)
