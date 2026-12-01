extends RefCounted
## Spoken beats for Célia and Bento. The expanded campaign also uses their
## actual station after the opening chapters have been resolved.

const STATION_LINES := {
	"celia": {
		"market:bread": ["O pão menor é o de canela. Deixei uma cesta perto da mesa para quem veio sem prato.",
			"Se sobrar, levo para a Dora. Amanhã ela inventa um jeito melhor de comer esse pão."],
		"break": ["Senta. Esse banco ficou no sol de manhã, ainda deve estar morno.",
			"Deixei o pano da mesa de molho. A mancha pode esperar até depois do almoço."],
		"evening": ["Sobrou pão do almoço. Já cortei para o café de amanhã.",
			"Estou de olho nas crianças perto do poço. Pode sentar aqui, se quiser."],
		"shelter:0": ["Acabei de pôr a água no fogo. Prefere chá forte ou mais fraco?",
			"Quando acabar, me lembra de tirar as canecas da janela. A chuva virou de lado."],
		"shelter:1": ["Dei baixa nas duas toalhas que chegaram ontem. Falta anotar quem trouxe as canecas.",
			"Se quiser ajudar, conta quantas secaram. Eu sempre perco a conta quando alguém entra."],
	},
	"bento": {
		"market:repairs": ["Pode largar a dobradiça aqui. Se o pino ainda gira, dá para endireitar.",
			"Marquei com giz as que precisam de peça. O resto eu devolvo no fim da feira."],
		"break": ["Meu almoço esfriou. Pelo menos não tem risco de queimar a mão.",
			"Se trouxe ferramenta, deixa eu terminar de comer. Depois confiro a folga do cabo."],
		"evening": ["Hoje já fiz barulho suficiente. O ferro pode ficar onde está.",
			"Se alguma coisa quebrou no caminho, me mostra. Posso medir daqui, sem acender a forja."],
		"shelter:0": ["Fechei o respiro por causa da chuva. A bigorna ainda está seca.",
			"Encoste a peça aqui. Quero ouvir se o rebite soltou."],
		"shelter:1": ["Guardei o ferro molhado longe do braseiro.",
			"Deixa a peça na bancada. Peso quando secar, senão o preço sai errado."],
	},
}

static func station_lines(id: String, activity: String) -> PackedStringArray:
	return PackedStringArray(STATION_LINES.get(id, {}).get(activity, []))

static func lines(id: String, met: bool, today: bool, activity: String, raining: bool, restored: bool, quest: String) -> PackedStringArray:
	if id == "celia":
		if restored:
			return PackedStringArray(["Ouvi a praça antes de ver vocês chegando. O vale está diferente.", "Fique para comer. O resto da conversa cabe na mesa."])
		if not met:
			return PackedStringArray(["Você voltou. A porta continua emperrando no mesmo lugar?", "Se emperrar, levante um pouco pelo puxador. Seu pai fazia assim. Como você está?"])
		if raining:
			return PackedStringArray(["A chuva fez o trabalho do regador hoje.", "Tenho chá pronto. Pode ficar aqui até a chuva passar."])
		if today:
			return PackedStringArray(["Encontrou o que procurava?", "Passe pela mesa da praça quando quiser conversar com calma."])
		if activity.begins_with("work"):
			return PackedStringArray(["Estou deixando a praça pronta antes que cheguem as crianças.", "Hoje faltaram duas canecas. Aposto que deixaram as duas no poço outra vez."])
		return PackedStringArray(["Já fechei a cozinha. Senta um minuto comigo.", "Eu guardo o pão de hoje para o café de amanhã. Quer levar um pouco?"])
	if quest == "rumors" and not today:
		return PackedStringArray(["Iara viu luz no lago. Parece conversa até você ver este cristal esquentar longe da forja.", "Pergunte a ela para que lado a luz subiu. Eu consigo consertar sua ferramenta, mas não sei consertar um rio."])
	if not met:
		return PackedStringArray(["Mostre a ferramenta. Uma folga pequena acaba virando cabo partido.", "Se precisar de reparo, me procure na ferraria. Um cristal esquentou sozinho aqui. Iara viu algo parecido no Lago Sereno."])
	if raining:
		return PackedStringArray(["Fechei o respiro da forja. Água no ferro quente dá um susto que ninguém merece.", "Se trouxe minério, deixo secar aqui antes de pesar."])
	if today:
		return PackedStringArray(["Faltou alguma medida?", "Posso conferir a ferramenta outra vez. O martelo já está à mão."])
	if activity.begins_with("work"):
		return PackedStringArray(["Escutou a batida? Esta peça já não responde como ferro bom.", "Se você vier da mina com cobre limpo, eu tenho uso para ele."])
	return PackedStringArray(["O martelo pode descansar um pouco.", "Amanhã eu volto para a bancada cedo. Hoje ainda posso olhar uma rachadura."])
