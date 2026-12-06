extends RefCounted
## Only public memories are passed here. Never look up a private letter from
## the album. The artwork and the little story both use the selected edition.
const Catalog = preload("res://scripts/festivals/catalog.gd")

const Boats = preload("res://scripts/festivals/album_boats.gd")
const Stones = preload("res://scripts/festivals/album_stones.gd")
const Broth = preload("res://scripts/festivals/album_broth.gd")
const Linen = preload("res://scripts/festivals/album_linen.gd")
const PUBLIC := {"post":"PROVAS DO CORETO","linen":"VARAL DE VERDELUME","boats":"REGATA DO LAGO","stones":"LAJES DE MARA","broth":"FOGÃO DA PASSARELA"}
const SEASONS := ["Primavera","Verão","Outono","Inverno"]
const MARKS := ["roof","leaf","boat"]
const MARK_NAMES := ["telha","folha","barco"]
const NOTES := [
	"Meu telhado coube inteiro no carimbo. Téo disse que era só virar a praça pra chuva cair do lado de fora.",
	"Carimbei uma folha. Téo achou que era uma árvore brotando no palco. Combinamos de deixar crescer.",
	"Carimbei o barco do lago. Téo mediu com o polegar. Se a banda tocar sentada, cabe todo mundo.",
]
const SMALL_NOTES := [
	"No postal, o telhado cabe num carimbo.",
	"Téo viu uma árvore no meu carimbo de folha.",
	"Carimbei o barco. A banda cabe se tocar sentada.",
]


static func verbs(id: String, back: bool) -> Array[String]:
	match id:
		"boats": return ["Ver casco" if back else "Soltar vela","Ver flâmulas","Ver barco","boats_launch" if back else "boats_sail"]
		"stones": return ["Ver lasca" if back else "Ouvir frase","Ver sino","Ver lasca",""]
		"broth": return ["Ver caneca" if back else "Servir caldo","Ver descanso","Ver caneca","broth_pour" if back else "broth_serve"]
		"linen": return ["Dobrar linho" if back else "Desdobrar","Ver pregador","Ver estampa","linen_open"]
		"post": return ["Ver a praça" if back else "Virar postal","Ver papéis","Ver postal","post_paper"]
	return ["Examinar","Ver a peça","Ver a obra","page"]


static func words(id:String, record: Dictionary, display: Dictionary, piece:bool,
		back:bool, compact:bool) -> Dictionary:
	var event := Catalog.get_event(id)
	var work: Dictionary = record.get("work",{})
	var when := int(display.get("piece_day",0)) if piece else int(record.get("day",0))
	var date := "%s %d · Ano %d" % [SEASONS[int(event.season)],int(event.day),Catalog.year(when)]
	var result := {"kicker":"ÁLBUM DO RECOMEÇO","title":str(event.name),"ticket": date,
			"season":"","voice":"","tip":""}
	if id=="boats":result.merge(Boats.notes(work,piece,back,compact),true)
	if id=="stones":result.merge(Stones.notes(work,piece,back,compact),true)
	if id=="broth":result.merge(Broth.notes(work,piece,back,compact),true)
	if id=="linen":result.merge(Linen.notes(work,piece,back,compact),true)
	if id=="post":
		if piece:
			result.season = "Papel das andorinhas"
			result.voice = ("O resto da folha é por minha conta." if compact else
					"Amélia imprimiu uma andorinha no canto. Disse que o resto da folha era por minha conta.")
			result.tip = "Da banca de Amélia"
		elif back:
			var which := maxi(0,MARKS.find(str(work.get("stamp","roof"))))
			result.season = "Minha marca"
			result.voice = SMALL_NOTES[which] if compact else NOTES[which]
			result.tip = "Carimbo de %s" % MARK_NAMES[which]
		else:
			result.season = "Postal de Téo"
			result.voice = ("Na impressão de Téo, o coreto saiu ao contrário." if compact else
					"Téo desenhou o coreto na madeira. Quando passou a tinta pro papel, a praça inteira trocou de lado.")
			result.tip = "De primeira · %d de 6 cartas" % int(work.get("clean",0))
	return result
