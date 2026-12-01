extends SceneTree
const BASE="res://assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/"
const Catalog=preload("res://scripts/production_kit_catalog.gd")
const Geometry=preload("res://scripts/resource_geometry.gd")
const Motion=preload("res://scripts/actor_motion_catalog.gd")
func _initialize() -> void: _run.call_deferred()
func _hashes() -> Dictionary:
	var result: Dictionary={}
	var paths: Array[String]=[BASE+"source_original.png",BASE+"recipe_01.json",BASE+"visual_registration.json",BASE+"comparison_gallery.gd",BASE+"render_comparison.gd","res://scripts/main.gd","res://scripts/resource_geometry.gd","res://scripts/production_kit_catalog.gd","res://scripts/art_library.gd","res://scripts/actor_motion_catalog.gd","res://scripts/visual_space.gd","res://project.godot",Catalog.PATH,Motion.MANIFEST_PATH,Motion.ACTIONS_PATH,Motion.REFINEMENTS_PATH,"res://assets/art/dirt.png"]
	for kind: String in Catalog.MINERAL_IDS:
		var entry:=Catalog.mineral_result(kind)
		paths.append(str(entry.path)); paths.append(str(entry.definition.path))
	for frame: Dictionary in Motion.visual("hero").states.idle.down.frames: paths.append(str(frame.path))
	for path: String in paths: result[path]=FileAccess.get_sha256(path)
	return result
func _run() -> void:
	if DisplayServer.get_name()=="headless": push_error("GPU required"); quit(1); return
	root.size=Vector2i(480,540); root.content_scale_size=Vector2i(480,540)
	var originals: Dictionary={}
	for kind: String in Catalog.MINERAL_IDS: originals[kind]=Catalog.mineral_result(kind).definition
	var install:=Geometry.configure_profiles(originals)
	if not install.valid: push_error(str(install)); quit(1); return
	var before:=_hashes()
	var gallery: Node=load(BASE+"comparison_gallery.gd").new()
	root.add_child(gallery)
	var captures: Array[Dictionary]=[]
	for stage: int in range(2):
		gallery.candidate_view=stage==1; gallery.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var image:=root.get_texture().get_image()
		var name: String=["old_1x.png","candidate_1x.png"][stage]
		var error:=image.save_png(BASE+"evidence/"+name)
		if error!=OK: push_error("capture_save_failed"); quit(1); return
		captures.append({"name":name,"size":[image.get_width(),image.get_height()],"candidate_geometry_compiled":false})
	var after:=_hashes()
	var report: Dictionary={"scope":"Stationary art-only review. Hero uses actual Main.draw_character47. Current mineral uses actual Main.draw_mineral and approved real catalog. Candidate03b uses identical native texture/rectangle/white/nearest/rounding math with explicit visual-only registration. No candidate geometry compiled/configured/installed; no World/controller/save/contact or normal catalog edit.","captures":captures,"pane_resolution":[480,540],"sources_before":before,"sources_after":after,"hashes_stable":before==after,"candidate_geometry_compiled":false,"personal_save_accessed":false,"renderer":RenderingServer.get_current_rendering_method(),"gpu":RenderingServer.get_video_adapter_name()}
	var output:=FileAccess.open(BASE+"evidence/result.json",FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t")); output.close()
	gallery.queue_free(); await process_frame
	print(("PASS" if before==after else "FAIL")+": original art03b comparison; no candidate physical profile")
	quit(0 if before==after else 1)
