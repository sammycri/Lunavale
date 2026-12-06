extends "res://scripts/inventory_view.gd"
## One open field satchel. The tool strap and the inner pockets share the same
## order, action callbacks and persistence as the campaign. A temporary carry is
## always local to this control until a valid destination is activated.
const Vignette:=preload("res://scripts/interface/postcard.gd")
const M:=preload("res://scripts/interface/mochila/materiais.gd")
const Pocket:=preload("res://scripts/interface/mochila/bolso.gd")
const Sheet:=preload("res://scripts/interface/mochila/ficha.gd")
const Work:=preload("res://scripts/interface/mochila/oficios.gd")
const Quantity:=preload("res://scripts/interface/mochila/quantidade.gd")
const Pages:=preload("res://scripts/interface/mochila/apoio.gd")
const Patch:=preload("res://scripts/interface/mochila/distintivo.gd")
var patches:Array[Patch]=[]
var strip:VBoxContainer
var strip_name:Label
var strip_active:=-1
var belt_title:HBoxContainer
var selling:=false
var organized:=false
var large:=false
var small:=false
var moving_focus:=-1
var destination:=-1
var drag_source:=-1
var picked:=-1
var active:=-1
var stack:Dictionary
var entries:Array[Dictionary]
var left:VBoxContainer
var right:VBoxContainer
var list:VBoxContainer
var belt:VBoxContainer
var header:HBoxContainer
var inventory_label:Label
var sheet:Sheet
var paper:VBoxContainer
var action:Button
var stepper:Quantity
var header_buttons:Array[Button]
var header_text:Array[String]
var primary:Callable
var busy:=false
var hint_text:=""
var notice_text:=""
var slot_dimensions:=Vector2i.ZERO
var n_shortcuts:Label
var columns_container:HBoxContainer
var source_scroll:=0
var station:BoxContainer
var tab_state:=Vector3i(-1,-1,-1)
var anchor:Control

func configure(owner_ui:CanvasLayer,snapshot:Dictionary,actions:Dictionary,state:Dictionary)->void:
	host=owner_ui
	data=snapshot
	callbacks=actions
	selling=bool(snapshot.get("selling",false))
	organized=snapshot.has("positions")
	large=M.use_large(host)
	small=M.compact(host)
	selected_id=str(data.get("selected_id",""))
	if selected_id.is_empty():selected_id=str(state.get("selected_id",""))
	category=str(state.get("sale_filter","all")) if selling else "all"
	sort_order=clampi(int(state.get("sale_sort",0)),0,2)
	source_scroll=int(state.get("sale_scroll" if selling else "bag_scroll",0))
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	size_flags_horizontal=Control.SIZE_EXPAND_FILL
	size_flags_vertical=Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation",4)
	M.head(host,"venda" if selling else "mochila")
	for raw:Dictionary in data.get("items",[]):
		if int(raw.get("quantity",0))>0:items.append(raw if organized else _metadata(raw))
	_build_header()
	columns_container=UI.horizontal(self,7)
	columns_container.size_flags_vertical=Control.SIZE_EXPAND_FILL
	left=M.panel(columns_container,"madeira" if selling else "forro",9,1.42)
	right=M.panel(columns_container,"ficha",10)
	_build_sidebar(right)
	_build_bag(left)
	_update_active()
	_refresh_equipped()
	_refresh_pockets()
	left.resized.connect(_queue_layout)
	resized.connect(_queue_layout)
	_layout.call_deferred()
	_focus_start.call_deferred()

func saved_state()->Dictionary:
	var out:Dictionary=host.inventory_state.duplicate()
	out["selected_id"]=selected_id
	if selling:
		out["sale_filter"]=category
		out["sale_sort"]=sort_order
		out["sale_scroll"]=bag_scroll.scroll_vertical
	else:
		out["bag_scroll"]=bag_scroll.scroll_vertical
	return out

