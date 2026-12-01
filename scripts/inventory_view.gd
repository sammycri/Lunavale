class_name ValeInventoryView
extends VBoxContainer
## The visible slot order is the controller's order. Moving a pile, equipping or
## using it delegates to the same campaign callbacks as the toolbar and shops.
const UI := preload("res://scripts/ui_components.gd")
const TOOL_IDS := ["hoe","seed","watering","pickaxe","sword","rod","net"]
const CATEGORY_ORDER := ["seed","crop","food","material","fish","insect","forage","quest","relic","tool"]
const SLOT_SIZE := Vector2(40, 49)
const SLOT_GAP := 5
const LIST_COLUMNS := 6

var host: CanvasLayer
var data: Dictionary
var callbacks: Dictionary
var items: Array[Dictionary] = []
var category := "all"
var selected_id := ""
var sort_order := 0

var shortcut_grid: GridContainer
var bag_grid: GridContainer
var bag_scroll: ScrollContainer
var description: ScrollContainer
var details: VBoxContainer
var detail_action_box: VBoxContainer
var category_picker: OptionButton
var status_label: Label
var equipped_label: Label
var notice: Label
var item_buttons: Array[Button] = []
var position_buttons: Array[Button] = []
var detail_actions: Array[Control] = []
var amount: SpinBox
var sell_button: Button
var move_origin := -1

func configure(owner_ui: CanvasLayer, snapshot: Dictionary, actions: Dictionary, state: Dictionary) -> void:
	host = owner_ui
	data = snapshot.duplicate(true)
	callbacks = actions
	selected_id = str(data.get("selected_id", ""))
	if selected_id.is_empty():
		selected_id = str(state.get("selected_id", ""))
	category = str(state.get("category", "all"))
	sort_order = clampi(int(state.get("sort", 0)), 0, 2)
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 6)
	for raw: Dictionary in data.get("items", []):
		if int(raw.get("quantity", 0)) > 0:
			items.append(_metadata(raw))
	_build_header()
	var columns := UI.horizontal(self, 8)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var bag := UI.card(columns, Color("292420"), 7)
	bag.add_theme_constant_override("separation", 4)
	bag.get_parent().size_flags_stretch_ratio = 1.55
	var right := UI.card(columns, Color("222a25"), 8)
	right.get_parent().custom_minimum_size.x = 166
	right.get_parent().size_flags_stretch_ratio = 1.0
	_build_sidebar(right)
	_build_bag(bag)
	_focus_start.call_deferred()

func saved_state() -> Dictionary:
	return {"selected_id": selected_id, "category": category, "sort": sort_order}

func _build_header() -> void:
	var row := UI.horizontal(self, 7)
	if not bool(data.get("selling", false)):
		var title := UI.label("Organizar", 16, UI.GOLD)
		title.name = "OrganizeHeading"
		row.add_child(title)
	if data.has("positions"):
		status_label = UI.label("", 12, UI.MUTED, true)
		row.add_child(status_label)
	else:
		var spacer := Control.new()
		spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(spacer)
	if data.has("sale_vendor"):
		row.add_child(UI.action("Voltar ao balcão", func(): _call("close"), Vector2(0, 31)))
	if _has("pending_rewards") and int(data.get("pending_reward_count", 0)) > 0:
		var pending := UI.action("Recompensas", func(): _call("pending_rewards"), Vector2(0, 27))
		pending.name = "PendingRewards"
		row.add_child(pending)
	if _has("collection"):
		row.add_child(UI.action("Coleções", func(): _call("collection"), Vector2(0, 27)))
	notice = UI.label("", 13, UI.GOLD, true)
	notice.name = "InventoryNotice"
	notice.hide()
	add_child(notice)

func show_notice(message: String) -> void:
	if notice.text == message:
		return
	notice.text = message
	notice.visible = not message.is_empty()

func _build_bag(bag: VBoxContainer) -> void:
	if not bool(data.get("selling", false)) and (data.has("positions") or not data.get("tools", []).is_empty()):
		bag.add_child(UI.label("Atalhos", 13, UI.GOLD))
		shortcut_grid = _grid(bag, TOOL_IDS.size())
		if not data.has("positions"):
			_build_fixed_shortcuts()
	var controls := UI.horizontal(bag, 6)
	var heading := UI.label("Inventário", 13, UI.GOLD)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls.add_child(heading)
	if not data.has("positions") and not items.is_empty():
		_build_filters(controls)
	bag_scroll = UI.scroll(bag)
	bag_scroll.name = "BackpackScroll"
	bag_grid = _grid(bag_scroll, TOOL_IDS.size() if data.has("positions") else LIST_COLUMNS)
	if data.has("positions"):
		_fill_positions()
	else:
		_fill_items()

