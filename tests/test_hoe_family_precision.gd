extends SceneTree
## Pure finite quantization study. No Main, target fitting, Game mutations,
## viewport, export or production publication. Root runs this opt-in script.
const Motion=preload("res://scripts/semantic_motion.gd")
const Renderer=preload("res://scripts/semantic_renderer.gd")
const DIRECTIONS: Array[String]=["right","down","up"]
const TIERS: Array[String]=["starter","copper","iron","lunar"]
const VECTORS={"right":Vector2.RIGHT,"down":Vector2.DOWN,"up":Vector2.UP}
## The crop is the authored render canvas. S/N preserve their larger input
## cells in the source atlas; those cells are never used as body destinations.
const NATIVE={
	"right":{"canvas":Vector2(64,64),"pivot":Vector2(32,60),"source_cell":Vector2(64,64),"source_crop":Rect2(0,0,64,64),"columns":5},
	"down":{"canvas":Vector2(64,64),"pivot":Vector2(32,60),"source_cell":Vector2(96,112),"source_crop":Rect2(16,12,64,64),"columns":4},
	"up":{"canvas":Vector2(64,64),"pivot":Vector2(32,58),"source_cell":Vector2(96,112),"source_crop":Rect2(16,14,64,64),"columns":4},
}
const BASES: Array[Vector2]=[Vector2.ZERO,Vector2(-1,-1),Vector2(800,688),Vector2(-800,-688),Vector2(800,-688),Vector2(-800,688)]
var profile_path:=""
var output_root:=""
var freeze_path:=""
var raw: Dictionary={}
var freeze: Dictionary={}
var images: Dictionary={}
var sources_before: Dictionary={}
var normal_before: Dictionary={}
var summaries: Array[Dictionary]=[]
var checks:=0
var failed_checks:=0
var preparations:=0
var failures: Array[String]=[]
var failure_examples: Array[Dictionary]=[]

func _initialize() -> void: _run.call_deferred()
func _check(ok: bool, label: String) -> void:
	checks+=1
	if not ok:
		failed_checks+=1
		if failures.size()<40: failures.append(label);push_error(label)
func _xy(value: Vector2) -> Array: return [value.x,value.y]
func _pair_equals(value: Variant,expected: Vector2) -> bool:
	if not value is Array or value.size()!=2: return false
	if typeof(value[0]) not in [TYPE_INT,TYPE_FLOAT] or typeof(value[1]) not in [TYPE_INT,TYPE_FLOAT]: return false
	return Vector2(float(value[0]),float(value[1]))==expected
func _rect_equals(value: Variant,expected: Rect2) -> bool:
	if not value is Array or value.size()!=4: return false
	return _pair_equals([value[0],value[1]],expected.position) and _pair_equals([value[2],value[3]],expected.size)
func _remember(path: String) -> void:
	if not sources_before.has(path): sources_before[path]=FileAccess.get_sha256(path)

