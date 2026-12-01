extends SceneTree
const BASE="res://assets/art/kit_v1/mineral_revision_20261021/copper_pilot01/"
const Geometry=preload("res://scripts/resource_geometry.gd")
const Catalog=preload("res://scripts/production_kit_catalog.gd")
const Motion=preload("res://scripts/actor_motion_catalog.gd")
func _initialize() -> void: _run.call_deferred()
func _hashes() -> Dictionary:
	var result: Dictionary={}
	var paths: Array[String]=[BASE+"candidate_geometry.json",BASE+"source_original.png",BASE+"comparison_gallery.gd",BASE+"render_comparison.gd","res://scripts/main.gd","res://scripts/resource_geometry.gd","res://scripts/production_kit_catalog.gd","res://scripts/art_library.gd","res://scripts/actor_motion_catalog.gd","res://scripts/visual_space.gd","res://project.godot",Catalog.PATH,Motion.MANIFEST_PATH,Motion.ACTIONS_PATH,Motion.REFINEMENTS_PATH,"res://assets/art/dirt.png"]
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
	var candidate: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(BASE+"candidate_geometry.json"))
	var proposed:=originals.duplicate(true); proposed.copper=candidate
	var before:=_hashes()
	var gallery: Node=load(BASE+"comparison_gallery.gd").new()
	root.add_child(gallery)
	var outcomes: Array[Dictionary]=[]
	for stage: int in range(3):
		var install:=Geometry.configure_profiles(originals if stage==0 else proposed)
		if not install.valid: push_error(str(install)); quit(1); return
		gallery.label_text="Cobre atual" if stage==0 else "Piloto novo / não aprovado"
		gallery.show_mineral_geometry=stage==2
		gallery.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var image:=root.get_texture().get_image()
		var name: String=["old_1x.png","candidate_1x.png","candidate_geometry_1x.png"][stage]
		image.save_png(BASE+"evidence/"+name)
		outcomes.append({"name":name,"active_profile":Geometry.profile("copper"),"source_hash":FileAccess.get_sha256(str(Geometry.profile("copper").source))})
	Geometry.configure_profiles(originals)
	var after:=_hashes()
	var report: Dictionary={"scope":"Stationary art comparison via actual Main.draw_mineral/draw_character47px. Only process-memory candidate profile for rendering, no World/controller/contact test or catalog writes. Original four real definitions restored after capture. Not production integration or art/physical acceptance.","captures":outcomes,"pane_resolution":[480,540],"sources_before":before,"sources_after":after,"hashes_stable":before==after,"personal_save_accessed":false,"renderer":RenderingServer.get_current_rendering_method(),"gpu":RenderingServer.get_video_adapter_name()}
	var output:=FileAccess.open(BASE+"evidence/result.json",FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t")); output.close()
	gallery.queue_free(); await process_frame
	print(("PASS" if before==after else "FAIL")+": native copper art comparison; no physical/product approval")
	quit(0 if before==after else 1)
