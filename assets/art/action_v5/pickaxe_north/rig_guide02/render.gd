extends SceneTree
const HERE="res://assets/art/action_v5/pickaxe_north/rig_guide02/"
const OUT="res://assets/art/action_v5/pickaxe_north/evidence/rig_guide02/"
const Stroke=preload("res://scripts/mining_stroke.gd")
const Work=preload("res://scripts/work_intent.gd")
const Profile=preload("res://assets/art/action_v5/pickaxe_north/rig_guide02/candidate_profile.gd")
var checks:=0
var failures: Array[String]=[]

func _initialize() -> void:_run.call_deferred()
func check(value: bool,message: String) -> void:
	checks+=1
	if not value:failures.append(message);push_error(message)

func hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in [HERE+"gallery.gd",HERE+"render.gd",HERE+"trajectory.json",HERE+"candidate_profile.gd",
		"res://assets/art/action_v5/pickaxe_north/static_01/pickaxe_starter_north.png",
		"res://assets/art/action_v5/pickaxe_north/static_01/tool_contract.json",
		"res://assets/art/action_v5/pickaxe_north/static_01/view_proposal.json",
		"res://assets/art/motion_v3/hero/idle/up/00.png","res://assets/art/motion_v3/catalog.json",
		"res://assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/source_original.png",
		"res://assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/candidate_geometry.json",
		"res://scripts/mining_stroke.gd","res://scripts/work_intent.gd","res://scripts/main.gd",
		"res://scripts/semantic_renderer.gd","res://scripts/resource_geometry.gd",
		"res://assets/art/action_v5/pickaxe_east/trajectory_feasibility/candidate_profile.gd",
		"res://project.godot"]:
		result[path]=FileAccess.get_sha256(path)
	return result

func frame(gallery: Node) -> Image:
	gallery.zooms.clear();gallery.queue_redraw()
	await process_frame;await RenderingServer.frame_post_draw
	var first:=root.get_texture().get_image()
	for i: int in range(4):gallery.zooms.append(ImageTexture.create_from_image(first.get_region(Rect2i(72+240*i,160,96,96))))
	gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
	return root.get_texture().get_image()

