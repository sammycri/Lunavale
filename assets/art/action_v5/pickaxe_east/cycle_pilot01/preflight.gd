extends SceneTree
## Densely samples the REAL immutable path and REAL authored source palms.
## Each phase tests the four extreme rounded body/tool-relative placements;
## these span all independent fractional actor X/Y origins, not just integer feet.
const HERE="res://assets/art/action_v5/pickaxe_east/cycle_pilot01/"
const OUT="res://assets/art/action_v5/pickaxe_east/evidence/cycle_pilot01/"
const Stroke=preload("res://scripts/mining_stroke.gd")
const Profile=preload("res://assets/art/action_v5/pickaxe_east/trajectory_feasibility/candidate_profile.gd")
const Work=preload("res://scripts/work_intent.gd")
var images: Dictionary={}
func _initialize() -> void:_run.call_deferred()
func sources() -> Dictionary:
	var paths: Array[String]=[HERE+"fixture.json",HERE+"gallery.gd",HERE+"preflight.gd",HERE+"build_fixture.py"]
	var fixture: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(HERE+"fixture.json"))
	for frame: Dictionary in fixture.actors.hero.families.pickaxe.directions.right.frames:
		for layer: Dictionary in frame.layers:
			if str(layer.path) not in paths:paths.append(str(layer.path))
	for path: String in ["res://scripts/main.gd","res://scripts/art_library.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://scripts/mining_pose.gd","res://scripts/mining_stroke.gd","res://scripts/work_intent.gd","res://scripts/resource_geometry.gd","res://scripts/production_kit_catalog.gd","res://project.godot","res://assets/art/action_v5/manifest.json","res://assets/art/motion_v5/catalog.json","res://assets/art/action_v5/pickaxe_east/static_01/gallery.gd","res://assets/art/action_v5/pickaxe_east/prefix_plan01/gallery.gd","res://assets/art/action_v5/pickaxe_east/static_01/pickaxe_starter_east.png","res://assets/art/action_v5/pickaxe_east/trajectory_feasibility/candidate_profile.gd","res://assets/art/action_v5/pickaxe_east/preparation_phase020/source_body11.png","res://assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/source_original.png"]:
		if path not in paths:paths.append(path)
	var result: Dictionary={}
	for path: String in paths:result[path]=FileAccess.get_sha256(path)
	return result
func palm_pixels(sample: Dictionary, key: String) -> bool:
	var point: Vector2=sample.sockets[key]
	for layer: Dictionary in sample.layers:
		var path: String=layer.path
		if not images.has(path):
			var image:=Image.new();image.load_png_from_buffer(FileAccess.get_file_as_bytes(path));images[path]=image
		var image: Image=images[path]
		for pixel: Vector2i in [Vector2i(point.floor()),Vector2i(point.round())]:
			var color:=image.get_pixelv(pixel)
			if color.a>.99 and color.r>.65 and color.g>.25 and color.g<.9 and color.b<.7:return true
	return false
