extends SceneTree
const Motion=preload("res://scripts/semantic_motion.gd")
var hashes: Dictionary={}
var authoring_fixture:=false
var output_dir:="res://test-results/hoe_pilot/"
const FIXTURE := "res://assets/art/action_v5/hoe_east/skeleton_02/sequence/fixture.json"

func _initialize() -> void: _run.call_deferred()

func _run() -> void:
	if DisplayServer.get_name()=="headless": push_error("Graphical backend required"); quit(1); return
	if "--candidate" in OS.get_cmdline_user_args():
		authoring_fixture=true
		Motion._manifest=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
		Motion._loaded=true
		output_dir="res://assets/art/action_v5/hoe_east/skeleton_02/sequence/evidence/"
	if not Motion.has_clip("hero","hoe","right"): push_error("No authored east clip; cannot capture approval evidence"); quit(1); return
	root.size=Vector2i(960,540)
	root.content_scale_size=Vector2i(960,540)
	var game:=root.get_node("Game")
	game.save_override="user://hoe_pilot_%d/state.json"%OS.get_process_id()
	var gallery: Node=load("res://tests/hoe_pilot_gallery.gd").new()
	root.add_child(gallery)
	await process_frame
	hashes=_hashes()
	DirAccess.make_dir_recursive_absolute(output_dir+"frames")
	gallery.strip=true
	gallery.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(output_dir+"strip.png")
	gallery.strip=false
	var fps:=30
	for frame: int in range(180):
		gallery.review_seconds=float(frame)/fps
		gallery.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		# Magnify the already-quantized logical1x pixels. Drawing the body at
		# height188 would resample native art differently and hide raster loss.
		var logical_frame: Image=root.get_texture().get_image()
		gallery.zoom_texture=ImageTexture.create_from_image(logical_frame.get_region(Rect2i(177,230,96,100)))
		gallery.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(output_dir+"frames/frame_%04d.png"%frame)
	var report: Dictionary={"scope":"Authoring fixture uses production Main.draw_semantic_action and genuine idle; phases driven explicitly, no gameplay input or independent artistic approval.","logical_resolution":[960,540],"zoom":"4x nearest of the actual logical1x region177,230,96,100, captured after the same phase; not an independent higher-resolution actor draw","native_size":str(DisplayServer.window_get_size()),"renderer":RenderingServer.get_current_rendering_method(),"gpu":RenderingServer.get_video_adapter_name(),"engine":Engine.get_version_info(),"frames":180,"fps":fps,"seconds":6,"failed_draws":gallery.failed_draws,"sources_before":hashes,"sources_after":_hashes(),"hashes_stable":hashes==_hashes(),"personal_save_accessed":false}
	report.in_memory_authoring_fixture=authoring_fixture
	var okay: bool=gallery.failed_draws.is_empty() and report.hashes_stable
	gallery.queue_free()
	await process_frame
	var output:=FileAccess.open(output_dir+"result.json",FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t"))
	output.close()
	print(("PASS" if okay else "FAIL")+": captured authoring gallery; visual review still required")
	quit(0 if okay else 1)

func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in ["res://scripts/main.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd",Motion.MANIFEST_PATH,"res://tests/hoe_pilot_gallery.gd","res://tests/render_hoe_pilot.gd","res://project.godot"]:
		result[path]=FileAccess.get_sha256(path)
	for path: String in Motion.paths("hero"): result[path]=FileAccess.get_sha256(path)
	if authoring_fixture: result[FIXTURE]=FileAccess.get_sha256(FIXTURE)
	return result