func _grid(parent: Control, columns: int) -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = columns
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", SLOT_GAP)
	grid.add_theme_constant_override("v_separation", SLOT_GAP)
	parent.add_child(grid)
	return grid

func _build_sidebar(parent: VBoxContainer) -> void:
	description = UI.scroll(parent)
	description.name = "ItemDescription"
	var stack := UI.vertical(description, 9)
	details = UI.vertical(stack, 4)
	if not data.get("equipment", []).is_empty() or not data.get("tools", []).is_empty():
		stack.add_child(HSeparator.new())
		_build_equipment(stack)
	if not data.get("skills", []).is_empty():
		stack.add_child(HSeparator.new())
		_build_skills(stack)
	detail_action_box = UI.vertical(parent, 4)

func _build_filters(row: HBoxContainer) -> void:
	category_picker = OptionButton.new()
	category_picker.name = "ItemCategory"
	category_picker.add_theme_font_size_override("font_size", 12)
	_category_option("all", "Todos", items.size())
	var available := {}
	for item: Dictionary in items:
		var id := str(item.get("category", "material"))
		var entry: Dictionary = available.get(id, {"title": str(item.get("category_name", "Materiais")), "count": 0})
		entry.count += 1
		available[id] = entry
	for id: String in CATEGORY_ORDER:
		if available.has(id):
			_category_option(id, available[id].title, available[id].count)
		if category == id and not available.has(id):
			category = "all"
	category_picker.item_selected.connect(func(index: int):
		category = str(category_picker.get_item_metadata(index))
		_fill_items())
	row.add_child(category_picker)
	var sort := OptionButton.new()
	sort.name = "SortItems"
	sort.add_theme_font_size_override("font_size", 12)
	for option: String in ["Nome", "Categoria", "Quantidade"]:
		sort.add_item(option)
	sort.select(sort_order)
	sort.tooltip_text = "Ordenar itens"
	sort.item_selected.connect(func(index: int):
		sort_order = index
		_fill_items())
	row.add_child(sort)

func _category_option(key: String, title: String, count: int) -> void:
	var index := category_picker.item_count
	category_picker.add_item("%s %d" % [title, count])
	category_picker.set_item_metadata(index, key)
	if category == key:
		category_picker.select(index)

func _build_fixed_shortcuts() -> void:
	var tools := {}
	for raw: Dictionary in data.get("tools", []):
		tools[int(raw.index)] = _metadata(raw)
	for index in range(TOOL_IDS.size()):
		var tool: Dictionary = tools.get(index, {})
		var button := _slot(shortcut_grid, tool, str(index + 1))
		button.name = "FixedShortcut_%d" % index
		button.disabled = tool.is_empty() or not _has("select_tool")
		button.pressed.connect(func(): _call("select_tool", [index]))

func _fill_positions() -> void:
	UI.clear(shortcut_grid)
	UI.clear(bag_grid)
	position_buttons.clear()
	var positions: Array = data.positions
	var selected := {}
	for index in range(positions.size()):
		var stack: Dictionary = _metadata(positions[index]) if not positions[index].is_empty() else {}
		var shortcut := index < TOOL_IDS.size()
		var button := _slot(shortcut_grid if shortcut else bag_grid, stack, str(index + 1) if shortcut else "")
		button.name = "Position_%d" % index
		button.set_meta("item_id", stack.get("id", ""))
		button.toggle_mode = true
		button.pressed.connect(_press_position.bind(index))
		button.focus_entered.connect(_inspect_position.bind(index))
		button.set_drag_forwarding(_drag_stack.bind(index), _can_drop_stack.bind(index), _drop_stack.bind(index))
		position_buttons.append(button)
		if not shortcut:
			UI.keep_focus_visible(bag_scroll, button)
		if not stack.is_empty() and (selected.is_empty() or stack.id == selected_id):
			selected = stack
	_show_item(selected)
	_sync_moving()

