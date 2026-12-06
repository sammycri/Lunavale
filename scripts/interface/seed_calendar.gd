extends RefCounted
## A planting table. Seasons show when nightly growth is possible.
## A whole row remains readable even when its seed packet is empty.
const A:=preload("res://scripts/interface/atelier.gd")
const W:=preload("res://scripts/ui_components.gd")
const Crops:=preload("res://scripts/crop_catalog.gd")
const SEASONS:=["Prim.","Ver.","Out.","Inv."]

static func open(ui:CanvasLayer,stock,choose:Callable,back:=Callable())->void:
	var season:int=stock.season_index()
	ui._open_shell("Sementes e estações",stock.season_name()+" · Escolha um pacote da mochila.",Vector2(510,515),true,"folio.seeds",true)
	ui.screen_id="generic"
	ui.screen_back=back if back.is_valid() else Callable(ui,"close")
	var pad:=PanelContainer.new()
	ui.screen_content.add_child(pad)
	pad.add_theme_stylebox_override("panel",A.frame(&"paper",9))
	pad.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var shelf:=W.vertical(pad,3)
	var header:=W.horizontal(shelf,2)
	var first:=A.emphasis(W.label("Pacotes",15,A.CHARCOAL))
	first.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	header.add_child(first)
	_caption(header,"Dias",50)
	for i in 4:
		var name_:=_caption(header,SEASONS[i],37)
		if i==season:
			name_.add_theme_color_override("font_color",A.OXIDE)
			A.emphasis(name_)
	var pane:=W.scroll(shelf)
	ui.body=W.vertical(pane,3)
	for id:String in Crops.ids():
		var def:=Crops.definition(id)
		var n:int=stock.count(def.seed_item)
		var list:=W.horizontal(ui.body,2)
		var label:="%s  ·  ×%d"%[def.name,n]
		var action:=W.action(label,choose.bind(def.seed_item),Vector2(0,35))
		action.name="Seed_"+id
		action.accessibility_name="Selecionar %s, %d na mochila"%[stock.item_name(def.seed_item),n]
		action.disabled=n==0
		action.icon=ui.item_metadata(def.seed_item).get("icon")
		action.add_theme_constant_override("icon_max_width",24)
		action.add_theme_font_size_override("font_size",16)
		action.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		action.alignment=HORIZONTAL_ALIGNMENT_LEFT
		list.add_child(action)
		if n and not ui.focus_queued:
			action.call_deferred("grab_focus")
			ui.focus_queued=true
		W.keep_focus_visible(pane,action)
		_caption(list,str(def.growth_days)+(" +%d"%def.regrow_days if def.regrow_days>0 else ""),50)
		var seasons:PackedStringArray
		for i:int in 4:
			var marker:=CenterContainer.new()
			list.add_child(marker)
			marker.custom_minimum_size.x=37
			if i in def.seasons:
				seasons.append(Crops.SEASON_NAMES[i])
				marker.add_child(W.icon(A.emblem(&"sprout",true),18))
			else:
				marker.add_child(W.label("–",16,A.CHARCOAL))
		var note:="%d dias de rega"%def.growth_days
		if def.regrow_days:note+=", rebrote em %d dias"%def.regrow_days
		note+=". Cresce em "+", ".join(seasons).to_lower()+"."
		action.accessibility_description=note
		action.tooltip_text=note
	# A scrollbar occupies the same gutter in the table and heading.
	var gutter:=Control.new()
	header.add_child(gutter)
	var bar:=pane.get_v_scroll_bar()
	var shape:=func():
		gutter.visible=bar.visible
		gutter.custom_minimum_size.x=maxf(0,bar.size.x-2.0)
	bar.visibility_changed.connect(shape)
	bar.resized.connect(shape)
	shape.call()
	ui.screen_content.add_child(W.label("Dias de rega até colher. A chuva conta. O sinal + indica o rebrote.",14,A.INK,true))
	ui._menu_action(ui.screen_content,"Voltar",{"back":ui.screen_back},"back",false,Vector2(0,35))

static func _caption(row:Control,txt:String,width:int)->Label:
	var c:=W.label(txt,14,A.CHARCOAL)
	c.custom_minimum_size.x=width
	c.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	c.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	row.add_child(c)
	return c
