class_name ValeInventoryView
extends VBoxContainer
## Presentation only. A snapshot describes owned items; every mutation is delegated
## to the controller. The view never invents capacity, equipment or item effects.
const UI := preload("res://scripts/ui_components.gd")
const TOOL_IDS := ["hoe","seed","watering","pickaxe","sword","rod","net"]
const CATEGORY_ORDER := ["seed","crop","food","material","fish","insect","forage","quest","relic","tool"]

var host: CanvasLayer
var data: Dictionary
var callbacks: Dictionary
var items: Array[Dictionary] = []
var category: String = "all"
var selected_id: String = ""
var current_tab: String = "items"
var sort_order: int = 0
var tabs: HBoxContainer
var content: VBoxContainer
var grid: GridContainer
var grid_scroll: ScrollContainer
var details: VBoxContainer
var detail_action_box: VBoxContainer
var item_buttons: Array[Button] = []
var category_buttons: Array[Button] = []
var detail_actions: Array[Control] = []
var amount: SpinBox
var sell_button: Button
var selected_label: Label

func configure(owner_ui: CanvasLayer, snapshot: Dictionary, actions: Dictionary, state: Dictionary) -> void:
	host = owner_ui
	data = snapshot.duplicate(true)
	callbacks = actions
	selected_id = str(data.get("selected_id",""))
	if selected_id.is_empty(): selected_id=str(state.get("selected_id",""))
	category = str(state.get("category","all"))
	current_tab = str(state.get("tab","items"))
	sort_order = int(state.get("sort",0))
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation",10)
	for raw: Dictionary in data.get("items",[]):
		if int(raw.get("quantity",0)) <= 0: continue
		var item: Dictionary = host.item_metadata(str(raw.id),int(data.get("equipment_tier",0)))
		item.merge(raw,true)
		items.append(item)
	tabs = UI.horizontal(self,6)
	for entry: Array in [["items","Mochila"],["equipment","Equipamentos"],["skills","Habilidades"]]:
		var tab_id: String = entry[0]
		var tab := UI.action(entry[1],func(): show_tab(tab_id),Vector2(134,34))
		tab.name = "Tab_"+tab_id
		tab.toggle_mode = true
		tabs.add_child(tab)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tabs.add_child(spacer)
	if _has("collection"):
		tabs.add_child(UI.action("Coleções",func(): _call("collection"),Vector2(104,34)))
	if int(data.get("pending_reward_count",0))>0 and _has("pending_rewards"):
		var pending_row := UI.horizontal(self,8)
		var pending_label := UI.label("Há recompensas guardadas aguardando espaço.",12,UI.GOLD)
		pending_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		pending_row.add_child(pending_label)
		var pending_button := UI.action("Ver recompensas",func(): _call("pending_rewards"),Vector2(150,34))
		pending_button.name="PendingRewards"
		pending_row.add_child(pending_button)
	content = UI.vertical(self)
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	show_tab(current_tab,false)

func saved_state() -> Dictionary:
	return {"selected_id":selected_id,"category":category,"tab":current_tab,"sort":sort_order}

func show_tab(tab_id: String, focus: bool = true) -> void:
	current_tab = tab_id
	UI.clear(content)
	for index: int in range(3):
		(tabs.get_child(index) as Button).set_pressed_no_signal(["items","equipment","skills"][index]==tab_id)
	match tab_id:
		"equipment": _build_equipment()
		"skills": _build_skills()
		_: _build_items()
	if focus:
		var tab: Button = tabs.get_node("Tab_"+tab_id)
		tab.call_deferred("grab_focus")

