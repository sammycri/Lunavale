extends RefCounted
## Source-only480ms cast->hold. No Game/FishingSession/input/reel/reward authority.
const Renderer=preload("res://scripts/semantic_renderer.gd")
const FIXTURE="res://assets/art/action_v6/rod_south_cast_hold01/source01/fixture01.json"
const FIXTURE_SHA="0223acfefa00a9a6c5999f316825f33cca262f719718a0fa319f8dd6f52f3b11"
const START_MS=[0,50,110,190,270,350,420,480]
var frames: Array[Dictionary]=[]
var textures: Dictionary={}
var error: String="unconfigured"
static func number(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value))
static func vector(value: Variant) -> Vector2:
	if not value is Array or value.size()!=2:return Vector2.INF
	for n: Variant in value:
		if not number(n):return Vector2.INF
	return Vector2(float(value[0]),float(value[1]))
func _fail(reason: String) -> bool:
	frames.clear();textures.clear();error=reason;return false
func texture(path: String) -> Texture2D:return textures.get(path) as Texture2D
func configure() -> bool:
	frames.clear();textures.clear();error="invalid_source"
	if not FileAccess.file_exists(FIXTURE) or FileAccess.get_sha256(FIXTURE)!=FIXTURE_SHA:return _fail("fixture_pin_mismatch")
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	if not raw is Dictionary or raw.get("schema")!="lv_rod_s_cast_hold_source01":return _fail("invalid_fixture")
	if vector(raw.get("canvas"))!=Vector2(96,128) or vector(raw.get("pivot"))!=Vector2(48,92) or vector(raw.get("registration_offset"))!=Vector2.ZERO:return _fail("invalid_registration")
	for key: String in["scale_height","target_height","tier","cast_duration_ms","hold_after_ms"]:
		if not number(raw.get(key)):return _fail("invalid_numeric_contract")
	if float(raw.scale_height)!=56.0 or float(raw.target_height)!=47.0 or float(raw.tier)!=0.0 or float(raw.cast_duration_ms)!=480.0 or float(raw.hold_after_ms)!=480.0 or raw.get("direction")!="down":return _fail("invalid_cast_scope")
	if not raw.get("source_start_ms") is Array or raw.source_start_ms.size()!=8:return _fail("invalid_clock")
	for k: int in range(8):
		if not number(raw.source_start_ms[k]) or float(raw.source_start_ms[k])!=float(START_MS[k]):return _fail("invalid_clock")
	if not raw.get("source_hashes") is Dictionary or raw.source_hashes.size()!=26:return _fail("invalid_sources")
	for path: Variant in raw.source_hashes:
		if not path is String or not str(path).begins_with("res://assets/art/action_v6/rod_south_cast_hold01/") or ".." in str(path) or not str(path).ends_with(".png"):return _fail("invalid_texture_path")
		if not raw.source_hashes[path] is String or FileAccess.get_sha256(path)!=str(raw.source_hashes[path]):return _fail("source_pin_mismatch")
		var tex: Texture2D=ResourceLoader.load(path) as Texture2D
		if tex==null or tex.get_size()!=Vector2(96,128):return _fail("texture_unavailable")
		textures[path]=tex # Strong references; no load-and-drop RID lifetime.
	if not raw.get("frames") is Array or raw.frames.size()!=8:return _fail("invalid_frame_count")
	var used: Dictionary={}
	for k: int in range(8):
		var row: Variant=raw.frames[k]
		if not row is Dictionary or row.get("id")!="rod-s-cast-K"+str(k) or row.get("dataset_id")!="rod-s-cast-hold01":return _fail("invalid_frame_id")
		if not number(row.get("start_ms")) or float(row.start_ms)!=float(START_MS[k]):return _fail("invalid_frame_time")
		if not row.get("layers") is Dictionary or row.layers.size()!=5:return _fail("invalid_frame_layers")
		for name: String in["body","rod","head","fararm","neararm"]:
			if not row.layers.get(name) is String or not textures.has(row.layers[name]):return _fail("unavailable_layer")
			used[row.layers[name]]=true
		if not row.get("anchors") is Dictionary or row.anchors.size()!=6:return _fail("invalid_anchors")
		for name: String in["primary","support","reel","line_tip","butt"]:
			var p: Vector2=vector(row.anchors.get(name))
			if not p.is_finite() or not Rect2(0,0,96,128).has_point(p):return _fail("invalid_anchor_point")
		if not row.get("secondary_active") is bool or bool(row.secondary_active)!=(k!=0):return _fail("invalid_secondary_visibility")
		if not row.anchors.get("secondary_active") is bool or row.anchors.secondary_active!=row.secondary_active:return _fail("invalid_secondary_contract")
		if vector(row.get("primary_hand"))!=vector(row.anchors.primary) or not vector(row.get("secondary_hand")).is_finite():return _fail("invalid_hand_socket")
		if k>0 and vector(row.secondary_hand)!=vector(row.anchors.support):return _fail("invalid_active_support")
		frames.append(row.duplicate(true))
	if used.size()!=textures.size():return _fail("unused_texture_cache_entry")
	error="";return true