func _fill_items() -> void:
	UI.clear(bag_grid)
	item_buttons.clear()
	var visible_items: Array[Dictionary] = []
	for item: Dictionary in items:
		if category == "all" or str(item.get("category", "")) == category:
			visible_items.append(item)
	visible_items.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if sort_order == 2 and int(a.quantity) != int(b.quantity):
			return int(a.quantity) > int(b.quantity)
		if sort_order == 1 and str(a.get("category", "")) != str(b.get("category", "")):
			return str(a.get("category", "")) < str(b.get("category", ""))
		return str(a.get("name", a.id)).naturalnocasecmp_to(str(b.get("name", b.id))) < 0)
	var selected := {}
	for item: Dictionary in visible_items:
		var id: String = item.id
		var button := _slot(bag_grid, item)
		button.name = "Item_" + id
		button.set_meta("item_id", id)
		button.toggle_mode = true
		button.pressed.connect(_show_item.bind(item))
		button.focus_entered.connect(_show_item.bind(item))
		item_buttons.append(button)
		UI.keep_focus_visible(bag_scroll, button)
		if selected.is_empty() or id == selected_id:
			selected = item
	if visible_items.is_empty():
		bag_grid.add_child(UI.label("Sua mochila está vazia." if items.is_empty() else "Nenhum item nessa categoria.", 15, UI.MUTED, true))
	_show_item(selected)

func _slot(parent: GridContainer, item: Dictionary, number: String = "") -> Button:
	var button := UI.action("", Callable(), SLOT_SIZE)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.tooltip_text = "Posição vazia" if item.is_empty() else str(item.name)
	parent.add_child(button)
	if not number.is_empty():
		var key_label := UI.label(number, 11, UI.MUTED)
		key_label.position = Vector2(4, 2)
		button.add_child(key_label)
	if item.is_empty():
		return button
	var icon := UI.icon(item.get("icon"), 30)
	button.add_child(icon)
	icon.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_KEEP_SIZE)
	icon.offset_left = -15
	icon.offset_right = 15
	icon.offset_top = -19
	icon.offset_bottom = 11
	if icon.texture == null:
		var initials := UI.label(str(item.name).left(4), 11, UI.INK)
		initials.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.add_child(initials)
		initials.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		initials.offset_left = -20
		initials.offset_right = 20
		initials.offset_top = -7
	var count := int(item.get("quantity", 0))
	if count > 0:
		var label := UI.label("×%d" % count, 10, UI.INK)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		label.add_theme_color_override("font_shadow_color", Color("151815"))
		label.add_theme_constant_override("shadow_offset_x", 1)
		label.add_theme_constant_override("shadow_offset_y", 1)
		button.add_child(label)
		label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		label.offset_left = 2
		label.offset_right = -4
		label.offset_top = -15
	return button

func _focus_start() -> void:
	var buttons := position_buttons if data.has("positions") else item_buttons
	for button: Button in buttons:
		if not selected_id.is_empty() and button.get_meta("item_id", "") == selected_id:
			button.grab_focus()
			return
	if not buttons.is_empty():
		buttons[0].grab_focus()
	else:
		description.grab_focus()

func _metadata(raw: Dictionary) -> Dictionary:
	var item: Dictionary = host.item_metadata(str(raw.id), int(raw.get("tier", data.get("equipment_tier", 0))))
	item.merge(raw, true)
	return item

func _inspect_position(index: int) -> void:
	if move_origin >= 0:
		return
	var stack: Dictionary = data.positions[index]
	_show_item(_metadata(stack) if not stack.is_empty() else {})

func _press_position(index: int) -> void:
	if move_origin == index:
		move_origin = -1
	elif move_origin >= 0:
		_move_stack(move_origin, index)
		return
	elif not data.positions[index].is_empty():
		_inspect_position(index)
		move_origin = index
	_sync_moving()

func _sync_moving() -> void:
	for index in range(position_buttons.size()):
		position_buttons[index].set_pressed_no_signal(index == move_origin)
	status_label.text = "Mover %s · escolha o destino" % str(_metadata(data.positions[move_origin]).name) \
		if move_origin >= 0 else "Arraste ou escolha origem e destino."