func _build_header()->void:
	header=host.header_actions
	if data.has("sale_vendor"):
		_extra("Voltar ao balcão","venda","close")
	if _has("pending_rewards") and int(data.get("pending_reward_count",0))>0:
		_extra("Recompensas","reserva","pending_rewards").name="PendingRewards"
	if _has("collection"):
		_extra("Coleções","campo","collection").name="FieldBook"
	notice=host.screen_footer
	notice.name="InventoryNotice"
	notice.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	notice.add_theme_font_override("font",M.Style.body_font())
	notice.add_theme_font_size_override("font_size",M.adjust_size(13,large))

func _extra(title:String,emblem:String,key:String)->Button:
	var b:=M.action(title,_call.bind(key),38,M.insignia(emblem,24))
	b.accessibility_name=title
	b.tooltip_text=title
	b.add_theme_font_size_override("font_size",M.adjust_size(14,large))
	header_buttons.append(b)
	header_text.append(title)
	header.add_child(b)
	return b

func _build_bag(bag:VBoxContainer)->void:
	# The two grids can scroll together on very shallow displays, so all
	# controls remain reachable even when a phone reports tall safe insets.
	bag_scroll=M.reading(bag,false)
	bag_scroll.name="BackpackScroll"
	list=UI.vertical(bag_scroll,5)
	if organized:
		belt=UI.vertical(bag,4)
		bag.move_child(belt,0)
		var row:=UI.horizontal(belt,4)
		belt_title=row
		status_label=M.rendered_label(row,"À mão",M.adjust_size(15,large),M.CREAM,true)
		status_label.name="OrganizeHeading"
		status_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		n_shortcuts=M.text("7 atalhos",M.adjust_size(12,large),M.GOLD,false,false)
		row.add_child(n_shortcuts)
		shortcut_grid=_grid(belt,TOOL_IDS.size())
		inventory_label=M.rendered_label(list,"Bolsos",M.adjust_size(15,large),M.CREAM,true)
	elif selling and not items.is_empty():
		var filters:=UI.horizontal(bag,4)
		bag.move_child(filters,0)
		_build_filters(filters)
	if not selling and not organized:
		inventory_label=M.rendered_label(list,"Bolsos",M.adjust_size(15,large),M.CREAM,true)
		inventory_label.name="OrganizeHeading"
	bag_grid=_grid(list,TOOL_IDS.size())
	if organized:_build_badges(bag)
	if organized:_fill_positions()
	else:_fill_items()
	bag_scroll.set_deferred("scroll_vertical",source_scroll)

func _build_badges(pane:Control)->void:
	var skills:Array=data.get("skills",[])
	if skills.is_empty():return
	strip=UI.vertical(pane,3)
	strip_name=M.rendered_label(strip,"Habilidades",M.adjust_size(15,large),M.CREAM,true)
	strip_name.name="SkillHeading"
	var bg:=PanelContainer.new()
	bg.add_theme_stylebox_override("panel",M.lining("esmalte",4))
	strip.add_child(bg)
	var line:=UI.horizontal(bg,1)
	for i:int in skills.size():
		var patch:=Patch.new()
		var skill:Dictionary=skills[i]
		if not skill.has("id"):skill.id=Work.SKILLS.get(str(skill.name),"")
		patch.prepare(skill,large)
		patch.custom_minimum_size.y=32
		patch.pressed.connect(_inspect_badge.bind(i,true))
		patch.focus_entered.connect(_inspect_badge.bind(i,false))
		patch.gui_input.connect(_badge_key)
		line.add_child(patch)
		patches.append(patch)

func _inspect_badge(index:int,press:bool)->void:
	if move_origin>=0:
		if not press:return
		move_origin=-1
		_target(-1)
	strip_active=index
	if not cycling():anchor=patches[index]
	_show_item({"skill":data.skills[index]})

func _badge_key(event:InputEvent)->void:
	if Pages.inspect_press(event):
		description.grab_focus()
		get_viewport().set_input_as_handled()