func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--profile="): profile_path=argument.trim_prefix("--profile=")
		if argument.begins_with("--evidence-root="): output_root=argument.trim_prefix("--evidence-root=")
	if profile_path.is_empty() or not profile_path.begins_with("res://") or ".." in profile_path or not FileAccess.file_exists(profile_path):
		push_error("Pure hoe precision requires an explicit own --profile=res://...json");quit(1);return
	if output_root.is_empty(): output_root="res://test-results/hoe-family-precision_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root):
		push_error("Use a new project-local precision evidence directory");quit(1);return
	var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(profile_path))
	if not parsed is Dictionary: push_error("Hoe precision profile is not an object");quit(1);return
	raw=parsed
	freeze_path=profile_path.get_base_dir()+"/source_freeze.json"
	if FileAccess.file_exists(freeze_path):
		var historical: Variant=JSON.parse_string(FileAccess.get_file_as_string(freeze_path))
		if historical is Dictionary: freeze=historical
	for path: String in [profile_path,freeze_path,"res://tests/test_hoe_family_precision.gd","res://tests/test_hoe_family_current.gd","res://tests/test_semantic_motion.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd",Motion.MANIFEST_PATH,"res://scripts/main.gd","res://scripts/action_definitions.gd","res://scripts/work_intent.gd","res://scripts/resource_geometry.gd","res://scripts/mining_family_catalog.gd","res://assets/art/action_v6/mining_publication.json","res://project.godot"]: _remember(path)
	if not _preflight(): _finish(true);return
	Motion.reload();normal_before=Motion._manifest.duplicate(true)
	Motion._manifest=raw.duplicate(true);Motion._loaded=true
	_check(Renderer.REFERENCE_HEIGHT==56.0 and Renderer.GRIP_TOLERANCE==2.0,"Literal native height56 and grip limit2 remain unchanged")
	for direction: String in DIRECTIONS:
		var clip: Dictionary=raw.actors.hero.families.hoe.directions[direction]
		for tier: int in range(4):
			for key: int in range(15):
				var phase: float=clip.frames[key].start_phase
				var sample: Dictionary=Motion.sample("hero","hoe",direction,phase)
				_check(not sample.is_empty() and int(sample.get("frame",-1))==key and float(sample.get("phase",-1))==phase,"Every authored start decodes its own unchanged phase/key")
				if sample.is_empty(): continue
				var equipment: Dictionary=Motion.equipment("hoe",tier,str(sample.tool.view_id))
				_check(not equipment.is_empty(),"Own exact direction/tier equipment exists")
				if equipment.is_empty(): continue
				if not _source_regions(sample,equipment): continue
				var sample_before: Dictionary=sample.duplicate(true)
				var equipment_before: Dictionary=equipment.duplicate(true)
				for height: float in [47.0,56.0]: _sweep(sample,equipment,direction,tier,key,height)
				_check(sample==sample_before and equipment==equipment_before,"Precision study never rewrites palms/tool/native registration or geometry")
		var endpoint: Dictionary=Motion.sample("hero","hoe",direction,1.0)
		_check(int(endpoint.get("frame",-1))==14 and endpoint==Motion.sample("hero","hoe",direction,1.1),"Source endpoint remains14 without wrapping or retiming")
	for direction: String in ["left","up_right","up_left","down_right","down_left"]: _check(not Motion.has_clip("hero","hoe",direction),"Unproduced directions stay absent, without mirroring: "+direction)
	_check(Motion.equipment("hoe",4,"right_east").is_empty(),"An unproduced fifth tier remains absent")
	_check(summaries.size()==360,"Complete finite study has15keys x3views x4tiers x2heights")
	Motion.reload()
	_check(Motion._manifest==normal_before,"Normal SemanticMotion manifest restored exactly after memory-only preview")
	_finish(false)