func _run() -> void:
	var before:=sources()
	var fixture: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(HERE+"fixture.json"))
	var frames: Array=fixture.actors.hero.families.pickaxe.directions.right.frames
	var gallery: Node=load(HERE+"gallery.gd").new();root.add_child(gallery);gallery.install(fixture)
	var phases: Array[float]=[]
	for index: int in range(4001):phases.append(index*.000125)
	for frame: Dictionary in frames:
		for offset: float in [-.0000001,0.0,.0000001]:
			var value: float=float(frame.start_phase)+offset
			if value>=0 and value<=.5 and value not in phases:phases.append(value)
	phases.sort()
	var stroke:=Stroke.capture(Profile.profile(),Work.capture(Vector2.ZERO,Vector2.RIGHT,"dense_coverage","pickaxe",0))
	var failures: Array=[];var observations:=0;var worst_primary:=0.0;var worst_secondary:=0.0;var worst_tip:=0.0
	var cell_counts: Dictionary={};var source_palms: Array=[]
	for frame: Dictionary in frames:
		gallery.exact_phase=float(frame.start_phase)
		var sample: Dictionary=gallery.main_pose(Vector2(365.25,350.25)).get("sample",{})
		var p:=not sample.is_empty() and palm_pixels(sample,"primary_hand")
		var s:=not sample.is_empty() and palm_pixels(sample,"secondary_hand")
		source_palms.append({"frame":source_palms.size(),"primary_real_skin":p,"secondary_real_skin":s})
		if not p or not s:failures.append({"source_frame":source_palms.size()-1,"reason":"missing_real_palm_pixel"})
	for phase: float in phases:
		var rigid:=Stroke.sample(stroke,phase*.42)
		var native:=Vector2(32,60)+Vector2(rigid.origin)/Stroke.SCALE
		var scaled:=native*Stroke.SCALE
		var fraction:=Vector2(fposmod(scaled.x,1),fposmod(scaled.y,1))
		var low:=-fraction*.5;var high:=(Vector2.ONE-fraction)*.5
		if fraction.x<.000001:high.x=low.x
		if fraction.y<.000001:high.y=low.y
		for delta: Vector2 in [Vector2(low.x,low.y),Vector2(low.x,high.y),Vector2(high.x,low.y),Vector2(high.x,high.y)]:
			var at:=Vector2(300,300)+Vector2(32,60)*Stroke.SCALE+delta
			gallery.exact_phase=phase
			var bound: Dictionary=gallery.main_pose(at)
			observations+=1
			if bound.is_empty():
				if failures.size()<100:failures.append({"phase":phase,"reason":"Main_bind_unavailable"})
				continue
			var prepared:=SemanticRenderer.prepare(bound.sample,bound.equipment,at,47)
			if not prepared.valid:
				if failures.size()<100:failures.append({"phase":phase,"frame":bound.sample.frame,"reason":prepared.reason_code})
				continue
			var resolved:=SemanticRenderer.resolve_commands(prepared.commands,Callable(gallery.art,"motion_texture"))
			if resolved.size()!=prepared.commands.size() and failures.size()<100:failures.append({"phase":phase,"reason":"atomic_source_resolution_failed"})
			worst_primary=maxf(worst_primary,float(prepared.primary_error))
			if bound.sample.sockets.secondary_active:worst_secondary=maxf(worst_secondary,float(prepared.secondary_error))
			var actual:=Stroke.sample(gallery.active_mining_stroke,phase*.42)
			worst_tip=maxf(worst_tip,Vector2(prepared.working_edge).distance_to(actual.tip))
			if bool(bound.sample.sockets.secondary_active)!=(phase>=.2) and failures.size()<100:failures.append({"phase":phase,"reason":"secondary_activation_not_exact20"})
			var index: String=str(bound.sample.frame);cell_counts[index]=int(cell_counts.get(index,0))+1
	var contact: Dictionary=gallery.first_contact(Vector2(515.25,350.25))
	var after:=sources();var stable:=before==after
	var okay: bool=failures.is_empty() and stable and gallery.errors.is_empty() and worst_primary<=2 and worst_secondary<=2 and worst_tip<.708 and cell_counts.size()==frames.size() and not contact.is_empty()
	DirAccess.make_dir_recursive_absolute(OUT)
	var result:=FileAccess.open(OUT+"dense_result.json",FileAccess.WRITE)
	result.store_string(JSON.stringify({"scope":"Real Main.semantic_action_pose + MiningPose.bind + SemanticRenderer.prepare/atomic loaded-source resolution. Fixed source sockets at every dense phase and interval boundary±epsilon; four extreme body/tool rounding placements span all fractional feet coordinates. No temporal/input/art acceptance.","okay":okay,"phase_samples":phases.size(),"observations":observations,"phase_step":.000125,"boundary_epsilon":.0000001,"worst_primary":worst_primary,"worst_active_secondary":worst_secondary,"worst_dynamic_tip":worst_tip,"cell_counts":cell_counts,"real_source_palms":source_palms,"first_contact_phase":float(contact.get("elapsed",-1))/.42,"contact":str(contact),"failures":failures,"gallery_errors":gallery.errors,"sources_before":before,"sources_after":after,"sources_stable":stable,"graphical":false,"normal_publication":false,"included_cost":0,"usd":0},"\t")+"\n");result.close()
	gallery.queue_free();await process_frame
	print(("PASS"if okay else"FAIL")+": dense actual-source Main/binder: %d observations, primary%.5f secondary%.5f tip%.5f, failures%d"%[observations,worst_primary,worst_secondary,worst_tip,failures.size()])
	quit(0 if okay else 1)