func _build_items() -> void:
	var columns := UI.horizontal(content,12)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var categories := VBoxContainer.new()
	categories.custom_minimum_size.x = 126
	columns.add_child(categories)
	categories.add_child(UI.label("CATEGORIAS",11,UI.MUTED))
	var categories_scroll := UI.scroll(categories)
	var categories_list := UI.vertical(categories_scroll,3)
	category_buttons.clear()
	var available: Dictionary = {}
	for item: Dictionary in items: available[str(item.get("category","material"))] = str(item.get("category_name","Materiais"))
	if category!="all" and not available.has(category): category="all"
	_add_category(categories_list,"all","Todos",items.size())
	for category_id: String in CATEGORY_ORDER:
		if not available.has(category_id): continue
		var count := 0
		for item: Dictionary in items:
			if str(item.get("category","material"))==category_id: count+=1
		_add_category(categories_list,category_id,str(available[category_id]),count)
	var center := UI.vertical(columns,7)
	center.custom_minimum_size.x = 360
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sort_row := UI.horizontal(center,6)
	selected_label = UI.label("",12,UI.MUTED)
	selected_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sort_row.add_child(selected_label)
	var sort := OptionButton.new()
	sort.name = "SortItems"
	sort.add_theme_font_size_override("font_size",12)
	for option: String in ["Nome","Categoria","Quantidade"]: sort.add_item(option)
	sort.select(clampi(sort_order,0,2))
	sort.tooltip_text = "Ordenar a lista de itens"
	sort.item_selected.connect(func(index: int): sort_order=index; _fill_grid())
	sort_row.add_child(sort)
	grid_scroll = UI.scroll(center)
	grid = GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation",6)
	grid.add_theme_constant_override("v_separation",6)
	grid_scroll.add_child(grid)
	var detail_panel := PanelContainer.new()
	detail_panel.custom_minimum_size.x = 268
	detail_panel.add_theme_stylebox_override("panel",UI.box(Color("192d29"),Color("526b55"),12))
	columns.add_child(detail_panel)
	var detail_stack := UI.vertical(detail_panel,8)
	var detail_scroll := UI.scroll(detail_stack)
	detail_scroll.name="ItemDescription"
	details = UI.vertical(detail_scroll,8)
	detail_action_box=UI.vertical(detail_stack,5)
	_fill_grid()

func _add_category(parent: VBoxContainer, key: String, title: String, count: int) -> void:
	var button := UI.action("%s  %d"%[title,count],func():
		category=key
		for entry: Button in category_buttons: entry.set_pressed_no_signal(entry.get_meta("category")==key)
		_fill_grid(),Vector2(118,26))
	button.add_theme_font_size_override("font_size",12)
	for state: String in ["normal","pressed","hover","focus"]:
		var style: StyleBox=host.theme_data.get_stylebox(state,"Button").duplicate()
		style.content_margin_top=3
		style.content_margin_bottom=3
		button.add_theme_stylebox_override(state,style)
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.toggle_mode = true
	button.set_pressed_no_signal(category==key)
	button.set_meta("category",key)
	parent.add_child(button)
	category_buttons.append(button)

func _fill_grid() -> void:
	UI.clear(grid)
	item_buttons.clear()
	var visible_items: Array[Dictionary] = []
	for item: Dictionary in items:
		if category=="all" or str(item.get("category","material"))==category: visible_items.append(item)
	visible_items.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
		if sort_order==2 and int(a.quantity)!=int(b.quantity): return int(a.quantity)>int(b.quantity)
		if sort_order==1 and str(a.get("category",""))!=str(b.get("category","")): return str(a.get("category",""))<str(b.get("category",""))
		return str(a.get("name",a.id)).naturalnocasecmp_to(str(b.get("name",b.id)))<0)
	selected_label.text = "%d tipos de item"%visible_items.size()
	var found := false
	for item: Dictionary in visible_items:
		if str(item.id)==selected_id: found=true
	if not found: selected_id = "" if visible_items.is_empty() else str(visible_items[0].id)
	for item: Dictionary in visible_items:
		var id: String = item.id
		var button := UI.action("",func(): select_item(id),Vector2(66,64))
		button.name = "Item_"+id
		button.set_meta("item_id",id)
		button.toggle_mode = true
		button.set_pressed_no_signal(id==selected_id)
		button.tooltip_text = "%s × %d"%[item.get("name",id),int(item.quantity)]
		grid.add_child(button)
		var icon := UI.icon(item.get("icon",null),40)
		icon.position = Vector2(13,5)
		icon.size = Vector2(40,40)
		button.add_child(icon)
		if icon.texture==null:
			var fallback := UI.label(str(item.get("name",id)).left(3),13,UI.GOLD)
			fallback.position=Vector2(17,18)
			button.add_child(fallback)
		var quantity := UI.label("×%d"%int(item.quantity),12,UI.INK)
		quantity.position=Vector2(7,45)
		quantity.size=Vector2(52,16)
		quantity.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
		button.add_child(quantity)
		button.focus_entered.connect(func(): select_item(id))
		item_buttons.append(button)
	if visible_items.is_empty():
		var empty := UI.label("Sua mochila está vazia.\nExplore os caminhos para coletar materiais.",15,UI.MUTED,true)
		empty.custom_minimum_size=Vector2(330,120)
		grid.add_child(empty)
	select_item(selected_id)
	_wire_grid_focus()
	if not item_buttons.is_empty(): tabs.get_child(0).focus_neighbor_bottom=tabs.get_child(0).get_path_to(item_buttons[0])