func _build_filters(row:HBoxContainer)->void:
	super._build_filters(row)
	for child:OptionButton in row.get_children():
		child.fit_to_longest_item=false
		child.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		child.custom_minimum_size.y=32 if small else 36
		child.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		child.accessibility_name="Filtrar itens" if child==category_picker else "Ordenar itens"
		child.add_theme_font_override("font",M.Style.body_font())
		child.add_theme_font_size_override("font_size",M.adjust_size(14,large))
		for state in ["normal","hover","pressed","hover_pressed"]:
			child.add_theme_stylebox_override(state,M.lining("esmalte",6))
	var exists:=false
	for i:int in category_picker.item_count:
		if category_picker.get_item_metadata(i)==category:exists=true
	if not exists:
		category="all"
		category_picker.select(0)
	# A requested post-purchase selection outside a remembered filter must
	# remain visible when returning from a transaction.
	for item:Dictionary in items:
		if item.id==selected_id and category!="all" and item.category!=category:
			category="all"
			category_picker.select(0)
			break

func _build_sidebar(parent:VBoxContainer)->void:
	description=M.reading(parent)
	description.name="ItemDescription"
	paper=UI.vertical(description,7)
	if items.is_empty() and (selling or data.get("tools",[]).is_empty()):
		Vignette.banner(paper,&"market" if selling else &"home","",50 if small else 84)
	sheet=Sheet.new()
	paper.add_child(sheet)
	sheet.prepare(selling,items.is_empty() and data.get("tools",[]).is_empty(),large,small)
	details=sheet
	if not selling:
		equipped_label=Work.equipment(paper,data,large)
	detail_action_box=UI.vertical(parent,4)
	station=BoxContainer.new()
	station.vertical=true
	station.add_theme_constant_override("separation",4)
	detail_action_box.add_child(station)
	if selling:
		stepper=Quantity.new()
		station.add_child(stepper)
		stepper.prepare("unidades","SellAmount",small,large,host.touch_hints)
		stepper.changed.connect(_sale_amount)
		amount=stepper.value
	action=M.action("",_invoke,40 if host.touch_hints else 34)
	action.name="SellSelected" if selling else "UseSelected"
	action.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	action.add_theme_font_size_override("font_size",M.adjust_size(15,large))
	action.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	station.add_child(action)
	if selling:sell_button=action
	_set_action({})

func _set_action(item:Dictionary)->void:
	var name_of:=str(item.get("name",""))
	var id:=str(item.get("id",""))
	var title:=""
	primary=Callable()
	detail_actions.clear()
	if selling and item.get("sellable",false) and _has("sell") and int(item.get("max_sale",item.quantity))>0:
		var total:=int(item.get("max_sale",item.quantity))
		stepper.set_available(total)
		primary=_sell.bind(id)
		title=_sale_label(1)
		if total>1:
			for control:Control in [stepper.lower,stepper.edit,stepper.higher]:detail_actions.append(control)
	elif not selling:
		if organized and item.get("shortcut_use",false) and _has("use_shortcut"):
			var aboard:=picked>=0 and picked<TOOL_IDS.size()
			title="Pôr em uso" if aboard else "Escolher atalho"
			primary=_call.bind("use_shortcut",[id]) if aboard else _start_shortcut.bind(picked)
		elif item.get("category")=="seed" and _has("select_seed"):
			title="Selecionar para plantar"
			primary=_call.bind("select_seed",[id])
		elif item.get("consumable",false) and _has("eat"):
			title="Consumir 1"
			primary=_call.bind("eat",[id])
		elif int(item.get("tool_slot",-1))>=0 and _has("select_tool"):
			title="Equipar ferramenta"
			primary=_call.bind("select_tool",[int(item.tool_slot)])
	if stepper:stepper.visible=not detail_actions.is_empty()
	action.visible=primary.is_valid()
	action.text=title
	action.accessibility_name=title+" · "+name_of
	if action.visible:detail_actions.append(action)
	station.visible=action.visible
	detail_action_box.visible=action.visible and station.vertical

func _invoke()->void:
	if primary.is_valid() and _current():primary.call()

func _sale_amount(n:int)->void:
	if is_instance_valid(action) and not stack.is_empty():
		action.text=_sale_label(n)
		action.accessibility_name=action.text+" · "+str(stack.name)

func _sale_label(n:int)->String:
	return "Vender %s · %s"%[M.number(n),M.coins(n*int(stack.get("price",0)))]