func _preflight() -> bool:
	var initial_failures: int=failed_checks
	_check(raw.get("schema_version")==1 and raw.get("duration_seconds")==0.420 and raw.get("contact_seconds")==0.210,"Candidate preserves own420/210ms contract")
	var actors: Variant=raw.get("actors")
	if not actors is Dictionary or not actors.get("hero") is Dictionary or not actors.hero.get("families") is Dictionary or not actors.hero.families.get("hoe") is Dictionary:
		_check(false,"Own hero/hoe structure is present");return false
	var directions: Variant=actors.hero.families.hoe.get("directions")
	if not directions is Dictionary:
		_check(false,"Own partial direction map exists");return false
	_check(directions.size()==3,"Source is exactly the three own produced views, not a promised eight-view family")
	for direction: String in DIRECTIONS:
		var value: Variant=directions.get(direction)
		if not value is Dictionary: _check(false,"Missing declared direction:"+direction);continue
		var clip: Dictionary=value
		var native: Dictionary=NATIVE[direction]
		_check(_pair_equals(clip.get("canvas"),native.canvas) and _pair_equals(clip.get("pivot"),native.pivot) and _pair_equals(clip.get("registration_offset"),Vector2.ZERO) and clip.get("scale_height")==56 and clip.get("frames") is Array and clip.get("frames",[]).size()==15,"Every view retains its literal64px render crop, authored pivot and15poses at reference56:"+direction)
		if not clip.get("frames") is Array: continue
		var previous:=-1.0
		for key: int in range(clip.frames.size()):
			var frame: Dictionary=clip.frames[key]
			var phase: float=frame.get("start_phase",-1)
			_check(phase>=0 and phase<=1 and phase>previous,"Authored key starts remain finite ordered one-shot data")
			previous=phase
			_check(frame.get("tool") is Dictionary and frame.tool.get("visible") is bool and frame.get("sockets") is Dictionary and frame.sockets.get("secondary_active") is bool,"Authored visibility and secondary applicability are literal bool flags")
			var cell_origin: Vector2=Vector2(key%int(native.columns),floori(float(key)/float(native.columns)))*Vector2(native.source_cell)
			var expected_crop:=Rect2(cell_origin+Rect2(native.source_crop).position,Vector2(native.canvas))
			for layer: Dictionary in frame.get("layers",[]):
				_check(_rect_equals(layer.get("rect"),expected_crop),"Each source retains its literal own atlas cell and64px crop:"+direction+"/K"+str(key))
	var equipment: Variant=raw.get("equipment")
	_check(equipment is Dictionary and equipment.get("hoe") is Dictionary,"Own hoe equipment map exists")
	if equipment is Dictionary and equipment.get("hoe") is Dictionary:
		_check(equipment.hoe.size()==4,"Own equipment has exactly four produced material tiers")
		for tier: String in TIERS: _check(equipment.hoe.get(tier) is Dictionary,"Own tier exists:"+tier)
	var hashes: Variant=raw.get("source_hashes")
	if not hashes is Dictionary or hashes.is_empty(): _check(false,"Candidate has an explicit nonempty source hash index");return false
	for path: String in hashes:
		_remember(path)
		var valid: bool=path.begins_with("res://assets/art/") and path.ends_with(".png") and ".." not in path and FileAccess.file_exists(path) and FileAccess.get_sha256(path)==str(hashes[path])
		_check(valid,"Exact own original PNG hash:"+path)
		if not valid: continue
		var image:=Image.new()
		var decoded: int=image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))
		_check(decoded==OK and image.get_width()>0 and image.get_height()>0,"Own PNG decodes without imported/source substitutions:"+path)
		if decoded==OK: images[path]=image
	_check(freeze.get("sources") is Array and not freeze.get("sources",[]).is_empty(),"Historical source-freeze index exists")
	for row: Dictionary in freeze.get("sources",[]):
		var path: String=row.get("path","")
		_remember(path)
		_check(FileAccess.file_exists(path) and FileAccess.get_sha256(path)==str(row.get("sha256","")),"Historical pre-family source stays immutable:"+path)
	return failed_checks==initial_failures

func _source_regions(sample: Dictionary, equipment: Dictionary) -> bool:
	var valid:=true
	for layer: Dictionary in sample.layers:
		var image: Image=images.get(str(layer.path))
		var ok: bool=image!=null and Rect2(Vector2.ZERO,Vector2(image.get_size())).encloses(layer.rect)
		_check(ok,"Decoded body region belongs to its hashed original PNG")
		valid=valid and ok
	var tool_image: Image=images.get(str(equipment.path))
	var tool_ok: bool=tool_image!=null and Rect2(Vector2.ZERO,Vector2(tool_image.get_size())).encloses(equipment.rect)
	_check(tool_ok,"Decoded tool region belongs to the exact hashed tier/view source")
	return valid and tool_ok

func _fractions(body_offset: float, tool_offset: float) -> Array[float]:
	var result: Array[float]=[]
	for n: int in range(16): result.append(float(n)/16.0)
	# Boundary probes are chosen from the fixed authored transforms, before any
	# preparation result is observed. No successful/failing pose is repositioned.
	for offset: float in [body_offset,tool_offset]:
		var threshold: float=fposmod(0.5-offset,1.0)
		for side: float in [-0.001,0.0,0.001]:
			var fraction: float=fposmod(threshold+side,1.0)
			if fraction not in result: result.append(fraction)
	return result

