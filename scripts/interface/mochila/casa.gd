extends "res://scripts/household_view.gd"
## Transaction controller for the two household spreads. Both screens keep
## the inventory snapshot read-only and pass a confirmed number to the game.
const M:=preload("res://scripts/interface/mochila/materiais.gd")
const Pages:=preload("res://scripts/interface/mochila/apoio.gd")
const Cell:=preload("res://scripts/interface/mochila/bolso.gd")
const Amount:=preload("res://scripts/interface/mochila/quantidade.gd")
const Food:=preload("res://scripts/interface/mochila/efeitos.gd")
const DIRECTION:=["Mochila","Baú"]
var small:bool
var large:bool
var touch:bool
var row:HBoxContainer
var by_id:Dictionary={}
var amount:Amount
var highlighted:Button
var confirmed:=false
var kitchen:=false
var note:Label
var name_text:Label
var legend:Label
var product:TextureRect
var list_scroll:ScrollContainer
var reading:ScrollContainer
var recipe_text:Label
var nutrition:Food
var ingredients:VBoxContainer
var rows:Array
var material:Dictionary
var sources:Array[Dictionary]=[{},{}]
var grids:Array[GridContainer]
var columns:Array[VBoxContainer]
var running:=false
var hint:String=""
var total:Label

func prepare(ui:CanvasLayer,data:Dictionary,callbacks:Dictionary,recipes:bool)->void:
	host=ui
	snapshot=data
	actions=callbacks
	small=M.compact(host)
	large=M.use_large(host)
	touch=ui.touch_hints
	kitchen=recipes

func px(n:int)->int:
	return M.adjust_size(n,large)

func show_kitchen(ui:CanvasLayer,data:Dictionary,callbacks:Dictionary)->void:
	prepare(ui,data,callbacks,true)
	var name_:String=data.get("title","Cozinha")
	var sub:String=data.get("subtitle","Caderno de receitas")
	row=Pages.open(ui,"kitchen","kitchen",name_,sub,"cozinha",callbacks.close,"")
	var left:=M.panel(row,"forro",9,0.78)
	list_scroll=M.reading(left,false)
	var list:=W.vertical(list_scroll,4)
	var desired:String=data.get("selected_id","stew")
	var max_rows:int=1
	for entry:Dictionary in data.recipes:
		var id:String=entry.id
		max_rows=maxi(max_rows,entry.ingredients.size())
		by_id[id]=entry
		var info:Dictionary=host.item_metadata(entry.output_item)
		var b:=Pages.list_button(list,entry.name,info.get("icon"),large,"Recipe_"+id)
		var portions:int=entry.available
		b.accessibility_description=format_portions(portions)
		b.tooltip_text=b.accessibility_description
		b.focus_entered.connect(select_recipe.bind(id))
		b.pressed.connect(select_recipe.bind(id))
		b.gui_input.connect(jump.bind(b))
		b.set_meta("id",id)
		list_buttons.append(b)
	detail=M.panel(row,"ficha",10,1.24)
	reading=M.reading(detail)
	reading.name="RecipePage"
	var book:=W.vertical(reading,4)
	var title:=W.horizontal(book,7)
	product=W.icon(null,34 if small else 48)
	title.add_child(product)
	name_text=M.rendered_label(title,"",px(17 if small else 20),M.INK,true)
	name_text.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	M.rule(book)
	ingredients=W.vertical(book,1)
	for n:int in max_rows:
		var line:=W.horizontal(ingredients,5)
		var icon:=W.icon(null,22)
		line.add_child(icon)
		var label:=M.rendered_label(line,"",px(14),M.INK)
		label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		var qty:=M.text("",px(14),M.INK,false,false)
		line.add_child(qty)
		rows.append([line,icon,label,qty])
	recipe_text=M.rendered_label(book,"",px(14),M.SOFT)
	nutrition=Food.new()
	book.add_child(nutrition)
	nutrition.prepare(large)
	note=M.rendered_label(book,"",px(14),M.TEAL)
	# Fixed preparation tray. Reading long instructions never obscures it.
	var tray:=W.horizontal(detail,7)
	total=M.rendered_label(tray,"Porções",px(14))
	total.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	add_amount(tray,true)
	action_button=Pages.button(detail,"Cozinhar",make,large)
	action_button.name="CookSelected"
	action_button.clip_text=true
	if not by_id.has(desired) and not list_buttons.is_empty():
		desired=list_buttons[0].get_meta("id")
	Pages.attach(ui,row)
	select_recipe(desired)
	start_focus()

func add_amount(parent:Control,recipes:bool)->void:
	amount=Amount.new()
	parent.add_child(amount)
	amount.prepare("porções" if recipes else "quantidade","RecipeAmount" if recipes else "StorageAmount",small,large,touch)
	count_picker=amount.value
	if recipes:amount.changed.connect(set_ingredients)