func _sell(id:String)->void:
	if stack.get("id")==id:_call("sell",[id,stepper.read()])

func _fill_positions()->void:
	entries.clear()
	for raw:Dictionary in data.positions:entries.append(_metadata(raw) if raw else {})
	_remake(position_buttons)
	_choose()

func _fill_items()->void:
	entries.clear()
	for item:Dictionary in items:
		if category=="all" or str(item.category)==category:entries.append(item)
	entries.sort_custom(func(a:Dictionary,b:Dictionary)->bool:
		if sort_order==2 and int(a.quantity)!=int(b.quantity):return int(a.quantity)>int(b.quantity)
		if sort_order==1 and str(a.category)!=str(b.category):return str(a.category)<str(b.category)
		return str(a.name).naturalnocasecmp_to(str(b.name))<0)
	_remake(item_buttons)
	_choose()

func _remake(buttons:Array[Button])->void:
	while buttons.size()>entries.size():
		var b:Button=buttons.pop_back()
		b.get_parent().remove_child(b)
		b.queue_free()
	for i:int in entries.size():
		var shortcut:=organized and i<TOOL_IDS.size()
		var slot:Pocket
		if i<buttons.size():slot=buttons[i]
		else:
			slot=Pocket.new()
			var key:String=host.tool_key_labels[i].text if shortcut else ""
			var where:="Atalho %d"%(i+1) if shortcut else "Bolso %d"%(i+1-(7 if organized else 0))
			slot.prepare("belt" if shortcut else "tray" if selling else "bag",where,key,large)
			slot.custom_minimum_size.y=43 if small else 57
			(shortcut_grid if shortcut else bag_grid).add_child(slot)
			slot.pressed.connect(_press_position.bind(i))
			slot.focus_entered.connect(_inspect_position.bind(i))
			slot.gui_input.connect(_slot_key.bind(i))
			if organized:
				slot.set_drag_forwarding(_drag_stack.bind(i),_can_drop_stack.bind(i),_drop_stack.bind(i))
				slot.mouse_entered.connect(_point.bind(i))
			buttons.append(slot)
		# Remove previous generated names before assigning item IDs. A re-sort
		# otherwise renames a duplicate "Item_*" node during the permutation.
		slot.name="Position_%d"%i
		slot.display(entries[i])
	if not organized:
		for i:int in entries.size():buttons[i].name="Item_"+str(entries[i].id)
	_wire_focus()

func _choose()->void:
	var first:=-1
	for i:int in entries.size():
		var id:=str(entries[i].get("id",""))
		if id.is_empty():continue
		if first<0:first=i
		if id==selected_id:
			first=i
			break
	picked=first
	anchor=null
	strip_active=-1
	_show_item(entries[first] if first>=0 else {})

func _buttons()->Array[Button]:
	return position_buttons if organized else item_buttons

func _selected()->Control:
	if strip_active>=0 and strip_active<patches.size():return patches[strip_active]
	var buttons:=_buttons()
	if buttons.is_empty():return null
	return buttons[clampi(picked,0,buttons.size()-1)]

func _focus_start()->void:
	if not _current():return
	var target:=_selected()
	if target:
		target.grab_focus()
		if bag_scroll.is_ancestor_of(target):bag_scroll.ensure_control_visible(target)
	else:description.grab_focus()

func _current()->bool:
	return is_inside_tree() and is_instance_valid(host) and host.inventory_view==self and host.modal

func _inspect_position(index:int)->void:
	if index>=entries.size():return
	if move_origin>=0:
		moving_focus=index
		_target(index)
		return
	picked=index
	if not cycling():anchor=_buttons()[index]
	strip_active=-1
	_show_item(entries[index])

func _press_position(index:int)->void:
	if not _current():return
	if move_origin==index:cancel_pending()
	elif move_origin>=0:_move_stack(move_origin,index)
	else:
		_inspect_position(index)
		if organized and not entries[index].is_empty():
			move_origin=index
			moving_focus=index
			_sync_moving()
		else:_refresh_pockets()

func _point(index:int)->void:
	if move_origin>=0 or drag_source>=0:_target(index)

