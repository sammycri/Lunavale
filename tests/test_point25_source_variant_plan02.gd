extends SceneTree
const Point25=preload("res://scripts/review/point25_operation_plan02.gd")
const VariantPlan=preload("res://scripts/review/point25_source_variant_plan01.gd")
const FREEZE="res://docs/evidence/e1_point25_source_variants_20261030/source_freeze02.json"
var checks := 0
var failures: Array[String]=[]
var output := ""
func _initialize() -> void:_run.call_deferred()
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:failures.append(label);push_error(label)
func request(origin: Vector2,view: String,tier: int=0) -> Dictionary:
	return {"input_schema":Point25.INPUT_SCHEMA,"origin":origin,"view":view,"region":"variant_data_only","family":"pickaxe","tier":tier,"sequence":1}
func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--evidence-root=") and output.is_empty():output=arg.trim_prefix("--evidence-root=")
		else:quit(2);return
	if not output.begins_with("res://test-results/") or ".." in output or DirAccess.dir_exists_absolute(output):quit(2);return
	DirAccess.make_dir_recursive_absolute(output)
	var frozen: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	for path: String in frozen.pins:check(FileAccess.get_sha256(path)==frozen.pins[path],"Finite source before "+path)
	var seen: Dictionary={}
	var geometries := 0
	var min_margin := INF
	var max_nominal_error := 0.0
	for base: int in [-32,0,640]:
		for fx: float in [0.0,0.125,3.0,6.0,9.0,15.5,26.0,29.0,31.875]:
			for fy: float in [0.0,0.125,3.0,6.0,9.0,15.5,26.0,29.0,31.875]:
				for view: String in Point25.VIEWS:
					var raw: Dictionary=request(Vector2(base+fx,base+fy),view)
					var plan: Dictionary=Point25.capture(raw)
					var variant: Dictionary=VariantPlan.capture(plan,raw)
					if not variant.get("valid",false):check(false,"Valid Point25 has finite source candidate");continue
					geometries+=1
					seen[variant.slot]=true
					var cell: Vector2i=plan.visual_plan.cell
					var low_x: float=cell.x*32.0+6.0
					var low_y: float=cell.y*32.0+6.0
					var high_x: float=cell.x*32.0+26.0
					var high_y: float=cell.y*32.0+26.0
					check(variant.cell==cell and variant.effect_cell==plan.effect_selection.cell,"Source never changes selected cell")
					check(variant.point_x>=low_x and variant.point_x<=high_x and variant.point_y>=low_y and variant.point_y<=high_y,"Authored point stays in selected cell core")
					check(variant.variant.x in [-1,0,1] and variant.variant.y in [-1,0,1] and variant.index==(variant.variant.y+1)*3+variant.variant.x+1,"Exactly nine finite source slots")
					check(variant.offset_x==plan.visual_plan.offset_x+variant.variant.x*6.0 and variant.offset_y==plan.visual_plan.offset_y+variant.variant.y*6.0,"Source coefficients are own fixed view offsets, no dynamic body shift")
					check(absf(variant.nominal_focus_error_x)<=6 and absf(variant.nominal_focus_error_y)<=6,"Explicit bounded nominal-focus difference")
					check(VariantPlan.validate(variant,plan,raw),"Own exact value snapshot validates")
					var margin: float=minf(minf(variant.point_x-cell.x*32.0,(cell.x+1)*32.0-variant.point_x),minf(variant.point_y-cell.y*32.0,(cell.y+1)*32.0-variant.point_y))
					min_margin=minf(min_margin,margin);max_nominal_error=maxf(max_nominal_error,float(variant.nominal_focus_error))
	# Target all three P bands explicitly. The first generic fraction sample
	# covers55slots, so it is not a complete nine-slot coverage witness.
	for base: int in [-32,0,640]:
		for ix: float in [0.5,16.0,31.5]:
			for iy: float in [0.5,16.0,31.5]:
				for view_index: int in range(8):
					var offset: Array[float]=Point25._offset(view_index)
					var raw_band: Dictionary=request(Vector2(base+ix-offset[0],base+iy-offset[1]),str(Point25.VIEWS[view_index]))
					var plan_band: Dictionary=Point25.capture(raw_band)
					var choice: Dictionary=VariantPlan.capture(plan_band,raw_band)
					check(choice.get("valid",false),"Targeted band source exists")
					if not choice.get("valid",false):continue
					geometries+=1;seen[choice.slot]=true
					check(choice.variant==Vector2i(1 if ix<6 else -1 if ix>26 else 0,1 if iy<6 else -1 if iy>26 else 0),"All nine distinct P-band choices witnessed")
	check(geometries==2160 and seen.size()==72,"All eight views and all nine slots actually covered")
	var raw: Dictionary=request(Vector2(14.3223295211792,14.3223295211792),"down_right")
	var plan: Dictionary=Point25.capture(raw)
	var first: Dictionary=VariantPlan.capture(plan,raw)
	check(first.cell==Vector2i.ZERO and first.variant==Vector2i(-1,-1),"Known projected-P boundary retains scalar cell and safe source slot")
	for tier: int in [1,2,3]:
		var other_raw: Dictionary=request(raw.origin,"down_right",tier);other_raw["occupant"]={"id":"not_retained"}
		var other: Dictionary=VariantPlan.capture(Point25.capture(other_raw),other_raw)
		check(other.slot==first.slot and other.point_x==first.point_x and other.point_y==first.point_y,"Tier/extra occupant do not select pose geometry")
	raw["pointer_world"]=Vector2(900,700);plan=Point25.capture(raw)
	var refused: Dictionary=VariantPlan.capture(plan,raw)
	check(refused.valid and not refused.effect_accepted and refused.effect_cell==null,"Free source candidate never grants refused pointer an effect")
	var forged: Dictionary=refused.duplicate(true);forged["effect_accepted"]=true
	check(not VariantPlan.validate(forged,plan,raw),"Forged effect flag rejected")
	forged=refused.duplicate(true);forged["cell"]=Vector2i(50,50)
	check(not VariantPlan.validate(forged,plan,raw),"Forged source cell rejected")
	var altered: Dictionary=plan.duplicate(true);altered["visual_plan"]["point_x"]=0.0
	check(not VariantPlan.capture(altered,raw).valid,"Altered plan cannot choose a new source")
	check(not VariantPlan.capture({},raw).valid,"Missing plan refuses explicitly")
	for path: String in frozen.pins:check(FileAccess.get_sha256(path)==frozen.pins[path],"Finite source after "+path)
	var file:=FileAccess.open(output+"/report01.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"schema":"lv_point25_nine_source_slots_data01","checks":checks,"failures":failures,"geometries":geometries,"distinct_source_slots":seen.size(),"observed_min_scalar_cell_margin":min_margin,"observed_max_nominal_focus_error":max_nominal_error,"source_assets_exist":false,"art_contact_or_runtime_approved":false,"normal_publication":false,"E1_complete":false},"\t",true,true));file.close()
	print(JSON.stringify({"checks":checks,"failures":failures.size(),"geometries":geometries,"slots":seen.size()}));quit(0 if failures.is_empty() else 1)
