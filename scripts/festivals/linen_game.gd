extends "res://scripts/festivals/craft_game.gd"
const Round = preload("res://scripts/festivals/linen_round.gd")
const Desk = preload("res://scripts/festivals/linen_surface.gd")
const NAMES=Desk.Picture.NAMES
var r:Round
var table:Desk

func _create() -> void:
	r=Round.new()
	table=Desk.new()
	clock=r
	surface=table
	title="Varal das Estampas"
	host="VIVEIRO    /    FLORA"
	season="PRIMAVERA"
	_style=&"linen"
	accent=Color("#536936")

func _words() -> Dictionary:
	var n:="Matriz %d de 2"%(mini(1,r.cells.size())+1)
	match r.phase:
		&"welcome":
			if not r.previous.is_empty():return words("Seu último pano","Guardei a sua estampa para comparar.","Hoje tem trevo também. Onde vai ficar a dobra?")
			return words("Linho e folhas","Ponha duas folhas de um lado. Eu dobro o pano.","Quer ver o que sai do outro lado?")
		&"demo":return words("Amostra de Flora","Quando a tinta pega, a folha ganha uma irmã.","A costura do meio é o espelho.")
		&"matrix":return words(n,"Qual folha vai deixar sua marca?",hint("Toque na folha ou arraste até o linho.","pegar"))
		&"position":
			if r.blocked:return words(NAMES[r.leaf].capitalize(),"Essa parte do pano já tem uma folha.","A primeira continua ali. Experimente ao lado.")
			return words(NAMES[r.leaf].capitalize(),"Escolha um dos nove pontos à esquerda.",hint("Toque onde quer deixar a folha.","pousar"))
		&"laying":return words("Na trama","A folha repousa sobre o linho.","")
		&"ready":return words("Duas matrizes","Quer experimentar essa dobra?","Dá para mudar a composição depois de abrir.")
		&"fold",&"rolling":return words("Sob o rolo","Devagar, para a tinta pegar nos veios.","")
		&"closed":return words("Pano dobrado","Puxe pela franja. Já está seco.","Vamos ver o desenho inteiro?")
		&"opening":return words("Revelação","Olha o desenho aparecendo na dobra.","")
		&"printed":
			var at_seam:=r.cells[0]%3==2 or r.cells[1]%3==2
			return words("Prova aberta","Parece que vai bater asas." if at_seam else "Ficou uma clareira no meio.","Quer mostrar no varal ou experimentar outra folha?")
		&"pinning":return words("No varal","Segura esse canto enquanto eu prendo o outro.","")
	return words("Linho estampado","O vento faz o resto.","%s e %s. Leve o desenho para o álbum."%[NAMES[r.motifs[0]].capitalize(),NAMES[r.motifs[1]]])

func _choices() -> Array:
	match r.phase:
		&"welcome":return [["start","Escolher folhas"],["demo","Ver a dobra"],["back","Voltar"]]
		&"demo":return [["start","Escolher folhas"]]
		&"matrix":return [["undo","Retirar folha"]] if r.cells.size() else [["back","Voltar"]]
		&"position":return [["change","Trocar de folha"]]
		&"ready":return [["print","Passar o rolo"],["undo","Retirar folha"]]
		&"closed":return [["open","Abrir o pano"]]
		&"printed":return [["hang","Pendurar"],["undo","Recompor"]]
		&"review":return [["finish","Guardar estampa"],["undo","Recompor"]]
	return []

func _object_labels() -> Array:
	match r.phase:
		&"matrix":return NAMES.slice(0,r.count_leaves())
		&"position":
			var a:=[]
			for i in 9:a.append("Linha %d, coluna %d%s"%[1+i/3,1+i%3,", ocupada" if i in r.cells else ""])
			return a
	return []

func _suggestion() -> int:
	if r.phase==&"position":return r.focus_cell
	return r.leaf if r.phase==&"matrix" else ACTION

func _direction(dx:int,dy:int,cycle:=false) -> void:
	_direction_grid(dx,dy,cycle,3 if r.phase==&"position" else 2)

func _is_draggable(ix:int) -> bool:
	return r.phase==&"matrix" and ix>=0 and ix<r.count_leaves()

func _drop(ix:int,_target:int,p:Vector2) -> void:
	var cell:=table.cell_at(table.page_at(p))
	if cell>=0:
		r.choose(ix)
		r.carried=true
		r.choose(cell)
		_sync()
