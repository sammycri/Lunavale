extends SceneTree
## Explicit real-profile static capture, independent of gameplay/acceptance.
const Pilot=preload("res://scripts/review/mining_east_pilot.gd")
const Work=preload("res://scripts/work_intent.gd")
const ReviewSource=preload("res://tests/mining_east_review_source.gd")
const Gallery=preload("res://tests/mining_east_static_gallery.gd")
var textures: Dictionary={}
var profile_path:=""
var output_root:="res://test-results/mining_east_pilot_static"
var profile: Dictionary={}

func _initialize() -> void: _run.call_deferred()
func _texture(path: String) -> Texture2D:
	if not textures.has(path): textures[path]=load(path)
	return textures[path] as Texture2D
func _hashes() -> Dictionary:
	var hashes: Dictionary={}
	for path: String in ["res://scripts/review/mining_east_pilot.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://scripts/work_intent.gd","res://tests/mining_east_review_source.gd","res://tests/mining_east_static_gallery.gd","res://tests/render_mining_east_static.gd","res://project.godot",profile_path]: hashes[path]=FileAccess.get_sha256(path)
	for path: String in profile.get("source_hashes",{}): hashes[path]=FileAccess.get_sha256(path)
	return hashes

func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--pilot-profile="): profile_path=argument.trim_prefix("--pilot-profile=")
		if argument.begins_with("--evidence-root="): output_root=argument.trim_prefix("--evidence-root=")
	if DisplayServer.get_name()=="headless": push_error("Static source gallery needs a renderer");quit(1);return
	var read: Dictionary=ReviewSource.read(profile_path)
	if not read.valid: push_error("Static gallery refused: "+str(read.reason_code));quit(1);return
	profile=read.profile
	var before:=_hashes()
	var pilot:=Pilot.new()
	var configured: Dictionary=pilot.configure(profile,Work.capture(Vector2.ZERO,Vector2.RIGHT,"stone","pickaxe",0,1),Callable(self,"_texture"))
	if not configured.valid: push_error("Static gallery profile invalid: "+str(configured.reason_code));quit(1);return
	root.size=Vector2i(1100,600);root.content_scale_size=Vector2i(1100,600)
	var gallery:=Gallery.new();gallery.configure(pilot);root.add_child(gallery)
	await process_frame;gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(output_root)
	var image: Image=root.get_texture().get_image()
	var saved: bool=not image.is_empty() and image.save_png(output_root+"/static_native_and_47.png")==OK
	var after:=_hashes()
	var report: Dictionary={"profile_path":profile_path,"pilot_id":profile.get("pilot_id",""),"image":output_root+"/static_native_and_47.png","saved":saved,"failures":gallery.failures.duplicate(),"samples":gallery.observations.duplicate(true),"sources_before":before,"sources_after":after,"hashes_stable":before==after,"personal_save_accessed":false,"scope":"Five real source poses drawn with production SemanticRenderer, body reference height56 (source64x64 at scale1) and game height47 (scale47/56), same rigid tool and metadata. Fixed presentation feet per column/row, generous margin for raised tool. Not Main gameplay, no action clock/contact proof, no continuous animation or artistic acceptance. Synthetic/repeated-idle fixture refused before loading."}
	var okay: bool=saved and gallery.failures.is_empty() and gallery.observations.size()==10 and before==after
	gallery.queue_free();await process_frame
	var file:=FileAccess.open(output_root+"/report.json",FileAccess.WRITE)
	if file: file.store_string(JSON.stringify(report,"\t"));file.close()
	else: okay=false;push_error("Cannot write static gallery report")
	print("%s: real-profile five-key static gallery at56 and47; artistic acceptance excluded"%["PASS" if okay else "FAIL"])
	quit(0 if okay else 1)
