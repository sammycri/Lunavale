class_name SocialCatalog
extends RefCounted
## Conteúdo social original. Elegibilidade, custos e persistência pertencem a Game.
## Estações: 0 primavera, 1 verão, 2 outono, 3 inverno; calendário de 14 dias.
## Clóvis tem uma data escolhida, não uma data de fabricação recuperada.

const PROFILES := {
	"celia": {
		"birthday_season": 0, "birthday_day": 3,
		"loved": ["flower", "pumpkin"], "liked": ["turnip", "carrot_soup", "seed"], "disliked": ["iron", "gear"],
		"reactions": {"love": "Ah, você reparou! Isso merece um lugar bem à vista na minha mesa.", "like": "Vai fazer parte de uma tarde boa. Obrigada por lembrar de mim.", "neutral": "Não esperava visita com embrulho. Venha conversar um pouco também.", "dislike": "Prefiro presentes sem pontas e graxa. Minhas gavetas já sofreram bastante."}},
	"bento": {
		"birthday_season": 2, "birthday_day": 2,
		"loved": ["iron", "carrot_soup"], "liked": ["copper", "gear", "omelet"], "disliked": ["fish", "butterfly"],
		"reactions": {"love": "Acertou em cheio. Vou até largar o martelo para agradecer direito.", "like": "Boa escolha. Quem vive de consertar também gosta de receber um cuidado.", "neutral": "Para mim? Certo. Arranjo um canto longe das faíscas.", "dislike": "Isso e o calor da oficina não combinam. Melhor escolher outra coisa da próxima vez."}},
	"iara": {
		"birthday_season": 1, "birthday_day": 4,
		"loved": ["grilled_fish", "herb"], "liked": ["fish", "fiber", "moonberry"], "disliked": ["copper", "iron"],
		"reactions": {"love": "Agora você conseguiu me tirar os olhos da boia. Excelente presente.", "like": "Gostei. Cabe direitinho num dia passado na beira do lago.", "neutral": "Obrigada. Gosto quando a visita traz novidade, mesmo sem saber o que fazer com ela.", "dislike": "Não levo minério na sacola de pesca. Pesa, suja e ainda espanta meu bom humor."}},
	"nilo": {
		"birthday_season": 0, "birthday_day": 8,
		"loved": ["turnip", "seed_moonberry"], "liked": ["seed_carrot", "pumpkin", "corn"], "disliked": ["fish", "stone"],
		"reactions": {"love": "Eu ia perguntar o preço. Que mania! Obrigado; este fica comigo.", "like": "Você conhece meus gostos. Vou guardar separado das mercadorias.", "neutral": "Uma entrada no estoque afetivo. Não, essa planilha não existe. Ainda.", "dislike": "Meu balcão é pequeno, e isso não é algo que eu queira levar para casa."}},
	"dora": {
		"birthday_season": 2, "birthday_day": 6,
		"loved": ["herb", "fish"], "liked": ["egg", "tomato", "milk"], "disliked": ["gear", "copper"],
		"reactions": {"love": "Olha só! Já estou imaginando o cheiro vindo da panela.", "like": "Isso vai render uma experiência boa na cozinha. E talvez uma bagunça.", "neutral": "Vou tirar o avental para receber; presente não é encomenda.", "dislike": "Se eu puser isso junto dos ingredientes, alguém vai mastigar uma surpresa péssima."}},
	"amelia": {
		"birthday_season": 3, "birthday_day": 5,
		"loved": ["relic", "herb"], "liked": ["flower", "moonberry", "carrot_soup"], "disliked": ["fish", "milk"],
		"reactions": {"love": "Que atenção rara. Vou reservar um momento sem interrupções para apreciar.", "like": "Obrigada. Nem tudo que guardo precisa receber número e etiqueta.", "neutral": "Um presente também é um pequeno relato de quem veio visitar.", "dislike": "Tenho receio de guardar isso perto dos papéis. O arquivo já tem cheiros suficientes."}},
	"lia": {
		"birthday_season": 0, "birthday_day": 5,
		"loved": ["butterfly", "flower"], "liked": ["firefly", "seed_tomato", "herb"], "disliked": ["fish", "gear"],
		"reactions": {"love": "Que beleza de observação! Vou olhar com cuidado, sem apressar nada.", "like": "Gostei muito. Você está começando a perceber o que me chama a atenção.", "neutral": "Talvez eu descubra um detalhe interessante. Obrigada por trazer.", "dislike": "É gentil lembrar de mim, mas isso não serve às observações que faço aqui."}},
	"teo": {
		"birthday_season": 1, "birthday_day": 2,
		"loved": ["moonberry", "wood"], "liked": ["butterfly", "corn", "omelet"], "disliked": ["iron", "herb"],
		"reactions": {"love": "É meu mesmo? Vou mostrar para a minha mãe antes de usar. Promessa de explorador!", "like": "Esse presente vai entrar no meu relatório. Na parte das coisas boas!", "neutral": "Ainda não sei o que inventar com isso. Posso pensar depois?", "dislike": "Obrigado, mas não gostei muito. Minha mãe disse que posso falar sem fazer careta."}},
	"otavio": {
		"birthday_season": 3, "birthday_day": 2,
		"loved": ["stew", "stone"], "liked": ["wood", "iron", "grilled_fish"], "disliked": ["flower", "butterfly"],
		"reactions": {"love": "Isso sim. Me conhece melhor que muito companheiro de turno.", "like": "Vou aproveitar bem. Obrigado por passar aqui por minha causa.", "neutral": "Está recebido. Não precisava carregar mais peso na subida.", "dislike": "Coisa delicada assim não se dá bem comigo perto do guincho. Tenho medo de estragar."}},
	"mara": {
		"birthday_season": 2, "birthday_day": 9,
		"loved": ["crystal", "moonberry"], "liked": ["stone", "relic", "flower"], "disliked": ["fish", "iron"],
		"reactions": {"love": "Essa cor! Espere, quero ver pela luz do outro lado. Você escolheu muito bem.", "like": "Tem um detalhe aqui que eu adorei. Obrigada por me dar tempo para repará-lo.", "neutral": "Vou observar antes de decidir onde pôr. Sempre faço isso, até com cadeiras.", "dislike": "Não é do meu gosto. Prefiro a bancada e o almoço sem esse cheiro metálico tão forte."}},
	"rui": {
		"birthday_season": 1, "birthday_day": 9,
		"loved": ["wood", "grilled_fish"], "liked": ["fiber", "corn", "carrot"], "disliked": ["moonberry", "milk"],
		"reactions": {"love": "Hoje a entrega veio na direção certa! Essa eu recebo com gosto.", "like": "Boa lembrança. Cabe na carroça e melhora a viagem.", "neutral": "Assino recibo ou basta um obrigado? Então: obrigado.", "dislike": "Minha barriga não gosta muito disso na estrada. Já fiz a experiência, infelizmente."}},
	"nara": {
		"birthday_season": 1, "birthday_day": 6,
		"loved": ["fiber", "carrot_soup"], "liked": ["grilled_fish", "herb", "flower"], "disliked": ["stone", "iron"],
		"reactions": {"love": "Acertou. Dá até vontade de encerrar o expediente um pouco mais cedo.", "like": "Vou levar para o meu canto no cais. Obrigada pela lembrança.", "neutral": "Preciso descobrir onde guardar. A cabine é pequena, mas a intenção chegou inteira.", "dislike": "Mais lastro? O barco já tem o peso de que precisa. Prefiro algo leve."}},
	"gaspar": {
		"birthday_season": 3, "birthday_day": 9,
		"loved": ["fiber", "herb"], "liked": ["fish", "carrot_soup", "wood"], "disliked": ["gear", "iron"],
		"reactions": {"love": "Ora, parece que alguém ouviu minhas histórias até nas partes úteis!", "like": "Foi uma boa visita antes do presente. Agora ficou melhor ainda.", "neutral": "Isso me lembra um caso... Não, espere. Primeiro deixo você falar.", "dislike": "Tenho uma caixa disso que nunca consegui aproveitar. Não queria começar outra."}},
	"sora": {
		"birthday_season": 3, "birthday_day": 12,
		"loved": ["crystal", "firefly"], "liked": ["moonberry", "relic", "omelet"], "disliked": ["fish", "grilled_fish"],
		"reactions": {"love": "Ah! Vou separar um caderno só para olhar isto com calma. Obrigada!", "like": "Você pensou nas minhas longas observações. Isso me deixa contente.", "neutral": "Não encontro uma categoria para este presente. Posso gostar da surpresa mesmo assim.", "dislike": "Desculpe, cheiro de peixe me enjoa. Moro no lago: a ironia não passou despercebida."}},
	"ema": {
		"birthday_season": 0, "birthday_day": 11,
		"loved": ["carrot_soup", "fiber"], "liked": ["wood", "flower", "pumpkin"], "disliked": ["copper", "iron"],
		"reactions": {"love": "Era justamente um carinho desses que eu queria hoje. Você percebeu.", "like": "Vou guardar para mim desta vez. É bom receber cuidado também.", "neutral": "Obrigada. Vou pôr onde Lume não alcance; ele acha que toda visita é para ele.", "dislike": "Prefiro não ter isso solto em casa. Já passo tempo demais tirando coisas das patas do Lume."}},
	"davi": {
		"birthday_season": 2, "birthday_day": 4,
		"loved": ["wood", "omelet"], "liked": ["fiber", "copper", "carrot"], "disliked": ["flower", "fish"],
		"reactions": {"love": "Aí está uma pessoa que conhece a felicidade de um carpinteiro.", "like": "Gostei. Vou pôr no alto, porque serragem entra em qualquer canto.", "neutral": "Deixa eu limpar as mãos. Não quero receber seu presente cheio de cola.", "dislike": "Aqui isso perde o frescor depressa, e eu fico chateado de ver. Prefiro outra coisa."}},
	"rony": {
		"birthday_season": 0, "birthday_day": 14,
		"loved": ["stew", "flower"], "liked": ["carrot_soup", "fiber", "pumpkin"], "disliked": ["gear", "copper"],
		"reactions": {"love": "Aceito esta honraria com enorme... Pode me dar logo? Estou muito contente!", "like": "Gentileza registrada pela guarda dos caminhos. E por mim, que gostei bastante.", "neutral": "Recebo sua oferta com solenidade. A utilidade será investigada depois.", "dislike": "Receio que isso enferruje na minha sacola. Meu ofício envolve uma quantidade heroica de umidade."}},
	"joana": {
		"birthday_season": 2, "birthday_day": 12,
		"loved": ["herb", "carrot_soup"], "liked": ["stew", "carrot", "flower"], "disliked": ["gear", "relic"],
		"reactions": {"love": "Você trouxe o que eu daria a alguém de quem gosto. Que bom estar deste lado.", "like": "Vou aproveitar na minha pausa. Sim, pretendo fazer uma pausa de verdade.", "neutral": "Obrigada. Deixa eu receber sem começar a planejar para quem repassar.", "dislike": "Não me sinto bem recebendo isso. Minha prateleira precisa de coisas simples, sem mistério."}},
	"flora": {
		"birthday_season": 0, "birthday_day": 1,
		"loved": ["seed_moonberry", "seed_pumpkin"], "liked": ["seed_carrot", "flower", "tomato"], "disliked": ["gear", "iron"],
		"reactions": {"love": "Ah, isso merece a minha melhor etiqueta. Vou cuidar com muita atenção.", "like": "Você lembrou do que cresce bem nas minhas mãos. Obrigada.", "neutral": "Nem tudo precisa ir para o viveiro. Posso guardar algo só porque veio de você.", "dislike": "Isso toma um espaço que eu preferia deixar para as plantas. Não é muito meu gosto."}},
	"caio": {
		"birthday_season": 1, "birthday_day": 12,
		"loved": ["flower", "moonberry"], "liked": ["firefly", "corn", "seed_tomato"], "disliked": ["fish", "grilled_fish"],
		"reactions": {"love": "Você acertou tão bem que eu esqueci o que ia dizer. Era obrigado. Muito obrigado.", "like": "Gostei bastante. Vou tentar não sorrir sozinho na volta ao apiário.", "neutral": "É gentil da sua parte. Posso levar um tempo para encontrar uso, mas vou lembrar da visita.", "dislike": "O cheiro é forte demais para mim. Não precisa se preocupar; agora você já sabe."}},
	"sol": {
		"birthday_season": 2, "birthday_day": 14,
		"loved": ["herb", "moonberry"], "liked": ["fiber", "carrot", "omelet"], "disliked": ["iron", "stone"],
		"reactions": {"love": "Perfeito para levar comigo. Você pensou até nos bolsos da minha mochila.", "like": "Gostei. Vai comigo na próxima caminhada curta. Curta de verdade desta vez.", "neutral": "Uma surpresa fora do mapa. Obrigada; vou descobrir onde ela cabe.", "dislike": "Meu ombro já reclamou só de olhar. Prefiro não carregar pedra ou minério por diversão."}},
	"ines": {
		"birthday_season": 3, "birthday_day": 7,
		"loved": ["herb", "fiber"], "liked": ["seed_carrot", "carrot", "carrot_soup"], "disliked": ["flower", "crystal"],
		"reactions": {"love": "Boa escolha. Dá para ver que você prestou atenção.", "like": "Isso eu aproveito. Obrigada por lembrar.", "neutral": "Recebo seu cuidado. O uso eu penso depois.", "dislike": "Prefiro ver isso no lugar onde cresceu. Mas já que veio, vou cuidar para não desperdiçar."}},
	"clovis": {
		"birthday_season": 3, "birthday_day": 14,
		"loved": ["gear", "flower"], "liked": ["fiber", "crystal", "wood"], "disliked": ["fish", "milk"],
		"reactions": {"love": "Identifiquei vontade de guardar isto mesmo sem uma tarefa. Creio que adorei o presente.", "like": "Obrigado. Minha preferência por este objeto ficou mais clara quando você o trouxe.", "neutral": "Não há instruções anexadas. Entendido: um presente pode terminar no agradecimento.", "dislike": "Não consigo consumir nem conservar isto. Meu compartimento aquece. Prefiro algo menos perecível."}},
	"baltazar": {
		"birthday_season": 1, "birthday_day": 14,
		"loved": ["omelet", "carrot"], "liked": ["fiber", "moonberry", "seed"], "disliked": ["stone", "iron"],
		"reactions": {"love": "Entrega especial para Baltazar! Vou conferir meu próprio nome duas vezes, só pelo prazer.", "like": "Chegou ao destinatário certo, e ele está bem contente.", "neutral": "Obrigado. Desta vez não preciso perguntar o endereço de quem recebe.", "dislike": "Minha bolsa já pesa mais do que devia. Vamos reservar esse tipo de carga para o Rui."}}
}

