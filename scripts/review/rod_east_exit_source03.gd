extends RefCounted
## Isolated source reader: no Main, FishingSession, clocks, effects or rewards.
const Render=preload("res://scripts/semantic_renderer.gd")
const Cast=preload("res://scripts/review/rod_east_cast_hold01.gd")
const FIXTURE="res://assets/art/action_v6/rod_east_pose01/exit_family01/fixture_source03.json"
const FIXTURE_SHA="2536648cc6fabe7caf8752ac11e6bfb0969db1b00d4e5234cb1898af9dfe60f6"
const IDS=["abortK0","abortK1","abortK2","abortK3","abortK4","abortK5","abortK6","lowerK7","catchK7"]
var valid: bool=false
var error: String="unconfigured"
var loads: int=0
var texture_loads: int=0
var cast: RefCounted
var textures: Dictionary={}
var poses: Dictionary={}
var paths: Dictionary={}
var samples: Dictionary={}
var gears: Dictionary={}

func _init() -> void:
	_load_once()
static func number(value: Variant) -> bool:return (value is int or value is float) and is_finite(float(value))
static func integer(value: Variant) -> bool:return number(value) and floorf(float(value))==float(value)
static func vector(value: Variant) -> Vector2:
	if not value is Array or value.size()!=2:return Vector2.INF
	for n: Variant in value:
		if not number(n):return Vector2.INF
	return Vector2(float(value[0]),float(value[1]))
func _fail(reason: String) -> bool:
	valid=false;error=reason;return false
func texture(path: String) -> Texture2D:return textures.get(path) as Texture2D
func _load_once() -> bool:
	loads+=1
	if loads!=1:return _fail("load_once")
	if FileAccess.get_sha256(FIXTURE)!=FIXTURE_SHA:return _fail("fixture_pin")
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	if not raw is Dictionary or raw.get("schema")!="lv_rod_E_exit_source03":return _fail("fixture_schema")
	for key: String in ["canvas","pivot","registration_offset"]:
		if not vector(raw.get(key)).is_finite():return _fail("invalid_vector_contract")
	if vector(raw.canvas)!=Vector2(64,64) or vector(raw.pivot)!=Vector2(32,60) or vector(raw.registration_offset)!=Vector2.ZERO:return _fail("registration")
	if not number(raw.get("scale_height")) or float(raw.scale_height)!=56 or not number(raw.get("target_height")) or float(raw.target_height)!=47 or not integer(raw.get("tier")) or int(raw.tier)!=0 or raw.get("direction")!="right":return _fail("density_scope")
	if not raw.get("source_hashes") is Dictionary or raw.source_hashes.size()!=55:return _fail("finite_sources")
	if not raw.get("poses") is Dictionary or raw.poses.size()!=10 or not raw.get("paths") is Array or raw.paths.size()!=9:return _fail("finite_pose_paths")
	if not raw.get("approved_cast_fixture") is Dictionary or raw.approved_cast_fixture.get("path")!=Cast.FIXTURE or raw.approved_cast_fixture.get("sha256")!=Cast.FIXTURE_SHA:return _fail("cast_authority")
	cast=Cast.new()
	if not cast.configure():return _fail("cast:"+str(cast.error))
	for path: String in cast.textures:textures[path]=cast.textures[path] # Same strong resources, not reloads.
	for path: Variant in raw.source_hashes:
		if not path is String or not str(path).begins_with("res://assets/art/") or not str(path).ends_with(".png") or ".." in path:return _fail("source_path")
		if not raw.source_hashes[path] is String or FileAccess.get_sha256(path)!=str(raw.source_hashes[path]):return _fail("source_hash")
		if not textures.has(path):
			var tex: Texture2D=ResourceLoader.load(path) as Texture2D
			if tex==null or tex.get_size()!=Vector2(64,64):return _fail("source_texture")
			textures[path]=tex;texture_loads+=1
	if textures.size()!=55:return _fail("cache_union")
	var used: Dictionary={}
	for path: String in cast.textures:used[path]=true
	for id: Variant in raw.poses:
		if not id is String or id not in ["C","R","F","L","N2","H","B","G","M","idle"]:return _fail("pose_id")
		var row: Variant=raw.poses[id]
		if not row is Dictionary or row.get("id")!=id or not row.get("layers") is Array or row.layers.is_empty():return _fail("pose_schema")
		for key: String in ["primary","secondary_hand","grip_secondary","line_tip","reel","butt"]:
			var v: Vector2=vector(row.get(key))
			if not v.is_finite() or not Rect2(0,0,64,64).has_point(v):return _fail("pose_anchor")
		if not row.get("secondary_active") is bool or not row.get("tool_visible") is bool or not integer(row.get("tool_depth")) or int(row.tool_depth) not in [-10,10]:return _fail("pose_flags")
		if not row.get("gear_path") is String or not textures.has(row.gear_path):return _fail("gear_source")
		var layers: Array[Dictionary]=[]
		var depths: Dictionary={}
		for layer: Variant in row.layers:
			if not layer is Dictionary or not layer.get("path") is String or not textures.has(layer.path) or not integer(layer.get("depth")) or int(layer.depth) not in [0,20,30,40]:return _fail("layer_schema")
			if depths.has(int(layer.depth)):return _fail("ambiguous_body_depth")
			depths[int(layer.depth)]=true;used[layer.path]=true
			layers.append({"path":str(layer.path),"rect":Rect2(0,0,64,64),"depth":int(layer.depth)})
		used[row.gear_path]=true
		poses[id]=row.duplicate(true)
		samples[id]={"valid":true,"dataset_id":"rod_E_exit03_"+id,"family":"rod","direction":"right","canvas":Vector2(64,64),"pivot":Vector2(32,60),"registration_offset":Vector2.ZERO,"scale_height":56.0,"contact_native":vector(row.line_tip),"layers":layers,"sockets":{"primary_hand":vector(row.primary),"secondary_hand":vector(row.secondary_hand),"secondary_active":bool(row.secondary_active)},"tool":{"origin":vector(row.primary),"rotation":0.0,"depth":int(row.tool_depth),"visible":bool(row.tool_visible)}}
		gears[id]={"valid":true,"dataset_id":"rod_E_exit03_"+id,"path":str(row.gear_path),"rect":Rect2(0,0,64,64),"scale_height":56.0,"grip_primary":vector(row.primary),"grip_secondary":vector(row.grip_secondary),"working_edge":vector(row.line_tip)}
	if used.size()!=textures.size():return _fail("unused_runtime_texture")
	for index: int in range(9):
		var row: Variant=raw.paths[index]
		if not row is Dictionary or row.get("id")!=IDS[index] or not integer(row.get("entry_key")) or int(row.entry_key)!=mini(index,7) or not row.get("caught") is bool or bool(row.caught)!=(index==8):return _fail("path_binding")
		if not row.get("times_ms") is Array or not row.get("pose_ids") is Array or row.times_ms.size()!=row.pose_ids.size() or row.times_ms.size()<3:return _fail("path_clock_arrays")
		var previous: int=-1
		for key: int in range(row.times_ms.size()):
			if not integer(row.times_ms[key]) or int(row.times_ms[key])<=previous:return _fail("path_clock_order")
			previous=int(row.times_ms[key])
			if not row.pose_ids[key] is String or (key==0 and row.pose_ids[key]!="K"+str(int(row.entry_key))) or (key>0 and not poses.has(row.pose_ids[key])):return _fail("path_pose")
		if int(row.times_ms[0])!=0 or not integer(row.get("duration_ms")) or int(row.duration_ms)!=(120 if index==0 else 280 if index==2 else 240) or previous!=int(row.duration_ms) or row.pose_ids.back()!="idle":return _fail("path_duration")
		paths[row.id]=row.duplicate(true)
	valid=true;error="";return true