func _drag_stack(_point: Vector2, source: int) -> Variant:
	var stack: Dictionary = data.positions[source]
	if stack.is_empty():
		return null
	var preview := UI.icon(_metadata(stack).get("icon"), 38)
	preview.size = Vector2(38, 38)
	position_buttons[source].set_drag_preview(preview)
	move_origin = -1
	_sync_moving()
	return {"inventory": get_instance_id(), "source": source}

func _can_drop_stack(_point: Vector2, payload: Variant, destination: int) -> bool:
	return _has("move_stack") and payload is Dictionary and payload.get("inventory") == get_instance_id() \
		and payload.get("source") != destination

func _drop_stack(point: Vector2, payload: Variant, destination: int) -> void:
	if _can_drop_stack(point, payload, destination):
		_move_stack.call_deferred(payload.source, destination)

func _move_stack(source: int, destination: int) -> void:
	if not _has("move_stack"):
		move_origin = -1
		_sync_moving()
		return
	var scroll_top := bag_scroll.scroll_vertical
	data.positions = callbacks.move_stack.call(source, destination)
	move_origin = -1
	_fill_positions()
	_refresh_equipped()
	bag_scroll.set_deferred("scroll_vertical", scroll_top)
	if destination < position_buttons.size():
		position_buttons[destination].call_deferred("grab_focus")

func select_item(id: String) -> void:
	for item: Dictionary in items:
		if str(item.id) == id:
			_show_item(item)
			return
	_show_item({})

func _show_item(item: Dictionary) -> void:
	selected_id = str(item.get("id", ""))
	for button: Button in item_buttons:
		button.set_pressed_no_signal(str(button.get_meta("item_id")) == selected_id)
	UI.clear(details)
	UI.clear(detail_action_box)
	detail_actions.clear()
	amount = null
	sell_button = null
	description.scroll_vertical = 0
	if item.is_empty():
		details.add_child(UI.label("Selecione um item", 15, UI.MUTED, true))
	else:
		_build_item_details(item)
	_wire_focus()

func _build_item_details(item: Dictionary) -> void:
	var id: String = item.id
	var heading := UI.horizontal(details, 7)
	heading.add_child(UI.icon(item.get("icon"), 34))
	var text := UI.vertical(heading, 2)
	text.add_child(UI.label(str(item.name), 16, UI.GOLD, true))
	var count := int(item.get("quantity", 0))
	var category_name := str(item.get("category_name", "Item"))
	text.add_child(UI.label("%s  ·  ×%d" % [category_name, count] if count > 0 else category_name, 12, UI.MUTED, true))
	var information := str(item.get("description", ""))
	if not information.is_empty():
		details.add_child(UI.label(information, 13, UI.INK, true))
	var usage := str(item.get("usage", ""))
	if not usage.is_empty():
		details.add_child(UI.label(usage, 12, UI.MUTED, true))
	var price := int(item.get("price", 0))
	var sellable := bool(item.get("sellable", price > 0))
	if bool(item.get("consumable", false)) and _has("eat"):
		_add_detail_action("Consumir 1", func(): _call("eat", [id]))
	var slot := int(item.get("tool_slot", -1))
	if str(item.get("category", "")) == "seed" and _has("select_seed"):
		_add_detail_action("Selecionar para plantar", func(): _call("select_seed", [id]))
	elif slot >= 0 and _has("select_tool"):
		_add_detail_action("Equipar ferramenta" if data.has("positions") else "Selecionar na barra", func(): _call("select_tool", [slot]))
	if bool(data.get("selling", false)):
		if sellable and _has("sell"):
			_build_sale(id, count, price)
		elif not sellable:
			details.add_child(UI.label("Este item não pode ser vendido.", 12, UI.MUTED, true))

func _build_sale(id: String, count: int, price: int) -> void:
	var row := UI.horizontal(detail_action_box, 5)
	row.add_child(UI.label("Quantidade", 12, UI.MUTED))
	amount = SpinBox.new()
	amount.name = "SellAmount"
	amount.min_value = 1
	amount.max_value = maxi(1, count)
	amount.value = 1
	amount.step = 1
	amount.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(amount)
	detail_actions.append(amount.get_line_edit())
	sell_button = _add_detail_action("Vender 1 · %d ouros" % price, func():
		if amount.get_line_edit().has_focus():
			amount.apply()
		_call("sell", [id, clampi(int(amount.value), 1, count)]))
	sell_button.name = "SellSelected"
	amount.value_changed.connect(func(number: float): sell_button.text = "Vender %d · %d ouros" % [int(number), int(number) * price])

