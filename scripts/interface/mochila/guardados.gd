extends RefCounted
## Small single-task sheets with an illustrated opening, a readable record
## and a fixed action. All state and transactions belong to the caller.
const P:=preload("res://scripts/interface/mochila/apoio.gd")
const M:=preload("res://scripts/interface/mochila/materiais.gd")
const W:=preload("res://scripts/ui_components.gd")
const Art:=preload("res://scripts/interface/mochila/pranchas.gd")

static func starter(ui:CanvasLayer,take:Callable)->void:
	var small:=M.compact(ui)
	var large:=M.use_large(ui)
	var spread:=P.open(ui,"storage","starter_chest","Baú da família","Casa do Recomeço","bau",ui.close,"",Vector2(625,306 if not large else 330))
	ui.screen_footer.hide()
	var body:=M.panel(spread,"ficha",9)
	var notes:=W.vertical(M.reading(body),6)
	Art.photo(notes,"chest",81 if small else 120,"Enxada de ferro envolta em linho azul dentro de um baú aberto.")
	var description:="A enxada ainda está enrolada no pano que seu pai usava para guardar as ferramentas."
	M.rendered_label(notes,description,M.adjust_size(15,large))
	var choices:=W.horizontal(body,6)
	var button:=P.button(choices,"Pegar a enxada",take,large,ui.item_metadata("hoe").icon)
	button.expand_icon=true
	button.add_theme_constant_override("icon_max_width",25)
	button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	button.name="TakeFamilyHoe"
	var close:=P.button(choices,"Fechar o baú",ui.close,large)
	close.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	P.attach(ui,spread)
	P.focus.call_deferred(button)

static func reserve(ui:CanvasLayer,items:Dictionary,coins:int,bundles:int,claim:Callable,back:Callable)->void:
	var small:=M.compact(ui)
	var large:=M.use_large(ui)
	var pending:=bundles>0
	var sub:="1 entrega em reserva" if bundles==1 else "%s entregas em reserva"%M.number(bundles) if pending else "Registro de entregas"
	var spread:=P.open(ui,"reserve","reserve","Recompensas guardadas",sub,"reserva",back,"",Vector2(626,415 if pending else 340))
	var contents:=M.panel(spread,"ficha",9)
	var message:=W.vertical(M.reading(contents),5)
	Art.photo(message,"parcel",(38 if small else 81) if pending else (80 if small else 114),"Encomendas de papel amarradas com barbante sobre madeira ao sol.")
	if pending:
		M.rendered_label(message,"O que não couber na mochila ou no saldo continua guardado.",M.adjust_size(14,large),M.SOFT)
		for key:String in items:
			var meta:Dictionary=ui.item_metadata(key)
			_line(message,meta.name,meta.icon,items[key],large)
		if coins>0:_line(message,"Ouros",Art.get_art("coin"),coins,large)
	else:
		M.rendered_label(message,"Todas as recompensas já foram recebidas.",M.adjust_size(16,large),M.INK,true)
	var tray:=W.horizontal(contents,5)
	var accept:=P.button(tray,"Recolher recompensas",claim,large)
	accept.name="ClaimReserved"
	accept.disabled=not pending
	accept.visible=pending
	accept.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var previous:=P.button(tray,"Voltar à mochila",back,large,M.insignia("mochila",24))
	previous.name="ReturnToBag"
	previous.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	P.attach(ui,spread)
	P.focus.call_deferred(accept if pending else previous)

static func _line(parent:Control,title:String,icon:Texture2D,value:int,large:bool)->void:
	var row:=W.horizontal(parent,7)
	row.add_child(W.icon(icon,27))
	var label:=M.rendered_label(row,title,M.adjust_size(15,large))
	label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var num:=M.text(M.number(value),M.adjust_size(15,large),M.TEAL,true,false)
	row.add_child(num)
	M.rule(parent)
