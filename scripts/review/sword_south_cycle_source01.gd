extends RefCounted
## Own S/starter source cycle only; no Main, target, HP or logical sweep.
const Render=preload("res://scripts/semantic_renderer.gd")
const Actions=preload("res://scripts/action_definitions.gd")
const Still=preload("res://scripts/review/sword_south_stills_source01.gd")
const FIXTURE="res://assets/art/action_v6/sword_south_cycle01/fixture_source01.json"
const FIXTURE_SHA="a635965038323eefeca4560047c97e460c4569b14dec9c2a9c39bad09a96f350"
const START_MS=[0,16,40,80,120,160,215,280,330]
const DURATION=0.34
const CONTACT=0.12
var valid: bool=false
var error: String="unconfigured"
var loads: int=0
var textures: Dictionary={}
var rows: Array[Dictionary]=[]
var samples: Array[Dictionary]=[]
var equipment: Array[Dictionary]=[]
var base: RefCounted
func _init() -> void:_load_once()
static func number(value: Variant) -> bool:return Still.number(value)
static func integer(value: Variant) -> bool:return Still.integer(value)
static func v(value: Variant) -> Vector2:return Still.v(value)
func _fail(reason: String) -> bool:
	valid=false;error=reason;return false
func texture(path: String) -> Texture2D:return textures.get(path) as Texture2D
func _load_once() -> bool:
	loads+=1
	if loads!=1:return _fail("load_once")
	if FileAccess.get_sha256(FIXTURE)!=FIXTURE_SHA:return _fail("fixture_pin")
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	if not raw is Dictionary or raw.get("schema")!="lv_sword_S_own_cycle01" or raw.get("status")!="pending_native_source_cycle_review":return _fail("source_schema")
	if v(raw.get("canvas"))!=Vector2(64,64) or v(raw.get("pivot"))!=Vector2(32,60) or v(raw.get("registration_offset"))!=Vector2.ZERO or v(raw.get("gear_canvas"))!=Vector2(40,40):return _fail("canonical_registration")
	if not number(raw.get("scale_height")) or float(raw.scale_height)!=56 or not number(raw.get("target_height")) or float(raw.target_height)!=47 or raw.get("direction")!="down" or not integer(raw.get("tier")) or int(raw.tier)!=0:return _fail("density_scope")
	if not integer(raw.get("duration_ms")) or int(raw.duration_ms)!=340 or not integer(raw.get("contact_ms")) or int(raw.contact_ms)!=120 or Actions.duration("sword")!=DURATION or Actions.contact_time("sword")!=CONTACT:return _fail("native_clock")
	if not raw.get("starts_ms") is Array or raw.starts_ms.size()!=9:return _fail("starts")
	for i: int in range(9):
		if not integer(raw.starts_ms[i]) or int(raw.starts_ms[i])!=START_MS[i]:return _fail("start_number")
	if not raw.get("accepted_stills") is Dictionary:return _fail("accepted_stills")
	for pair: Array in [["fixture","sha256"],["reader","reader_sha256"],["gate","gate_sha256"]]:
		var path: Variant=raw.accepted_stills.get(pair[0]);var pin: Variant=raw.accepted_stills.get(pair[1])
		if not path is String or not pin is String or FileAccess.get_sha256(path)!=pin:return _fail("accepted_pin")
	base=Still.new()
	if not base.valid:return _fail("accepted_stills:"+str(base.error))
	for path: String in base.textures:textures[path]=base.textures[path]
	if not raw.get("source_hashes") is Dictionary or raw.source_hashes.size()!=31:return _fail("finite_sources")
	for path: Variant in raw.source_hashes:
		if not path is String or ".." in path or not str(path).ends_with(".png") or not (str(path).begins_with("res://assets/art/action_v6/sword_south_") or path=="res://assets/art/motion_v3/hero/idle/down/00.png") or not raw.source_hashes[path] is String:return _fail("source_path")
		if FileAccess.get_sha256(path)!=str(raw.source_hashes[path]):return _fail("source_hash")
		if not textures.has(path):
			var tex: Texture2D=ResourceLoader.load(path) as Texture2D
			if tex==null or tex.get_size() not in [Vector2(64,64),Vector2(40,40)]:return _fail("source_texture")
			textures[path]=tex
	if not raw.get("rows") is Array or raw.rows.size()!=9:return _fail("nine_keys")
	var used: Dictionary={}
	for index: int in range(9):
		var timed: Variant=raw.rows[index]
		if not timed is Dictionary:return _fail("clock_row")
		for field: String in ["index","start_ms","end_ms","approved_still_index"]:
			if not integer(timed.get(field)):return _fail("clock_number")
		var expected_end: int=START_MS[index+1] if index<8 else 340
		var anchor: int=0 if index==2 else 1 if index==4 else -1
		if int(timed.index)!=index or int(timed.start_ms)!=START_MS[index] or int(timed.end_ms)!=expected_end or int(timed.approved_still_index)!=anchor or not timed.get("tool_visible") is bool or timed.tool_visible!=(index not in [0,8]):return _fail("clock_contract")
		var row: Variant=timed.get("pose")
		if not row is Dictionary or not row.get("id") is String or not integer(row.get("reference_ms")) or int(row.reference_ms)!=START_MS[index]:return _fail("pose_schema")
		if anchor>=0 and row!=base.rows[anchor]:return _fail("approved_still_not_literal")
		for field: String in ["primary_hand","free_hand"]:
			if not v(row.get(field)).is_finite() or not Rect2(0,0,64,64).has_point(v(row[field])):return _fail("body_socket")
		for field: String in ["gear_grip","gear_tip"]:
			if not v(row.get(field)).is_finite() or not Rect2(0,0,40,40).has_point(v(row[field])):return _fail("gear_socket")
		if not row.get("secondary_active") is bool or row.secondary_active or not integer(row.get("tool_depth")) or int(row.tool_depth)!=(-10 if index==7 else 10) or not number(row.get("tool_rotation")) or float(row.tool_rotation)!=0:return _fail("rigid_single_hand")
		if v(row.primary_hand).x>=32 or v(row.free_hand).x<=40:return _fail("right_hand_identity")
		if not row.get("gear_path") is String or not textures.has(row.gear_path) or textures[row.gear_path].get_size()!=Vector2(40,40) or not row.get("layers") is Array or row.layers.size()!=(1 if index in [0,8] else 6):return _fail("layer_schema")
		var layers: Array[Dictionary]=[];var depths: Dictionary={}
		for layer: Variant in row.layers:
			if not layer is Dictionary or not layer.get("path") is String or not textures.has(layer.path) or textures[layer.path].get_size()!=Vector2(64,64) or not integer(layer.get("depth")) or depths.has(int(layer.depth)):return _fail("body_layer")
			depths[int(layer.depth)]=true;used[layer.path]=true
			layers.append({"path":str(layer.path),"rect":Rect2(0,0,64,64),"depth":int(layer.depth)})
		if index in [0,8]:
			if layers[0].path!="res://assets/art/motion_v3/hero/idle/down/00.png" or layers[0].depth!=0:return _fail("idle_not_literal")
		elif not depths.has(0) or not depths.has(20) or not depths.has(30):return _fail("head_palm_identity")
		used[row.gear_path]=true;rows.append(timed.duplicate(true))
		var primary: Vector2=v(row.primary_hand);var grip: Vector2=v(row.gear_grip);var tip: Vector2=v(row.gear_tip);var dataset: String="own_S_sword_cycle01_"+str(index)
		samples.append({"valid":true,"dataset_id":dataset,"family":"sword","direction":"down","canvas":Vector2(64,64),"pivot":Vector2(32,60),"registration_offset":Vector2.ZERO,"scale_height":56.0,"contact_native":primary+tip-grip,"layers":layers,"sockets":{"primary_hand":primary,"secondary_hand":v(row.free_hand),"secondary_active":false},"tool":{"origin":primary,"rotation":0.0,"depth":int(row.tool_depth),"visible":bool(timed.tool_visible)}})
		equipment.append({"valid":true,"dataset_id":dataset,"path":str(row.gear_path),"rect":Rect2(0,0,40,40),"scale_height":56.0,"grip_primary":grip,"grip_secondary":grip,"working_edge":tip})
	if used.size()!=textures.size() or textures.size()!=31:return _fail("finite_used_cache")
	valid=true;error="";return true