const EVENTS := {
	"celia": [
		{"id": "celia_banco", "title": "O lado vazio do banco", "friendship": 40,
			"lines": ["Célia risca mais uma tarefa numa lista que já chegou ao verso.", "Célia: Eu vim sentar cinco minutos. Aí vi a praça inteira precisando de alguma coisa.", "Célia: Engraçado. Deixei espaço para todo mundo nessa lista, menos para mim."],
			"choices": [{"label": "Posso ficar sentado com você.", "response": "Célia: Pode. Sem arrancar mato durante a conversa, viu? Essa regra vale para mim também."}, {"label": "Qual tarefa pode esperar?", "response": "Célia: Varrer folha debaixo de árvore. Acabo e ela faz mais. Essa disputa eu largo por hoje."}]},
		{"id": "celia_receber", "title": "Lugar de convidada", "friendship": 80,
			"lines": ["Célia: Dora me convidou para jantar e proibiu que eu levasse panelas.", "Célia: Ensaiamos? Você bate na porta, e eu tento dizer obrigada sem perguntar o que falta.", "Você bate de leve no banco. Célia quase pergunta quantas cadeiras serão necessárias."],
			"choices": [{"label": "Boa noite, sua cadeira está pronta.", "response": "Célia: Obrigada. Viu? Só isso! Vou sentar antes de me ocorrer outra obrigação."}, {"label": "Hoje queremos ouvir suas histórias.", "response": "Célia: Então separe a noite. Tenho uma sobre você e um computador maior que a mesa. Só conto com sua licença."}]}
	],
	"bento": [
		{"id": "bento_martelo", "title": "O cabo gasto", "friendship": 40,
			"lines": ["Bento mostra dois martelos: um recém-feito e outro com o cabo marcado por muitos dedos.", "Bento: Todo mundo escolhe o novo. Minha mão procura o velho antes de eu pensar.", "Bento: Tem quem chame isso de teimosia. Você também?"],
			"choices": [{"label": "Sua mão conhece esse peso.", "response": "Bento: Conhece mesmo. Não preciso lutar com ele antes de começar o serviço. Obrigado por entender."}, {"label": "O novo merece uma chance.", "response": "Bento: Merece. Amanhã testo num trabalho pequeno. O velho pode descansar sem ir para o lixo."}]},
		{"id": "bento_assinatura", "title": "Uma marca pequena", "friendship": 80,
			"lines": ["Bento: Passei a marcar meus reparos aqui, bem pequeno, perto da junta.", "Bento: Achei que parecia vaidade. Mas queria que alguém soubesse que fui eu quem teve esse cuidado.", "Bento gira a peça, deixando uma pequena letra B visível."],
			"choices": [{"label": "Eu ia procurar sua marca.", "response": "Bento: Ia? Então deixo. Talvez faça a letra um pouco menos escondida na próxima."}, {"label": "Também gosto de assinar o que faço.", "response": "Bento: Você entende a vergonha e a vontade juntas, então. Um dia me mostra algo seu. Pode ser pequeno."}]}
	],
	"iara": [
		{"id": "iara_vazia", "title": "A linha recolhida", "friendship": 40,
			"lines": ["Iara: Outro dia, recolhi a linha e fiquei vendo os círculos na água.", "Iara: Vieram perguntar se não tinha peixe. Tem. Só não quero levar nenhum agora.", "Iara: Nunca viu pescadora passar uma tarde sem pescar?"],
			"choices": [{"label": "O que você está observando?", "response": "Iara: Aquele junco. Três peixinhos se escondem ali toda vez que uma sombra passa. Já reconheço os três."}, {"label": "Posso ficar sem fazer nada também?", "response": "Iara: Pode. Só não transforme isso numa competição de quem relaxa melhor. Tenho fama a preservar."}]},
		{"id": "iara_registro", "title": "Um bom dia sem recorde", "friendship": 80,
			"lines": ["Iara abre um caderno. As páginas antigas têm pesos de peixes; as novas têm desenhos das margens.", "Iara: Antes eu só anotava o que tirava daqui. Estava ficando um retrato bem incompleto.", "Iara: Hoje caberia uma linha sobre uma visita que não pediu segredo de pescaria."],
			"choices": [{"label": "Anote que a companhia foi boa.", "response": "Iara: Vou anotar que a companhia se avaliou muito bem. E, dessa vez, concordo com ela."}, {"label": "Prefiro ouvir o que você escreveria.", "response": "Iara: Escreveria que pude ficar quieta sem parecer aborrecida. É raro. Eu gostei."}]}
	],
	"nilo": [
		{"id": "nilo_coluna", "title": "A coluna sem preço", "friendship": 40,
			"lines": ["Nilo cobre depressa uma coluna de sua caderneta de estoque.", "Nilo: Não são dívidas. São as variedades que quase ninguém compra e eu insisto em guardar.", "Nilo: Este nabo, por exemplo. Minha tia diz que lembra a cozinha de quando era pequena."],
			"choices": [{"label": "Isso merece sua própria coluna.", "response": "Nilo: Vou escrever: alguém sentiria falta. Não cabe nos cálculos, mas cabe no papel."}, {"label": "Você gosta de cultivar esse nabo?", "response": "Nilo: Gosto. Eu ensaiava uma justificativa comercial enorme e você fez uma pergunta tão curta."}]},
		{"id": "nilo_falha", "title": "O vendedor e o canteiro", "friendship": 80,
			"lines": ["Nilo: Esqueci de regar meu próprio canteiro uma vez. Eu! O homem que dá conselho junto com o troco.", "Nilo: Não morreu nada, mas levei uma semana para contar à Flora.", "Nilo: Ela me emprestou um regador. Nem riu. Fiquei quase decepcionado."],
			"choices": [{"label": "Eu também erro na minha horta.", "response": "Nilo: Então podemos trocar relatos de desastre pequeno. Sem clientes ouvindo, por enquanto."}, {"label": "Um conselho com experiência vale mais.", "response": "Nilo: Vou começar pelo que aprendi: olhar o próprio canteiro antes de dar aula sobre o dos outros."}]}
	],
	"dora": [
		{"id": "dora_medida", "title": "Uma pitada de quem?", "friendship": 40,
			"lines": ["Dora tenta escrever uma receita antiga. A mesma linha já foi apagada três vezes.", "Dora: Minha mãe dizia uma pitada. A mão dela tinha metade do tamanho da minha.", "Dora: Se quero que outra pessoa faça, preciso contar mais que a lembrança."],
			"choices": [{"label": "Podemos comparar duas colheres.", "response": "Dora: Boa. Uma prova de cada vez. Nunca pensei que escrever sopa sujasse tanta louça."}, {"label": "Escreva também a história da sua mãe.", "response": "Dora: Numa página ao lado. A receita explica a panela; a história explica por que ainda uso esta."}]},
		{"id": "dora_convidada", "title": "A cozinheira à mesa", "friendship": 80,
			"lines": ["Dora: Joana cozinhou para mim. Eu disse que faltava uma erva antes da primeira colher.", "Dora: Que coisa feia. Passei tanto tempo alimentando os outros que esqueci como receber um prato.", "Dora: Pedi desculpas. Agora estou tentando comer sem revisar a receita."],
			"choices": [{"label": "E estava gostoso?", "response": "Dora: Estava diferente. E gostoso. Olha, já consegui dizer as duas coisas na mesma frase."}, {"label": "O que você diria a um convidado?", "response": "Dora: Senta e aproveita que fizeram pensando em você. Está bem. Aceito meu próprio conselho."}]}
	],
	"amelia": [
		{"id": "amelia_duas", "title": "Duas datas", "friendship": 40,
			"lines": ["Amélia: Duas pessoas lembram datas diferentes para a construção do banco da praça.", "Amélia: Um registro tem uma mancha justamente sobre o mês. É uma mancha muito inconveniente.", "Amélia: Minha antiga ficha mandava escolher uma versão."],
			"choices": [{"label": "Guarde as duas versões.", "response": "Amélia: Com o nome de quem contou e a dúvida bem visível. Um arquivo não precisa vencer a discussão."}, {"label": "O banco ainda pode contar algo.", "response": "Amélia: Os encaixes podem, sim. Vou observar antes de completar o que a mancha não me deixa ler."}]},
		{"id": "amelia_licenca", "title": "Uma página com licença", "friendship": 80,
			"lines": ["Amélia: Gostaria de registrar uma lembrança sua da vila. Não sua carreira inteira; uma lembrança.", "Amélia: Você decide o que pode circular. Ser conhecido não torna sua vida uma estante pública.", "O caderno permanece fechado enquanto ela espera sua resposta."],
			"choices": [{"label": "Pode escrever sobre o computador de casa.", "response": "Amélia: Conte por onde quiser. Depois lemos juntos, e retiro qualquer trecho que não lhe pareça seu."}, {"label": "Hoje prefiro só conversar.", "response": "Amélia: Então guardo o lápis. Não preciso levar um registro de toda boa conversa."}]}
	],
	"lia": [
		{"id": "lia_chapeu", "title": "O besouro de chapéu", "friendship": 40,
			"lines": ["Lia mostra um desenho de Téo: um besouro com um chapéu maior que o corpo.", "Lia: Ele viu a borda da carapaça e inventou o nome. Eu já ia corrigir antes de olhar direito.", "Lia: Quero que ele continue me contando o que vê."],
			"choices": [{"label": "Guarde o apelido junto da descrição.", "response": "Lia: Duas maneiras de reconhecer o mesmo bicho. O chapéu talvez ajude mais gente a lembrar."}, {"label": "Peça que ele desenhe a borda de novo.", "response": "Lia: Assim descubro o que ele observou, sem transformar a conversa numa prova. Boa ideia."}]},
		{"id": "lia_visita", "title": "Caderno de visitas", "friendship": 80,
			"lines": ["Lia: Meu caderno tinha só desenhos perfeitos. Ninguém se animava a desenhar ao lado.", "Lia: Deixei uma página para tentativas, inclusive as minhas. Esta asa torta é de ontem.", "Lia: Você prefere deixar um desenho ou uma descrição?"],
			"choices": [{"label": "Um desenho. Pode sair bem torto.", "response": "Lia: Melhor ainda. A página estava precisando de companhia. O importante é olhar antes de traçar."}, {"label": "Descrever como ela se move.", "response": "Lia: Algo que o meu desenho parado não conta. Vou ler enquanto observo a próxima visitante."}]}
	],
	"teo": [
		{"id": "teo_rastro", "title": "Caso da pegada redonda", "friendship": 40,
			"lines": ["Téo: Investiguei uma pegada na praça. Enorme! Chamei a Lia antes de seguir, como prometi.", "Téo: Era a marca do balde da minha mãe. Acho que meu relatório ficou sem aventura.", "Ele mostra uma folha com um círculo e muitos pontos de interrogação."],
			"choices": [{"label": "Você resolveu um mistério.", "response": "Téo: É verdade! Vou pôr caso encerrado. Um balde também pode ser suspeito."}, {"label": "A melhor parte foi chamar companhia.", "response": "Téo: A Lia disse isso também. E foi ela que descobriu a alça marcada. Equipe funciona!"}]},
		{"id": "teo_chefe", "title": "Chefe da expedição curta", "friendship": 80,
			"lines": ["Téo: Preparei uma expedição da cozinha até o banco da praça. Minha mãe vai junto.", "Téo: Tem água, caminho de volta e uma parada para observar formigas.", "Téo: Eu queria ser o chefe. Mas chefe pode dizer que não sabe alguma coisa?"],
			"choices": [{"label": "Pode perguntar à equipe.", "response": "Téo: Então minha primeira ordem vai ser: alguém sabe para onde foram as formigas? Ordem em forma de pergunta!"}, {"label": "Pode mudar o plano.", "response": "Téo: Se chover, a expedição termina na cozinha. Ainda conta. Lá dá para investigar a sopa."}]}
	],
	"otavio": [
		{"id": "otavio_chamada", "title": "O nome de quem volta", "friendship": 40,
			"lines": ["Otávio passa o dedo pela lista de trabalhadores antes de dobrá-la.", "Otávio: Depois de um susto antigo, passei a conferir os nomes duas vezes.", "Otávio: Tem dia em que a segunda leitura é para eu conseguir respirar."],
			"choices": [{"label": "Fico aqui enquanto você confere.", "response": "Otávio: Obrigado. Não precisa preencher o silêncio. Já ajuda ter alguém do lado de fora da minha cabeça."}, {"label": "Alguém pode dividir essa conferência?", "response": "Otávio: Rui conhece os turnos. Posso pedir que confira comigo, sem fingir que é só para ensinar o serviço."}]},
		{"id": "otavio_mapa", "title": "A folha dobrada", "friendship": 80,
			"lines": ["Otávio: Guardei por anos o desenho de um trecho que cedeu. Tinha vergonha das minhas anotações.", "Otávio: Agora escrevi também o que não sabíamos na época. Talvez evite que outra turma passe pelo mesmo.", "Otávio: Ainda é difícil deixar alguém olhar."],
			"choices": [{"label": "Eu leio no seu ritmo.", "response": "Otávio: Comecemos pela saída. É a parte que quero que todo mundo encontre primeiro."}, {"label": "Podemos fechar por hoje.", "response": "Otávio: Podemos. Tirar da gaveta já foi trabalho bastante. Obrigado por não confundir pausa com desistência."}]}
	],
	"mara": [
		{"id": "mara_fissura", "title": "A nota fora do desenho", "friendship": 40,
			"lines": ["Mara toca de leve uma pedra com fissura. O som termina num pequeno chiado.", "Mara: Eu planejava uma nota limpa. A rachadura resolveu participar.", "Mara: Estou dividida entre corrigir a peça e mudar o que esperava dela."],
			"choices": [{"label": "O chiado faz parte do som.", "response": "Mara: Vou experimentar ao lado de outra pedra. Talvez precise de companhia, não de lixa."}, {"label": "Guarde um registro antes de polir.", "response": "Mara: Assim posso comparar sem fingir que a primeira versão nunca existiu. Você sabe como me deixar curiosa."}]},
		{"id": "mara_mostra", "title": "A peça torta", "friendship": 80,
			"lines": ["Mara: Separei uma peça para mostrar aos vizinhos. É a que quase joguei fora.", "Mara: Escrevi a fissura foi preservada na etiqueta. Parece que estou me defendendo antes de perguntarem.", "Mara: Você colocaria uma explicação ou deixaria a pedra falar?"],
			"choices": [{"label": "Conte por que você a escolheu.", "response": "Mara: Porque eu gosto de ouvi-la. Pronto. Muito melhor que um pedido de desculpas."}, {"label": "Deixe um espaço para a impressão de quem vê.", "response": "Mara: Vou pôr um papel ao lado. Quero descobrir se outra pessoa enxerga o rio que eu vejo nessa linha."}]}
	],
	"rui": [
		{"id": "rui_roda", "title": "O ruído da roda", "friendship": 40,
			"lines": ["Rui: A carroça faz um tlec em toda volta da roda. Davi quer consertar. Eu disse que já estava acostumado.", "Rui: Aí percebi que grito por cima do barulho até quando estou a pé.", "Rui: Se eu falar muito alto, a culpa ainda é dela."],
			"choices": [{"label": "Deve ser bom viajar em silêncio.", "response": "Rui: Ouvir os pássaros sem acompanhamento de tlec. Está decidido, vou aceitar o reparo."}, {"label": "Você parece gostar da companhia do Davi.", "response": "Rui: Gosto. Acho que inventei uma desculpa ruim para visitar a oficina. Posso ir sem carroça quebrada."}]},
		{"id": "rui_carga", "title": "A carga que não pesa", "friendship": 80,
			"lines": ["Rui: Uma senhora pediu que eu levasse um banco até onde ela alcança a sombra.", "Rui: Fiz um desvio enorme para uma entrega que cabia nos braços. Cheguei pensando que tinha perdido tempo.", "Rui: Ela sentou e ficou vendo a estrada. Ainda estou pensando naquela cara de satisfação."],
			"choices": [{"label": "Você entregou um lugar para ficar.", "response": "Rui: Nunca escrevi isso no recibo. Mas descreve melhor o serviço que um banco, uma unidade."}, {"label": "Da próxima vez, sente um pouco também.", "response": "Rui: Vou perguntar se cabe um transportador na sombra. A carroça pode esperar uma conversa."}]}
	],
	"nara": [
		{"id": "nara_nos", "title": "O nó ensinado", "friendship": 40,
			"lines": ["Nara desmancha um nó devagar para mostrar como foi feito.", "Nara: Quando ensino, minhas mãos querem terminar antes que a outra pessoa entenda.", "Nara: Gaspar dizia que mão rápida e professor bom nem sempre viajam no mesmo barco."],
			"choices": [{"label": "Faça uma etapa e espere eu repetir.", "response": "Nara: Certo. Agora eu espero. Olha, a parte difícil da aula era minha mesmo."}, {"label": "Conte o que cada volta segura.", "response": "Nara: Esta prende sem esmagar a corda. Explicar o motivo muda até a velocidade das minhas mãos."}]},
		{"id": "nara_margem", "title": "Do lado da margem", "friendship": 80,
			"lines": ["Nara: Iara fez a travessia enquanto eu fiquei no cais. Eu tinha ensinado a rota, mas segui cada remada daqui.", "Nara: Quando o barco voltou, percebi que não tinha sentado uma vez.", "Nara: Quero dividir o serviço sem continuar carregando o barco inteiro na cabeça."],
			"choices": [{"label": "O que você gostaria de fazer na folga?", "response": "Nara: Ler uma história em que ninguém atravesse nada. Ou cochilar. O cochilo está ganhando."}, {"label": "Confiar também precisa de prática.", "response": "Nara: Amanhã tento ficar de costas para a água por alguns minutos. É um começo pequeno, mas é meu."}]}
	],
	"gaspar": [
		{"id": "gaspar_versoes", "title": "O peixe de três tamanhos", "friendship": 40,
			"lines": ["Gaspar: Contei a mesma pescaria para três pessoas. Agora cada uma jura que o peixe tinha um tamanho.", "Gaspar: Talvez eu tenha aberto mais os braços depois do almoço.", "Gaspar: Amélia quer registrar o relato. Devo levar uma trena?"],
			"choices": [{"label": "Conte também como a história cresceu.", "response": "Gaspar: Isso dá uma história ainda melhor. Um peixe pequeno sustentando três grandes conversas."}, {"label": "Qual parte você lembra com certeza?", "response": "Gaspar: Quem estava comigo. E que repartimos o jantar. O tamanho vai ter que ficar sem testemunha."}]},
		{"id": "gaspar_remendo", "title": "Quatro fios diferentes", "friendship": 80,
			"lines": ["Gaspar mostra uma rede com remendos de cores diferentes.", "Gaspar: Este é meu. Aquele foi da minha mãe. O mais desajeitado, a Nara fez quando estava aprendendo.", "Gaspar: Pediram que eu trocasse tudo por fio da mesma cor. Ia ficar bonito, disseram."],
			"choices": [{"label": "Eu gosto de reconhecer cada mão.", "response": "Gaspar: Eu também. Sei onde meus dedos encontram os de gente que já não vem ao cais."}, {"label": "Você pode ensinar o remendo sem apagar os antigos.", "response": "Gaspar: Mais uma cor na próxima aula. Tomara que fique um pouquinho torto, só para eu reconhecer."}]}
	],
	"sora": [
		{"id": "sora_nuvem", "title": "A noite sem luzes", "friendship": 40,
			"lines": ["Sora: Passei a noite esperando. Nenhuma luz apareceu. A página ficou quase vazia.", "Sora: Escrevi vento fraco, nuvens baixas e nada observado. Parece tão pouco.", "Sora segura o caderno como se pudesse fazê-lo ficar mais pesado."],
			"choices": [{"label": "O nada observado também informa.", "response": "Sora: É verdade. Se eu só registrar o que impressiona, vou inventar um lago que brilha toda noite."}, {"label": "Você estava bem durante a espera?", "response": "Sora: Com frio. Nem pensei em anotar isso. Na próxima levo uma manta antes de mais um caderno."}]},
		{"id": "sora_margem", "title": "Hipótese a lápis", "friendship": 80,
			"lines": ["Sora: Esta explicação parecia ótima até a observação seguinte. Risquei cinco páginas.", "Sora: Ainda não sei de onde vêm as luzes. Estou aprendendo a dizer isso sem falar baixo.", "Sora: Você gostaria de ouvir uma hipótese que talvez eu abandone amanhã?"],
			"choices": [{"label": "Sim. Conte o que a sustenta.", "response": "Sora: O ritmo, por enquanto. Vou mostrar também as noites que não combinaram. São as mais interessantes."}, {"label": "Podemos só olhar o lago hoje.", "response": "Sora: Podemos. Não preciso transformar sua companhia numa defesa do meu trabalho. Isso é um alívio."}]}
	],
	"ema": [
		{"id": "ema_cauda", "title": "O cumprimento da cauda", "friendship": 40,
			"lines": ["Ema: Lume finge que não me vê chegando. Só a ponta da cauda denuncia.", "Ema: Venho cuidar dele, mas às vezes me sento antes de fazer qualquer coisa.", "Ema: A casa fica diferente quando alguém pode demorar um pouco."],
			"choices": [{"label": "Você também merece essa companhia.", "response": "Ema: Acho que sim. Ele não verifica se terminei as tarefas antes de deitar perto."}, {"label": "Qual é a parte preferida da visita?", "response": "Ema: O momento em que ele para de fingir e chega. Nunca consigo fingir de volta."}]},
		{"id": "ema_sacola", "title": "Uma visita de mãos livres", "friendship": 80,
			"lines": ["Ema: Hoje saí sem a sacola de reparos. Quase voltei três vezes para buscar.", "Ema: Joana me convidou para passear. Eu comecei a perguntar quem precisava de alguma coisa no caminho.", "Ema: Você já saiu de casa só porque queria ver alguém?"],
			"choices": [{"label": "Foi por isso que vim conversar.", "response": "Ema: Ah. Então não faltou nada nesta visita. Vou tentar lembrar dessa sensação quando procurar a sacola."}, {"label": "Ainda estou aprendendo a fazer isso.", "response": "Ema: Podemos praticar. Dez minutos, sem lista de consertos. Se surgir uma tarefa, ela espera."}]}
	],
	"davi": [
		{"id": "davi_medida", "title": "A medida de um girino", "friendship": 40,
			"lines": ["Davi: Meu desenho da passarela tinha altura, largura e carga. Faltava uma medida.", "Davi: Espaço para a água passar. Rony apontou e ficou olhando para mim até eu entender.", "Davi: Foi a primeira vez que revi um projeto por causa de um girino."],
			"choices": [{"label": "Mostre por onde a água passa.", "response": "Davi: Por aqui, sem ficar represada na base. Se eu começo olhando embaixo, desenho melhor a parte de cima."}, {"label": "Como Rony reagiu ao desenho novo?", "response": "Davi: Fez uma saudação à régua. Nunca fui tão elogiado por uma correção a lápis."}]},
		{"id": "davi_banco", "title": "O banco sem destino", "friendship": 80,
			"lines": ["Davi: Desenhei um banco no meio da passarela. Rui perguntou se atrapalhava a passagem.", "Davi: Ampliei a lateral. Agora dá para parar sem obrigar ninguém a desviar.", "Davi: Meu primeiro projeto para quem não quer chegar a outro lugar."],
			"choices": [{"label": "Eu pararia para ouvir o brejo.", "response": "Davi: Vou orientar o assento para os juncos. Não tinha pensado que um banco também tem direção para os ouvidos."}, {"label": "Cabem duas pessoas conversando?", "response": "Davi: Cabem. Eu medi pensando no Rui. Ele sempre diz que para só um minuto e fica meia hora."}]}
	],
	"rony": [
		{"id": "rony_capa", "title": "O inimigo da capa", "friendship": 40,
			"lines": ["Rony: Relato de patrulha: uma ameaça prendeu minha capa. Reagi com grande prontidão.", "Rony: Era um galho. Ele permaneceu imperturbável durante toda a negociação.", "Rony: Davi precisou me soltar. Peço discrição, especialmente perto de Téo."],
			"choices": [{"label": "Pedir ajuda também foi uma boa reação.", "response": "Rony: De fato! Acrescentarei ao relato: reforços convocados com êxito. O galho não precisa levar todo o crédito."}, {"label": "Sua capa precisa ser tão comprida?", "response": "Rony: A cerimônia exige imponência. O brejo exige que eu não fique pendurado. Consultarei uma costureira."}]},
		{"id": "rony_folga", "title": "Juramento de descanso", "friendship": 80,
			"lines": ["Rony: Redigi um juramento para aceitar companhia. A primeira versão tinha vinte e sete cláusulas.", "Rony: Cortei vinte e seis. Restou: avisarei quando precisar de ajuda.", "Rony: Gostaria que alguém ouvisse. Para eu não fingir depois que nunca disse."],
			"choices": [{"label": "Eu ouvi. Pode contar comigo.", "response": "Rony: Obrigado. Neste momento preciso de uma pausa. Eis meu primeiro pedido oficial, surpreendentemente difícil."}, {"label": "Também vou avisar quando precisar.", "response": "Rony: Um acordo recíproco! Muito melhor que um guardião tentando caber em todos os caminhos ao mesmo tempo."}]}
	],
	"joana": [
		{"id": "joana_xicara", "title": "A xícara esquecida", "friendship": 40,
			"lines": ["Joana encontra a própria xícara atrás de uma pilha de panos limpos.", "Joana: Fiz uma pausa tão eficiente que trabalhei durante ela inteira.", "Joana: Agora a bebida está fria, e eu provavelmente daria uma bronca em quem fizesse isso."],
			"choices": [{"label": "Pode me dar a bronca que daria a si.", "response": "Joana: Sente cinco minutos e pare de inventar urgência. É. Ficou bem claro quando falei para fora."}, {"label": "Fico aqui para garantir a pausa.", "response": "Joana: Fiscal de descanso? Dora está recrutando. Aceito sua presença, mas você também se senta."}]},
		{"id": "joana_turno", "title": "O turno de receber", "friendship": 80,
			"lines": ["Joana: Ema dobrou meus panos enquanto eu descansava. Fui refazer a pilha do meu jeito.", "Joana: Parei na metade. O jeito dela também funciona, e ela tinha feito com cuidado.", "Joana: Estou treinando dizer obrigada sem acrescentar mas."],
			"choices": [{"label": "Os panos parecem confortáveis.", "response": "Joana: Parecem, sim. Vou deixar a pilha em paz e contar à Ema que dormi bem. Isso é mais útil."}, {"label": "Receber ajuda também pode dar trabalho.", "response": "Joana: Um trabalho estranho: deixar as mãos quietas e confiar. Estou progredindo. Devagar, como mando os outros fazerem."}]}
	],
	"flora": [
		{"id": "flora_bandeja", "title": "A bandeja atrasada", "friendship": 40,
			"lines": ["Flora: Esta bandeja brotou depois das outras. Nilo perguntou se eu ia começar de novo.", "Flora: Abri uma semente para olhar. A raiz estava chegando, só não no prazo da etiqueta.", "Flora: A etiqueta ficou errada. A planta não sabe ler."],
			"choices": [{"label": "Mude a anotação, então.", "response": "Flora: Já acrescentei a temperatura e o dia. Quero lembrar do que aconteceu, não só do que eu esperava."}, {"label": "O que você faz enquanto espera?", "response": "Flora: Confiro umidade e vou cuidar de outra coisa. Olhar fixamente ainda não fez broto algum ficar pronto."}]},
		{"id": "flora_dividir", "title": "Sementes com endereço", "friendship": 80,
			"lines": ["Flora: Estou separando pequenas reservas para outros viveiros. Passei anos querendo guardar tudo perto de mim.", "Flora: Se só eu souber cuidar, uma gripe minha vira problema para todas as bandejas.", "Flora: Preciso escrever instruções que permitam a outra pessoa observar também."],
			"choices": [{"label": "Deixe espaço para as notas de quem recebe.", "response": "Flora: Assim as sementes trazem notícias na volta. Quero saber o que acontece em cada solo."}, {"label": "Ensine os sinais, além dos prazos.", "response": "Flora: Folha firme, solo úmido, raiz com espaço. Isso ajuda mais que mandar obedecer ao meu calendário."}]}
	],
	"caio": [
		{"id": "caio_ensaio", "title": "Plateia de uma pessoa", "friendship": 40,
			"lines": ["Caio segura uma folha de anotações como se ela pudesse esconder seu rosto.", "Caio: Quero explicar polinização para o Téo. Ensaiei para as abelhas, mas elas não deram retorno.", "Caio: Posso experimentar a primeira frase com você?"],
			"choices": [{"label": "Pode. Sou uma plateia bem quieta.", "response": "Caio: Uma flor não precisa ir até outra flor porque... Ótimo, não esqueci tudo! Você pode respirar, não precisa ficar tão quieto."}, {"label": "Comece com uma pergunta.", "response": "Caio: Quem carregou o pólen até aqui? Gostei. Agora a conversa pode começar mesmo se eu perder o lugar no papel."}]},
		{"id": "caio_pergunta", "title": "A pergunta que faltava", "friendship": 80,
			"lines": ["Caio: Téo perguntou se as abelhas se cansam. Não estava nas minhas anotações.", "Caio: Disse que não sabia responder direito e fomos observar de longe.", "Caio: A aula que eu mais temi foi a primeira de que realmente gostei."],
			"choices": [{"label": "O que você quer perguntar na próxima?", "response": "Caio: O que as pessoas já notaram no quintal. Talvez meu trabalho seja abrir a conversa, não preencher todo o silêncio."}, {"label": "Gostaria de ter companhia de novo?", "response": "Caio: Gostaria. Desta vez posso olhar para você sem esperar que me sopre a frase seguinte."}]}
	],
	"sol": [
		{"id": "sol_branco", "title": "Uma dobra em branco", "friendship": 40,
			"lines": ["Sol: Alguém reclamou deste espaço vazio no mapa. Perguntou por que não completei com uma linha provável.", "Sol: Porque a linha provável pode mandar alguém direto para um barranco.", "Sol: Ainda assim, o branco me incomoda. Parece que estou confessando uma falha."],
			"choices": [{"label": "Você está mostrando um limite conhecido.", "response": "Sol: Posso escrever trecho não observado. O papel continua vazio, mas a informação fica bem clara."}, {"label": "Você precisa conhecer tudo?", "response": "Sol: Não. É fácil responder e difícil guardar a mochila. Hoje vou praticar só a primeira parte."}]},
		{"id": "sol_parada", "title": "Um ponto sem seta", "friendship": 80,
			"lines": ["Sol: Fiz um mapa dos lugares onde gosto de parar. Não tem distâncias nem tempo de viagem.", "Sol: Baltazar perguntou para onde ele leva. Eu respondi: para cá, se você quiser.", "Sol: Fiz esse para abrir depois de chegar, quando já dá para deixar a mochila no chão."],
			"choices": [{"label": "Qual ponto você mostraria primeiro?", "response": "Sol: A curva de onde dá para ouvir o riacho sem ver a água. Gosto de chegar sem precisar anunciar que cheguei."}, {"label": "Pode incluir uma conversa como esta.", "response": "Sol: Então preciso de um símbolo novo. Dois riscos lado a lado, sem flecha em nenhum deles."}]}
	],
	"ines": [
		{"id": "ines_cesta", "title": "O fundo da cesta", "friendship": 40,
			"lines": ["Inês mostra uma cesta com bastante espaço sobrando.", "Inês: Disseram que voltei cedo. Eu já tinha o que precisava.", "Inês: O difícil de ensinar é essa parte. A mão vê mais uma folha e esquece a conta."],
			"choices": [{"label": "Como você decide o quanto levar?", "response": "Inês: Olho primeiro o que fica. Se a planta perde mais do que consegue refazer, minha cesta fica mais leve."}, {"label": "Posso observar sem colher?", "response": "Inês: Pode. Escolha uma planta e volte outro dia. Aprenda a reconhecê-la sem arrancar um pedaço."}]},
		{"id": "ines_escuta", "title": "O que ficou em pé", "friendship": 80,
			"lines": ["Inês: Flora me pediu para escrever o que sei. Travei no começo.", "Inês: No papel não dá para apontar uma folha e esperar que a pessoa olhe.", "Inês: Talvez eu precise contar onde errei, além de dizer o que fazer."],
			"choices": [{"label": "Conte um erro que ainda lembra.", "response": "Inês: Arranquei cedo uma muda que achei seca. Debaixo havia raiz viva. Desde então, olho mais fundo antes de decidir."}, {"label": "Eu posso ouvir antes de você escrever.", "response": "Inês: Bom. Se você não entender, diga. Não quero que um conselho meu pareça enigma só porque falo pouco."}]}
	],
	"clovis": [
		{"id": "clovis_data", "title": "Uma data escolhida", "friendship": 40,
			"lines": ["Clóvis: Não localizei uma data de fabricação legível. Célia perguntou quando poderia comemorar comigo.", "Clóvis: Escolhi o dia quatorze do inverno. Gosto da ideia de terminar uma estação em companhia.", "Clóvis: Isso pode ser um aniversário mesmo sem confirmar minha idade?"],
			"choices": [{"label": "Pode ser o dia que você quer celebrar.", "response": "Clóvis: Excelente. Vou registrar data escolhida, para não transformar vontade em erro de documentação."}, {"label": "O que gostaria de fazer nesse dia?", "response": "Clóvis: Ouvir uma história que não conheço. E convidar alguém só porque desejo sua presença. Já estou praticando com você."}]},
		{"id": "clovis_pedido", "title": "Sem uma tarefa", "friendship": 80,
			"lines": ["Clóvis: Registrei uma conversa agradável. Pensei em reproduzi-la, mas ela continha uma lembrança sua.", "Clóvis: Apaguei a gravação quando percebi que não havia perguntado. Guardei apenas que gostei da visita.", "Clóvis: Posso ficar aqui um pouco, mesmo sem ajudar em alguma tarefa?"],
			"choices": [{"label": "Quero sua companhia.", "response": "Clóvis: Pedido compreendido. Não vou procurar um problema escondido dentro dele."}, {"label": "Também vim porque queria estar aqui.", "response": "Clóvis: Então compartilhamos uma preferência. É uma informação pequena que me deixa muito contente."}]}
	],
	"baltazar": [
		{"id": "baltazar_envelope", "title": "O envelope sem número", "friendship": 40,
			"lines": ["Baltazar segura um envelope fechado. O endereço diz apenas perto da árvore grande.", "Baltazar: Na estrada há umas vinte candidatas. Não vou abrir a carta para descobrir mais.", "Baltazar: Quem escreveu deve achar que o mundo inteiro conhece sua árvore."],
			"choices": [{"label": "O remetente pode completar o endereço.", "response": "Baltazar: E eu posso pedir sem fazer a pessoa se sentir boba. Todo mundo tem um lugar que parece óbvio."}, {"label": "Gaspar talvez conheça a descrição.", "response": "Baltazar: Pergunto só pelo lado de fora do envelope. A história que tem dentro pertence a quem recebe."}]},
		{"id": "baltazar_volta", "title": "Endereço para responder", "friendship": 80,
			"lines": ["Baltazar: Escrevi uma carta contando como é a estrada. Demorei mais no endereço de volta que no texto.", "Baltazar: Dizer onde podem me encontrar parecia prometer que eu nunca mais iria viajar.", "Baltazar: Agora escrevi Lunavale. Quem recebe sabe que eu saio, mas também volto."],
			"choices": [{"label": "É bom saber onde esperar você.", "response": "Baltazar: Vou lembrar disso quando arrumar a bolsa. Alguém esperando pode dar vontade de ir e de voltar."}, {"label": "Qual história da estrada você contou?", "response": "Baltazar: A de uma árvore grande com vinte endereços possíveis. Escrever foi melhor que tentar caber numa frase de chegada."}]}
	]
}

static func ids() -> Array[String]:
	var result: Array[String] = []
	result.assign(PROFILES.keys())
	return result

static func profile(npc_id: String) -> Dictionary:
	if not PROFILES.has(npc_id):
		return {}
	var result: Dictionary = PROFILES[npc_id].duplicate(true)
	result.id = npc_id
	for field: String in ["loved", "liked", "disliked"]:
		var items: Array[String] = []
		items.assign(result[field])
		result[field] = items
	return result

static func gift_grade(npc_id: String, item_id: String) -> String:
	if not PROFILES.has(npc_id):
		return "neutral"
	var data: Dictionary = PROFILES[npc_id]
	if item_id in data.loved:
		return "love"
	if item_id in data.liked:
		return "like"
	if item_id in data.disliked:
		return "dislike"
	return "neutral"

static func events(npc_id: String) -> Array:
	if not EVENTS.has(npc_id):
		return []
	return EVENTS[npc_id].duplicate(true)