func _sweep(sample: Dictionary,equipment: Dictionary,direction: String,tier: int,key: int,height: float) -> void:
	var factor: float=height/56.0
	var visible: bool=sample.tool.visible
	var secondary_active: bool=sample.sockets.secondary_active
	var registration: Vector2=sample.registration_offset
	var pivot: Vector2=sample.pivot
	var canvas: Vector2=sample.canvas
	var body_offset: Vector2=(registration-pivot)*factor
	var tool_offset: Vector2=(registration+Vector2(sample.tool.origin)-pivot)*factor
	var xs: Array[float]=_fractions(body_offset.x,tool_offset.x)
	var ys: Array[float]=_fractions(body_offset.y,tool_offset.y)
	var expected_size:=Vector2(54,54) if height==47.0 else Vector2(64,64)
	# Bound each rounding error plus the known size-quantization contribution;
	# this is an inequality, not an expected copy of Renderer.prepare's origin.
	var anchor_budget: Vector2=Vector2(0.5,0.5)+pivot.abs()*(expected_size/canvas-Vector2.ONE*factor).abs()
	var summary: Dictionary={"direction":direction,"tier":TIERS[tier],"tier_index":tier,"key":key,"height":height,"phase":sample.phase,"tool_view":sample.tool.view_id,"tool_visible":visible,"secondary_active":secondary_active,"primary_checked":visible,"secondary_checked":visible and secondary_active,"grip_tolerance":2.0,
		"native_canvas":_xy(canvas),"native_source_cell":_xy(NATIVE[direction].source_cell),"native_source_crop":[Rect2(NATIVE[direction].source_crop).position.x,Rect2(NATIVE[direction].source_crop).position.y,64,64],"native_pivot":_xy(pivot),"native_registration":_xy(registration),"native_primary":_xy(sample.sockets.primary_hand),"native_secondary":_xy(sample.sockets.secondary_hand),"native_tool_origin":_xy(sample.tool.origin),"native_tool_rotation":sample.tool.rotation,"equipment_path":equipment.path,"native_grip_primary":_xy(equipment.grip_primary),"native_grip_secondary":_xy(equipment.grip_secondary),
		"fractions_x":xs,"fractions_y":ys,"bases":[] ,"expected_body_size":_xy(expected_size),"ground_anchor_rounding_budget":_xy(anchor_budget),"preparations":0,"valid_preparations":0,"failed_preparations":0,"valid_primary_diagnostic_max":0.0,"valid_secondary_diagnostic_max":0.0,"applicable_primary_max":null,"applicable_secondary_max":null,"ground_anchor_error_max":[0.0,0.0],"contact_plane_error_max":0.0,"first_failure":null}
	if visible: summary.applicable_primary_max=0.0
	if visible and secondary_active: summary.applicable_secondary_max=0.0
	var label: String="%s/%s/K%d/%dpx"%[direction,TIERS[tier],key,int(height)]
	for base: Vector2 in BASES:
		summary.bases.append(_xy(base))
		for x: float in xs:
			for y: float in ys:
				var feet:=base+Vector2(x,y)
				var prepared: Dictionary=Renderer.prepare(sample,equipment,feet,height)
				preparations+=1;summary.preparations+=1
				_check(prepared.valid,"Fixed-source preparation must remain valid: "+label)
				if not prepared.valid:
					summary.failed_preparations+=1
					var failure: Dictionary={"direction":direction,"tier":TIERS[tier],"key":key,"height":height,"feet":_xy(feet),"reason_code":prepared.get("reason_code",""),"tool_visible":visible,"secondary_active":secondary_active}
					if summary.first_failure==null: summary.first_failure=failure
					if failure_examples.size()<40: failure_examples.append(failure)
					continue
				summary.valid_preparations+=1
				_check(is_equal_approx(float(prepared.scale),factor),"Scale remains47/56 or native1; never fits the grip:"+label)
				var primary: float=prepared.primary_error
				var secondary: float=prepared.secondary_error
				summary.valid_primary_diagnostic_max=maxf(summary.valid_primary_diagnostic_max,primary)
				summary.valid_secondary_diagnostic_max=maxf(summary.valid_secondary_diagnostic_max,secondary)
				_check(not visible or (primary<=2.0 and (not secondary_active or secondary<=2.0)),"Literal2px applies only to the visible tool and active hands:"+label)
				if visible: summary.applicable_primary_max=maxf(summary.applicable_primary_max,primary)
				if visible and secondary_active: summary.applicable_secondary_max=maxf(summary.applicable_secondary_max,secondary)
				var body_count:=0
				var tool_count:=0
				var first_body:=Rect2()
				for command: Dictionary in prepared.commands:
					if command.kind=="body":
						var destination: Rect2=command.destination
						if body_count==0: first_body=destination
						body_count+=1
						_check(destination.size==expected_size and destination==first_body and destination.position==destination.position.round(),"All body layers preserve one fixed pixel rectangle:"+label)
						var projected_feet: Vector2=destination.position+pivot*destination.size/canvas-registration*factor
						var error: Vector2=(projected_feet-feet).abs()
						summary.ground_anchor_error_max=[maxf(summary.ground_anchor_error_max[0],error.x),maxf(summary.ground_anchor_error_max[1],error.y)]
						_check(error.x<=anchor_budget.x+0.0001 and error.y<=anchor_budget.y+0.0001,"Declared feet remain inside analytical raster rounding budget:"+label)
					elif command.kind=="equipment":
						tool_count+=1
						_check(is_equal_approx(float(command.factor),factor) and float(command.rotation)==float(sample.tool.rotation),"Tool keeps its fixed authored rotation and scale:"+label)
				_check(body_count==sample.layers.size() and (tool_count>0)==visible,"Hidden tools stay hidden; all declared body partitions remain:"+label)
				var canonical_contact: Vector2=feet+Vector2(VECTORS[direction])*(25.0*height/47.0)
				var contact_error: float=Vector2(prepared.contact_expected).distance_to(canonical_contact)
				summary.contact_plane_error_max=maxf(summary.contact_plane_error_max,contact_error)
				_check(contact_error<=0.0002,"Ground contact convention preserves direction/reach without a target:"+label)
	summaries.append(summary)

