extends RefCounted
## Existing calendars, tasks and receipts remain authoritative. The neighbors
## look at the same public progress as the player using the street stations.
const Dates=preload("res://scripts/e3_festival_calendar.gd")
const Fair=preload("res://scripts/e3_return_fair.gd")
const Seasons=preload("res://scripts/e3_seasonal_festivals.gd")
const SUFFIX={Fair.ID:"fair",Seasons.LIGHTS:"lights",Seasons.VIGIL:"vigil",Seasons.ROOTS:"roots"}
const PEOPLE={
	Fair.ID:{
		"celia":{
			"at":Vector2(810,580),"shift":41,"job":"Separando um morango para a feira","cue":"berry",
			"setup":"Esse morango é pra quem chegar primeiro. Até a feira abrir, a escolha ainda pode mudar.",
			"first":"Segura a cesta por baixo quando trouxer. Tem morango que chega de cabeça pra baixo, todo amassadinho. Esses são meus.",
			"annual":"As três cestas que você trouxe voltaram vazias. Olha o que veio nelas desta vez.",
			"late":"Pode escolher a primeira cesta. Gosto quando as cores mudam de lugar.",
			"done":"Ficou tudo arrumado tão bonito que uma menina pediu licença pra pegar um morango. Eu dei dois.",
			"ask":"Por que os amassados?",
			"aside":"Pela manhã ponho esses no fundo da chaleira com um pingo d’água. O cheiro faz a rua inteira perguntar se tem feira de novo.",
			"morning":"Passei a água quente nos morangos da feira. O fundo da chaleira ficou cor-de-rosa. Deixei assim.",
			"next_ask":"Alguém sentiu o cheiro?",
			"next_aside":"Um menino parou no portão com a caneca na mão. Disse que era pra mãe. Lambi a colher enquanto ele tomava.",
			"other":"Conversar sobre a vila",
		},
		"bento":{
			"at":Vector2(642,609),"shift":45,"job":"Firmando a alça de uma cesta","cue":"greet",
			"setup":"Esse rebite segura. A prova é encher a cesta e levar até a banca.",
			"first":"Se a alça ranger, larga a cesta comigo. O fundo eu já conferi.",
			"annual":"O peso das suas cestas arredondou a madeira bem aqui. Agora cabe na mão.",
			"late":"Botei um rebite em cada alça. Pode vir pelo lado da ladeira sem medo.",
			"done":"Você trouxe as três. Eu fiquei olhando a alça o caminho inteiro. Agora já posso olhar os morangos.",
			"ask":"E se soltar?",
			"aside":"Se soltar, eu volto com você até onde soltou. Cesta, verdura, rebite. A gente traz tudo de uma vez.",
			"morning":"A cesta que você trouxe voltou debaixo do meu braço. Na oficina, já tá cheia de prego.",
			"next_ask":"Tantos assim?",
			"next_aside":"Sobrou um canto pro meu almoço. Ontem só fui lembrar dele quando a última cesta passou.",
			"other":"Falar da ferraria",
		},
	},
	Seasons.LIGHTS:{
		"iara":{
			"at":Seasons.SITES[Seasons.LIGHTS].hosts.iara,"shift":45,"job":"Alinhando a boia ao reflexo","cue":"listen",
			"setup":"Pintei a boia metade de branco. Quero saber se vou enxergar a ponta quando a luz cair na água.",
			"first":"Depois da primeira luz tem água escura. É lá que eu olho pra ver a boia sumir.",
			"annual":"Na sua pescaria, a boia sumiu e ficou só o reflexo. Pintei a minha de branco pra ver se engana a vista de novo.",
			"late":"Tem lugar na ponta do píer. Se a boia sumir ali, a água avisa antes da linha.",
			"done":"Seu peixe passou debaixo da luz. Parecia que tinha levado o pavio aceso nas costas.",
			"ask":"A ponta branca ajuda?",
			"aside":"Ajuda até passar por uma luz. Aí aparecem duas boias. Uma eu sinto aqui, na ponta do dedo.",
			"morning":"Um menino me perguntou onde foi parar a luz que o seu peixe levou. Mostrei a ele o sol na água.",
			"next_ask":"E ele acreditou?",
			"next_aside":"Foi esperar o sol sumir. Queria ver se o peixe sabia o caminho de volta.",
			"other":"Conversar sobre o lago",
		},
		"nara":{
			"at":Seasons.SITES[Seasons.LIGHTS].hosts.nara,"shift":32,"job":"Protegendo a chama no cais","cue":"knot",
			"setup":"A vela ainda tá no abrigo da minha mão. Quando a margem escurecer eu levo pra ponta.",
			"first":"Vou baixar um pouco a lanterna. O reflexo comprido atrapalha quem tá de olho na linha.",
			"annual":"A chama quase apagou quando você puxou o peixe. Hoje eu trouxe mais pavio.",
			"late":"Na primeira vez fiquei olhando a vela. Agora vejo o vento pela chama na água.",
			"done":"Você puxou a linha e eu guardei a chama na mão. Veio água até no meu cotovelo. Pavio seco.",
			"ask":"Quanto tempo ela dura?",
			"aside":"Até a última pessoa voltar por essa tábua. Pus uma vela inteira de reserva no bolso.",
			"morning":"Fui trocar o pavio depois da sua pescaria. Tinha uma escama grudada no vidro. Ainda brilha.",
			"next_ask":"Vai limpar?",
			"next_aside":"Deixei de molho. Se a escama ficar, fica. Gosto de saber qual lanterna viu o peixe.",
			"other":"Falar dos barcos",
		},
	},
	Seasons.VIGIL:{
		"ema":{
			"at":Seasons.SITES[Seasons.VIGIL].hosts.ema,"shift":45,"job":"Abrindo o caderno da vigília","cue":"linen",
			"setup":"Se eu puser o pano por baixo, a capa puxa o sereno. O papel fica seco.",
			"first":"Deixei uma página em branco pra cada marca na passarela. A do vaga-lume é pequenina. Um ponto basta.",
			"annual":"Guardei suas três marcas entre as folhas. O papel fechou torto na altura da libélula.",
			"late":"A capa já tomou duas chuvas. Por dentro ainda cabe o que você encontrar esta noite.",
			"done":"Luz, casco e asas. Fechei o caderno e abri de novo. Tudo que você viu ficou no lugar.",
			"ask":"E se eu não vir nada?",
			"aside":"Fica quietinho na marca. Quando a tábua para de tremer, dá pra ver a asa mexendo.",
			"morning":"Fui arejar o caderno. O papel abriu sozinho na página das suas três marcas.",
			"next_ask":"Molhou?",
			"next_aside":"Só o fio que prende as folhas. Passei um novo, bem amarelo, pra achar a página quando chegar de noite.",
			"other":"Conversar sobre o brejo",
		},
		"rony":{
			"at":Seasons.SITES[Seasons.VIGIL].hosts.rony,"shift":42,"job":"Conferindo os bichos com a lupa","cue":"warning",
			"setup":"A lente embaçou. Vou ter que anotar pelo tamanho do barulho.",
			"first":"Se ouvir a tábua ranger, sou eu procurando o besouro. Pra fazer o registro, espere eu passar.",
			"annual":"Relatório anterior, três marcas suas e uma espécie nova minha. A minha era uma gota de água.",
			"late":"Com a lupa, a passarela tem o dobro de moradores. Ainda tô tirando da conta os meus dedos.",
			"done":"Eu já ia anunciar uma espécie nova. Virei o seu registro e era o besouro de barriga pra cima.",
			"ask":"Por que tanta pressa?",
			"aside":"Uma vez fiquei até amanhecer esperando um inseto mexer a pata. Era a letra da página de trás.",
			"morning":"Apliquei a lupa ao seu registro. Apareceram mais três bichos. Dois eram tinta.",
			"next_ask":"E o terceiro?",
			"next_aside":"Voou antes do relatório. Vou precisar de uma página com tampa.",
			"other":"Falar da investigação",
		},
	},
	Seasons.ROOTS:{
		"celia":{
			"at":Seasons.SITES[Seasons.ROOTS].hosts.celia,"shift":37,"job":"Resguardando as folhas novas","cue":"seedling",
			"setup":"Separei as mudas pelo tamanho da folha. A menor vai perto de quem passa devagar.",
			"first":"Tem três casas esperando as mudas do poço. Quando for plantar, deixe o nome da rua virado pra fora.",
			"annual":"A menor das que você plantou deu uma folha do tamanho da minha mão. Trouxe a filha dela.",
			"late":"O papel das etiquetas amolece com o frio. Segura pelo caixote e chega tudo junto.",
			"done":"Você deixou as três na terra. A da entrada já dobrou a folha pra luz.",
			"ask":"Como escolhe a casa?",
			"aside":"Eu pergunto quem abre a janela mais cedo. A primeira folha sempre procura essa fresta.",
			"morning":"A muda que você plantou na entrada foi pra janela de uma casa fechada havia tempo. Hoje abriram as duas folhas.",
			"next_ask":"Quem mora lá?",
			"next_aside":"Ainda vou bater. Hoje passei devagar pra dar tempo de regarem em paz.",
			"other":"Falar sobre a fazenda",
		},
		"dora":{
			"at":Seasons.SITES[Seasons.ROOTS].hosts.dora,"shift":48,"job":"Escrevendo etiquetas para as janelas","cue":"ladle",
			"setup":"Fiz a etiqueta da cozinha dos dois lados. Quero enxergar o nome lá de dentro.",
			"first":"Se for plantar, guarde a muda do caminho pra minha janela. É a que pega sol na hora do almoço.",
			"annual":"A muda que você deixou aguentou o vapor da minha panela. Trouxe uma etiqueta maior.",
			"late":"Escrevi ‘cozinha’ grande o bastante pra alguém acertar a janela desta vez.",
			"done":"Já vi a minha na terra. Amanhã cedo vou buscar antes de pôr a água pra ferver.",
			"ask":"Ela vai gostar da cozinha?",
			"aside":"O vidro fica embaçado quando tem sopa. Vou limpar uma rodinha bem na altura da folha.",
			"morning":"Levei sua muda pra janela. Toda vez que levanto a tampa, ela recebe uma nuvenzinha.",
			"next_ask":"E a etiqueta?",
			"next_aside":"Pus virada pra dentro. Assim, quando estiver cozinhando, lembro que tenho mais uma boca pra dar água.",
			"other":"Falar da cozinha",
		},
	},
}

