extends SceneTree
const HERE="res://assets/art/action_v5/pickaxe_north/hair_identity_revision01/"
const OLD="res://assets/art/action_v5/pickaxe_north/cycle_pilot01/"
const OUT="res://assets/art/action_v5/pickaxe_north/hair_identity_revision01/evidence/main_comparison/"

func _initialize() -> void:_run.call_deferred()

func hashes() -> Dictionary:
	var result: Dictionary={}
	for name: String in ["contact_body.png","contact_base.png","contact_rear_arms.png","primary_arm.png","secondary_arm.png","patch_recipe.json","changes.json","source_audit.json","fixture.json","gallery.gd","render.gd"]:result[HERE+name]=FileAccess.get_sha256(HERE+name)
	for id: String in ["phase000","phase008","phase020","phase028945"]:
		for name: String in ["fixture.json","contract.json","contact_base.png","contact_rear_arms.png","contact_body.png"]:
			var path:=OLD+"poses/"+id+"/"+name;result[path]=FileAccess.get_sha256(path)
	for path: String in [OLD+"gallery_four.gd","res://scripts/main.gd","res://scripts/art_library.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://scripts/mining_pose.gd","res://scripts/mining_stroke.gd","res://scripts/work_intent.gd","res://scripts/resource_geometry.gd","res://assets/art/action_v5/manifest.json","res://assets/art/motion_v5/catalog.json","res://project.godot","res://assets/art/action_v5/pickaxe_north/static_01/pickaxe_starter_north.png","res://assets/art/action_v5/pickaxe_north/rig_candidate03/candidate_profile.gd","res://assets/art/action_v5/pickaxe_north/rig_candidate03/trajectory.json","res://assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/source_original.png"]:result[path]=FileAccess.get_sha256(path)
	return result

func _run() -> void:
	var before:=hashes();var checks:=0;var failures: Array=[]
	DirAccess.make_dir_recursive_absolute(OUT)
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	var gallery: Node=load(HERE+"gallery.gd").new();root.add_child(gallery)
	var maximum_primary:=0.0
	for fx: int in range(8):
		for fy: int in range(8):
			var at:=Vector2(330+fx/8.0,205+fy/8.0)
			var value: Dictionary=gallery.inspected(1,at);checks+=1
			if not value.valid:failures.append({"at":str(at),"reason":value.reason_code});continue
			maximum_primary=maxf(maximum_primary,value.primary_error)
	if DisplayServer.get_name()!="headless":
		for path: String in before:
			var snapshot:=OUT+"source_snapshot/"+path.trim_prefix("res://")
			DirAccess.make_dir_recursive_absolute(snapshot.get_base_dir());DirAccess.copy_absolute(path,snapshot)
		DisplayServer.window_move_to_foreground()
		for comparison: bool in [false,true]:
			gallery.comparison=comparison;gallery.guides=false;gallery.queue_redraw()
			await process_frame;await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(OUT+("head_comparison_1x.png" if comparison else "four_milestones_1x.png"))
			checks+=1
			if not DisplayServer.window_is_focused():failures.append({"reason":"window not focused"})
	var after:=hashes();checks+=2
	if before!=after:failures.append({"reason":"source changed"})
	if not gallery.errors.is_empty():failures.append_array(gallery.errors)
	var file:=FileAccess.open(OUT+("headless_result.json" if DisplayServer.get_name()=="headless" else "result.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify({"scope":"Only phase.08 hair revision, proportional same Main/binder staticfourbench and0/retained08/revised08 comparison. No newbodycycle/temporalcoverage/contactmatrix/normalpublication.","checks":checks,"failures":failures,"maximum_primary_error_phase008":maximum_primary,"fractional_origins_phase008":64,"sources_before":before,"sources_after":after,"sources_stable":before==after,"other_phases_unchanged":true,"overhead016_drawn":false,"included":0,"usd":0,"shared_balance":"846before/after; prior847->846 belongs to coordination stop_south includedjob, not this free revision."},"\t")+"\n")
	file.close();gallery.queue_free();await process_frame
	print(("PASS" if failures.is_empty() else "FAIL")+": phase.08 hair static comparison only, "+str(checks)+"checks; identity review pending")
	quit(0 if failures.is_empty() else 1)