func select_item(id: String) -> void:
	selected_id = id
	for button: Button in item_buttons: button.set_pressed_no_signal(str(button.get_meta("item_id"))==id)
	UI.clear(details)
	UI.clear(detail_action_box)
	detail_actions.clear()
	amount=null
	sell_button=null
	var item: Dictionary = {}
	for entry: Dictionary in items:
		if str(entry.id)==id: item=entry; break
	if item.is_empty():
		details.add_child(UI.label("SEU INVENTÁRIO",11,UI.GOLD))
		details.add_child(UI.label("Tudo o que você encontra fica guardado aqui.",16,UI.INK,true))
		details.add_child(UI.label("Selecione um item para ver seu uso e as ações disponíveis.",14,UI.MUTED,true))
		return
	var heading := UI.horizontal(details,10)
	heading.add_child(UI.icon(item.get("icon",null),44))
	var title := UI.vertical(heading,2)
	title.add_child(UI.label(str(item.get("name",id)),19,UI.GOLD,true))
	title.add_child(UI.label(str(item.get("category_name","Item")),12,UI.MUTED))
	details.add_child(UI.label("Na mochila  ×%d"%int(item.quantity),13,UI.INK))
	details.add_child(HSeparator.new())
	details.add_child(UI.label(str(item.get("description","")),14,UI.INK,true))
	var usage: String = str(item.get("usage",""))
	if not usage.is_empty(): details.add_child(UI.label(usage,13,UI.MUTED,true))
	var value: int = int(item.get("price",0))
	if bool(item.get("sellable",value>0)): details.add_child(UI.label("Venda  %d ouros por unidade"%value,12,UI.GOLD))
	else: details.add_child(UI.label("Este item não pode ser vendido.",12,UI.MUTED,true))
	if bool(item.get("consumable",false)) and _has("eat"):
		_add_detail_action("Consumir 1",func(): _call("eat",[id]))
	var slot: int = int(item.get("tool_slot",-1))
	if str(item.get("category",""))=="seed" and _has("select_seed"):
		_add_detail_action("Selecionar para plantar",func(): _call("select_seed",[id]))
	elif slot>=0 and _has("select_tool"):
		_add_detail_action("Selecionar na barra",func(): _call("select_tool",[slot]))
	if bool(data.get("selling",false)) and bool(item.get("sellable",value>0)) and _has("sell"):
		var sale_row := UI.horizontal(detail_action_box,6)
		sale_row.add_child(UI.label("Quantidade",12,UI.MUTED))
		amount=SpinBox.new()
		amount.name="SellAmount"
		amount.min_value=1
		amount.max_value=int(item.quantity)
		amount.value=1
		amount.step=1
		amount.allow_greater=false
		amount.allow_lesser=false
		amount.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		sale_row.add_child(amount)
		detail_actions.append(amount.get_line_edit())
		sell_button=_add_detail_action("Vender 1 · %d ouros"%value,func():
			if amount.get_line_edit().has_focus(): amount.apply()
			_call("sell",[id,clampi(int(amount.value),1,int(item.quantity))]))
		sell_button.name="SellSelected"
		amount.value_changed.connect(func(number: float): sell_button.text="Vender %d · %d ouros"%[int(number),int(number)*value])
	elif bool(item.get("sellable",value>0)):
		details.add_child(UI.label("Venda com Nilo ou na caixa de envio da fazenda.",12,UI.MUTED,true))
	_wire_grid_focus()