static func day_of(day:int)->Dictionary:
	if day<1:return {}
	var date:Dictionary=Dates.EVENTS[floori(posmod(day-1,56)/14.0)]
	return date if date.day==posmod(day-1,14)+1 else {}

static func owns(id:String)->bool:
	return id in PEOPLE

static func shift(date:Dictionary,npc:String,minute:float)->Dictionary:
	var work:Dictionary=PEOPLE[date.id].get(npc,{})
	if work.is_empty() or minute<date.opens-work.shift or minute>=date.closes:
		return {}
	var key:="festival:"+str(date.id)
	if date.id==Fair.ID and minute>=date.opens:
		key="market:bread" if npc=="celia" else "market:repairs"
	return {"area":date.region,"key":key,"target":work.at,"label":work.job,"face":Vector2.DOWN}

static func receipt(id:String,date:int)->String:
	return Fair.receipt(date) if id==Fair.ID else Seasons.receipt(id,date)

static func state(game:Node,info:Dictionary)->Dictionary:
	var id:String=info.id
	var marks:Dictionary=game.reward_receipts
	var prior:=false
	var today:=int(game.day)
	if today>56:
		var prefix:=receipt(id,0).trim_suffix("0")
		for name:String in marks:
			if name.begins_with(prefix):
				var day:=int(name.substr(prefix.length()))
				if day>0 and day<today and (today-day)%56==0:
					prior=true
					break
	return {"setup":game.minutes<info.opens,"participated":marks.has(receipt(id,today)),
		"had_previous":prior,"later_year":today>56,"held":Fair.carried(game) if id==Fair.ID else -1,
		"count":Fair.displayed(game) if id==Fair.ID else Seasons.progress(game,id)}

