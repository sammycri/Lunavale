extends SceneTree
## End-to-end timings of the actual "Nova história" action. Run in a fresh
## directory (APPDATA points there), and keep generated progress inside it.

func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	var home := OS.get_environment("LUNA_SOM_TEMP").replace("\\", "/").trim_suffix("/")
	var user := OS.get_user_data_dir().replace("\\", "/")
	if home.is_empty() or not user.begins_with(home+"/") or AudioServer.get_driver_name() != "Dummy":
		push_error("Execute com um perfil de teste isolado e som Dummy.")
		quit(2)
		return
	var scene: PackedScene = load("res://scenes/release.tscn")
	var app := scene.instantiate()
	root.get_node("Game").set("save_override", user.path_join("opening-test.json"))
	root.add_child(app)
	await create_timer(.1).timeout
	var sound: Node = app.get("music")
	if not sound or is_instance_valid(sound.get("_music")):
		push_error("A cena não começou no título com o áudio do vale em espera.")
		quit(2)
		return
	var start := Time.get_ticks_usec()
	app.call("new_game")
	var spent := Time.get_ticks_usec() - start
	var started: bool = app.get("started") and is_instance_valid(sound.get("_music"))
	var result := {"start_us": spent, "script": sound.get_script().resource_path,
		"initialized": started, "clip_count": sound.get("_sounds").size(),
		"prepared": "_clips" in sound, "version": Engine.get_version_info().string}
	print("OPEN ", JSON.stringify(result))
	await create_timer(.17).timeout
	app.queue_free()
	await create_timer(.23).timeout
	quit(0 if started else 1)