func select_recipe(id:String)->void:
	if not current() or not by_id.has(id):return
	if id==selected:
		if highlighted:highlighted.set_pressed_no_signal(true)
		return
	selected=id
	material=by_id[id]
	var meal:Dictionary=host.item_metadata(material.output_item)
	name_text.text=material.name
	product.texture=meal.get("icon")
	recipe_text.text=material.description
	nutrition.set_item(meal)
	var seconds:=int(material.get("buff_seconds",0))
	note.text="Vigor por %d s"%seconds if seconds else ""
	note.visible=seconds>0
	for b:Button in list_buttons:
		var chosen:=id==str(b.get_meta("id"))
		b.set_pressed_no_signal(chosen)
		if chosen:highlighted=b
	var portions:int=material.available
	amount.set_available(portions)
	action_button.text="Cozinhar "+str(material.name)
	action_button.disabled=portions==0
	reading.scroll_vertical=0
	set_ingredients(1)
	link_actions()

func set_ingredients(parts:int)->void:
	if material.is_empty():return
	var ready:=true
	var from:Array=material.ingredients
	for i:int in rows.size():
		var nodes:Array=rows[i]
		nodes[0].visible=i<from.size()
		if i>=from.size():continue
		var ing:Dictionary=from[i]
		var needed:=int(ing.amount)*parts
		nodes[1].texture=host.item_metadata(ing.id).get("icon")
		nodes[2].text="%d × %s"%[needed,ing.name]
		var lack:=int(ing.owned)<needed
		if lack:ready=false
		nodes[3].text=("Falta %s" if needed-int(ing.owned)==1 else "Faltam %s")%M.number(needed-int(ing.owned)) if lack else "%s em mãos"%M.number(ing.owned)
		nodes[3].add_theme_color_override("font_color",M.RUBRIC if lack else M.TEAL)
	var left:int=material.available
	var hint_=format_portions(left) if left>0 else "Sem espaço para mais desta refeição." if ready else "Reúna os ingredientes indicados na receita."
	Pages.frame(host,hint_)

func format_portions(n:int)->String:
	return "Pode preparar 1 porção." if n==1 else "Pode preparar até %d porções."%n if n>1 else "Ainda não pode preparar esta receita."

func make()->void:
	if not current() or action_button.disabled or confirmed:return
	confirmed=true
	actions.craft.call(selected,amount.read())

func show_storage(ui:CanvasLayer,data:Dictionary,callbacks:Dictionary)->void:
	prepare(ui,data,callbacks,false)
	hint="Escolha onde guardar cada coisa."
	row=Pages.open(ui,"storage","storage","Baú",data.house_name,"bau",callbacks.close,hint,Vector2(862,468))
	for side:int in 2:
		var from_bag:=side==0
		var pane:=M.panel(row,"forro" if from_bag else "madeira",6)
		columns.append(pane)
		var title:=W.horizontal(pane,6)
		title.add_child(W.icon(M.insignia("mochila" if from_bag else "bau",24),24))
		var text:=Pages.tag(title,DIRECTION[side],large,true)
		text.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		var scroll:=M.reading(pane,false)
		scroll.name="BagSide" if from_bag else "StorageSide"
		var grid:=GridContainer.new()
		grid.columns=1
		grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		scroll.add_child(grid)
		grids.append(grid)
		var entries:Array=data.inventory if from_bag else data.stored
		if entries.is_empty():
			scroll.hide()
			var message:=M.rendered_label(pane,"A mochila está vazia." if from_bag else "Ainda não há itens aqui.",px(15),M.CREAM)
			message.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			message.size_flags_vertical=Control.SIZE_EXPAND_FILL
		for entry:Dictionary in entries:
			var id:String=entry.id
			if int(entry.quantity)<=0:continue
			var piece:Dictionary=ui.item_metadata(id)
			piece.quantity=int(entry.quantity)
			sources[side][id]=piece
			var b:=Cell.new()
			grid.add_child(b)
			b.name=("Deposit_" if from_bag else "Withdraw_")+id
			b.prepare("bag" if from_bag else "tray",DIRECTION[side],"",large)
			b.display(piece)
			b.set_meta("from_bag",from_bag)
			b.set_meta("id",id)
			b.custom_minimum_size.y=42 if small else 52
			b.pressed.connect(select_stored.bind(id,from_bag))
			b.focus_entered.connect(select_stored.bind(id,from_bag))
			b.gui_input.connect(jump.bind(b))
			b.set_drag_forwarding(_start.bind(b),_accept.bind(side),_release.bind(side))
			list_buttons.append(b)
		scroll.resized.connect(reflow)
		targets(pane.get_parent(),side)
	var plate:=PanelContainer.new()
	plate.add_theme_stylebox_override("panel",M.lining("ficha",6))
	detail=W.vertical(plate,3)
	var tray:=W.horizontal(detail,6)
	product=W.icon(null,27)
	tray.add_child(product)
	var ident:=W.vertical(tray,0)
	ident.size_flags_stretch_ratio=1.5
	name_text=M.rendered_label(ident,"",px(16),M.INK,true)
	legend=M.rendered_label(ident,"",px(12),M.TEAL)
	for field:Label in [name_text,legend]:
		field.autowrap_mode=TextServer.AUTOWRAP_OFF
		field.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	add_amount(tray,false)
	action_button=Pages.button(tray,"Guardar",transfer,large)
	action_button.name="TransferSelected"
	action_button.custom_minimum_size.x=86
	var desired:=str(data.get("selected_id",""))
	var side:=0 if data.get("deposit",true) else 1
	if not sources[side].has(desired):
		if sources[1-side].has(desired) or sources[side].is_empty():side=1-side
		if not sources[side].is_empty() and not sources[side].has(desired):desired=sources[side].keys()[0]
	plate.visible=not list_buttons.is_empty()
	Pages.attach(ui,row)
	ui.screen_content.add_child(plate)
	select_stored(desired,side==0)
	start_focus()