func frame_for_elapsed(seconds: float) -> int:
	if frames.is_empty() or not error.is_empty() or not is_finite(seconds) or seconds<0:return -1
	var key:=0
	for k: int in range(1,8):
		if seconds>=float(START_MS[k])/1000.0:key=k
		else:break
	return key # No modulo: every time >=480ms holds K7, never casts again.
func prepare(seconds: float,feet: Vector2,height: float=47.0) -> Dictionary:
	var key: int=frame_for_elapsed(seconds)
	if key<0:return {"valid":false,"reason_code":"invalid_source_time_or_configuration"}
	var row: Dictionary=frames[key]
	var layers: Array[Dictionary]=[]
	var depths: Dictionary={"body":0,"head":20,"fararm":30,"neararm":40}
	for name: String in["body","head","fararm","neararm"]:layers.append({"path":str(row.layers[name]),"rect":Rect2(0,0,96,128),"depth":int(depths[name])})
	var a: Dictionary=row.anchors
	var sample: Dictionary={"valid":true,"family":"rod","direction":"down","dataset_id":str(row.dataset_id),"canvas":Vector2(96,128),"pivot":Vector2(48,92),"registration_offset":Vector2.ZERO,"scale_height":56.0,"contact_native":vector(a.line_tip),"layers":layers,"sockets":{"primary_hand":vector(row.primary_hand),"secondary_hand":vector(row.secondary_hand),"secondary_active":bool(row.secondary_active)},"tool":{"origin":vector(a.primary),"rotation":0.0,"depth":10,"visible":true}}
	var equipment: Dictionary={"valid":true,"dataset_id":str(row.dataset_id),"path":str(row.layers.rod),"rect":Rect2(0,0,96,128),"scale_height":56.0,"grip_primary":vector(a.primary),"grip_secondary":vector(a.support),"working_edge":vector(a.line_tip)}
	var pose: Dictionary=Renderer.prepare(sample,equipment,feet,height)
	if not pose.valid:return pose
	var tool_command: Dictionary={}
	var body_command: Dictionary={}
	for command: Dictionary in pose.commands:
		if command.kind=="equipment":tool_command=command
		elif int(command.depth)==0:body_command=command
	if tool_command.is_empty() or body_command.is_empty():return {"valid":false,"reason_code":"missing_prepared_command"}
	var transform:=Transform2D(float(tool_command.rotation),Vector2.ONE*float(tool_command.factor),0.0,Vector2(tool_command.origin))
	var anchors: Dictionary={}
	for name: String in["primary","support","reel","line_tip","butt"]:anchors[name]=transform*(vector(a[name])-Vector2(equipment.grip_primary))
	pose["frame"]=key;pose["elapsed_seconds"]=seconds;pose["source_phase"]=clampf(seconds/0.48,0,1)
	pose["source_stage"]="hold_source" if seconds>=0.48 else "casting_source"
	pose["secondary_active"]=row.secondary_active;pose["anchors_world"]=anchors;pose["line_tip"]=anchors.line_tip
	pose["equipment_transform"]=transform;pose["body_rect"]=body_command.destination
	return pose
func draw_pose(canvas: CanvasItem,pose: Dictionary,tint: Color=Color.WHITE,diagnostic: bool=false) -> bool:
	if not pose.get("valid",false):return false
	var commands: Array[Dictionary]=[]
	for command: Dictionary in pose.commands:
		if not diagnostic or command.kind=="equipment" or int(command.depth) in[30,40]:commands.append(command)
	return Renderer.draw_commands(canvas,Renderer.resolve_commands(commands,Callable(self,"texture")),tint)
