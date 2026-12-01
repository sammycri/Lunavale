extends SceneTree
const HERE="res://assets/art/action_v5/pickaxe_east/trajectory_feasibility/rig_guide03/"
const OUT="res://assets/art/action_v5/pickaxe_east/evidence/rig_guide03/retake02/"
const Renderer=preload("res://scripts/semantic_renderer.gd")
var checks:=0
var failures: Array[String]=[]

func _initialize() -> void:_run.call_deferred()
func check(value: bool,message: String) -> void:
	checks+=1
	if not value:failures.append(message);push_error(message)

func hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in [HERE+"gallery.gd",HERE+"render.gd",
		"res://assets/art/action_v5/pickaxe_east/trajectory_feasibility/candidate_profile.gd",
		"res://assets/art/action_v5/pickaxe_east/grip_revision_02/contact_body/contact_body.png",
		"res://assets/art/action_v5/pickaxe_east/static_01/pickaxe_starter_east.png",
		"res://assets/art/action_v5/pickaxe_east/grip_revision_02/geometry_analysis.json",
		"res://assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/source_original.png",
		"res://assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/candidate_geometry.json",
		"res://docs/evidence/e1_mining_stroke_candidate_20261021/pilot05/headless_result.json",
		"res://scripts/main.gd","res://scripts/mining_stroke.gd","res://scripts/work_intent.gd",
		"res://scripts/semantic_renderer.gd","res://scripts/resource_geometry.gd",
		"res://assets/art/action_v5/manifest.json","res://assets/art/motion_v5/catalog.json","res://project.godot"]:
		result[path]=FileAccess.get_sha256(path)
	return result

func frame(gallery: Node) -> Image:
	gallery.zooms.clear();gallery.queue_redraw()
	await process_frame;await RenderingServer.frame_post_draw
	var first:=root.get_texture().get_image()
	for i: int in range(3):gallery.zooms.append(ImageTexture.create_from_image(first.get_region(Rect2i(112+320*i,165,96,80))))
	gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
	return root.get_texture().get_image()

func _run() -> void:
	var headless:=DisplayServer.get_name()=="headless"
	var before:=hashes()
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	var gallery: Node=load(HERE+"gallery.gd").new();root.add_child(gallery)
	check(gallery.near_contact>0,"Frozen near-contact provenance loaded")
	for phase: float in [0,.08,.16,.18,.2,.3,.35,.5]:
		var parts: Array=gallery._parts(phase)
		var validity:=Renderer._equipment_segments({"rect":Rect2(0,0,40,56),"segments":parts})
		check(validity.valid,"Every guide partition completely covers the exact source")
		var sample: Dictionary=gallery._pose_for_phase(Vector2(160.25,235.25),phase)
		check(not sample.is_empty(),"Shared immutable hypothesis03 samples successfully")
	if headless:
		gallery.queue_free();await process_frame
		print(("PASS" if failures.is_empty() else "FAIL")+": %d guide preflight checks"%checks)
		quit(0 if failures.is_empty() else 1);return
	DisplayServer.window_move_to_foreground()
	DirAccess.make_dir_recursive_absolute(OUT+"frames")
	DirAccess.make_dir_recursive_absolute(OUT+"stills")
	var stills: Array[Dictionary]=[]
	for phase: float in [0,.08,.16,.18,.2,.3,.35,.5]:
		gallery.explicit_phase=phase
		var image: Image=await frame(gallery)
		var path: String="stills/phase_%03d.png"%roundi(phase*1000)
		image.save_png(OUT+path)
		stills.append({"path":path,"phase":phase,"samples":gallery.draw_records.duplicate(true)})
	gallery.explicit_phase=-1
	var timeline: Array[Dictionary]=[]
	for i: int in range(180):
		gallery.seconds=float(i)/30
		var image: Image=await frame(gallery)
		image.save_png(OUT+"frames/%05d.png"%i)
		check(DisplayServer.window_is_focused(),"Guide capture remains focused")
		timeline.append({"frame":i,"seconds":gallery.seconds,"samples":gallery.draw_records.duplicate(true),"focused":DisplayServer.window_is_focused()})
	for error: String in gallery.errors:check(false,error)
	var after:=hashes();check(before==after,"Captured guide sources remain frozen")
	var output:=FileAccess.open(OUT+"result.json",FileAccess.WRITE)
	output.store_string(JSON.stringify({"checks":checks,"failures":failures,"sources_before":before,"sources_after":after,
		"frames":timeline,"stills":stills,"near_contact":gallery.near_contact,"ore_offset":str(gallery.ore_offset),
		"scope":"Independent rigid visual hypothesis03 guide. Fixed E11 body is silhouette/density reference, not authored moving arms. Whole-body empty/near compositions use actual tool/body/resource ordering; diagnostic uses explicitly clipped head/trunk/legs reference and x-ray joints. No normal Main/input/gameplay/hand/cycle/publication approval.",
		"core_reference_rects":[[0,0,64,28],[24,28,14,17],[0,45,64,19]],
		"partition_rule":"phase<.2 entire tool behind; .2.. .3 source rows0..13 front, .3.. .35 rows0..23 front, >=.35 rows0..32 front. Remaining rows behind. Same transform and bitmap, complete nonoverlapping coverage.",
		"personal_save_accessed":false,"generation_cost":0,"usd":0},"\t")+"\n")
	output.close();gallery.queue_free();await process_frame
	print(("PASS" if failures.is_empty() else "FAIL")+": %d rigid guide checks; visual review required"%checks)
	quit(0 if failures.is_empty() else 1)
