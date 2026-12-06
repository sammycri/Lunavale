extends "res://scripts/festivals/game_panel.gd"
## Baltazar's table. Text and input map the player's gesture to the model.
## No story callbacks, storage or inventory in the game itself.
const Round = preload("res://scripts/festivals/post_round.gd")
const Table = preload("res://scripts/festivals/post_table.gd")
const PLACES: Array[String] = ["a praça", "o viveiro", "o lago"]
const ROUTES: Array[String] = ["da praça", "do viveiro", "do lago"]
const BAG_NAMES: Array[String] = ["Malote da praça · telha","Malote do viveiro · folha","Malote do lago · barco"]
const STAMP_NAMES: Array[String] = ["Carimbo da telha","Carimbo da folha","Carimbo do barco"]

var model := Round.new()
var table := Table.new()
var _last := -1
var _demo_seen := false


func _setup_game() -> void:
	name = "PostGame"
	table.name = "PostTable"
	stage = table
	model.begin(year,bool(options.get("reduced_effects",false)))
	var stamp_id := str(previous.get("stamp",""))
	_last = Round.MARKS.find(stamp_id)
	table.configure(model,stamp_id,str(options.get("weather","clear")),bool(options.get("large_story_text",false)))
	model.cue_requested.connect(_cue)


func _cue(key: String) -> void:
	if not ended:
		cue_requested.emit(key)


func _advance(dt: float) -> void:
	var phase_before := model.phase
	model.advance(dt)
	table.animate(dt)
	if phase_before==model.phase:
		return
	if model.phase==&"sign":
		table.enter_sign()
	if phase_before==&"example":
		_demo_seen = true
	# Ignore any pointer held across the change of paper.
	_clear_pointer()
	_refresh(_suggestion())


func _suggestion() -> int:
	match model.phase:
		&"sort": return maxi(selected,0)
		&"sign": return model.stamp
		&"press", &"sent", &"refused": return -1
	return ACTION


func _at_start() -> bool:
	return model.phase in [&"welcome",&"example"]


func _show_selection(ix: int) -> void:
	if table.selected!=ix:
		table.selected = ix
		table.queue_redraw()


func _object_labels() -> Array:
	match model.phase:
		&"sort": return BAG_NAMES
		&"sign": return STAMP_NAMES
	return []


func _object_area(ix: int) -> Rect2:
	var r := table.fitted()
	var f := r.size.x/Table.PAGE.x
	var object := table.object_rect(ix)
	return Rect2(table.position+r.position+object.position*f,object.size*f)


func _object_description(_ix: int) -> String:
	if model.phase == &"sign":
		return "Escolha uma marca para o postal do coreto de Téo."
	var c := model.card()
	return "Carta %d de seis. Carimbo de %s, selo de %s. %s" % [
		model.index+1,Round.SHAPES[c.x],Round.SHAPES[c.y],
		"Devolvida. Siga o carimbo." if c.z else "Siga o selo."
	]


func _object_at(p: Vector2) -> int:
	return table.target(table.page_at(p))


func _is_draggable(ix: int) -> bool:
	return model.phase == &"sort" and ix==3


func _drag(ix: int, pos: Vector2) -> void:
	if _is_draggable(ix):
		table.dragging = true
		table.pointer = table.page_at(pos).clamp(Vector2(27,19),Table.PAGE-Vector2(27,19))
		table.queue_redraw()


func _cancel_drag() -> void:
	if table.dragging:
		table.dragging = false
		table.queue_redraw()


func _drop(ix: int, target: int, pos: Vector2) -> void:
	if _is_draggable(ix) and target>=0 and target<3:
		_send(target,table.page_at(pos))
	elif _is_draggable(ix):
		_refresh(maxi(selected,0))


func _pick(ix: int) -> void:
	if model.phase==&"sign" and model.impress(ix):
		_refresh(-1)
	elif model.phase==&"sort":
		if ix==3:
			_read()
		else:
			_send(ix,Table.PAPER)


func _send(ix: int, source: Vector2) -> void:
	if model.send(ix):
		selected = ix
		table.reading = false
		table.from = source
		_refresh(-1)


func _read() -> void:
	table.reading = not table.reading
	_refresh(maxi(selected,0))


func _command(cmd: String) -> void:
	match cmd:
		"start":
			if model.start():
				table.reading = false
				_refresh(0)
		"example":
			if model.show_example():
				_refresh(ACTION)
		"read": _read()
		"again":
			if model.redo_print():
				_refresh(model.stamp)
		"finish": _finish(model.result())