func _add_detail_action(title: String, callback: Callable) -> Button:
	var button := UI.action(title, callback, Vector2(0, 31))
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_action_box.add_child(button)
	detail_actions.append(button)
	return button

func _build_equipment(parent: VBoxContainer) -> void:
	parent.add_child(UI.label("Equipamentos", 14, UI.GOLD))
	equipped_label = UI.label("", 13, UI.INK, true)
	parent.add_child(equipped_label)
	_refresh_equipped()
	for entry: Dictionary in data.get("equipment", []):
		var row := UI.horizontal(parent, 6)
		if entry.get("icon") != null:
			row.add_child(UI.icon(entry.icon, 23))
		var line := UI.label("%s · %s" % [str(entry.name), str(entry.value)], 12, UI.INK, true)
		line.tooltip_text = str(entry.get("description", ""))
		row.add_child(line)

func _refresh_equipped() -> void:
	if equipped_label == null:
		return
	var index := int(callbacks.active_tool.call()) if _has("active_tool") else int(data.get("selected_tool", -1))
	for raw: Dictionary in data.get("tools", []):
		if int(raw.index) == index:
			equipped_label.text = "Em uso · " + str(_metadata(raw).name)
			equipped_label.show()
			return
	equipped_label.hide()

func _build_skills(parent: VBoxContainer) -> void:
	parent.add_child(UI.label("Habilidades", 14, UI.GOLD))
	for skill: Dictionary in data.get("skills", []):
		var level := int(skill.get("level", 0))
		parent.add_child(UI.label("%s · Nível %d" % [str(skill.get("name", "Habilidade")), level], 13, UI.INK, true))
		var bonus := str(skill.get("description", ""))
		if not bonus.is_empty():
			parent.add_child(UI.label(bonus, 12, UI.MUTED, true))
		var next := int(skill.get("next_xp", 0))
		if next > 0 or level >= 10:
			var progress := ProgressBar.new()
			progress.custom_minimum_size.y = 6
			progress.show_percentage = false
			progress.max_value = float(next if next > 0 else 100)
			progress.value = float(skill.get("xp", 0) if next > 0 else 100)
			parent.add_child(progress)
			parent.add_child(UI.label("%d / %d experiência" % [int(skill.get("xp", 0)), next]
				if next > 0 else "Nível máximo alcançado", 11, UI.MUTED, true))

func _wire_focus() -> void:
	var organized := data.has("positions")
	var buttons := position_buttons if organized else item_buttons
	var count := TOOL_IDS.size() if organized else LIST_COLUMNS
	var return_target: Control = buttons[0] if not buttons.is_empty() else null
	for index in range(buttons.size()):
		var button: Button = buttons[index]
		var column := index % count
		var left: Control = buttons[index-1] if column > 0 else button
		var sidebar: Control = description if detail_actions.is_empty() else detail_actions[0]
		var right: Control = buttons[index+1] if column < count - 1 and index + 1 < buttons.size() else sidebar
		var up: Control = buttons[index-count] if index >= count else (category_picker if category_picker != null else button)
		var down: Control = buttons[index+count] if index + count < buttons.size() else button
		button.focus_neighbor_left = button.get_path_to(left)
		button.focus_neighbor_right = button.get_path_to(right)
		button.focus_neighbor_top = button.get_path_to(up)
		button.focus_neighbor_bottom = button.get_path_to(down)
		if not selected_id.is_empty():
			if button.get_meta("item_id", "") == selected_id:
				return_target = button
	if return_target != null:
		if category_picker != null:
			category_picker.focus_neighbor_bottom = category_picker.get_path_to(buttons[0])
		description.focus_neighbor_left = description.get_path_to(return_target)
		for action: Control in detail_actions:
			action.focus_neighbor_left = action.get_path_to(return_target)
	if not detail_actions.is_empty():
		description.focus_neighbor_bottom = description.get_path_to(detail_actions[0])
		detail_actions[0].focus_neighbor_top = detail_actions[0].get_path_to(description)
	else:
		description.focus_neighbor_bottom = NodePath()

func _has(key: String) -> bool:
	return callbacks.has(key) and (callbacks[key] as Callable).is_valid()

func _call(key: String, arguments: Array = []) -> void:
	if _has(key):
		callbacks[key].callv(arguments)
