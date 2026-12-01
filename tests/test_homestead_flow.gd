extends SceneTree
## Production input and household UI with explicit location/resource fixtures.
## Campaign navigation is verified independently without progression fixtures.
const SceneShutdown = preload("res://tests/scene_shutdown.gd")
var game: Node
var main: Node
var directory: String
var checks := 0
var failures: Array[String]=[]

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, message: String) -> void:
	checks+=1
	if not ok: failures.append(message)

func _settle() -> void:
	await process_frame
	await process_frame
	await process_frame

func _click(prefix: String) -> void:
	for button: Node in main.ui.body.find_children("*","Button",true,false):
		if button.text.begins_with(prefix) and not button.disabled: button.pressed.emit(); return
	_check(false,"Active button missing: "+prefix)

func _advance(seconds: float) -> void:
	for frame: int in range(ceili(seconds*60)): main._process(1.0/60.0)

func _marker(id: String) -> void:
	main.ui.close()
	for marker: Dictionary in main.world.interactions:
		if marker.id!=id: continue
		_check(main.world.walkable(marker.pos),"Fixture interaction feet must remain walkable: "+id)
		main.hero=marker.pos
		main.interact()
		return
	_check(false,"House marker missing: "+id)

func _run() -> void:
	game=root.get_node("Game")
	directory="user://household_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory)
	game.save_override=directory+"/state.json"
	main=load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	main.new_game()
	main.ui.close()
	main.music.set_volume(0)
	for house: String in ["farm_house","marsh_house"]:
		game.pet=house=="marsh_house"
		for level: int in range(3 if house=="farm_house" else 1):
			game.house_level=level
			var plan: Dictionary=main.world.Interiors.build(house,level)
			main.set_region(plan.exterior.region,plan.exterior.arrival,false)
			Input.action_press("move_up")
			_advance(1)
			Input.action_release("move_up")
			_check(main.world.region==house,"Walking into the door must enter "+house+" level"+str(level))
			_check(not main.ui.modal and main.world.walkable(main.hero),"Door entry must leave a playable, unobstructed character")
			_marker("storage")
			await _settle()
			_check(main.ui.screen_id=="storage","Chest opens real storage")
			main.ui.close()
			game.player_pos=main.hero
			_check(game.save_game() and game.load_game(),"Interior save roundtrip succeeds")
			main.continue_game()
			_check(main.world.region==house and main.hero==game.player_pos,"Continue preserves interior and feet position")
			var portal: Dictionary=main.world.portals[0]
			main.hero=portal.trigger.position+Vector2(portal.trigger.size.x*0.5,-16)
			main.transition_cooldown=0
			Input.action_press("move_down")
			_advance(0.6)
			Input.action_release("move_down")
			_check(main.world.region==plan.exterior.region,"Walking out of the house must return to the correct exterior")
	game.house_level=0
	main.enter_house("farm_house")
	game.add("wood",12)
	game.add("old_chip",1)
	main.show_storage("wood",true)
	await _settle()
	var amount: SpinBox=main.ui.body.find_child("StorageAmount",true,false)
	amount.value=5
	await _settle()
	_click("Guardar")
	await _settle()
	_check(game.storage.farm_house.get("wood",0)==5 and game.count("wood")==7,"Chest button must deposit exact quantity")
	main.show_storage("wood",false)
	await _settle()
	amount=main.ui.body.find_child("StorageAmount",true,false)
	amount.value=2
	await _settle()
	_click("Retirar")
	await _settle()
	_check(game.storage.farm_house.wood==3 and game.count("wood")==9,"Chest withdrawal returns exact quantity to the bag")
	_check(game.load_game() and game.storage.farm_house.wood==3,"Chest transaction is saved immediately")
	main.show_storage("old_chip",true)
	await _settle()
	_check(main.ui.body.find_child("TransferSelected",true,false).disabled,"Quest item cannot be deposited through UI")
	game.add("carrot",4)
	game.add("herb",4)
	_marker("kitchen")
	await _settle()
	var reading: ScrollContainer=main.household_view.detail.get_child(0)
	_check(reading.size.y>120,"Recipe details must have useful visible height, not collapse above the controls")
	_check(main.ui.panel.get_global_rect().encloses(main.ui.body.find_child("CookSelected",true,false).get_global_rect()),"Cook action must remain inside the screen")
	_click("Sopa de cenoura")
	await _settle()
	amount=main.ui.body.find_child("RecipeAmount",true,false)
	amount.value=2
	await _settle()
	_click("Cozinhar Sopa")
	await _settle()
	_check(game.count("carrot_soup")==2 and game.count("carrot")==2,"Kitchen must produce the requested batches and charge ingredients")
	_check(game.load_game() and game.count("carrot_soup")==2,"Cooked food persists after reloading")
	_marker("bed")
	await _settle()
	var day: int=game.day
	_click("Descansar até amanhã")
	await _settle()
	_check(game.day==day+1 and main.world.region=="farm_house" and not main.ui.modal,"Bed advances the day and returns to the room")
	game.add("seed_carrot",3)
	main.show_inventory(false,"seed_carrot")
	await _settle()
	_click("Selecionar para plantar")
	await _settle()
	_check(game.selected_seed=="seed_carrot" and main.tool==1 and not main.ui.modal,"Inventory selects the actual seed species")
	main.set_region("farm",Vector2(560,600),false)
	main.facing=Vector2.DOWN
	main.tool=0
	main.use_tool()
	_advance(0.5)
	main.tool=1
	main.use_tool()
	_advance(0.36) # Complete the new sowing recovery before requesting watering.
	_check(game.plots.get("17,19",{}).get("crop_id","")=="carrot","Real field action plants the selected species")
	main.tool=2
	main.use_tool()
	_advance(0.5)
	_check(game.plots.get("17,19",{}).get("watered",false),"Watering contact reaches the new crop")
	var shutdown_result: Dictionary=await SceneShutdown.shutdown(self,main)
	main=null
	_check(shutdown_result.released,"Scene/audio teardown: "+str(shutdown_result.retained))
	game.save_override=""
	for name: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+name)
	DirAccess.remove_absolute(directory)
	for failure: String in failures: push_error(failure)
	print(("PASS" if failures.is_empty() else "FAIL")+": %d household/controller checks; %d failures; isolated progress."%[checks,failures.size()])
	quit(0 if failures.is_empty() else 1)
