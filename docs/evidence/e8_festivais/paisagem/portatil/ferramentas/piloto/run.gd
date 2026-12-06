extends SceneTree
func _initialize()->void:run.call_deferred()
func run()->void:
	var s=load("res://scripts/packing_trial/test_scene.gd")
	if not s or not s.can_instantiate():quit(2);return
	var app:Node=s.new()
	root.add_child(app)
	Engine.max_fps=0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	app.shots=OS.get_environment("LUNAVALE_E8_OUTPUT")
	var result:Dictionary=await app.go()
	var file:=FileAccess.open(app.shots.path_join("check.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(result,"  "))
	print(result.count," compared · ",result.mismatches," sets vary · ",result.irregular," fallback · ",result.drawn," layers")
	quit(0 if not result.mismatches and result.drawn>0 else 1)