func select_path(entry_key: Variant,caught: Variant=false) -> String:
	if not valid or not integer(entry_key) or int(entry_key)<0 or int(entry_key)>7 or not caught is bool:return ""
	if caught:return "catchK7" if int(entry_key)==7 else ""
	return "lowerK7" if int(entry_key)==7 else "abortK"+str(int(entry_key))
func key_for_elapsed(id: String,seconds: float) -> int:
	if not valid or not paths.has(id) or not is_finite(seconds) or seconds<0:return -1
	var key: int=0
	var times: Array=paths[id].times_ms
	for i: int in range(1,times.size()):
		if seconds>=float(times[i])/1000.0:key=i
		else:break
	return key # No modulo or recast: every time after duration is literal idle.
func prepare(entry_key: Variant,caught: Variant,seconds: float,feet: Vector2,height: float=47.0) -> Dictionary:
	return prepare_path(select_path(entry_key,caught),seconds,feet,height)
func prepare_path(id: String,seconds: float,feet: Vector2,height: float=47.0) -> Dictionary:
	var key: int=key_for_elapsed(id,seconds)
	if key<0:return {"valid":false,"reason_code":"invalid_path_or_time"}
	var row: Dictionary=paths[id]
	var pose_id: String=row.pose_ids[key]
	var prepared: Dictionary={}
	if key==0:
		prepared=cast.prepare(float(Cast.START_MS[int(row.entry_key)])/1000.0,feet,height)
	else:
		prepared=Render.prepare(samples[pose_id],gears[pose_id],feet,height)
	if not prepared.get("valid",false):return prepared
	prepared.exit_path=id;prepared.exit_frame=key;prepared.pose_id=pose_id;prepared.exit_elapsed=seconds;prepared.exit_duration=float(row.duration_ms)/1000.0;prepared.entry_key=int(row.entry_key);prepared.caught_source_only=bool(row.caught)
	if key>0:
		prepared.tool_visible=bool(poses[pose_id].tool_visible);prepared.secondary_active=bool(poses[pose_id].secondary_active)
		var body: Dictionary={};var tool: Dictionary={}
		for command: Dictionary in prepared.commands:
			if command.kind=="body" and int(command.depth)==0:body=command
			if command.kind=="equipment":tool=command
		prepared.body_rect=body.destination
		prepared.anchors_world={}
		if not tool.is_empty():
			var transform:=Transform2D(float(tool.rotation),Vector2.ONE*float(tool.factor),0.0,Vector2(tool.origin))
			prepared.equipment_transform=transform
			for name: String in ["primary","grip_secondary","line_tip","reel","butt"]:prepared.anchors_world[name]=transform*(vector(poses[pose_id][name])-vector(poses[pose_id].primary))
	return prepared
func draw_pose(canvas: CanvasItem,pose: Dictionary,tint: Color=Color.WHITE,diagnostic: bool=false) -> bool:
	if not valid or not pose.get("valid",false):return false
	var commands: Array[Dictionary]=[]
	for command: Dictionary in pose.commands:
		if not diagnostic or command.kind=="equipment" or int(command.depth) in [30,40]:commands.append(command)
	return Render.draw_commands(canvas,Render.resolve_commands(commands,Callable(self,"texture")),tint)
