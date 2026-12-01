extends SceneTree
const BASE="res://assets/art/kit_v1/mineral_revision_20261021/material_family_pilot04b/"
const Motion=preload("res://scripts/actor_motion_catalog.gd")
func _initialize() -> void: _run.call_deferred()
func _hashes() -> Dictionary:
	var result: Dictionary={}
	var paths: Array[String]=[BASE+"family_visuals.json",BASE+"comparison_gallery.gd",BASE+"render_comparison.gd","res://scripts/main.gd","res://scripts/art_library.gd","res://scripts/actor_motion_catalog.gd","res://scripts/equipment_visuals.gd","res://scripts/visual_space.gd","res://scripts/production_kit_catalog.gd","res://scripts/resource_geometry.gd","res://project.godot",Motion.MANIFEST_PATH,Motion.ACTIONS_PATH,Motion.REFINEMENTS_PATH,"res://assets/art/dirt.png","res://assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/source_original.png","res://assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/recipe_01.json","res://assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/candidate_geometry.json"]
	var family: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(BASE+"family_visuals.json"))
	for kind: String in family.order:
		for key: String in ["path","recipe","source_manifest"]:
			paths.append(str(family.materials[kind][key]))
	for frame: Dictionary in Motion.visual("hero").states.idle.down.frames: paths.append(str(frame.path))
	for path: String in paths:
		assert(FileAccess.file_exists(path),"Missing watched file "+path)
		result[path]=FileAccess.get_sha256(path)
	return result
func _run() -> void:
	if DisplayServer.get_name()=="headless": push_error("GPU required"); quit(1); return
	root.size=Vector2i(960,540); root.content_scale_size=Vector2i(960,540)
	var family: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(BASE+"family_visuals.json"))
	for kind: String in family.order:
		var data: Dictionary=family.materials[kind]
		if FileAccess.get_sha256(str(data.path))!=data.sha256: push_error("Source hash "+kind); quit(1); return
	var before:=_hashes()
	var gallery: Node=load(BASE+"comparison_gallery.gd").new()
	root.add_child(gallery)
	var captures: Array[Dictionary]=[]
	for stage: int in range(2):
		gallery.labelled=stage==0; gallery.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var picture:=root.get_texture().get_image()
		var name: String=["family_1x.png","family_unlabelled_1x.png"][stage]
		if picture.save_png(BASE+"evidence/"+name)!=OK: push_error("Capture write"); quit(1); return
		captures.append({"name":name,"size":[picture.get_width(),picture.get_height()],"new_geometry_compiled":false,"labels":stage==0})
	var after:=_hashes()
	var report: Dictionary={"scope":"Art-only four original minerals with actual Main.draw_character47; all material texture rectangles use identical native Main.draw_mineral white/nearest/rounding math. Fixed visual anchors20,33/scale47/56 only. Current mine1 floor sampling/tint and neutral unchanged. No new resource profile compiled/configured/installed, World/controller/input/save/contact or normal catalog publication.","captures":captures,"sources_before":before,"sources_after":after,"hashes_stable":before==after,"new_geometry_compiled":false,"personal_save_accessed":false,"renderer":RenderingServer.get_current_rendering_method(),"gpu":RenderingServer.get_video_adapter_name(),"hero_positions":[[70,200],[70,405]],"mineral_positions_rows":[[[260,200],[460,200],[660,200],[860,200]],[[260,405],[460,405],[660,405],[860,405]]],"order":family.order}
	var output:=FileAccess.open(BASE+"evidence/result.json",FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t")); output.close()
	gallery.queue_free(); await process_frame
	print(("PASS" if before==after else "FAIL")+": family art comparison; no physical/publication approval")
	quit(0 if before==after else 1)