func _target(index:int)->void:
	var from:=drag_source if drag_source>=0 else move_origin
	if index==from:index=-1
	if index==destination:return
	if destination>=0 and destination<position_buttons.size():position_buttons[destination].preview(null)
	destination=index
	if index>=0 and from>=0:
		position_buttons[index].preview(entries[from].get("icon"),drag_source<0)
	_hint()

func _sync_moving()->void:
	_refresh_pockets()
	_hint()

func cancel_pending()->bool:
	if move_origin<0:return false
	var old:=move_origin
	move_origin=-1
	_target(-1)
	_sync_moving()
	if old<position_buttons.size():position_buttons[old].grab_focus()
	return true

func _drag_stack(_point:Vector2,source:int)->Variant:
	if entries[source].is_empty() or not _current():return null
	var preview:=Control.new()
	preview.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var icon:=UI.icon(entries[source].get("icon"),40)
	preview.add_child(icon)
	icon.position=Vector2(-18,-25)
	position_buttons[source].set_drag_preview(preview)
	move_origin=-1
	_target(-1)
	_inspect_position(source)
	drag_source=source
	_sync_moving()
	return {"inventory":get_instance_id(),"source":source,"id":entries[source].id}

func _can_drop_stack(_point:Vector2,payload:Variant,to:int)->bool:
	if not _current() or not (payload is Dictionary) or not _has("move_stack"):return false
	var from:=int(payload.get("source",-1))
	if payload.get("inventory")!=get_instance_id() or from<0 or from>=entries.size() or entries[from].get("id")!=payload.get("id"):return false
	_target(to)
	return to!=from

func _notification(what:int)->void:
	if what==NOTIFICATION_DRAG_END and drag_source>=0:
		drag_source=-1
		_target(-1)
		_sync_moving()

func _move_stack(source:int,to:int)->void:
	if not _current() or not _has("move_stack"):return
	var id:=str(entries[source].get("id",""))
	if id.is_empty():return
	_target(-1)
	data.positions=callbacks.move_stack.call(source,to)
	move_origin=-1
	drag_source=-1
	selected_id=id
	stack={}
	_fill_positions()
	_update_active()
	_refresh_equipped()
	_sync_moving()
	if picked>=0:
		var button:Pocket=position_buttons[picked]
		button.grab_focus()
		button.settle(bool(data.get("reduced_motion",false)))
		if bag_scroll.is_ancestor_of(button):bag_scroll.ensure_control_visible(button)

func _update_active()->void:
	var index:=int(callbacks.active_tool.call()) if _has("active_tool") else int(data.get("selected_tool",-1))
	active=-1
	if _has("active_item") and not selling:
		var current:=str(callbacks.active_item.call())
		for i:int in entries.size():
			if entries[i].get("id")==current:
				active=i
				break
		return
	if selling or index<0:return
	for tool:Dictionary in data.get("tools",[]):
		if int(tool.index)==index:
			for i:int in entries.size():
				if str(tool.id)==str(entries[i].get("id")):
					active=i
					return

func _show_item(item:Dictionary)->void:
	selected_id=str(item.get("id",""))
	if stack!=item:
		description.scroll_vertical=0
		stack=item
		_set_action(item)
	sheet.show_item(item)
	_refresh_pockets()
	_wire_actions()
	_hint()

func _refresh_pockets()->void:
	var buttons:=_buttons()
	for i:int in buttons.size():
		buttons[i].update_flags(i==picked and strip_active<0,i==move_origin or i==drag_source,i==active)
	for idx:int in patches.size():patches[idx].select(idx==strip_active)

func show_notice(message:String)->void:
	notice_text=message
	if is_instance_valid(notice):
		var caption:=notice_text if notice_text else hint_text
		if notice.text!=caption:notice.text=caption
		if not notice.visible:notice.show()

