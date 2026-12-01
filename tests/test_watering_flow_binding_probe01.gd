extends SceneTree
## Value-only REAL private flow adapter versus accepted Source contact_expected. No Main,
## action, actor movement, Game call, target occupant, range or SOURCE landing repair. The private flow endpoint clamp is the only adapted value.
const Binding=preload("res://scripts/review/watering_flow_binding01.gd")
const Source=preload("res://scripts/review/watering_family8x4_source02.gd")
const Work=preload("res://scripts/work_intent.gd")
const Grid=preload("res://scripts/world_grid.gd")
const PROFILE="res://assets/art/action_v6/watering_family8x4_source01/profile_pending01.json"
const PROFILE_SHA="644c05f704d0a6a3ff90c21b40117c619b6c02bd3e90d121a29fb2baaffe28dd"
const SOURCE_GATE="res://docs/evidence/e1_watering_diagonal_materials_20261030/independent_source32_review03/review03.json"
const SOURCE_GATE_SHA="dfe8ba23f00b0a8b3ab81e5942fc2f89046ce29fe1890833bba475b1bfac8458"
const FREEZE="res://docs/evidence/e1_watering_family32_Main_20261030/flow_binding_probe01/source_freeze01.json"
const DIRECTIONS=["right","down_right","down","down_left","left","up_left","up","up_right"]
const VECTORS={"right":Vector2.RIGHT,"down_right":Vector2(Work.DIAGONAL,Work.DIAGONAL),"down":Vector2.DOWN,"down_left":Vector2(-Work.DIAGONAL,Work.DIAGONAL),"left":Vector2.LEFT,"up_left":Vector2(-Work.DIAGONAL,-Work.DIAGONAL),"up":Vector2.UP,"up_right":Vector2(Work.DIAGONAL,-Work.DIAGONAL)}
const OFFSETS=[.125,16.0,31.875]
var output_root: String=""
var checks: int=0
var failures: Array[String]=[]
var textures: Dictionary={}
var source_loads: int=0
func _initialize() -> void:_run.call_deferred()
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:failures.append(label);push_error(label)
func xy(v: Vector2) -> Array:return [v.x,v.y]
func cell(v: Vector2i) -> Array:return [v.x,v.y]
func texture(path: String) -> Texture2D:
	if not textures.has(path):
		var image: Image=Image.new()
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:return null
		textures[path]=ImageTexture.create_from_image(image);source_loads+=1
	return textures[path]
func main_nodes() -> Array[String]:
	var result: Array[String]=[]
	for node: Node in root.get_children():
		var script: Script=node.get_script() as Script
		if script!=null and script.resource_path=="res://scripts/main.gd":result.append(str(node.name))
		if node.name=="Main" and not str(node.name) in result:result.append(str(node.name))
	return result
func hashes(pins: Dictionary) -> Dictionary:
	var result: Dictionary={}
	for path: String in pins:result[path]=FileAccess.get_sha256(path)
	result[FREEZE]=FileAccess.get_sha256(FREEZE)
	return result
func finish(report: Dictionary,code: int) -> void:
	report["checks"]=checks;report["failures"]=failures
	var file: FileAccess=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file==null:push_error("Cannot write own probe report");quit(2);return
	file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("WATER TARGET CELL PURE PROBE | cases="+str(report.get("case_count",0))+" | mismatches="+str(report.get("mismatch_count",0))+" | failures="+str(failures.size()))
	quit(code)
