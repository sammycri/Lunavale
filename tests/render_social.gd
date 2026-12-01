extends SceneTree
## Production screenshots using explicit isolated social fixtures.
var main: Node
var game: Node
var directory: String
var failures: Array[String]=[]

func _initialize() -> void: _run.call_deferred()

func _run() -> void:
	if DisplayServer.get_name()=="headless": push_error("Display required"); quit(1); return
	root.size=Vector2i(1440,810)
	root.content_scale_size=Vector2i(960,540)
	game=root.get_node("Game")
	directory="user://social_render_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory)
	game.save_override=directory+"/state.json"
	main=load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	main.new_game()
	main.music.set_volume(0)
	main.camera.position_smoothing_enabled=false
	main.set_region("town",Vector2(736,480),false)
	game.relations.celia=48
	var npc: Dictionary=main._person("celia")
	var profile: Dictionary=main.Social.profile("celia")
	game.day=int(profile.birthday_season)*14+int(profile.birthday_day)
	for item: String in main.Content.ITEMS: game.inventory[item]=5
	DirAccess.make_dir_recursive_absolute("res://test-results/social")
	main.show_people("celia")
	await _capture("profile")
	main.show_social_calendar()
	await _capture("calendar")
	main.show_gifts(npc)
	main.social_view.select_gift(profile.loved[0])
	await _capture("gift")
	main.give_present(npc,profile.loved[0])
	await _capture("reaction")
	var event: Dictionary=game.available_social_event("celia")
	main.show_social_scene(npc,event)
	await _capture("scene")
	main.show_social_scene(npc,event,false,event.lines.size())
	await _capture("choices")
	game.complete_social_event("celia",event.id,1)
	main.show_people("celia")
	for frame: int in range(4): await process_frame
	main.social_view.detail.get_parent().scroll_vertical=100000
	await _capture("memory")
	main.queue_free()
	await process_frame
	game.save_override=""
	for file: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+file)
	DirAccess.remove_absolute(directory)
	print(("PASS" if failures.is_empty() else "FAIL")+": 7 social production captures; isolated fixtures.")
	quit(0 if failures.is_empty() else 1)

func _capture(id: String) -> void:
	main._process(0)
	main.camera.force_update_scroll()
	for frame: int in range(6):
		await process_frame
		await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_png("res://test-results/social/"+id+".png")!=OK: failures.append(id)