static func dialogue(id:String,npc:String,context:Dictionary)->Dictionary:
	var voice:Dictionary=PEOPLE[id][npc].duplicate()
	if context.setup:
		voice["line"]=voice.setup
	elif context.participated:
		voice["line"]=voice.done
	else:
		voice["line"]=voice.annual if context.had_previous else (voice.late if context.later_year else voice.first)
		if npc=="celia" and id==Fair.ID and context.held==2:
			voice.line="Chegou com os morangos. Traz pra perto, vou separar os que pegaram o peso da cesta."
		if npc=="bento" and id==Fair.ID and context.held>=0:
			voice.line="A alça aguentou até aqui. Falta levar a cesta até a distribuição. Guarda essa mão por baixo."
		if npc=="iara" and not context.rod:
			voice.line="Venha ver a boia sumir entre as luzes. Tenho uma vara pra emprestar, se quiser pescar do píer."
		if npc=="ema" and id==Seasons.VIGIL and context.count>0:
			voice.line="A primeira anotação pegou um pouco de sereno. Deixei a página aberta pro resto."
		if npc=="celia" and id==Seasons.ROOTS and context.count>0:
			voice.line="Já tem folha na terra. Vira a etiqueta pra rua quando plantar a próxima."
	if npc=="ema" and "rony" in context.on_duty:
		voice.aside="Espera o Rony passar. O casco escuro brilha quando a tábua para de tremer."
	if npc=="celia" and id==Seasons.ROOTS and "dora" in context.on_duty:
		voice.aside="Pergunte a quem abre a janela primeiro. A Dora abriu a dela antes do forno hoje."
	return voice

static func morning(game:Node,npc:String)->Dictionary:
	var date:=int(game.day)-1
	var info:=day_of(date)
	if info.is_empty() or npc not in PEOPLE[info.id] or not game.reward_receipts.has(receipt(info.id,date)):
		return {}
	return PEOPLE[info.id][npc]
