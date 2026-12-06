extends RefCounted
## Descriptions address the actual piece and the particular result shown,
## including when a screen reader inspects both works before replacement.
const Linen:=preload("res://scripts/festivals/linen_picture.gd")
const Boats:=preload("res://scripts/festivals/boats_picture.gd")
const WARES:= {
	"post":{
		"piece":"Amélia dobra o papel de modo que as asas se encontrem.",
		"food":"A geleia faz o lacre de cada biscoito.",
		"handle":"post_paper",
	},
	"linen":{
		"piece":"Inês entalhou folhas na madeira de poda.",
		"food":"A casca estala e solta o cheiro de erva-doce.",
		"handle":"linen_leaf",
	},
	"boats":{
		"piece":"Uma ponta marca o vento. A outra segue a vela.",
		"food":"Iara embrulha dois bolinhos na mesma folha.",
		"handle":"boats_sail",
	},
	"stones":{
		"piece":"O sino de Rui chama a primeira voz da roda.",
		"food":"A crosta do pão leva a marca da pedra quente.",
		"handle":"stones_touch",
	},
	"broth":{
		"piece":"Ema trançou um lugar para a caneca de Joana.",
		"food":"Ema amarrou a colher à tampa do pote.",
		"handle":"broth_bowl",
	},
}
const Broth:=preload("res://scripts/festivals/broth_round.gd")
const Stones:=preload("res://scripts/festivals/stones_round.gd")
const VESSELS=Broth.VESSELS
const NOTES=Stones.NAMES
const POSITIONS:=["alto à esquerda","alto ao centro","alto à direita",
	"meio à esquerda","centro","meio à direita",
	"embaixo à esquerda","embaixo ao centro","embaixo à direita"]


static func metric(id:String, work:Dictionary) -> String:
	match id:
		"post": return "De primeira · %d/6" % work.clean
		"linen": return "Duas espécies" if work.motifs[0]!=work.motifs[1] else "Uma espécie"
		"boats": return "%d de 4 boias" % Boats.count(work)
		"stones": return "Eco · %d/4" % work.echo
		"broth": return "%d de 3 pedidos" % work.exact
	return ""


static func best(id:String,state:Dictionary) -> String:
	var parts:=int({"post":6,"boats":4,"stones":4,"broth":3}.get(id,0))
	if parts==0:
		return "Folhas no linho"
	return "Melhor · %d/%d" % [roundi(float(state.best_score)*parts/100),parts]


static func caption(id:String,work:Dictionary,title:String) -> String:
	var dual:=not title.is_empty()
	match id:
		"post":
			var stamp:=str({"roof":"telhado","leaf":"folha","boat":"barco"}.get(work.stamp,""))
			return title+" · "+stamp+" %d/6" % work.clean if dual else "Carimbo de "+stamp
		"linen":
			if dual: return "Na estante" if title=="Estante" else "Nesta rodada"
			return "Faixa de linho estampada"
		"boats":
			if dual:return "%s · %d/4" % [title,Boats.count(work)]
			return "Casco de bolso"
		"stones":
			if dual:return "%s · %d/4" % [title,work.echo]
			return "Lasca de canto"
		"broth":
			if dual:return "%s · %s" % ["Nova" if title=="Novo" else "Estante",VESSELS[int(work.vessel)].to_lower()]
			return "Caneca de Joana"
	return title


static func accessible(id:String,work:Dictionary) -> String:
	var out:PackedStringArray=[]
	match id:
		"post":
			out.append(caption(id,work,""))
		"linen":
			for i in 2:
				out.append("%s no %s" % [Linen.NAMES[int(work.motifs[i])],POSITIONS[int(work.cells[i])]])
		"boats":
			var numbers:=PackedStringArray()
			for i in 4:
				if int(work.gates)&(1<<i):numbers.append(str(i+1))
			if numbers.size():out.append("Passagens "+", ".join(numbers))
			if work.grounded:out.append("Um trecho de areia")
		"stones":
			for note in work.notes:out.append(NOTES[int(note)])
		"broth":
			out.append("%s com %d %s de caldo" % [VESSELS[int(work.vessel)],work.level,"medida" if work.level==1 else "medidas"])
			out.append(Broth.TOPPINGS[int(work.topping)])
	out.append(metric(id,work))
	return ", ".join(out)


static func compare(id: String, work: Dictionary) -> String:
	match id:
		"post":
			return "Seu melhor resultado já está guardado."
		"linen":
			var first:=str(Linen.NAMES[int(work.motifs[0])])
			var second:=str(Linen.NAMES[int(work.motifs[1])])
			return "Duas folhas de "+first+"." if first==second else first.capitalize()+" e "+second+"."
		"boats":
			return "Teve areia pelo caminho." if work.grounded else "Um rastro só, de margem a margem."
		"stones":
			var sequence:=PackedStringArray()
			for note in work.notes:
				sequence.append(["Pausa","Funda","Clara","Fendida"][int(note)])
			return " · ".join(sequence)
		"broth":
			return "%d %s · %s · %d/3" % [int(work.level),"medida" if work.level==1 else "medidas",Broth.TOPPINGS[int(work.topping)],int(work.exact)]
	return ""
