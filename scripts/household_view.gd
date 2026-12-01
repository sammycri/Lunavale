class_name HouseholdView
extends RefCounted
## Snapshot-driven household screens. Simulation changes only through callbacks.
const W = preload("res://scripts/ui_components.gd")
var host: CanvasLayer
var snapshot: Dictionary
var actions: Dictionary
var selected: String = ""
var deposit := true
var detail: VBoxContainer
var count_picker: SpinBox
var action_button: Button
var list_buttons: Array[Button] = []

func show_kitchen(ui: CanvasLayer, data: Dictionary, callbacks: Dictionary) -> void:
	host=ui
	snapshot=data
	actions=callbacks
	selected=str(data.get("selected_id","stew"))
	ui._open_shell(data.get("title", "Cozinha"),
		data.get("description", "Receitas da casa · escolha os ingredientes e prepare sua refeição."),
		Vector2(890,500))
	ui.screen_id="kitchen"
	ui.screen_back=callbacks.get("close",Callable(ui,"close"))
	var columns := W.horizontal(ui.screen_content,16)
	columns.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var left := W.vertical(columns,8)
	left.custom_minimum_size.x=330
	left.add_child(W.label("CADERNO DE RECEITAS",12,W.GOLD))
	var scroll := W.scroll(left)
	var recipes := W.vertical(scroll,8)
	for entry: Dictionary in data.recipes:
		var id: String=entry.id
		var recipe_button := W.action(str(entry.name),func(): select_recipe(id),Vector2(316,58))
		recipe_button.name="Recipe_"+id
		recipe_button.icon=host.item_metadata(entry.output_item).get("icon",null)
		recipe_button.expand_icon=true
		recipe_button.add_theme_constant_override("icon_max_width",36)
		recipe_button.alignment=HORIZONTAL_ALIGNMENT_LEFT
		recipe_button.toggle_mode=true
		list_buttons.append(recipe_button)
		recipes.add_child(recipe_button)
	detail=W.vertical(W.card(columns,Color("192e2b"),14),9)
	detail.size_flags_vertical=Control.SIZE_EXPAND_FILL
	select_recipe(selected)
	for button: Button in list_buttons:
		if button.name=="Recipe_"+selected: button.call_deferred("grab_focus"); break

func select_recipe(id: String) -> void:
	selected=id
	W.clear(detail)
	var recipe: Dictionary={}
	for entry: Dictionary in snapshot.recipes:
		if entry.id==id: recipe=entry; break
	if recipe.is_empty(): return
	for button: Button in list_buttons: button.set_pressed_no_signal(button.name=="Recipe_"+id)
	var reading := W.vertical(W.scroll(detail),7)
	var heading := W.horizontal(reading,12)
	heading.add_child(W.icon(host.item_metadata(recipe.output_item).get("icon",null),44))
	heading.add_child(W.label(str(recipe.name),22,W.GOLD,true))
	reading.add_child(W.label(str(recipe.effect),13,W.GREEN,true))
	reading.add_child(W.label("INGREDIENTES · DISPONÍVEIS / NECESSÁRIOS",11,W.MUTED))
	var available: int=int(recipe.available)
	var quantities := W.vertical(reading,5)
	var labels: Array[Label]=[]
	for ingredient: Dictionary in recipe.ingredients:
		var row := W.horizontal(quantities,8)
		row.add_child(W.icon(host.item_metadata(ingredient.id).get("icon",null),26))
		var text := W.label("",13,W.INK)
		labels.append(text)
		row.add_child(text)
	var row := W.horizontal(detail,10)
	row.add_child(W.label("Porções",14,W.INK))
	count_picker=SpinBox.new()
	count_picker.name="RecipeAmount"
	count_picker.min_value=1
	count_picker.max_value=maxi(1,mini(99,available))
	count_picker.value=1
	count_picker.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	row.add_child(count_picker)
	action_button=W.action("Cozinhar "+str(recipe.name),func():
		count_picker.apply()
		actions.craft.call(id,int(count_picker.value)),Vector2(0,40))
	action_button.name="CookSelected"
	action_button.disabled=available<1
	detail.add_child(action_button)
	var update := func(value: float):
		for index: int in range(recipe.ingredients.size()):
			var ingredient: Dictionary=recipe.ingredients[index]
			var needed: int=int(ingredient.amount)*int(value)
			labels[index].text="%s  %d / %d"%[ingredient.name,int(ingredient.owned),needed]
			labels[index].add_theme_color_override("font_color",W.INK if int(ingredient.owned)>=needed else Color("d69984"))
	count_picker.value_changed.connect(update)
	update.call(1)
	if available<1: detail.add_child(W.label("Reúna os ingredientes indicados para preparar esta receita.",12,W.MUTED,true))