func _finish(refused: bool) -> void:
	var after: Dictionary={}
	for path: String in sources_before: after[path]=FileAccess.get_sha256(path)
	_check(sources_before==after,"Originals, source freeze, code, project and normal catalog bytes remain intact")
	var report: Dictionary={"schema_version":1,"profile_path":profile_path,"profile_sha256":sources_before.get(profile_path),"source_freeze":freeze_path,"refused_before_sampling":refused,"checks":checks,"failed_checks":failed_checks,"failures":failures,"failure_examples":failure_examples,"preparations":preparations,"key_tier_height_groups":summaries,"sources_before":sources_before,"sources_after":after,"hashes_stable":sources_before==after,"normal_manifest_restored":not refused and Motion._manifest==normal_before,
		"scope":"Pure opt-in finite precision study of own15poses xE/S/N x4tiers at47/56.1/16 fractions plus exact/adjacent fixed rounding thresholds at zero/negative-near-zero and four signed ordinary world quadrants. No Main, simulation, target fitting, retiming, art mutation, publication, capture or exports. Height56 is native inspection, not a new gameplay scale. Source alpha hashes/regions establish provenance, not artistic acceptance. Hidden/inactive grip errors are diagnostic; applicable visible errors retain literal2px. Worst valid metrics are not maxima over failed preparations. Finite samples are not a universal proof. Only aggregate key/tier/height rows and at most40failure examples are retained."}
	DirAccess.make_dir_recursive_absolute(output_root)
	var file:=FileAccess.open(output_root+"/report.json",FileAccess.WRITE)
	if file: file.store_string(JSON.stringify(report,"\t"));file.close()
	else: _check(false,"Write unique precision report")
	print("%s: %d own hoe precision checks; %d preparations; %d groups; %d failed checks"%["PASS" if failed_checks==0 else "FAIL",checks,preparations,summaries.size(),failed_checks])
	quit(0 if failed_checks==0 else 1)