func reflow()->void:
	if not current():return
	for grid in grids:
		var size_x:float=grid.get_parent().size.x-8
		var count:=clampi(floori(size_x/(44 if small else 55)),1,8)
		grid.columns=count
		var little:=int(row.size.y)<100
		for cell:Button in grid.get_children():cell.custom_minimum_size.y=39 if little else 50
		grid.get_parent().schedule()

func select_stored(id:String,from_bag:bool)->void:
	var side:=0 if from_bag else 1
	if not current() or not sources[side].has(id):return
	var update:=selected!=id or from_bag!=deposit
	deposit=from_bag
	selected=id
	material=sources[side][id]
	product.texture=material.get("icon")
	name_text.text=material.name
	var n:=int(material.quantity)
	legend.text="%s · %s"%[DIRECTION[side],M.number(n)]
	var other:int=sources[1-side].get(id,{}).get("quantity",0)
	var lock:=from_bag and bool(material.get("protected",false))
	var avail:=mini(n,int(snapshot.limit)-other) if not lock else 0
	if update:amount.set_available(avail)
	amount.visible=avail>1
	name_text.tooltip_text=str(material.name)
	legend.tooltip_text=legend.text
	action_button.disabled=avail<=0
	action_button.text="Guardar" if deposit else "Retirar"
	for b:Cell in list_buttons:
		var state:bool=b.get_meta("id")==id and from_bag==b.get_meta("from_bag")
		b.update_flags(state,false,false)
		if state:highlighted=b
	var where:="No baú" if from_bag else "Na mochila"
	var subtitle:="%s há %s."%[where,M.number(other)] if other else "Vai para o baú desta casa." if from_bag else "Vai para a sua mochila."
	if lock:subtitle="É importante para a história e fica com você."
	elif avail<=0:subtitle="A pilha no destino está cheia."
	Pages.frame(host,subtitle)
	link_actions()

func transfer()->void:
	if not current() or action_button.disabled or confirmed:return
	confirmed=true
	actions.transfer.call(selected,amount.read(),deposit)

func targets(node:Control,side:int)->void:
	if node is Cell:return
	node.set_drag_forwarding(Callable(),_accept.bind(side),_release.bind(side))
	for child:Node in node.get_children():
		if child is Control:targets(child,side)

func _start(_at:Vector2,b:Cell)->Variant:
	if not current():return null
	select_stored(b.get_meta("id"),b.get_meta("from_bag"))
	if action_button.disabled:return null
	var n:=amount.read()
	var preview:=Control.new()
	var icon:=Cell.new()
	preview.add_child(icon)
	icon.prepare("tray","")
	icon.position=Vector2(-22,-24)
	icon.size=Vector2(44,46)
	icon.display({"icon":material.get("icon"),"quantity":n})
	b.set_drag_preview(preview)
	return {"household":row.get_instance_id(),"id":selected,"bag":deposit,"n":n}

func _accept(_at:Vector2,value:Variant,side:int)->bool:
	return current() and value is Dictionary and value.get("household")==row.get_instance_id() and value.get("bag")!=(side==0) and value.get("id")==selected and not action_button.disabled

func _release(at:Vector2,value:Variant,side:int)->void:
	if _accept(at,value,side):
		count_picker.value=value.n
		transfer.call_deferred()

func current()->bool:
	return is_instance_valid(row) and row.is_inside_tree() and is_instance_valid(host) and host.modal and row.get_parent()==host.screen_content

func link_actions()->void:
	if not highlighted:return
	amount.connect_neighbors(highlighted,action_button,highlighted)
	if not kitchen:
		Pages.neighbors(amount.higher,{SIDE_RIGHT:action_button})
	Pages.neighbors(action_button,{SIDE_LEFT:highlighted if kitchen else amount.higher,SIDE_TOP:amount.higher if kitchen else highlighted,SIDE_BOTTOM:highlighted})
	if kitchen:Pages.neighbors(highlighted,{SIDE_RIGHT:amount.higher if not action_button.disabled else Pages.closer(host)})

func jump(event:InputEvent,b:Button)->void:
	if not current() or not Pages.inspect_press(event):return
	b.accept_event()
	if not action_button.disabled:action_button.grab_focus()
	else:Pages.closer(host).grab_focus()

func start_focus()->void:
	if not kitchen:reflow.call_deferred()
	Pages.focus.call_deferred(highlighted if highlighted else Pages.closer(host))