static func index_for_elapsed(elapsed: float) -> int:
	if not is_finite(elapsed):return -1
	var index: int=0
	for i: int in range(9):
		if elapsed>=float(START_MS[i])/1000.0:index=i
	return index
func prepare_key(index: Variant,feet: Vector2,height: float=47.0) -> Dictionary:
	if not valid or not integer(index) or int(index)<0 or int(index)>8:return {"valid":false,"reason_code":"unavailable_cycle_key"}
	var key: int=int(index);var anchor: int=int(rows[key].approved_still_index);var pose: Dictionary={}
	if anchor>=0:pose=base.prepare_key(anchor,feet,height) # Exact accepted commands and F32 transforms.
	else:pose=Render.prepare(samples[key],equipment[key],feet,height)
	if not pose.get("valid",false):return pose
	pose.frame=key;pose.key=str(rows[key].pose.id);pose.reference_ms=int(rows[key].start_ms);pose.secondary_active=false;pose.logical_S_sweep_defined=false
	for command: Dictionary in pose.commands:
		if command.kind=="body" and int(command.depth)==0:pose.body_rect=command.destination
	return pose
func prepare(elapsed: float,feet: Vector2,height: float=47.0) -> Dictionary:
	var pose: Dictionary=prepare_key(index_for_elapsed(elapsed),feet,height)
	if pose.get("valid",false):pose.elapsed=clampf(elapsed,0.0,DURATION);pose.phase=Actions.body_phase("sword",elapsed)
	return pose
func draw_pose(canvas: CanvasItem,pose: Dictionary,tint: Color=Color.WHITE,diagnostic: bool=false) -> bool:
	if not valid or not pose.get("valid",false):return false
	var commands: Array[Dictionary]=[]
	for command: Dictionary in pose.commands:
		if not diagnostic or command.kind=="equipment" or int(command.depth)==20:commands.append(command)
	return Render.draw_commands(canvas,Render.resolve_commands(commands,Callable(self,"texture")),tint)
