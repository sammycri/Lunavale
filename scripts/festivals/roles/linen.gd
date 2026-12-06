extends RefCounted
## Which side of a cloth is the front? To each neighbour it is a different image.
const LEAVES = ["samambaia","capuchinha","salgueiro","trevo"]
const VOICES = {
	"flora":{
		"setup":"Tem que molhar a folha um pouquinho. Se ela enrolar agora, a prensa só pega a beiradinha.",
		"first":"Olha essa folha mordida. Um bichinho recortou a borda melhor do que eu faria. Guardei pra mim.",
		"late":"O trevo cresceu no pé do varal. Deixei um pouco lá e trouxe uma folha pra prensa.",
		"annual":"A tinta do seu pano ficou no meu avental. De vez em quando visto ele pra vir ao viveiro.",
		"done":"Se alguém perguntar que folha é essa, vou dizer pra olhar devagar. Metade do gosto tá em adivinhar.",
		"ask":"Pode usar folha mordida?",
		"aside":"Ela leva o caminho do bicho pro pano. Uma vez achei o caminho inteiro de uma lagarta, da ponta até o talo.",
		"other":"Falar do viveiro","cue":"flower",
	},
	"ines":{
		"setup":"Tira as farpas antes de prender. Linho desfia com um sopro.",
		"first":"Madeira de poda. Pega dois. O vento daqui puxa pela ponta.",
		"annual":"Olhei as marcas que ficaram na corda. Tem uma que sei que é do seu pano.",
		"piece":"Passa o dedo no pregador que levou. A parte lisa fica do lado do linho.",
		"done":"Dobrei a ponta do seu pano sobre a corda. A tinta fica longe da madeira.",
		"ask":"Quem fez os pregadores?",
		"aside":"Eu. Pus o primeiro no cabelo. Ficou bom demais pra vender.",
		"other":"Perguntar pela coleta","cue":"sorting",
	},
	"caio":{
		"setup":"Tô esperando a abelha sair da flor. Fica com a folha, se quiser.",
		"first":"Pra fazer amarelo, dá pra usar a flor caída. A de cima… bom, a de cima ainda tem visita.",
		"annual":"Da última vez levei uma prova sua pro apiário. Fiquei um tempão olhando o desenho mudar na sombra.",
		"done":"Gostei. Se você pendurar perto das colmeias, eu te conto quem veio olhar primeiro.",
		"ask":"Uma abelha pousaria no pano?",
		"aside":"Na flor que eu fiz, uma pousou. Olhou um pouco e foi embora. Eu quase pedi desculpa.",
		"other":"Perguntar pelas colmeias","cue":"comb",
	},
	"lia":{
		"setup":"Olha o céu antes de sacudir o pano. Eu já desenhei uma mosca que achei que era tinta.",
		"first":"A mariposa passa um tempão de asa fechada. Abrir o pano me dá a mesma vontade de espiar.",
		"annual":"Eu queria comparar o seu pano com a asa que achei no viveiro. Fiz duas páginas no caderno.",
		"done":"Posso desenhar a metade que ficou mais escura? É nela que eu vejo o bicho.",
		"ask":"Qual é o lado certo?",
		"aside":"Pra mim, o que parece uma asa. Se eu gostar dos dois, desenho o bicho voando.",
		"other":"Conversar sobre os insetos","cue":"notebook",
	},
	"sol":{
		"setup":"A primeira folha que a Flora abriu parecia a curva da estrada. Já tô com papel na mão.",
		"first":"Se a gente virar o pano de lado, a folha vira uma ilha. Falta decidir onde é a praia.",
		"annual":"Guardei uma beirada branca do seu desenho no meu mapa. Se você fizer outra ilha, ela cabe lá.",
		"done":"Vou deixar o nome desse lugar em branco no mapa. Você escolhe quando voltar.",
		"ask":"E quem mora nessa ilha?",
		"aside":"Quero perguntar à pessoa que fez. Tem lugar que precisa de um dia inteiro antes de ganhar nome.",
		"other":"Falar da cartografia","cue":"chart",
	},
}
const MEMORIES = [
	"Tirei seu pano antes do orvalho. A samambaia deixou no meu pulso uma fileirinha de dentes verdes.",
	"Desprendi a capuchinha do linho. Até a marca que a chuva fez na folha ficou impressa.",
	"O salgueiro do seu pano fez uma curva bonita. Fui lá no viveiro ver de qual ramo eu tinha tirado a folha.",
	"Achei outro trevo debaixo da corda. O seu ganhou companhia antes mesmo de secar.",
]