func _choices() -> Array:
	match model.phase:
		&"welcome":
			return [["start","Participar"],["example","Ver exemplo"],["back","Voltar"]]
		&"example":
			return [["start","Participar"],["back","Voltar"]]
		&"sort":
			return [["read","Fechar leitura" if table.reading else "Ler os sinais"],["back","Sair"]]
		&"review":
			return [["finish","Guardar postal"],["again","Outra marca"],["back","Sair"]]
		_: return [["back","Sair"]]


func _input_tip(signing: bool) -> String:
	if device==Bindings.TOUCH:
		return "Toque em um carimbo." if signing else "Toque no malote ou arraste a carta até ele."
	var key := Bindings.prompt(_bindings,"interact",device)
	var dir := "Direcional" if device==Bindings.CONTROLLER else "← →"
	if device==Bindings.KEYBOARD and (_bindings.get("keys",{}).has("move_left") or _bindings.get("keys",{}).has("move_right")):
		dir = "%s / %s" % [Bindings.prompt(_bindings,"move_left",device),Bindings.prompt(_bindings,"move_right",device)]
	if size.x<560:
		return "%s escolhe   ·   %s confirma" % [dir,key]
	return "%s para escolher   ·   %s para %s" % [dir,key,"carimbar" if signing else "entregar"]


func _words() -> Dictionary:
	var card := model.card()
	var small := size.x<560
	var result := {
		"kicker":"POSTO DE BALTAZAR", "title":"Correio de Volta",
		"season":"PRIMAVERA    ·    ANO %d" % year, "ticket":"Remessa de seis",
		"voice":"Me ajuda a separar as cartas?" if small else "As cartas do vale saem daqui. Me ajuda a separar?",
		"tip":"O selo quadrado mostra o destino." if small else "O selo quadrado mostra o destino. Encontre a mesma marca no malote.",
	}
	match model.phase:
		&"welcome":
			if _last>=0:
				result.voice = "Guardei seu postal com a marca %s." % ROUTES[_last]
				result.tip = "Temos cartas devolvidas. Quer ajudar?"
			elif _demo_seen:
				result.voice = "Aquela foi para o lago. Restam seis."
			elif year>1:
				result.tip = "Carta devolvida volta à origem."
		&"example":
			result.ticket = "Um exemplo"
			result.voice = "Barco no selo. Esta vai para o lago."
			result.tip = "Repare na marca da bolsa azul, à direita."
		&"sort", &"sent", &"refused":
			result.ticket = "Carta %d de 6" % (model.index+1)
			var back := bool(card.z)
			result.voice = "Devolvida. Siga o carimbo redondo." if back else "Para onde vai? Siga o selo quadrado."
			result.tip = _input_tip(false)
			if model.errors or model.phase==&"refused":
				result.voice = "Essa volta comigo. Olhe o círculo à esquerda." if back else "Essa volta comigo. Olhe o selo à direita."
				if model.errors>=2:
					var place := Round.destination(card)
					result.tip = "Procure a marca %s no malote." % ROUTES[place]
			if model.phase==&"sent":
				result.voice = "De volta para %s." % PLACES[card.x] if back else "Já vai para %s." % PLACES[card.y]
				result.tip = "A pilha ficou um pouco menor." if model.index<5 else "Téo guardou um postal para você."
			elif table.reading:
				result.voice = "Veio %s. O selo indica %s." % [ROUTES[card.x],PLACES[card.y]]
				result.tip = "Devolvida. Procure o malote %s." % ROUTES[card.x] if back else "Procure o malote %s." % ROUTES[card.y]
		&"sign", &"press":
			result.ticket = "Postal de Téo"
			result.voice = "Que marca fica no postal de Téo?" if small else "Téo fez o coreto ao contrário. Que marca vai junto?"
			result.tip = _input_tip(true)
			if model.phase==&"press":
				result.voice = "Uma marca %s no canto do postal." % ROUTES[model.stamp]
				result.tip = "Um instante para a tinta secar."
		&"review":
			result.ticket = "Postal de Téo"
			if model.clean==Round.TOTAL:
				result.voice = "Seis entregues, todas de primeira!"
			elif model.clean==0:
				result.voice = "Conferimos uma a uma. As seis seguiram viagem."
			else:
				result.voice = "Seis entregues. %d de primeira." % model.clean
			result.tip = "Guardar o postal na estante?" if small else "Guardar o postal %s para a estante de casa?" % ROUTES[model.stamp]
	return result


func snapshot() -> Dictionary:
	return {
		"phase":String(model.phase),"index":model.index,"card":model.card(),"errors":model.errors,
		"clean":model.clean,"progress":model.progress(),"stamp":Round.MARKS[model.stamp],
		"navigation":navigation,"selected":selected,"dragging":table.dragging,"reading":table.reading,
		"confirming_leave":confirming_leave,"suspended":suspended or _app_blurred,"ended":ended,
		"device":device,"previous_mark":table.previous_mark,
	}
