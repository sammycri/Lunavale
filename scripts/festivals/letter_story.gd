extends RefCounted
## Private text of the player's correspondence. No festival announcement calls this code.
## Legacy first letters keep their wording after later editions.

const INTENTS := ["arrived","coffee","kept"]
const SUGAR := [
	{"id":"two","answer":"Duas.","line":"Eu já tava com a colher cheia."},
	{"id":"one","answer":"Uma só, agora.","line":"Uma. Ainda bem que eu perguntei."},
	{"id":"black","answer":"Tomo puro.","line":"Puro? Você dizia que café sem açúcar tinha gosto de cerca."},
]
const LAST_COFFEE := "Que saudade de te perguntar isso."

static func history(letters: Array, before_day: int) -> Dictionary:
	var out := {"sent":false,"kept":false,"coffee_seen":false}
	for record: Dictionary in letters:
		if int(record.day)>=before_day:
			continue
		if record.intent=="kept":
			out.kept=true
		if record.intent in ["arrived","coffee"]:
			out.sent=true
		if record.intent=="coffee" and record.get("echo_seen",false):
			out.coffee_seen=true
	return out

static func words(intent: String, past: Dictionary) -> String:
	match intent:
		"arrived": return "Ainda tô aqui." if past.get("sent",false) else "Cheguei."
		"coffee": return "Posso tomar um café com você?"
		"kept": return "Hoje, a folha fica comigo."
	return ""

static func reason(past:Dictionary) -> Array[Dictionary]:
	if past.get("sent",false):
		return [{"art":"draft","speaker":"Na mesa de escrever",
			"line":"Da outra vez, gastei a manhã escolhendo as palavras. Hoje, já sei até onde pôr o nome dela."}]
	if past.get("kept",false):
		return [{"art":"draft","speaker":"Na mesa de escrever",
			"line":"Ainda tenho a folha que guardei. Hoje tem papel novo."}]
	return [
		{"art":"message","speaker":"A mensagem de dona Célia",
			"line":"“A chave continua no mesmo lugar. Não precisa explicar nada, só volta pra casa.”"},
		{"art":"bus","speaker":"No ônibus",
			"line":"Escrevi “tá tudo bem”. Fiquei olhando até a tela apagar. Não mandei."}
	]

static func decision() -> Dictionary:
	return {"art":"draft","speaker":"Uma folha só minha","line":"O que eu consigo dizer hoje?"}

static func preview(intent:String,past:Dictionary) -> Dictionary:
	if intent not in INTENTS:
		return {}
	if intent=="kept":
		return {"art":"draft","inscription":words(intent,past),"speaker":"Sem destinatária",
			"line":"Guardar a folha no meu diário? Ela fica comigo. No próximo Correio, posso escrever outra."}
	return {"art":"draft","inscription":words(intent,past),"speaker":"Para dona Célia",
		"line":"Enviar a carta fechada? Posso procurar Célia a partir de amanhã."}

static func summary(intent:String,seen:bool,day:int,today:int,past:Dictionary) -> Dictionary:
	var page := {"art":"sealed","speaker":"Para dona Célia","inscription":words(intent,past)}
	if intent=="kept":
		page.art="kept"
		page.speaker="Minha folha dobrada"
		page["line"]="Guardei no diário. Só eu sei o que ficou aqui."
	elif seen:
		page["line"]=recollection(intent,past)
	elif day>=today:
		page["line"]="A carta ficou na caixa. Amanhã posso procurar Célia."
	else:
		page["line"]="A carta já saiu da caixa. Quero ouvir Célia quando encontrar ela."
	return page

static func recollection(intent:String, past:Dictionary) -> String:
	match intent:
		"coffee": return "“Que saudade de te perguntar isso.” Ainda lembro do barulho da colher."
		"arrived":
			if past.get("sent",false):
				return "Eu lavo, ela enxuga. A caneca já tem lugar no escorredor."
			return "A caneca lascada voltou pra prateleira das de todo dia."
	return ""

static func greeting(intent: String,past:Dictionary) -> String:
	if intent=="coffee":
		if past.get("coffee_seen",false):
			return "Li seu bilhete. Desta vez, trouxe a garrafa pequena. Da outra sobrou café pra metade da vila. Tem um instante?"
		return "Li seu bilhete. Trouxe o café. Tem um instante?"
	if intent=="arrived":
		return "Li seu bilhete. Queria te contar uma coisa. Tem um instante?"
	return ""

static func echo(intent:String,past:Dictionary,sugar:String="") -> Array[Dictionary]:
	var script: Array[Dictionary] = []
	match intent:
		"arrived":
			if past.get("sent",false):
				script.assign([
					{"speaker":"Célia","line":"Li o seu “ainda tô aqui”. A sua caneca tá no escorredor."},
					{"speaker":"Você","line":"Posso deixar aí?"},
					{"speaker":"Célia","line":"Pode. Hoje você lava e eu enxugo."}
				])
			else:
				script.assign([
					{"speaker":"Célia","line":"Li seu “cheguei”. Tirei a sua caneca do alto do armário."},
					{"speaker":"Você","line":"Aquela lascada?"},
					{"speaker":"Célia","line":"Aquela. Pus junto das de todo dia."}
				])
		"coffee":
			var again: bool=past.get("coffee_seen",false)
			script.assign([
				{"speaker":"Você","line":"Eu trouxe a minha caneca. Achei que ia precisar." if again else "Eu tinha ensaiado te contar como foi lá na cidade."},
				{"speaker":"Célia","line":"Já tem uma aqui. Quanto açúcar hoje?" if again else "Eu tenho tempo. Você ainda toma com duas de açúcar?", "choose":true}
			])
			for choice: Dictionary in SUGAR:
				if choice.id==sugar:
					script.append({"speaker":"Célia","line":choice.line})
					script.append({"speaker":"Célia","line":LAST_COFFEE})
					break
	for beat: Dictionary in script:
		beat["art"]="cups"
	return script
