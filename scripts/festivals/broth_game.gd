extends "res://scripts/festivals/craft_game.gd"
const Round=preload("res://scripts/festivals/broth_round.gd")
const Kitchen=preload("res://scripts/festivals/broth_surface.gd")
const AFTER:=["Ponho aqui no trançado. Até o colo fica quente.",
	"Nem tremeu quando sentei. O banco tá pronto pra ela.",
	"Eu ia passar pra frente. Aí você largou a concha. Entendi."]
var r:Round

func _create() -> void:
	r=Round.new()
	clock=r
	surface=Kitchen.new()
	title="Noite dos Caldos"
	host="BREJO MANSO    /    DORA"
	season="INVERNO"
	_style=&"broth"
	accent=Color("#884633")

static func desc(portion:Dictionary) -> String:
	var topping_:int=portion.topping
	var n:=int(portion.level)
	var text:="%s  ·  %d %s"%[Round.VESSELS[portion.vessel],n,"concha" if n==1 else "conchas"]
	return text+"  ·  "+String(Round.TOPPINGS[topping_]).to_lower() if topping_>=0 else text

func _words() -> Dictionary:
	var who:=String(Round.PEOPLE[r.client])
	var ticket:="Para "+who
	var wants:=desc(r.recipe())
	match r.phase:
		&"welcome":
			var line:="Pus a caneca de Joana no lugar de sempre." if r.knows else "Tantos lugares no banco, e a Joana ali de pé."
			return words("Três lugares",line,"Sirva Ema, depois Davi. A última porção é de Joana.")
		&"demo":return words("Receita de Dora","Uma concha de cada vez, e a cebolinha por cima.","Se passar da medida, devolva um pouco à panela.")
		&"vessel":
			return words(ticket,wants,hint("Toque no recipiente para servir.","pegar"))
		&"placing":return words(ticket,"%s já tem um lugar na mesa."%who,wants)
		&"measure":
			var tip:="A concha põe mais. O recipiente devolve uma."
			if r.rejected=="full":tip="Já está na borda. Devolva uma ou escolha a cobertura."
			if r.rejected=="empty":tip="Ainda está vazio. Use a concha ao lado."
			return words(ticket,wants,tip)
		&"pouring",&"returning":
			return words(ticket,wants,"Mais uma concha." if r.last_measure>0 else "Uma de volta à panela.")
		&"topping":return words(ticket,wants,hint("Toque no acabamento que quer servir.","temperar"))
		&"sprinkle":return words(ticket,"%s por cima."%Round.TOPPINGS[r.topping],wants)
		&"check":
			return words(ticket,desc(r.actual()),"Igual ao pedido. Podemos servir?" if not r.discrepancy() else "O pedido era %s."%wants.to_lower())
		&"different":
			return words(ticket,"A porção está diferente. Quer servir assim?","Confira a diferença em "+", ".join(r.discrepancy())+".")
		&"serving":
			return words(ticket,"É pra você, %s. Pode sentar."%who,desc(r.actual()))
		&"received":
			var line:=String(AFTER[r.client])
			if r.year>1 and r.client==1:line="O banco passou outro inverno sem ranger."
			if r.year>1 and r.client==2:line="Eu já tava aqui. Dá pra ver a neve do meu lugar."
			return words(who,line,desc(r.actual()))
	return words("%d de 3 pedidos"%r.exact,"O banco está cheio. Ainda tem caldo na panela.","Guarde no álbum a porção que chegou a Joana.")

func _choices() -> Array:
	match r.phase:
		&"welcome":return [["start","Abrir a cozinha"],["demo","Ver a concha"],["back","Voltar"]]
		&"demo":return [["start","Abrir a cozinha"]]
		&"vessel":return [["back","Voltar"]]
		&"measure":return [["top","Cobertura"],["vessel","Trocar louça"]]
		&"topping":return [["adjust","Ajustar porção"]]
		&"check":return [["serve","Servir"],["adjust","Ajustar porção"],["top","Outra cobertura"]]
		&"different":return [["adjust","Ajustar porção"],["anyway","Servir assim"]]
		&"received":return [["next","Ver a mesa" if r.client==2 else "Próximo pedido"]]
		&"review":return [["finish","Guardar receita"],["start","Servir de novo"]]
	return []

func _object_labels() -> Array:
	match r.phase:
		&"vessel":return Round.VESSELS
		&"measure":return ["Adicionar uma concha","Devolver uma concha"]
		&"topping":return Round.TOPPINGS
	return []

func _object_description(_ix:int) -> String:
	var request:="Pedido de %s, %s"%[Round.PEOPLE[r.client],desc(r.recipe())]
	return request+". Há %d conchas."%r.level if r.phase==&"measure" else request

func _suggestion() -> int:
	if r.phase in [&"vessel",&"topping"]:return 0
	if r.phase==&"measure":return 1 if r.last_measure<0 else 0
	return ACTION