func _hint()->void:
	var from:=drag_source if drag_source>=0 else move_origin
	if from>=0:
		var item:=str(entries[from].name)
		if destination>=0 and not entries[destination].is_empty():
			hint_text="Trocar %s por %s"%[item,entries[destination].name]
		elif destination>=0 and destination<7:
			hint_text="Colocar %s no atalho %d"%[item,destination+1]
		elif destination>=7:
			hint_text="Guardar %s neste bolso"%item
		else:hint_text="%s em mãos · Escolha o destino"%item
	elif host.touch_hints:
		hint_text="Toque na origem e no destino para mover" if organized else "Toque em um item para ver o preço"
	else:
		var key:=str(data.get("next_prompt","E"))
		if key in ["Tab","Enter","Espaço"]:key="PgDn"
		hint_text=("Arraste para mover  ·  "+key+" ver ficha") if organized else (key+" ver oferta")
	show_notice(notice_text)

func _slot_key(event:InputEvent,index:int)->void:
	if Pages.inspect_press(event):
		if cancel_pending():return
		_inspect_position(index)
		var target:Control=detail_actions[0] if not detail_actions.is_empty() else description
		target.grab_focus()
		get_viewport().set_input_as_handled()

func _wire_actions()->void:
	if not is_inside_tree():return
	var back:=_selected()
	if not back:return
	description.focus_neighbor_left=description.get_path_to(back)
	description.focus_neighbor_top=description.get_path_to(header_buttons[-1]) if header_buttons else NodePath()
	description.focus_neighbor_bottom=description.get_path_to(detail_actions[0]) if detail_actions else description.get_path_to(back)
	if stepper and stepper.visible:
		stepper.connect_neighbors(description,action,back)
		action.focus_neighbor_top=action.get_path_to(stepper.higher)
	else:action.focus_neighbor_top=action.get_path_to(description)
	action.focus_neighbor_left=action.get_path_to(back)
	action.focus_neighbor_bottom=action.get_path_to(back)
	_link_tabs(back)

func _wire_focus()->void:
	if not is_inside_tree():return
	var buttons:=_buttons()
	if buttons.is_empty():return
	var count:=bag_grid.columns
	var top:Control=category_picker if category_picker else header_buttons[0] if not header_buttons.is_empty() else host.panel.find_child("CloseScreen",true,false)
	for i:int in buttons.size():
		var b:Button=buttons[i]
		var is_belt:=organized and i<7
		var off:=0 if is_belt or not organized else 7
		var n:=shortcut_grid.columns if is_belt else count
		var col:=posmod(i-off,n)
		var last:=i+1>=buttons.size() or (is_belt and i+1==7)
		b.focus_neighbor_left=b.get_path_to(buttons[i-1] if col else b)
		b.focus_neighbor_right=b.get_path_to(buttons[i+1] if col<n-1 and not last else description)
		var prev:=i-n
		if organized and off==7 and prev<7:
			prev=mini(6,(floori(6.0/shortcut_grid.columns))*shortcut_grid.columns+col)
		var below:=i+n
		if is_belt and below>=7:below=7+col
		b.focus_neighbor_top=b.get_path_to(buttons[prev]) if prev>=0 else b.get_path_to(top) if top else b.get_path_to(b)
		var tag:=clampi(floori((col+.5)*patches.size()/n),0,maxi(patches.size()-1,0))
		var next:Control=buttons[below] if below<buttons.size() else patches[tag] if patches else b
		b.focus_neighbor_bottom=b.get_path_to(next)
	for idx:int in patches.size():
		var patch:Control=patches[idx]
		var col:=floori((idx+.5)*count/patches.size())
		var slot:=7+floori((buttons.size()-8)/float(count))*count+col
		var last:=slot if slot<buttons.size() else slot-count
		patch.focus_neighbor_top=patch.get_path_to(buttons[last])
		patch.focus_neighbor_left=patch.get_path_to(patches[idx-1] if idx>0 else patch)
		patch.focus_neighbor_right=patch.get_path_to(patches[idx+1] if idx+1<patches.size() else description)
	if category_picker:category_picker.focus_neighbor_bottom=category_picker.get_path_to(buttons[0])
	_wire_actions()

func _queue_layout()->void:
	if not busy:
		busy=true
		_layout.call_deferred()

