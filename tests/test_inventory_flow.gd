extends SceneTree
## Real production menus and callbacks, using a separate save/preferences directory.
const SceneShutdown = preload("res://tests/scene_shutdown.gd")
const Preferences = preload("res://scripts/player_preferences.gd")
var game: Node
var main: Node
var directory: String
var failures: Array[String] = []
var checks := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(condition: bool, message: String) -> void:
	checks+=1
	if not condition: failures.append(message)

func _click(prefix: String) -> void:
	for node: Node in main.ui.body.find_children("*","Button",true,false):
		if node.text.begins_with(prefix) and not node.disabled:
			node.pressed.emit()
			return
	_check(false,"Missing active button: "+prefix)

func _cancel() -> void:
	var event := InputEventAction.new()
	event.action="pause"
	event.pressed=true
	main._unhandled_input(event)

func _settle() -> void:
	await process_frame
	await process_frame

func _run() -> void:
	game=root.get_node("Game")
	directory="user://inventory_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory)
	game.save_override=directory+"/state.json"
	main=load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	await _settle()
	_cancel()
	_check(main.ui.modal and main.ui.screen_id=="title","Escape must retain the title, not leave an unusable world")
	_click("Como jogar")
	await _settle()
	_cancel()
	_check(main.ui.screen_id=="title","Help must return to title")
	_click("Opções")
	await _settle()
	_check(not FileAccess.file_exists(main.preferences_path()),"Opening settings must not write preferences or fire initial sliders")
	var slider: HSlider=main.ui.body.find_child("Volume_music",true,false)
	slider.value=0.25
	var effects: HSlider=main.ui.body.find_child("Volume_sfx",true,false)
	effects.value=0.8
	var loaded := Preferences.new()
	loaded.load_from(main.preferences_path())
	_check(is_equal_approx(float(loaded.values.music),0.25) and is_equal_approx(float(loaded.values.sfx),0.8),"Actual sliders must persist independent sound channels")
	_check(not loaded.set_value("music",NAN) and not loaded.set_value("fullscreen","true") and not loaded.set_value("other",1),"Preferences must reject invalid values")
	_cancel()
	_check(main.ui.screen_id=="title","Settings opened from title must return to title")
	_click("Nova história")
	await _settle()
	_click("Abrir a porta")
	await _settle()
	_check(main.started and not main.ui.modal,"New game must enter the world through the real title/prologue")
	main.music.set_volume(0)
	_test_transactions()
	var milk_before: int=game.count("milk")
	game.money=100
	main.show_shop({"id":"nilo","name":"Nilo"})
	await _settle()
	_click("1 × Leite")
	await _settle()
	_click("Confirmar compra")
	await _settle()
	_check(game.count("milk")==milk_before+1 and game.money==58,"Milk must have a real source through Nilo's shop")
	game.add("stew",2)
	game.food_buff=0
	game.energy=90
	game.hp=50
	main.show_inventory(false,"stew")
	await _settle()
	var before: int=game.count("stew")
	_click("Consumir 1")
	await _settle()
	_check(game.count("stew")==before-1 and game.energy==game.max_energy() and game.food_buff>0,"Consume button must consume one item and apply the new vigor limit before restoring energy")
	_check(main.ui.inventory_view.selected_id=="stew","Consuming an item must preserve detail selection")
	_check(game.load_game() and game.count("stew")==before-1,"Consumption must survive reload")
	main.show_pause()
	await _settle()
	_click("Mochila")
	await _settle()
	_cancel()
	_check(main.ui.screen_id=="pause" and main.ui.modal,"Escape from pause inventory must return to pause")
	_click("Opções")
	await _settle()
	_cancel()
	_check(main.ui.screen_id=="pause","In-game options must return to pause")
	_click("Mapa")
	await _settle()
	_click("Voltar")
	await _settle()
	_check(main.ui.screen_id=="pause","Map back button must use the same route as Escape")
	_click("Diário")
	await _settle()
	_click("Mapa e caminhos")
	await _settle()
	_cancel()
	await _settle()
	_click("Pedidos dos moradores")
	await _settle()
	_cancel()
	await _settle()
	_cancel()
	await _settle()
	_check(main.ui.screen_id=="pause","Nested journal pages must preserve the pause return path")
	var held_escape := InputEventKey.new()
	held_escape.physical_keycode=KEY_ESCAPE
	held_escape.pressed=true
	held_escape.echo=true
	main._unhandled_input(held_escape)
	_check(main.ui.screen_id=="pause","Holding Escape must not rapidly reopen and close menus")
	game.save_override=directory+"/missing/state.json"
	_click("Salvar")
	await _settle()
	_check(main.ui.toast_label.text.contains("salvar") and not main.ui.toast_label.text.contains("recursos"),"A failed manual save must preserve the real failure notice")
	game.save_override=directory+"/state.json"
	game.add("turnip",7)
	game.money=100
	main.show_inventory(true,"turnip")
	await _settle()
	var quantity: SpinBox=main.ui.body.find_child("SellAmount",true,false)
	quantity.value=3
	await _settle()
	before=game.count("turnip")
	var expected: int=game.money+3*int(game.Content.ITEMS.turnip.price)
	_click("Vender 3")
	await _settle()
	_check(game.count("turnip")==before-3 and game.money==expected,"Sell quantity must atomically credit the exact total")
	_check(game.load_game() and game.money==expected,"Sale must survive reloading the save")
	_click("Coleções")
	await _settle()
	_cancel()
	await _settle()
	_check(main.ui.screen_id=="inventory" and main.ui.inventory_view.data.selling and main.ui.inventory_view.selected_id=="turnip","Collection must return to the same sales context and selection")
	main.show_inventory()
	await _settle()
	_check(main.ui.panel.find_child("OrganizeHeading",true,false)!=null and main.ui.panel.find_children("Tab_*","Button",true,false).is_empty(),
		"The backpack opens directly with one organizer")
	var sword: Button = main.ui.panel.find_child("FixedShortcut_4",true,false)
	sword.pressed.emit()
	_check(main.tool==4 and not main.ui.modal,"Tool selection must change the live hotbar and resume the world")
	main.show_pause()
	await _settle()
	_click("Menu principal")
	await _settle()
	_click("Nova história")
	await _settle()
	_cancel()
	_check(main.ui.screen_id=="title" and game.money==expected,"Cancelling new-game confirmation must preserve the saved journey and return to title")
	var shutdown_result: Dictionary=await SceneShutdown.shutdown(self,main)
	main=null
	_check(shutdown_result.released,"Scene/audio teardown: "+str(shutdown_result.retained))
	game.save_override=""
	for filename: String in ["state.json","state.json.bak","state.json.tmp","preferences.cfg"]:
		if FileAccess.file_exists(directory+"/"+filename): DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)
	for failure: String in failures: push_error(failure)
	print(("PASS" if failures.is_empty() else "FAIL")+": %d inventory/settings integration checks; %d failures; isolated saves."%[checks,failures.size()])
	quit(0 if failures.is_empty() else 1)

func _test_transactions() -> void:
	game.add("wood",8)
	var before: int=game.count("wood")
	var coins: int=game.money
	for amount: int in [-1,0,before+1,1000000001]:
		_check(not game.sell("wood",amount) and game.count("wood")==before and game.money==coins,"Invalid quantity must leave inventory and coins unchanged")
	game.add("old_chip",1)
	_check(not game.sell("old_chip") and game.count("old_chip")==1,"Story items must remain unsellable")
	_check(not game.buy("unknown",1,5) and game.money==coins,"Unknown purchases must not charge money")
	game.inventory.wood=1000000000
	_check(not game.buy("wood",1,5) and game.money==coins,"Full stacks must not charge money for a failed purchase")
	game.inventory.wood=before
	game.money=1000000000
	_check(not game.sell("wood",1) and game.count("wood")==before,"Money limit must reject the whole sale")
	game.money=coins