func show_storage(ui: CanvasLayer, data: Dictionary, callbacks: Dictionary) -> void:
	host=ui
	snapshot=data
	actions=callbacks
	selected=str(data.get("selected_id",""))
	deposit=bool(data.get("deposit",true))
	ui._open_shell("Baú · "+str(data.house_name),"Os itens ficam guardados nesta casa, inclusive depois de salvar e sair.",Vector2(900,500))
	ui.screen_id="storage"
	ui.screen_back=callbacks.get("close",Callable(ui,"close"))
	var columns := W.horizontal(ui.screen_content,14)
	columns.size_flags_vertical=Control.SIZE_EXPAND_FILL
	for from_bag: bool in [true,false]:
		var pane := W.card(columns,Color("192e2b"),10)
		pane.add_child(W.label("SUA MOCHILA" if from_bag else "NESTE BAÚ",12,W.GOLD))
		var scroll := W.scroll(pane)
		var grid := GridContainer.new()
		grid.columns=5
		grid.add_theme_constant_override("h_separation",5)
		grid.add_theme_constant_override("v_separation",5)
		scroll.add_child(grid)
		var entries: Array=data.inventory if from_bag else data.stored
		for entry: Dictionary in entries:
			var id: String=entry.id
			var button := W.action("",func(): select_stored(id,from_bag),Vector2(68,65))
			button.name=("Deposit_" if from_bag else "Withdraw_")+id
			button.tooltip_text=str(host.item_metadata(id).name)
			button.toggle_mode=true
			list_buttons.append(button)
			grid.add_child(button)
			var icon := W.icon(host.item_metadata(id).get("icon",null),34)
			icon.position=Vector2(17,4)
			button.add_child(icon)
			var count := W.label("×%d"%int(entry.quantity),11,W.INK)
			count.position=Vector2(5,43)
			button.add_child(count)
		if entries.is_empty(): pane.add_child(W.label("Ainda não há itens aqui.",13,W.MUTED))
	detail=W.vertical(ui.screen_content,5)
	select_stored(selected,deposit)
	var focus: Button=list_buttons[0] if not list_buttons.is_empty() else null
	for button: Button in list_buttons:
		if button.name==("Deposit_" if deposit else "Withdraw_")+selected: focus=button; break
	if focus!=null: focus.call_deferred("grab_focus")

func select_stored(id: String, from_bag: bool) -> void:
	selected=id
	deposit=from_bag
	W.clear(detail)
	var entries: Array=snapshot.inventory if from_bag else snapshot.stored
	var entry: Dictionary={}
	for item: Dictionary in entries:
		if item.id==id: entry=item; break
	for button: Button in list_buttons: button.set_pressed_no_signal(button.name==("Deposit_" if from_bag else "Withdraw_")+id)
	if entry.is_empty():
		detail.add_child(W.label("Selecione um item na mochila para guardar, ou no baú para retirar.",13,W.MUTED,true))
		return
	var info: Dictionary=host.item_metadata(id)
	var row := W.horizontal(detail,12)
	var title := W.label(str(info.name)+" · ×%d"%int(entry.quantity),16,W.GOLD,true)
	title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	row.add_child(title)
	count_picker=SpinBox.new()
	count_picker.name="StorageAmount"
	count_picker.min_value=1
	count_picker.max_value=int(entry.quantity)
	count_picker.value=1
	count_picker.custom_minimum_size.x=110
	row.add_child(count_picker)
	action_button=W.action("Guardar" if from_bag else "Retirar",func():
		count_picker.apply()
		actions.transfer.call(id,int(count_picker.value),from_bag),Vector2(136,36))
	action_button.name="TransferSelected"
	action_button.disabled=from_bag and bool(info.get("protected",false))
	row.add_child(action_button)
	if action_button.disabled: detail.add_child(W.label("Itens importantes para a história ficam com você.",12,W.MUTED))