func _layout()->void:
	busy=false
	if not _current() or not is_instance_valid(left):return
	small=size.x<710 or size.y<260
	sheet.set_layout(small)
	var old_focus:=get_viewport().gui_get_focus_owner()
	var count:=7 if left.size.x>=258 else 4
	var dims:=Vector2i(count,44 if small else 52)
	var scroll_all:=left.size.y < (185 if count<7 else 151)
	var rewire:=false
	if category_picker:
		var filters:Control=category_picker.get_parent()
		var holder:Control=list if size.y<162 else left
		if holder!=filters.get_parent():
			filters.reparent(holder,false)
			holder.move_child(filters,0)
			rewire=true
	var low_tray:=selling and (size.y<180 or size.x<510)
	if station.vertical==low_tray:
		station.vertical=not low_tray
		station.reparent(self if low_tray else detail_action_box,false)
		stepper.size_flags_stretch_ratio=.75 if low_tray else 1.0
		detail_action_box.visible=action.visible and station.vertical
		rewire=true
	if strip:
		strip_name.visible=not small
		var parent:Control=list if scroll_all else left
		if strip.get_parent()!=parent:
			strip.reparent(parent,false)
			rewire=true
		for p:Control in patches:p.custom_minimum_size.y=38 if host.touch_hints else 34
	if belt_title:belt_title.visible=not small
	if inventory_label:inventory_label.visible=not small
	if belt:
		var parent:Control=list if scroll_all else left
		if belt.get_parent()!=parent:
			belt.reparent(parent,false)
			rewire=true
			parent.move_child(belt,0)
	for i:int in header_buttons.size():
		header_buttons[i].text="" if size.x<(420 if header_buttons.size()==1 else 540) else header_text[i]
	if slot_dimensions!=dims or rewire:
		slot_dimensions=dims
		tab_state=Vector3i(-1,-1,-1)
		for grid in [shortcut_grid,bag_grid]:
			if grid:
				grid.columns=count
				grid.add_theme_constant_override("h_separation",3 if small else 5)
				grid.add_theme_constant_override("v_separation",3 if small else 5)
		for button:Button in _buttons():button.custom_minimum_size.y=float(dims.y)
		_wire_focus()
		if old_focus and not old_focus.has_focus():Pages.focus(old_focus)
		bag_scroll.schedule()
	_hint()

func cycling()->bool:
	return Input.is_action_pressed("ui_focus_next") or Input.is_action_pressed("ui_focus_prev")

func _link_tabs(current:Control)->void:
	# Put the current pile at the beginning of the cycle. Its actions and
	# the header are reached without changing selection. Afterwards the
	# remaining containers follow in reading order. Tab never resets the
	# starting point halfway through a cycle.
	if not is_instance_valid(anchor) or not anchor.is_inside_tree():anchor=current
	var check:=Vector3i(anchor.get_instance_id(),_buttons().size(),detail_actions.size())
	if check==tab_state:return
	tab_state=check
	var order:Array[Control]=[anchor,description]
	order.append_array(detail_actions)
	order.append_array(header_buttons)
	var close:=Pages.closer(host)
	if close:order.push_back(close)
	if category_picker:
		for child:Control in category_picker.get_parent().get_children():order.push_back(child)
	for b:Control in _buttons():
		if b!=anchor:order.push_back(b)
	for b:Control in patches:
		if b!=anchor:order.push_back(b)
	for i:int in order.size():
		var b:=order[i]
		b.focus_previous=b.get_path_to(order[i-1])
		b.focus_next=b.get_path_to(order[(i+1)%order.size()])

func _start_shortcut(index:int)->void:
	if not _current() or index<TOOL_IDS.size() or index>=entries.size():return
	var target:=0
	for i:int in TOOL_IDS.size():
		if entries[i].is_empty():
			target=i
			break
	move_origin=index
	moving_focus=target
	_sync_moving()
	position_buttons[target].grab_focus()

func _refresh_equipped()->void:
	if not _has("active_item"):
		super()
		return
	if not equipped_label:return
	equipped_label.visible=active>=0
	if active>=0:equipped_label.text="Em uso · "+str(entries[active].name)