func _add_detail_action(title: String, callback: Callable) -> Button:
	var node := UI.action(title,callback,Vector2(0,34))
	node.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	detail_action_box.add_child(node)
	detail_actions.append(node)
	return node

func _wire_grid_focus() -> void:
	for index: int in range(item_buttons.size()):
		var button: Button=item_buttons[index]
		var col: int=index%5
		var row: int=index/5
		button.focus_neighbor_left=button.get_path_to(item_buttons[index-1]) if col>0 else button.get_path_to(category_buttons[0])
		if col<4 and index+1<item_buttons.size(): button.focus_neighbor_right=button.get_path_to(item_buttons[index+1])
		elif not detail_actions.is_empty(): button.focus_neighbor_right=button.get_path_to(detail_actions[0])
		else: button.focus_neighbor_right=button.get_path()
		button.focus_neighbor_top=button.get_path_to(item_buttons[index-5]) if row>0 else button.get_path_to(tabs.get_child(0))
		button.focus_neighbor_bottom=button.get_path_to(item_buttons[index+5]) if index+5<item_buttons.size() else button.get_path()
	for category_button: Button in category_buttons:
		if not item_buttons.is_empty(): category_button.focus_neighbor_right=category_button.get_path_to(item_buttons[0])
	for action: Control in detail_actions:
		for button: Button in item_buttons:
			if str(button.get_meta("item_id"))==selected_id: action.focus_neighbor_left=action.get_path_to(button)

func _build_equipment() -> void:
	var scroll := UI.scroll(content)
	tabs.get_child(1).focus_neighbor_bottom=tabs.get_child(1).get_path_to(scroll)
	scroll.focus_neighbor_top=scroll.get_path_to(tabs.get_child(1))
	var stack := UI.vertical(scroll,12)
	stack.add_child(UI.label("FERRAMENTAS DE CAMPO",11,UI.GOLD))
	var tools := GridContainer.new()
	tools.columns=4
	tools.add_theme_constant_override("h_separation",8)
	tools.add_theme_constant_override("v_separation",8)
	stack.add_child(tools)
	var entries: Array = data.get("tools",[])
	if entries.is_empty():
		for i: int in range(TOOL_IDS.size()):
			var info: Dictionary=host.item_metadata(TOOL_IDS[i],int(data.get("equipment_tier",0)))
			info["index"]=i
			entries.append(info)
	for raw_tool: Dictionary in entries:
		var tool: Dictionary=host.item_metadata(str(raw_tool.get("id","")),int(raw_tool.get("tier",data.get("equipment_tier",0))))
		tool.merge(raw_tool,true)
		var index: int=int(tool.get("index",TOOL_IDS.find(str(tool.get("id","")))))
		var card := PanelContainer.new()
		card.custom_minimum_size=Vector2(201,66)
		card.add_theme_stylebox_override("panel",UI.box(Color("203c32") if index==int(data.get("selected_tool",-1)) else Color("192e2b"),Color("789367") if index==int(data.get("selected_tool",-1)) else Color("405d4e"),8))
		tools.add_child(card)
		var row := UI.horizontal(card,8)
		row.add_child(UI.icon(tool.get("icon",null),40))
		var text := UI.vertical(row,4)
		text.add_child(UI.label(str(tool.get("name",tool.get("id","Ferramenta"))),13,UI.INK,true))
		var select := UI.action("Em uso" if index==int(data.get("selected_tool",-1)) else "Selecionar",func(): _call("select_tool",[index]),Vector2(0,26))
		select.add_theme_font_size_override("font_size",12)
		select.disabled=index<0 or not _has("select_tool")
		text.add_child(select)
		if scroll.focus_neighbor_bottom.is_empty(): scroll.focus_neighbor_bottom=scroll.get_path_to(select)
	stack.add_child(UI.label("MELHORIAS ATUAIS",11,UI.GOLD))
	var improvements := GridContainer.new()
	improvements.columns=3
	improvements.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	improvements.add_theme_constant_override("h_separation",8)
	improvements.add_theme_constant_override("v_separation",8)
	stack.add_child(improvements)
	for equipment: Dictionary in data.get("equipment",[]):
		var card := UI.card(improvements,Color("192e2b"),9)
		card.get_parent().custom_minimum_size.x=272
		var row := UI.horizontal(card,8)
		if equipment.get("icon",null)!=null: row.add_child(UI.icon(equipment.icon,30))
		var text := UI.vertical(row,3)
		text.add_child(UI.label(str(equipment.get("name","")),14,UI.INK))
		text.add_child(UI.label(str(equipment.get("value","")),12,UI.GOLD,true))
		card.add_child(UI.label(str(equipment.get("description","")),12,UI.MUTED,true))
	if data.get("equipment",[]).is_empty(): stack.add_child(UI.label("Melhore suas ferramentas com Bento, na vila.",14,UI.MUTED,true))

