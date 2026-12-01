extends SceneTree
## Actual production scene, with isolated representative art/UI fixtures.
var main: Node
var game: Node
var directory: String

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	if DisplayServer.get_name()=="headless": push_error("GPU capture requires a display"); quit(1); return
	root.size=Vector2i(1440,810)
	root.content_scale_size=Vector2i(960,540)
	game=root.get_node("Game")
	directory="user://homestead_render_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory)
	game.save_override=directory+"/state.json"
	main=load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	main.new_game()
	main.ui.close()
	main.music.set_volume(0)
	main.camera.position_smoothing_enabled=false
	DirAccess.make_dir_recursive_absolute("res://test-results/homestead")
	for level: int in range(3):
		game.house_level=level
		main.enter_house("farm_house")
		await _capture("farm_house_%d"%level)
	game.pet=true
	main.enter_house("marsh_house")
	await _capture("marsh_house")
	main.enter_house("farm_house")
	for id: String in game.Content.ITEMS: game.inventory[id]=12
	game.money=260
	main.show_kitchen("omelet")
	await _capture("kitchen_omelet")
	main.show_kitchen("carrot_soup")
	await _capture("kitchen_soup")
	game.storage.farm_house={"wood":43,"stone":18,"seed_tomato":8,"corn":7,"pumpkin":4,"moonberry":5,"grilled_fish":3}
	main.show_storage("wood",false)
	await _capture("storage")
	main.show_inventory(false,"seed_tomato")
	await _capture("new_inventory")
	main.show_seeds()
	await _capture("seed_calendar")
	main.ui.close()
	main.set_region("farm",Vector2(672,730),false)
	game.plots={}
	var column:=0
	for id: String in main.Crops.ids():
		var def: Dictionary=main.Crops.definition(id)
		for row: int in range(3):
			game.plots["%d,%d"%[17+column,19+row]]={"tilled":true,"planted":true,"watered":true,"age":[0,1,int(def.growth_days)][row],"crop_id":id,"regrowing":false}
		column+=1
	main.facing=Vector2.UP
	await _capture("crops")
	main.show_shop({"id":"flora","name":"Flora"})
	await _capture("seed_shop")
	main.queue_free()
	await process_frame
	await create_timer(0.3).timeout
	game.save_override=""
	for name: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+name)
	DirAccess.remove_absolute(directory)
	print("PASS: 11 homestead screenshots; production scene; isolated representative fixtures.")
	quit()

func _capture(id: String) -> void:
	main._process(0)
	main.camera.force_update_scroll()
	for frame: int in range(5):
		await process_frame
		await RenderingServer.frame_post_draw
	var error:=root.get_texture().get_image().save_png("res://test-results/homestead/"+id+".png")
	if error!=OK: push_error("Capture failed: "+id)