func _run() -> void:
	var headless:=DisplayServer.get_name()=="headless"
	var before:=hashes()
	var stroke:=Stroke.capture(Profile.profile(),Work.capture(Vector2(100,100),Vector2.UP,"guide_preflight","pickaxe",0))
	check(not stroke.is_empty(),"North fixed profile accepted by shared capture")
	if stroke.is_empty():quit(1);return
	check(float(stroke.duration)==.42 and float(stroke.active_from)==.2 and float(stroke.active_to)==.5,"Family duration and active window preserved")
	check(Stroke.intervals(stroke,0,.16*.42).is_empty(),"Raised preparation remains inert")
	check(Stroke.visibility_probes(stroke,0,.16*.42).is_empty(),"Raised preparation has no visibility/contact probes")
	check(Stroke.intervals(stroke,0,.42).size()==2,"Whole update contains only two active segments")
	check(absf(Stroke.visual_time(stroke,.42,.2*.42))<.000001,"First-node preset reverses prefix to key0")
	check(absf(Stroke.visual_time(stroke,.42))<.000001,"Empty action reverses full prefix to key0")
	for phase: float in [0,.08,.16,.2,.35,.5]:
		var sample:=Stroke.sample(stroke,phase*.42)
		var tip: Vector2=Vector2(sample.origin)+(Vector2(13,11)-Vector2(14,22)).rotated(float(sample.rotation))*Stroke.SCALE
		check(tip.distance_to(sample.tip)<.0001,"Actual rigid source anchor equals sampled physical tip")
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	var gallery: Node=load(HERE+"gallery.gd").new();root.add_child(gallery)
	check(gallery.textures.size()==3,"All three original sources loaded without import mutation")
	if headless:
		for phase: float in [0,.08,.16,.2,.35,.5]:
			gallery.explicit_phase=phase
			for i: int in range(4):
				var sample: Dictionary=gallery.pose_for(gallery.FOOT_CENTERS[i],i)
				check(not sample.is_empty(),"Guide case samples shared north profile")
		gallery.queue_free();await process_frame
		DirAccess.make_dir_recursive_absolute(OUT)
		var file:=FileAccess.open(OUT+"headless_result.json",FileAccess.WRITE)
		file.store_string(JSON.stringify({"checks":checks,"failures":failures,"sources_before":before,"sources_after":hashes(),"scope":"Candidate N guide preflight only, no body/contact/controller approval."},"\t")+"\n");file.close()
		print(("PASS" if failures.is_empty() else "FAIL")+": %d north guide preflight checks"%checks)
		quit(0 if failures.is_empty() else 1);return
	DisplayServer.window_move_to_foreground()
	DirAccess.make_dir_recursive_absolute(OUT+"frames")
	DirAccess.make_dir_recursive_absolute(OUT+"stills")
	var stills: Array[Dictionary]=[]
	for phase: float in [0,.08,.16,.2,.35,.5]:
		gallery.explicit_phase=phase
		var image: Image=await frame(gallery)
		var path: String="stills/phase_%03d.png"%roundi(phase*1000)
		image.save_png(OUT+path)
		stills.append({"path":path,"phase":phase,"samples":gallery.records.duplicate(true)})
	gallery.explicit_phase=-1
	for clock: float in [.24,.30,.36,.42]:
		gallery.explicit_clock=clock
		var image: Image=await frame(gallery)
		var path: String="stills/return_clock_%03d.png"%roundi(clock*1000)
		image.save_png(OUT+path)
		stills.append({"path":path,"clock":clock,"samples":gallery.records.duplicate(true)})
	gallery.explicit_clock=-1
	var timeline: Array[Dictionary]=[]
	for i: int in range(90):
		gallery.seconds=float(i)/30
		var image: Image=await frame(gallery)
		image.save_png(OUT+"frames/%05d.png"%i)
		check(DisplayServer.window_is_focused(),"Guide capture focused")
		for sample: Dictionary in gallery.records:
			check(float(sample.tip_transform_error)<.0001,"Rendered source working point follows exact shared sampled tip")
		timeline.append({"frame":i,"seconds":gallery.seconds,"focused":DisplayServer.window_is_focused(),"samples":gallery.records.duplicate(true)})
	for error: String in gallery.errors:check(false,error)
	var after:=hashes();check(before==after,"All measured guide/reference/normal sources frozen")
	var output:=FileAccess.open(OUT+"result.json",FileAccess.WRITE)
	output.store_string(JSON.stringify({"checks":checks,"failures":failures,"sources_before":before,"sources_after":after,
		"frames":timeline,"stills":stills,"body_source_full_opaque":true,"body_registration":[0,2],"body_pivot":[32,60],
		"source_scale":47.0/56.0,"tool_partitions":"none; complete rigid source behind full body",
		"rig_torso_shift_world_hypothesis":[5,0],"rig_is_not_body_art":true,
		"resource_near_offset":[0,-5.25],"resource_far_offset":[0,-20.25],
		"preset_impacts_are_not_contacts":true,"target_queries":0,"personal_save_accessed":false,
		"scope":"North guide using shared MiningStroke capture/sample/visual_time only; full opaque original idle N reference, no authored body/palms or controller/World/contact/LOS/input/mining acceptance. Correct north resource queue, no source partitions or late overlay. The proposed torso lean exists in diagnostic joints only, not in the unchanged idle bitmap.",
		"generation_cost":0,"usd":0},"\t")+"\n")
	output.close();gallery.queue_free();await process_frame
	print(("PASS" if failures.is_empty() else "FAIL")+": %d north rigid guide checks; independent visual review required"%checks)
	quit(0 if failures.is_empty() else 1)