static func invitation(tomorrow: bool)->String:
	return "%s vou estender o varal do viveiro. Apanhei folhas que cabem na palma da mão. Quero ver o tamanho que ganham no linho."%("Amanhã" if tomorrow else "Hoje")

static func introduction(public:Dictionary)->String:
	var new_leaf:bool=int(public.get("year",1))>1
	return ("Tem trevo na prensa. " if new_leaf else "")+"Escolha duas folhas e onde pôr cada uma. A dobra repete o desenho do outro lado."

static func stall(public:Dictionary)->String:
	return VOICES.ines.piece if public.get("piece",false) else "Alisei os pregadores até deslizarem pelo linho. A madeira veio da poda de inverno."

static func leaf(work:Dictionary,index:int=0)->int:
	var motifs:Array=work.get("motifs",[])
	return clampi(int(motifs[index]),0,3) if motifs.size()>index else 0

static func position(work:Dictionary)->String:
	var cells:Array=work.get("cells",[])
	if cells.size()!=2:return ""
	var a:=int(cells[0])
	var b:=int(cells[1])
	if a%3==2 and b%3==2:return "wings"
	if a%3==0 and b%3==0:return "channel"
	@warning_ignore("integer_division")
	if a/3==b/3:return "branch"
	if a%3==b%3:return "steps"
	return "islands"

static func result(work:Dictionary,_repeat:bool=false)->String:
	var list:PackedStringArray=[]
	for i:int in 2:
		list.append(LEAVES[leaf(work,i)])
	var marks:="Duas marcas de %s."%list[0] if list[0]==list[1] else "%s e %s."%[list[0].capitalize(),list[1]]
	var pattern:String={"wings":"A dobra juntou as asas.","channel":"Ficou um rio claro no meio.","branch":"Quatro folhas no mesmo ramo.","steps":"O desenho sobe pelo linho.","islands":"Dá pra ver as ilhas dos dois lados."}.get(position(work),"")
	return marks+" "+pattern

static func dialogue(npc:String,public:Dictionary,role:Dictionary)->Dictionary:
	var text:String=role.line
	var companions:Array=public.get("on_duty",[])
	var made:bool=public.get("participated",false)
	var work:Dictionary=public.get("current_work",{})
	var year:=int(public.get("year",1))
	if not public.get("setup",false):
		if npc=="flora" and not made and year>1:
			if public.get("had_previous",false):
				text="Da outra vez você pôs %s no pano. Nasceu trevo no pé do varal. Quer misturar?"%LEAVES[leaf(public.previous_work)]
			else:
				text=VOICES.flora.late
		if npc=="caio" and not made and "lia" in companions:
			text="A Lia tá vendo uma mariposa no pano. Eu consegui ver a asa agora que ela mostrou."
		if npc=="lia" and "sol" in companions:
			role.aside="Sol diz que a minha mariposa tem praia. Pedi que ela espere eu terminar de contar as pintinhas da asa."
		if npc=="sol" and made:
			text={
				"wings":"Juntou as margens bem na dobra. Se tiver ponte nesse mapa, é ali.",
				"channel":"Duas margens e um rio inteiro no meio. De que lado você ia querer morar?",
				"branch":"Tá tudo na mesma linha. Me lembra as casas na beira da estrada.",
				"steps":"Parece que dá pra subir de um lugar pro outro. Vou pôr as pedras no meu mapa.",
				"islands":"De uma ilha à outra, tem que ir de barco. Vou deixar a enseada aberta.",
			}.get(position(work),text)
		if npc=="lia" and made and position(work)=="wings":
			text="Agora eu vi. Ali onde as marcas encostam é o corpo da mariposa. Imagina ela fechando as asas."
		if npc=="ines" and public.get("piece",false):
			text=VOICES.ines.piece
	role.line=text
	return role

static func echo(_npc:String,work:Dictionary)->String:
	return MEMORIES[leaf(work)]
