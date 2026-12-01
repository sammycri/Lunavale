extends SceneTree
## Actual GPU screenshots with deliberately isolated representative game fixtures.
var main: Node
var game: Node
var directory: String

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	if DisplayServer.get_name()=="headless": push_error("GPU renderer required"); quit(1); return
	root.size=Vector2i(960,540)
	root.content_scale_size=Vector2i(960,540)
	game=root.get_node("Game")
	directory="user://ui_capture_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory)
	game.save_override=directory+"/state.json"
	main=load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	DirAccess.make_dir_recursive_absolute("res://test-results/interface")
	await _capture("title_new")
	main.new_game()
	main.ui.close()
	main.started=true
	main.show_title()
	await _capture("title_continue")
	main.started=true
	main.ui.hud.show()
	main.ui.close()
	main.ui.update_hud(main.world,main.tool,"E  Conversar  ·  Shift  Correr  ·  Ctrl  Esquivar")
	await _capture("hud")
	main.show_inventory()
	await _capture("inventory_beginning")
	var catalog: Script=load("res://scripts/item_catalog.gd")
	for id: String in catalog.ids(): game.inventory[id]=12 if id=="seed" else 7
	game.money=1240
	game.equipment=2
	main.tool=4
	game.skills={"combat":220,"farming":350,"mining":125,"fishing":180,"nature":80}
	main.show_inventory(true,"turnip")
	await _capture("inventory_selling")
	main.ui.inventory_view.select_item("old_chip")
	await _capture("inventory_protected")
	main.show_inventory(false,"turnip")
	await _capture("inventory_unified")
	main.show_pause()
	await _capture("pause")
	main.show_options(false)
	await _capture("settings")
	main.show_help(false)
	await _capture("help")
	main.show_shop({"id":"nilo","name":"Nilo"})
	await _capture("shop_nilo")
	main.ui.inventory_state={}
	game.inventory={}
	main.show_inventory()
	await _capture("inventory_empty")
	main.free()
	game.save_override=""
	for file: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+file)
	DirAccess.remove_absolute(directory)
	quit(0)

func _capture(name: String) -> void:
	# Refresh the genuine HUD/camera from the fixture without advancing time.
	main._process(0.0)
	for frame: int in range(5):
		await process_frame
		await RenderingServer.frame_post_draw
	var error: Error=root.get_texture().get_image().save_png("res://test-results/interface/"+name+".png")
	if error!=OK: push_error("Cannot capture "+name); quit(1)
	print("Captured UI "+name)
