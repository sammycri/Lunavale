extends RefCounted
## What the narrator can honestly remember after each completed objective.
## Do not give the current page any of the retrospective notes.
const LINES:PackedStringArray=[
	"Célia ainda sabia onde a porta prendia. Reconheci a casa pelo esforço de abrir.",
	"Os três nabos couberam nas minhas mãos. A espera toda coube naquela manhã.",
	"Bento sentiu o calor da pedra. Iara viu a luz mudar de rumo na água. Fiquei pensando nos dois.",
	"Rony leva a patrulha a sério. Se há tanto bicho fugindo do brejo, vale escutar quem fica.",
	"Em Pedra Clara, segui os trilhos. Na subida já reconhecia o caminho da escada.",
	"Quatro pisos abaixo da vila, as raízes passam de pedra em pedra como fios entre duas placas.",
	"Da primeira vez, fui à Casa das Marés por causa de Lume. Agora tenho motivo para voltar.",
	"No oitavo piso, encontrei um azul que nenhuma lâmpada da pedreira dava conta de explicar.",
	"O selo da casa e a peça do computador acabaram na mesma bancada. As duas serviram ao reparo.",
	"Quando Clóvis acordou, nossa primeira tarefa foi conversar. Gostei de começar assim.",
	"Em Verdelume, bastou olhar por onde a água seguia para entender o que faltava às folhas.",
	"Fiquei um tempo ouvindo a corrente depois que a água voltou a passar.",
	"O eco demorou a chegar. Pela primeira vez, esperei que terminasse antes de responder.",
	"Agora entendo o que minha família guardava. Um acordo também precisa de quem o cumpra.",
	"Deixei três ensopados na mesa da praça. É bom medir um trabalho pelas pessoas que cabem à mesa.",
	"No décimo segundo piso, levei comigo um pouco de cada lugar que ajudou a abrir o caminho.",
	"Perto do Núcleo, vi o que acontecia quando cada raiz tornava a ouvir as outras.",
	"Na porteira eu disse que era só por um tempo. Hoje abri a janela e pensei no que plantar amanhã.",
]

static func note(index:int)->String:
	return LINES[index] if index>=0 and index<LINES.size() else ""
