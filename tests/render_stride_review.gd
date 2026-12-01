extends SceneTree
## Dedicated art review. Does not load or write the player's save.
func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("Stride review requires GPU rendering")
		quit(1)
		return
	root.size=Vector2i(1440,1080)
	root.content_scale_size=root.size
	var gallery: Node=load("res://tests/stride_gallery.gd").new()
	root.add_child(gallery)
	var args:=OS.get_cmdline_user_args()
	gallery.stride_state="run" if "--run" in args else "dash" if "--source-run" in args else "walk"
	gallery.all_directions="--all" in args
	gallery.film="--film" in args
	var tag:=str(gallery.stride_state)+("_all" if gallery.all_directions else "_south")
	if "--before" in args: tag+="_before"
	var count:=135 if gallery.film else 1
	var directory: String="res://test-results/stride_"+tag+"_frames"
	if gallery.film: DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))
	for index in range(count):
		gallery.review_time=float(index)/30.0
		gallery.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var path: String=directory+"/frame_%04d.png"%index if gallery.film else "res://test-results/stride_"+tag+".png"
		root.get_texture().get_image().save_png(path)
	gallery.queue_free()
	await process_frame
	print("PASS: stride art review "+tag+" · "+str(count)+" rendered frames")
	quit()
