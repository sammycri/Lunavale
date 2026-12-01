extends SceneTree
## UI interaction and layout contracts, independent of player save files.
const CATALOG := preload("res://scripts/item_catalog.gd")
var ui: CanvasLayer
var checks := 0
var failures: Array[String] = []
var calls: Array = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	root.size=Vector2i(960,540)
	root.content_scale_size=Vector2i(960,540)
	ui=load("res://scripts/interface.gd").new()
	root.add_child(ui)
	await process_frame
	var callbacks := {"continue":func(): calls.append("continue"),"new_game":func(): calls.append("new"),"settings":func(): calls.append("settings"),"help":func(): calls.append("help"),"quit":func(): calls.append("quit")}
	ui.show_title_screen({"has_save":false,"save_summary":"Nenhuma história salva."},callbacks)
	await _settle()
	_check(ui.screen_id=="title","Title screen id")
	_check(_find("Action_continue").disabled,"Continue is unavailable without save")
	_check(root.gui_get_focus_owner()==_find("Action_new_game"),"New history receives initial keyboard focus")
	ui.cancel_modal()
	_check(ui.modal and ui.screen_id=="title","Cancel cannot leave an empty title screen")
	_check_layout("title")
	ui.show_title_screen({"has_save":true,"save_summary":"Primavera, dia 12 · Bosque dos Sussurros · 20 horas"},callbacks)
	await _settle()
	_check(not _find("Action_continue").disabled,"Continue enabled when save available")
	_find("Action_continue").pressed.emit()
	_check(calls.back()=="continue","Continue delegates to real controller callback")
	var items: Array[Dictionary]=[]
	for id: String in CATALOG.ids(): items.append({"id":id,"quantity":7})
	var snapshot := {"money":785,"selling":true,"items":items,"equipment_tier":2,"selected_id":"turnip","selected_tool":4,"tools":[{"id":"sword","index":4,"tier":2}],"skills":[{"name":"Combate","level":3,"xp":160,"next_xp":240,"description":"Aumenta o dano causado aos monstros."},{"name":"Cultivo","level":10,"xp":1500,"next_xp":0}],"equipment":[{"name":"Proteção","value":"140 de vida máxima","description":"Bento melhora o conjunto de equipamentos."}]}
	var inventory_callbacks := {"eat":func(id: String): calls.append(["eat",id]),"sell":func(id: String,count: int): calls.append(["sell",id,count]),"select_tool":func(index: int): calls.append(["tool",index]),"collection":func(): calls.append("collection"),"close":func(): calls.append("closed"); ui.close()}
	ui.show_inventory(snapshot,inventory_callbacks)
	await _settle()
	_check(ui.inventory_view.item_buttons.size()==items.size(),"All owned item types are present in the scrollable grid")
	_check(ui.inventory_view.selected_id=="turnip","Explicit selected item preserved")
	_check_layout("full inventory")
	ui.inventory_view.amount.value=4
	ui.inventory_view.sell_button.pressed.emit()
	_check(calls.back()==["sell","turnip",4],"Batch sale delegates actual selected quantity: "+str(calls.back()))
	ui.inventory_view.amount.value=999
	ui.inventory_view.sell_button.pressed.emit()
	_check(calls.back()==["sell","turnip",7],"Sale never requests more than owned: "+str(calls.back()))
	ui.inventory_view.amount.get_line_edit().grab_focus()
	ui.inventory_view.amount.get_line_edit().text="3"
	ui.inventory_view.sell_button.pressed.emit()
	_check(calls.back()==["sell","turnip",3],"Quantity typed without Enter is committed before selling")
	var description: ScrollContainer=_find("ItemDescription")
	description.grab_focus()
	_send_action("ui_down")
	await _settle()
	_check(description.scroll_vertical>0,"Item description can scroll with a controller")
	ui.inventory_view.select_item("old_chip")
	_check(ui.inventory_view.sell_button==null,"Protected quest item never exposes sale")
	ui.inventory_view.select_item("stew")
	for action: Control in ui.inventory_view.detail_actions:
		if action is Button and action.text=="Consumir 1": action.pressed.emit()
	_check(calls.back()==["eat","stew"],"Consume delegates selected real food")
	ui.inventory_view.select_item("seed")
	for action: Control in ui.inventory_view.detail_actions:
		if action is Button and action.text=="Selecionar na barra": action.pressed.emit()
	_check(calls.back()==["tool",1],"Seed selects actual slot one")
	var first: Button=ui.inventory_view.item_buttons[0]
	first.grab_focus()
	await process_frame
	var right: Control=first.get_node(first.focus_neighbor_right)
	_check(right is Button and right.has_meta("item_id"),"Grid focus moves to adjacent real item")
	var event := InputEventAction.new()
	event.action="ui_right"
	event.pressed=true
	Input.parse_input_event(event)
	await _settle()
	_check(root.gui_get_focus_owner()==right,"Arrow/controller navigation uses grid neighbors")
	_check(ui.inventory_view.selected_id==str(right.get_meta("item_id")),"Focus updates visible item details")
	var categories: OptionButton = _find("ItemCategory")
	for index in range(categories.item_count):
		if categories.get_item_metadata(index) == "food":
			categories.select(index)
			categories.item_selected.emit(index)
			break
	var food_count := items.filter(func(raw: Dictionary) -> bool: return CATALOG.metadata(raw.id).category == "food").size()
	_check(food_count > 0 and ui.inventory_view.item_buttons.size() == food_count,"Food filter includes every owned food item")
	ui.close()
	snapshot.erase("selected_id")
	ui.show_inventory(snapshot,inventory_callbacks)
	await _settle()
	_check(ui.inventory_view.category=="food","Category survives reopen after action")
	_check(ui.panel.find_children("Tab_*","Button",true,false).is_empty(),"Services share the backpack without separate tabs")
	_check(_all_text(ui.panel).contains("Em uso · Espada"),"Selected tool is indicated honestly")
	_check(_all_text(ui.panel).contains("Nível máximo alcançado"),"Maximum skill avoids misleading zero XP denominator")
	var grid_button: Button = ui.inventory_view.item_buttons.back()
	grid_button.grab_focus()
	_send_action("ui_right")
	await _settle()
	_check(root.gui_get_focus_owner() == ui.inventory_view.detail_actions[0],"Controller reaches the selected item's action directly from the grid")
	_send_action("ui_up")
	await _settle()
	_check(root.gui_get_focus_owner() == _find("ItemDescription"),"Controller reaches reading pane from item actions")
	_send_action("ui_left")
	await _settle()
	_check(root.gui_get_focus_owner() == grid_button,"Controller can return from the reading pane to the selected item")
	ui.close()
	ui.inventory_state={}
	ui.show_inventory({"items":[],"money":0},inventory_callbacks)
	await _settle()
	_check(ui.inventory_view.item_buttons.is_empty(),"Empty backpack contains no fabricated item slots")
	_check(_all_text(ui.panel).contains("Sua mochila está vazia"),"Empty backpack gives guidance")
	_check_layout("empty inventory")
	ui.cancel_modal()
	_check(calls.back()=="closed" and not ui.modal,"Inventory cancel uses controller back callback")
	var count_before := calls.size()
	ui.show_settings_screen({"music":0.65,"sfx":0.8,"fullscreen":false,"touch_controls":"auto"},{"music":func(value: float): calls.append(["music",value]),"sfx":func(value: float): calls.append(["sfx",value]),"fullscreen":func(value: bool): calls.append(["fullscreen",value]),"touch_controls":func(value: String): calls.append(["touch_controls",value]),"back":func(): calls.append("back")})
	await _settle()
	_check(calls.size()==count_before,"Constructing settings never writes preferences")
	(_find("Volume_music") as HSlider).value=0.35
	_check(calls.back()[0]=="music" and is_equal_approx(calls.back()[1],0.35),"Music slider delegates actual normalized value")
	(_find("Fullscreen") as CheckButton).button_pressed=true
	_check(calls.back()==["fullscreen",true],"Fullscreen delegates toggled value")
	(_find("TouchControlsMode") as OptionButton).select(1)
	(_find("TouchControlsMode") as OptionButton).item_selected.emit(1)
	_check(calls.back()==["touch_controls","on"],"Touch visibility delegates the selected mode")
	_check_layout("settings")
	ui.cancel_modal()
	_check(calls.back()=="back","Settings cancel follows origin callback")
	var pause_callbacks := {}
	for key: String in ["resume","inventory","journal","map","save","settings","title"]: pause_callbacks[key]=func(): calls.append(key)
	ui.show_pause_screen({"location":"Bosque dos Sussurros","day_label":"Primavera · dia 14 · 17:30","money":1240,"quest_title":"O santuário que aprendeu a escutar","quest_objective":"Reúna as peças e converse com Clóvis nas proximidades da Mina da Aurora."},pause_callbacks)
	await _settle()
	_check_layout("pause")
	for key: String in pause_callbacks: _check(_find("Action_"+key)!=null,"Pause exposes "+key)
	ui.open("Diálogo comprido","Subtítulo que orienta a conversa",func(): calls.append("legacy_back"))
	ui.add_text("Texto de teste. ".repeat(60))
	var legacy: Button = ui.button("Responder",func(): calls.append("respond"))
	await _settle()
	_check(legacy.get_parent()==ui.body,"Legacy body exposes direct buttons for campaign/controller")
	var help_scroll: ScrollContainer=ui.body.get_parent()
	_check(root.gui_get_focus_owner()==help_scroll and help_scroll.scroll_vertical==0,"Long help starts at its first line with a focusable reading pane")
	_send_action("ui_page_down")
	await _settle()
	_check(help_scroll.scroll_vertical>0,"Page Down scrolls long help without a mouse")
	_send_action("ui_focus_next")
	await _settle()
	_check(root.gui_get_focus_owner()==legacy,"Tab leaves reading pane for actual response button")
	ui.cancel_modal()
	_check(calls.back()=="legacy_back","Optional generic cancel returns to owning screen")
	for index: int in range(7):
		_check(ui.tools_row.get_child(index).focus_mode==Control.FOCUS_NONE,"HUD slot %d cannot steal movement/action input"%index)
		_check(ui.tool_icons[index].texture!=null,"HUD slot %d has a real icon"%index)
	for insets: Vector4 in [Vector4(48,20,32,16),Vector4(0,24,0,24),Vector4.ZERO]:
		ui.set_safe_insets(insets)
		ui.show_inventory(snapshot,inventory_callbacks)
		await _settle()
		var safe: Rect2=ui.safe_ui_rect()
		_check(safe.encloses(ui.panel.get_global_rect()),"Inventory remains inside simulated display safe area "+str(insets))
		_check(safe.encloses(ui.tools_row.get_global_rect()),"Hotbar remains inside simulated display safe area "+str(insets))
		_check(safe.encloses(ui._stats_panel.get_global_rect()) and safe.encloses(ui._location_panel.get_global_rect()),"Status and location remain inside safe display")
		ui.close()
	snapshot["pending_reward_count"]=2
	inventory_callbacks["pending_rewards"]=func(): calls.append("pending_rewards")
	ui.show_inventory(snapshot,inventory_callbacks)
	await _settle()
	_check(_find("PendingRewards") is Button,"Backpack exposes safely stored rewards")
	(_find("PendingRewards") as Button).pressed.emit()
	_check(calls.back()=="pending_rewards","Reward view delegates to the controller without granting items")
	_check_layout("inventory with pending rewards")
	ui.queue_free()
	await process_frame
	if failures.is_empty(): print("PASS: %d UI checks: snapshots, batch sale, protected items, navigation, categories, settings, legacy dialogs and960×540 layout. No saves written."%checks)
	else:
		for failure: String in failures: push_error(failure)
	quit(0 if failures.is_empty() else 1)

