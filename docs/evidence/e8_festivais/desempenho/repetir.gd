extends SceneTree
## Replays precisely the route requests made by the release probe. A changed
## foot position or intermediate waypoint is a discrepancy, even if it is safe.
var samples: Array
var output := OS.get_environment("LUNAVALE_E8_OUTPUT")
var requests := OS.get_environment("LUNAVALE_E8_REQUESTS")
var loops := maxi(1,int(OS.get_environment("LUNAVALE_E8_LOOPS")))

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var profile := OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty():
		push_error("O ensaio exige perfil isolado.")
		quit(2)
		return
	samples=JSON.parse_string(FileAccess.get_file_as_string(requests)).samples
	var world_script: GDScript = load("res://scripts/world_expansion.gd")
	var routes_script: GDScript = load("res://scripts/npc_routine.gd")
	var game := root.get_node("Game")
	game.new_game()
	var worlds := {}
	var routes := {}
	for row: Dictionary in samples:
		if worlds.has(row.region): continue
		var world: Node2D = world_script.new()
		world.navigation_only = true
		world.configure(row.region)
		var router: RefCounted = routes_script.new()
		router.configure(world,true,world.interior_data.is_empty())
		worlds[row.region]=world
		routes[row.region]=router
	var measurements := []
	var mismatch := []
	for run_index in loops:
		var us := []
		for index in samples.size():
			var row: Dictionary = samples[index]
			var from := Vector2(row.from[0],row.from[1])
			var to := Vector2(row.target[0],row.target[1])
			game.minutes = row.minute
			var router: RefCounted = routes[row.region]
			var t := Time.get_ticks_usec()
			var path: PackedVector2Array = router.route(from,to)
			us.append(Time.get_ticks_usec()-t)
			var expected := PackedVector2Array()
			for p: Array in row.route:
				expected.append(Vector2(p[0],p[1]))
			if path!=expected:
				mismatch.append([run_index,index])
		measurements.append(us)
		print("Passagem ",run_index," divergências ",mismatch.size())
		await process_frame
	var file := FileAccess.open(output.path_join("replay.json"),FileAccess.WRITE)
	if file == null:
		push_error("Falha ao escrever.")
		quit(1)
		return
	file.store_string(JSON.stringify({"loops":loops,"cases":samples.size(),
		"us":measurements,"mismatch":mismatch}))
	file.close()
	routes.clear()
	for w: Node2D in worlds.values():
		w.free()
	quit(0 if mismatch.is_empty() else 1)