func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--target-cell-probe-only":continue
		if arg.begins_with("--evidence-root=") and output_root.is_empty():output_root=arg.trim_prefix("--evidence-root=")
		else:push_error("Only optional probe-only flag and one evidence root");quit(2);return
	if output_root.is_empty():output_root="res://test-results/watering_target_cell_probe_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	var frozen: Variant=JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	if not frozen is Dictionary or not frozen.get("pins") is Dictionary:check(false,"Finite probe freeze required");finish({"setup_aborted":true},2);return
	var before: Dictionary=hashes(frozen.pins)
	for path: String in frozen.pins:check(before[path]==frozen.pins[path],"Pinned probe source "+path)
	check(FileAccess.get_sha256(PROFILE)==PROFILE_SHA and FileAccess.get_sha256(SOURCE_GATE)==SOURCE_GATE_SHA,"Accepted profile and source32 gate literal")
	var nodes_before: Array[String]=main_nodes();check(nodes_before.is_empty(),"No Main instantiated before value-only probe")
	if not failures.is_empty():finish({"setup_aborted":true},2);return
	var source: RefCounted=Source.new()
	if not source.configure(texture):check(false,"Accepted source configure "+str(source.error));finish({"setup_aborted":true},2);return
	var samples_before: PackedByteArray=var_to_bytes(source.samples)
	var raw_before: PackedByteArray=var_to_bytes(source.raw)
	var rows: Array[Dictionary]=[]
	var mismatches: Array[Dictionary]=[]
	var changed_count: int=0
	var unchanged_count: int=0
	var inside_count: int=0
	var maximum_delta: float=0
	var by_direction: Dictionary={}
	for direction: String in DIRECTIONS:
		by_direction[direction]={"cases":0,"mismatches":0}
		for ox: float in OFFSETS:
			for oy: float in OFFSETS:
				var origin: Vector2=Vector2(20*32,20*32)+Vector2(ox,oy)
				var heading: Vector2=Work.heading(VECTORS[direction])
				var preview: Dictionary=Work.preview(origin,heading)
				var pose: Dictionary=source.prepare(direction,.5,origin,47,0)
				check(not preview.is_empty() and pose.get("valid",false),"Actual pure preview/source prepare "+direction+" "+str([ox,oy]))
				if preview.is_empty() or not pose.get("valid",false):continue
				var source_before: PackedByteArray=var_to_bytes(pose)
				var bound: Dictionary=Binding.bind(preview,pose)
				check(bound.get("valid",false),"Real private presentation binding validates")
				if not bound.get("valid",false):continue
				var restored: Dictionary=bound.flow_pose.duplicate(true);restored["contact_expected"]=pose.contact_expected
				check(var_to_bytes(pose)==source_before and restored==pose,"Real adapter leaves every source/body/equipment field literal")
				check(Grid.cell_at(bound.flow_landing_world)==preview.cell and Grid.cell_at(bound.flow_landing_projected)==preview.cell,"Real adapter world/projected landing lies in captured tile at unchanged actor frame")
				if Grid.cell_at(bound.flow_landing_world)==preview.cell:inside_count+=1
				if bound.zero_delta:
					unchanged_count+=1;check(bound.flow_landing_projected==pose.contact_expected,"Zero delta retains accepted projected landing EXACTLY")
				else:changed_count+=1
				maximum_delta=maxf(maximum_delta,Vector2(bound.flow_visual_delta).length())
				var landing: Vector2=pose.contact_expected
				var current: Vector2i=Grid.cell_at(origin)
				var captured: Vector2i=preview.cell
				var landing_cell: Vector2i=Grid.cell_at(landing)
				var work_cell: Vector2i=Grid.cell_at(preview.work_point)
				var mismatch: bool=captured!=landing_cell
				check(preview.origin==origin and preview.heading==heading,"Pure Work values do not alter supplied origin/heading")
				check(Vector2(preview.work_point).distance_to(origin+heading*25)<.001 and landing.distance_to(Vector2(preview.work_point))<.001,"Literal source landing remains native Q25; mismatch is cell policy, not repaired geometry")
				var row: Dictionary={"direction":direction,"offset":[ox,oy],"origin":xy(origin),"heading":xy(heading),"current_cell":cell(current),"captured_target_cell":cell(captured),"work_point":xy(preview.work_point),"work_point_cell":cell(work_cell),"source_contact_expected":xy(landing),"source_contact_cell":cell(landing_cell),"captured_target_center":xy(Grid.center(captured)),"mismatch":mismatch,"landing_in_current_cell":landing_cell==current,"source_minus_work_point_distance":landing.distance_to(Vector2(preview.work_point)),"source_frame":pose.frame,"tier":0,"pose_source_dataset":pose.source_dataset,"scope":"Values only; no actual action/actor/terrain/occupant/range/cost/saved progress mutation"}
				row["flow_landing_world"]=xy(bound.flow_landing_world);row["flow_landing_cell"]=cell(bound.flow_landing_cell)
				row["flow_landing_projected"]=xy(bound.flow_landing_projected);row["flow_visual_delta"]=xy(bound.flow_visual_delta)
				row["zero_delta"]=bound.zero_delta;row["source_body_equipment_unchanged"]=restored==pose
				rows.append(row);by_direction[direction].cases+=1
				if mismatch:mismatches.append(row.duplicate(true));by_direction[direction].mismatches+=1
	check(rows.size()==72,"Eight named headings times three-by-three offsets yields72complete rows")
	check(inside_count==72 and changed_count==48 and unchanged_count==24,"Real adapter72inside/48changed/24literal, no source or native target mutation")
	check(samples_before==var_to_bytes(source.samples) and raw_before==var_to_bytes(source.raw),"Accepted source samples/profile remain value-identical")
	check(source_loads==93 and source.snapshot().configure_count==1,"Accepted source configured once with93strong native PNG references")
	var nodes_after: Array[String]=main_nodes();check(nodes_after.is_empty() and nodes_after==nodes_before,"Probe ended without instantiating Main")
	var after: Dictionary=hashes(frozen.pins);check(before==after,"All probe/source hashes unchanged")
	finish({"schema":"lv_watering_flow_binding_pure_probe01","scope":"Value-only72case diagnostic. Work.preview/Source.contact_expected/Grid.cell_at called directly; no Main, actions, actor movement, Game calls, occupant lookup, landing fix or publication.","case_count":rows.size(),"mismatch_count":mismatches.size(),"adapted_inside_count":inside_count,"adapted_changed_count":changed_count,"adapted_unchanged_count":unchanged_count,"maximum_visual_delta":maximum_delta,"by_direction":by_direction,"cases":rows,"mismatches":mismatches,"source_cache":source.snapshot(),"sources_before":before,"sources_after":after,"Main_nodes_before":nodes_before,"Main_nodes_after":nodes_after,"Main_instantiated":false,"actions_executed":false,"actor_moved":false,"landing_changed":true,"landing_change_scope":"Flow presentation only through real shared adapter; accepted Source contact_expected/body/equipment unchanged","profile_changed":false,"normal_publication":false,"visual_decision_required":true,"mismatch_is_not_auto_test_failure":"Differences are preserved as observations for Root decision before Main32 freeze. Only Root-authorized flow endpoint clamp is exercised; source and gameplay policy remain literal. Native Main/capture gate still required."},0 if failures.is_empty() else 1)
