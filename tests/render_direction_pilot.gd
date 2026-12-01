extends SceneTree
## Direction bench only; no game save/load and no claim of campaign input.
var scene: Node2D

func _initialize() -> void: _run.call_deferred()

func _run() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("GPU display required for direction evidence")
		quit(1)
		return
	root.size=Vector2i(960,540)
	root.content_scale_size=Vector2i(960,540)
	scene=load("res://scenes/art_direction_pilot.tscn").instantiate()
	root.add_child(scene)
	scene.hero=Vector2(252,306)
	var label := "first_house"
	var args := OS.get_cmdline_user_args()
	if not args.is_empty(): label=args[0]
	scene.calibration=label=="calibration"
	scene.mobile_safe_overlay=label=="mobile"
	scene.collision_overlay=label=="contacts"
	if label=="threshold":
		scene.threshold_preview=true
		scene.hero=Vector2(355,404)
	for frame in 8: await process_frame
	await RenderingServer.frame_post_draw
	var output := "res://assets/art/pilot_v1/evidence/"
	DirAccess.make_dir_recursive_absolute(output)
	var image := root.get_texture().get_image()
	var error := image.save_png(output+label+"_1x.png")
	if error!=OK: push_error("Could not write direction capture")
	print("DIRECTION_CAPTURE ",label," ",image.get_size()," result=",error)
	scene.queue_free()
	for frame in 3: await process_frame
	quit(0 if error==OK else 1)
