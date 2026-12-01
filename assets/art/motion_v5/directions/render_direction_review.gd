extends SceneTree
const Motion=preload("res://scripts/actor_motion_catalog.gd")
const BASE="res://assets/art/motion_v5/directions/"
var direction:="south"
var selection:="south"

func _initialize() -> void: _run.call_deferred()

func _hashes(path: String, candidate: Dictionary) -> Dictionary:
	var result: Dictionary={}
	for source: String in [path,"res://scripts/main.gd","res://scripts/actor_motion_catalog.gd","res://scripts/art_library.gd",Motion.MANIFEST_PATH,Motion.ACTIONS_PATH,Motion.REFINEMENTS_PATH,BASE+"direction_gallery.gd",BASE+"render_direction_review.gd"]:
		result[source]=FileAccess.get_sha256(source)
	for frame: Dictionary in candidate.clip.frames:
		result[str(frame.path)]=FileAccess.get_sha256(str(frame.path))
	var neutral: Dictionary=Motion.visual("hero").states.idle[str(candidate.motion_direction)]
	for frame: Dictionary in neutral.frames: result[str(frame.path)]=FileAccess.get_sha256(str(frame.path))
	for frame: Dictionary in Motion.visual("hero").states.run[str(candidate.motion_direction)].frames:
		result[str(frame.path)]=FileAccess.get_sha256(str(frame.path))
	return result

func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--direction="): selection=argument.trim_prefix("--direction=")
		if argument.begins_with("--selection="): selection=argument.trim_prefix("--selection=")
	direction=selection.get_slice("/",0)
	if direction not in ["south","south-east","north-east","north","north-west","west","south-west"]:
		push_error("Explicit supported direction required"); quit(1); return
	if selection!=direction and selection!=direction+"/retry_02":
		push_error("Explicit safe attempt required"); quit(1); return
	var path:=BASE+selection+"/candidate.json"
	if DisplayServer.get_name()=="headless" or not FileAccess.file_exists(path):
		push_error("A GPU and authored directional candidate are required"); quit(1); return
	var candidate: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
	if not candidate is Dictionary or candidate.get("direction","")!=direction:
		push_error("Candidate direction mismatch"); quit(1); return
	for frame: Dictionary in candidate.clip.frames:
		if not ResourceLoader.exists(str(frame.path),"Texture2D") or not load(str(frame.path)) is Texture2D:
			push_error("Import candidate textures before capture: "+str(frame.path)); quit(1); return
	root.size=Vector2i(960,540)
	root.content_scale_size=Vector2i(960,540)
	var gallery: Node=load(BASE+"direction_gallery.gd").new()
	root.add_child(gallery)
	gallery.install(candidate)
	var before:=_hashes(path,candidate)
	var out:="res://assets/art/motion_v5/evidence/directions/"+selection+"/"
	DirAccess.make_dir_recursive_absolute(out+"frames")
	gallery.strip=true
	gallery.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out+"strip_1x.png")
	gallery.strip=false
	for frame: int in range(90):
		gallery.review_seconds=float(frame)/30.0
		gallery.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(out+"frames/%05d.png"%frame)
	var after:=_hashes(path,candidate)
	var report: Dictionary={"scope":"Main.draw_character at47 logical px; explicit in-memory dash clip override only, production motion catalog untouched. Stationary finite-action art bench, not input/controller/collision/performance/platform or independent artistic approval.","direction":direction,"frames":90,"fps":30,"logical_resolution":[960,540],"candidate":candidate,"sources_before":before,"sources_after":after,"sources_stable":before==after,"personal_save_accessed":false,"gpu":RenderingServer.get_video_adapter_name()}
	var output:=FileAccess.open(out+"result.json",FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t")+"\n")
	output.close()
	Motion.reload()
	gallery.queue_free()
	await process_frame
	print(("PASS" if before==after else "FAIL")+": "+direction+" art bench captured; independent review required")
	quit(0 if before==after else 1)