func _build_skills() -> void:
	var scroll := UI.scroll(content)
	tabs.get_child(2).focus_neighbor_bottom=tabs.get_child(2).get_path_to(scroll)
	scroll.focus_neighbor_top=scroll.get_path_to(tabs.get_child(2))
	scroll.focus_neighbor_bottom=scroll.get_path_to(tabs.get_child(2))
	var stack := UI.vertical(scroll,8)
	var skills: Array=data.get("skills",[])
	if skills.is_empty():
		stack.add_child(UI.label("Suas habilidades crescem ao explorar, cultivar e cuidar da vila.",16,UI.MUTED,true))
	var skill_grid := GridContainer.new()
	skill_grid.columns=2
	skill_grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	skill_grid.add_theme_constant_override("h_separation",10)
	skill_grid.add_theme_constant_override("v_separation",10)
	stack.add_child(skill_grid)
	for skill: Dictionary in skills:
		var card := UI.card(skill_grid,Color("192e2b"),10)
		card.get_parent().custom_minimum_size.x=417
		var row := UI.horizontal(card)
		var title := UI.label(str(skill.get("name","Habilidade")),16,UI.INK)
		title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		row.add_child(title)
		row.add_child(UI.label("Nível %d"%int(skill.get("level",0)),14,UI.GOLD))
		if not str(skill.get("description","")).is_empty(): card.add_child(UI.label(str(skill.description),13,UI.MUTED,true))
		if skill.has("xp") and skill.has("next_xp") and int(skill.next_xp)>0:
			var progress := ProgressBar.new()
			progress.custom_minimum_size.y=7
			progress.show_percentage=false
			progress.max_value=maxf(1,float(skill.next_xp))
			progress.value=float(skill.xp)
			card.add_child(progress)
			card.add_child(UI.label("%d / %d experiência"%[int(skill.xp),int(skill.next_xp)],11,UI.MUTED))
		elif int(skill.get("level",0))>=10:
			var progress := ProgressBar.new()
			progress.custom_minimum_size.y=7
			progress.show_percentage=false
			progress.value=100
			card.add_child(progress)
			card.add_child(UI.label("Nível máximo alcançado",11,UI.GOLD))

func _has(key: String) -> bool:
	return callbacks.has(key) and (callbacks[key] as Callable).is_valid()

func _call(key: String, arguments: Array = []) -> void:
	if _has(key): callbacks[key].callv(arguments)
