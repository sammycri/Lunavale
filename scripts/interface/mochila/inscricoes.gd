extends RefCounted
## Text on the satchel's notes. An early find can explain its local use
## without naming a character whose story has yet to begin.
const LORE:={
	"old_chip":"Um pedacinho do computador que seu pai trouxe para casa.",
	"pet_token":"A marca dos antigos zeladores ainda é nítida no metal.",
	"gear":"Os dentes se encaixam tão bem que quase não se ouvem girar.",
	"seed":"Sementes de nabo guardadas para a próxima semeadura.",
	"hoe":"O cabo gasto encaixa na palma da mão. A lâmina abre a terra para a primeira semente.",
	"apple_compote":"Dora cozinha as maçãs devagar, até que a erva solte o perfume na calda.",
}
const USE:={
	"hoe":"Escolha um pedaço livre da fazenda para lavrar.",
	"wood":"Reserve algumas peças para a ferraria e as obras da casa.",
	"iron":"Bento usa o minério para fazer engrenagens e reforçar equipamentos.",
	"crystal":"Guarde os mais límpidos para as melhorias da ferraria.",
	"fiber":"Torcida em fios, a fibra serve para fazer amarras.",
	"gear":"Na ferraria, três minérios de ferro e duas madeiras rendem uma engrenagem.",
	"old_chip":"Guarde o circuito. Ainda há vida nele.",
	"pet_token":"Lume encontrou o selo depois que você cuidou do abrigo. Guarde-o com você.",
	"fish":"Leve à cozinha para preparar um peixe com milho.",
	"flower":"Uma lembrança para oferecer aos moradores.",
	"woodland_seed":"Escolha um atalho e plante em solo livre da fazenda, sem arar. A árvore cresce em nove dias.",
	"axe":"Escolha um atalho e mire a base de uma árvore silvestre adulta.",
}

static func apply(id:String,meta:Dictionary,crop:Dictionary,recipe:Dictionary,items:Dictionary,seasons:String)->void:
	if LORE.has(id):meta.description=LORE[id]
	if USE.has(id):meta.usage=USE[id]
	if not crop.is_empty():
		var days:=int(crop.growth_days)
		var result:="Pode colher após %d dias regados. %s."%[days,seasons]
		var repeat:=int(crop.regrow_days)
		if repeat>0:result+=" Rebrota em %d dias regados."%repeat
		if id=="seed":result+=" A galinha também gosta delas."
		meta.usage=result
	elif not recipe.is_empty() and recipe.get("category")=="cooking":
		var ordered:=PackedStringArray()
		for source:String in recipe.ingredients:
			ordered.append("%d × %s"%[int(recipe.ingredients[source]),str(items[source].name).to_lower()])
		meta.usage="Leva "+" e ".join(ordered)+"."
