extends "res://scripts/festivals/craft_game.gd"
const Round=preload("res://scripts/festivals/boats_round.gd")
const Lake=preload("res://scripts/festivals/boats_surface.gd")
var r:Round
var lake:Lake

func _create() -> void:
	r=Round.new()
	lake=Lake.new()
	clock=r
	surface=lake
	title="Barquinhos do Remanso"
	host="LAGO    /    IARA"
	season="VERÃO"
	_style=&"boats"
	accent=Color("#246565")

func _words() -> Dictionary:
	var area:="Canal dos juncos" if not r.course else "Volta dos salgueiros"
	var tilt:="Use ↑ e ↓ para virar a vela. A fita avisa da rajada."
	if device==Bindings.TOUCH:tilt="Toque nas setas ou arraste a vela na régua."
	elif device==Bindings.KEYBOARD and _bindings.get("keys",{}).has("move_up"):
		tilt="%s / %s viram a vela. A fita avisa da rajada."%[Bindings.prompt(_bindings,"move_up",device),Bindings.prompt(_bindings,"move_down",device)]
	match r.phase:
		&"welcome":
			var m:="Atravesse o vão entre cada par de boias." if r.previous.is_empty() else "Sua última esteira ainda risca a água."
			return words(area,m,"Ajuste a vela. Em trechos, você decide quando avançar.")
		&"demo":return words("Amostra de Iara","A corrente leva. A vela escolhe a margem.","Repare onde passa o meio do casco.")
		&"launch":return words("Largada","A água já puxou a proa.",tilt)
		&"afloat":
			var target:="Passagem %d de 4"%(r.wake.size()+1) if r.wake.size()<4 else "Entre no remanso"
			var text:="A fita aponta para onde a água vai puxar."
			if r.step_mode:text="Acerte a vela e avance meio segundo."
			elif r.wake.size():
				text="Passou entre as boias!" if r.gates&(1<<(r.wake.size()-1)) else "Essa ficou para trás. O barco segue."
			return words(target,text,tilt)
		&"grounded":return words("Na areia","O fundo raspou aqui. Quer que eu solte?","As passagens que já fez continuam valendo.")
		&"release":return words("Fundo livre","Empurrei de volta para o canal.","A vela volta ao meio.")
		&"docking":return words("No cais","Chegou. Eu seguro o cabo.","")
	return words("%d de 4 vãos"%r.hits(),"Essa é a esteira que seu barco deixou.","O casco de bolso vai lembrar das quatro passagens.")

func _choices() -> Array:
	match r.phase:
		&"welcome":return [["start","Largar barco"],["step","Em trechos"],["demo","Ver manobra"]]
		&"demo":return [["stop_demo","Voltar ao cais"]]
		&"afloat":
			if r.step_mode:return [["pulse","Avançar ½ s"],["run","Deixar correr"]]
			return [["rest","Em trechos"]]
		&"grounded":return [["release","Soltar o casco"]]
		&"review":return [["finish","Guardar travessia"],["step" if r.step_mode else "start","Outra volta"]]
	return []

func _object_labels() -> Array:
	return ["Inclinar para cima","Inclinar para baixo"] if r.active() else []

func _direction(dx:int,dy:int,cycle:=false) -> void:
	if r.active() and not cycle and not confirming_leave and dy:
		r.set_trim(r.trim+dy)
		_sync()
	elif r.active() and not cycle and not confirming_leave and dx and navigation<ACTION:
		_focus(ACTION)
	else:super._direction(dx,dy,cycle)

func _is_draggable(ix:int) -> bool:
	return r.active() and ix>=0 and ix<=1

func _drop(_ix:int,_target:int,p:Vector2) -> void:
	var v:=lake.page_at(p)
	if v.x>=Lake.RAIL and v.x<=640 and v.y>=0 and v.y<=256:
		r.set_trim(lake.drag_trim(v))
		_sync()

# Preserve ownership through a buoy. A finger which began dragging
# before the crossing must still be able to set the sail afterwards.
func _sync() -> void:
	if r.active() and _owner>=MOUSE and _old_revision!=r.revision:
		_old_revision=r.revision
		_update_labels()
		_layout()
		return
	super._sync()

func set_suspended(value:bool) -> void:
	super.set_suspended(value)
	if value and r and r.active():
		r.command("rest")
		if not confirming_leave:_sync()

func _notification(what:int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and r and r.active():
		r.command("rest")
		if not confirming_leave:_sync()
