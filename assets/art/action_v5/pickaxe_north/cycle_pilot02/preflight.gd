extends SceneTree
const HERE="res://assets/art/action_v5/pickaxe_north/cycle_pilot02/"
const OUT=HERE+"evidence/preflight/"
var checks:=0
var failures: Array=[]
var maximum_primary:=0.0
var maximum_secondary:=0.0
var maximum_tip:=0.0
var cell_results: Dictionary={}

func _initialize() -> void:_run.call_deferred()

func hashes() -> Dictionary:
	var values: Dictionary={}
	var paths: Array=JSON.parse_string(FileAccess.get_file_as_string(HERE+"observed_paths.json"))
	for path: String in paths:
		if FileAccess.file_exists(path):values[path]=FileAccess.get_sha256(path)
	return values

func inspect(gallery: Node,phase: float,at: Vector2,scope: String) -> void:
	var result: Dictionary=gallery.inspected(phase,at);checks+=1
	if not result.valid:
		if failures.size()<100:failures.append({"phase":phase,"at":str(at),"scope":scope,"reason":result.reason_code})
		return
	var value: Dictionary=gallery.semantic_action_pose("hero",at,Vector2.UP,"pickaxe",phase,47,0,true)
	var selected: int=int(value.sample.frame)
	if not cell_results.has(str(selected)):cell_results[str(selected)]={"max_primary":0.0,"max_required_secondary":0.0,"samples":0,"phase_min":phase,"phase_max":phase}
	var row: Dictionary=cell_results[str(selected)];row.samples+=1;row.phase_min=minf(row.phase_min,phase);row.phase_max=maxf(row.phase_max,phase)
	maximum_primary=maxf(maximum_primary,result.primary_error);row.max_primary=maxf(row.max_primary,result.primary_error)
	if bool(value.sample.sockets.secondary_active):
		maximum_secondary=maxf(maximum_secondary,result.secondary_error);row.max_required_secondary=maxf(row.max_required_secondary,result.secondary_error)
	var tip: Vector2=gallery.Stroke.sample(gallery.active_mining_stroke,phase*.42).tip
	var tip_error: float=result.working_edge.distance_to(tip)
	maximum_tip=maxf(maximum_tip,tip_error)
	if tip_error>.708 and failures.size()<100:failures.append({"phase":phase,"reason":"dynamic tip raster error","error":tip_error})

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	var before:=hashes();var gallery: Node=load(HERE+"gallery.gd").new();root.add_child(gallery)
	for i: int in range(gallery.cells.size()):
		var row: Dictionary=gallery.cells[i];var a: float=row.start_phase;var b: float=row.end_phase_exclusive if row.end_phase_exclusive!=null else .5
		var native: Dictionary=gallery.inspected(float(row.pose_phase),Vector2(130.25,275.25))
		checks+=1
		if not native.valid:failures.append({"id":row.id,"reason":"cell nominal prepare refused"})
		else:
			var resolved: Array=gallery.SemanticRendererScript.resolve_commands(native.commands,Callable(gallery.art,"motion_texture"))
			if resolved.size()!=native.commands.size():failures.append({"id":row.id,"reason":"atomic native texture/rect resolution refused"})
		var phases: Array[float]=[a,minf(.5,a+0.00000001),maxf(a,b-0.00000001),b]
		for step: int in range(33):phases.append(lerpf(a,b,step/32.0))
		for phase: float in phases:
			for fx: int in range(8):
				for fy: int in range(8):inspect(gallery,phase,Vector2(130+fx/8.0,275+fy/8.0),"each_interval64fractions")
		if i%8==0:print("N03 interval preflight "+str(i)+"/47")
	# Dense uniform time, plus exact actual-input first-touch extrema, foldedpose,
	# overhead, maximumempty and reached-prefix return mapping.
	for step: int in range(10001):
		var phase:=step/20000.0
		for fraction: Vector2 in [Vector2.ZERO,Vector2(.25,.25),Vector2(.5,.5),Vector2(.875,.875)]:inspect(gallery,phase,Vector2(130,275)+fraction,"dense10001")
	for touch: float in [.3964096949,.4457313120,.5]:
		for step: int in range(145):
			var elapsed:=step/144.0*.42
			gallery.install(Vector2(130.25,275.25))
			var phase: float=gallery.Stroke.visual_time(gallery.active_mining_stroke,elapsed,touch*.42)/.42
			inspect(gallery,phase,Vector2(130.25,275.25),"real_prefix_return_clock")
	var after:=hashes();checks+=2
	if before!=after:failures.append({"reason":"source changed"})
	var out:={"scope":"Dense actual Main.semantic_action_pose -> MiningPose.bind -> SemanticRenderer.prepare, all47held source intervals, body PNG palms audited separately. No alternative binder, no geometryinputmatrix, no temporal artwork acceptance.","checks":checks,"failures":failures,"source_poses":47,"maximum_primary_error":maximum_primary,"maximum_required_secondary_error":maximum_secondary,"maximum_dynamic_tip_raster_error":maximum_tip,"per_cell":cell_results,"sources_before":before,"sources_after":after,"sources_stable":before==after,"time_grid":10001,"interval_fraction_grid":64,"body_source_interpolation":false,"included":0,"usd":0}
	var file:=FileAccess.open(OUT+"result.json",FileAccess.WRITE);file.store_string(JSON.stringify(out,"\t")+"\n");file.close()
	gallery.queue_free();await process_frame
	print(("PASS" if failures.is_empty() else "FAIL")+": N03complete source preflight "+str(checks)+" checks; art/temporal input pending")
	quit(0 if failures.is_empty() else 1)