func _settle() -> void:
	for frame: int in range(4): await process_frame

func _send_action(action: String) -> void:
	var event := InputEventAction.new()
	event.action=action
	event.pressed=true
	Input.parse_input_event(event)

func _find(node_name: String) -> Node:
	return ui.panel.find_child(node_name,true,false)

func _check(condition: bool, message: String) -> void:
	checks+=1
	if not condition: failures.append(message)

func _check_layout(context: String) -> void:
	_check(Rect2(Vector2.ZERO,Vector2(960,540)).encloses(ui.panel.get_global_rect()),context+" panel fits960×540 viewport: "+str(ui.panel.get_global_rect())+" root:"+str(root.get_visible_rect()))
	_check(ui.screen_content.size.y>160,context+" keeps useful content height")
	_check(ui.screen_footer.get_global_rect().end.y<=ui.panel.get_global_rect().end.y-10,context+" footer remains inside panel")
	_check(ui.panel.size.x<=920,context+" no container expands beyond intended width")
	for control: Control in _visible_fixed_controls(ui.panel,false):
		if control is Button: _check(ui.panel.get_global_rect().encloses(control.get_global_rect()),context+" button in bounds: "+str(control.name))

func _visible_fixed_controls(node: Node, in_scroll: bool) -> Array[Control]:
	var result: Array[Control]=[]
	if node is ScrollContainer: in_scroll=true
	if node is Control and not in_scroll and node.is_visible_in_tree(): result.append(node)
	for child: Node in node.get_children(): result.append_array(_visible_fixed_controls(child,in_scroll))
	return result

func _all_text(node: Node) -> String:
	var text: String=str(node.text)+"\n" if node is Label or node is Button else ""
	for child: Node in node.get_children(): text+=_all_text(child)
	return text
