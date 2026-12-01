extends RefCounted
## Own S/starter static source only. No action clock, target or logical cut.
const Render=preload("res://scripts/semantic_renderer.gd")
const FIXTURE="res://assets/art/action_v6/sword_south_stills01/fixture_source01.json"
const FIXTURE_SHA="de5b171c204da8262e33d2f519c52e0b1fe096e1e0375c496388f9ce7f8c668d"
var valid: bool=false
var error: String="unconfigured"
var loads: int=0
var textures: Dictionary={}
var rows: Array[Dictionary]=[]
var samples: Array[Dictionary]=[]
var equipment: Array[Dictionary]=[]

func _init() -> void:_load_once()
static func number(value: Variant) -> bool:return (value is int or value is float) and is_finite(float(value))
static func integer(value: Variant) -> bool:return number(value) and floorf(float(value))==float(value)
static func v(value: Variant) -> Vector2:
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
	if not raw is Dictionary or raw.get("schema")!="lv_sword_S_own_stills_source01":return _fail("source_schema")
	if v(raw.get("canvas"))!=Vector2(64,64) or v(raw.get("pivot"))!=Vector2(32,60) or v(raw.get("registration_offset"))!=Vector2.ZERO or v(raw.get("gear_canvas"))!=Vector2(40,40):return _fail("fixed_registration")
	if not number(raw.get("scale_height")) or float(raw.scale_height)!=56 or not number(raw.get("target_height")) or float(raw.target_height)!=47 or raw.get("direction")!="down" or not integer(raw.get("tier")) or int(raw.tier)!=0:return _fail("density_scope")
	if not raw.get("source_hashes") is Dictionary or raw.source_hashes.size()!=12:return _fail("finite_sources")
	if not raw.get("rows") is Array or raw.rows.size()!=2:return _fail("two_stills")
	for path: Variant in raw.source_hashes:
		if not path is String or not str(path).begins_with("res://assets/art/action_v6/sword_south_stills01/") or ".." in path or not str(path).ends_with(".png") or not raw.source_hashes[path] is String:return _fail("source_path")
		if FileAccess.get_sha256(path)!=str(raw.source_hashes[path]):return _fail("source_hash")
		var tex: Texture2D=ResourceLoader.load(path) as Texture2D
		if tex==null or tex.get_size() not in [Vector2(64,64),Vector2(40,40)]:return _fail("source_texture")
		textures[path]=tex # Strong ownership; never load-and-drop before a draw.
	var used: Dictionary={}
	for index: int in range(2):
		var row: Variant=raw.rows[index]
		if not row is Dictionary or row.get("id")!=("prepare" if index==0 else "impact") or not integer(row.get("reference_ms")) or int(row.reference_ms)!=(40 if index==0 else 120):return _fail("still_reference")
		for key: String in ["primary_hand","free_hand"]:
			var p: Vector2=v(row.get(key))
			if not p.is_finite() or not Rect2(0,0,64,64).has_point(p):return _fail("body_socket")
		for key: String in ["gear_grip","gear_tip"]:
			var p: Vector2=v(row.get(key))
			if not p.is_finite() or not Rect2(0,0,40,40).has_point(p):return _fail("equipment_socket")
		if not row.get("secondary_active") is bool or row.secondary_active or not integer(row.get("tool_depth")) or int(row.tool_depth)!=10 or not number(row.get("tool_rotation")) or float(row.tool_rotation)!=0:return _fail("single_hand_rigid_pose")
		if v(row.primary_hand).x>=32 or v(row.free_hand).x<=40:return _fail("character_right_is_observer_left")
		if not row.get("gear_path") is String or not textures.has(row.gear_path) or textures[row.gear_path].get_size()!=Vector2(40,40) or not row.get("layers") is Array or row.layers.size()!=6:return _fail("layer_schema")
		var layers: Array[Dictionary]=[]
		var depths: Dictionary={}
		for layer: Variant in row.layers:
			if not layer is Dictionary or not layer.get("path") is String or not textures.has(layer.path) or textures[layer.path].get_size()!=Vector2(64,64) or not integer(layer.get("depth")) or depths.has(int(layer.depth)):return _fail("body_layer")
			depths[int(layer.depth)]=true;used[layer.path]=true
			layers.append({"path":str(layer.path),"rect":Rect2(0,0,64,64),"depth":int(layer.depth)})
		if not depths.has(0) or not depths.has(20) or not depths.has(30):return _fail("identity_palm_head_layers")
		used[row.gear_path]=true;rows.append(row.duplicate(true))
		var primary: Vector2=v(row.primary_hand);var grip: Vector2=v(row.gear_grip);var tip: Vector2=v(row.gear_tip)
		samples.append({"valid":true,"dataset_id":"own_S_sword_still01_"+str(row.id),"family":"sword","direction":"down","canvas":Vector2(64,64),"pivot":Vector2(32,60),"registration_offset":Vector2.ZERO,"scale_height":56.0,"contact_native":primary+tip-grip,"layers":layers,"sockets":{"primary_hand":primary,"secondary_hand":v(row.free_hand),"secondary_active":false},"tool":{"origin":primary,"rotation":0.0,"depth":10,"visible":true}})
		equipment.append({"valid":true,"dataset_id":"own_S_sword_still01_"+str(row.id),"path":str(row.gear_path),"rect":Rect2(0,0,40,40),"scale_height":56.0,"grip_primary":grip,"grip_secondary":grip,"working_edge":tip})
	if used.size()!=textures.size():return _fail("unused_runtime_source")
	valid=true;error="";return true
func prepare_key(index: Variant,feet: Vector2,height: float=47.0) -> Dictionary:
	if not valid or not integer(index) or int(index)<0 or int(index)>1:return {"valid":false,"reason_code":"unavailable_still"}
	var key: int=int(index)
	var pose: Dictionary=Render.prepare(samples[key],equipment[key],feet,height)
	if not pose.get("valid",false):return pose
	pose.still_id=str(rows[key].id);pose.reference_ms=int(rows[key].reference_ms);pose.secondary_active=false
	var body: Dictionary={};var gear: Dictionary={}
	for command: Dictionary in pose.commands:
		if command.kind=="body" and int(command.depth)==0:body=command
		if command.kind=="equipment":gear=command
	pose.body_rect=body.destination
	pose.equipment_transform=Transform2D(float(gear.rotation),Vector2.ONE*float(gear.factor),0.0,Vector2(gear.origin))
	pose.logical_S_sweep_defined=false
	return pose
func draw_pose(canvas: CanvasItem,pose: Dictionary,tint: Color=Color.WHITE,diagnostic: bool=false) -> bool:
	if not valid or not pose.get("valid",false):return false
	var commands: Array[Dictionary]=[]
	for command: Dictionary in pose.commands:
		if not diagnostic or command.kind=="equipment" or int(command.depth)==20:commands.append(command)
	return Render.draw_commands(canvas,Render.resolve_commands(commands,Callable(self,"texture")),tint)
