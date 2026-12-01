extends RefCounted
## Opt-in static source reader only. No Main, Game, FishingSession or action clock.
const Renderer=preload("res://scripts/semantic_renderer.gd")
const BASE="res://assets/art/action_v6/rod_east_pose01/stills01/"
const INDEX=BASE+"source_hashes01.json"
const INDEX_SHA="44492374403ab25d40daeab4596777056982294f9d300242fadf71679a6b3a4c"
const IDS=["rod-e-prepare01","rod-e-hold01"]
var error: String="unconfigured"
var poses: Dictionary={}
var textures: Dictionary={} # Strong references survive queued CanvasItem commands.

static func number(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value))
static func vector(value: Variant) -> Vector2:
	if not value is Array or value.size()!=2:return Vector2.INF
	for n: Variant in value:
		if not number(n):return Vector2.INF
	return Vector2(float(value[0]),float(value[1]))
func _fail(reason: String) -> bool:
	error=reason;poses.clear();textures.clear();return false
func texture(path: String) -> Texture2D:
	return textures.get(path) as Texture2D
func configure() -> bool:
	poses.clear();textures.clear();error="invalid_source"
	if not FileAccess.file_exists(INDEX) or FileAccess.get_sha256(INDEX)!=INDEX_SHA:return _fail("source_index_mismatch")
	var index: Variant=JSON.parse_string(FileAccess.get_file_as_string(INDEX))
	if not index is Dictionary or index.get("schema")!="lv_rod_e_static_migrated_sources01" or not index.get("source_hashes") is Dictionary:return _fail("invalid_source_index")
	if index.source_hashes.size()!=15:return _fail("incomplete_source_index")
	for path: Variant in index.source_hashes:
		if not path is String or not str(path).begins_with(BASE) or ".." in str(path):return _fail("invalid_source_path")
		if not index.source_hashes[path] is String or not FileAccess.file_exists(path) or FileAccess.get_sha256(path)!=str(index.source_hashes[path]):return _fail("source_hash_mismatch")
		if str(path).ends_with(".png"):
			var tex: Texture2D=ResourceLoader.load(path) as Texture2D
			if tex==null or tex.get_size()!=Vector2(64,64):return _fail("source_texture_unavailable")
			textures[path]=tex
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(BASE+"rig_source02.json"))
	if not raw is Dictionary or raw.get("schema")!="lv_rod_e_starter_source_stills02":return _fail("invalid_fixture")
	if not raw.get("poses") is Array or raw.poses.size()!=2:return _fail("invalid_pose_count")
	for row: Variant in raw.poses:
		if not row is Dictionary or not row.get("id") is String or row.id not in IDS or poses.has(row.id):return _fail("invalid_pose_id")
		if row.get("view")!="right" or not number(row.get("equipment_tier")) or float(row.equipment_tier)!=0.0:return _fail("invalid_static_scope")
		if vector(row.get("source_canvas"))!=Vector2(64,64) or vector(row.get("pivot"))!=Vector2(32,60) or vector(row.get("registration_offset"))!=Vector2.ZERO:return _fail("invalid_registration")
		if not number(row.get("scale_height")) or float(row.scale_height)!=56.0 or not number(row.get("target_body_height")) or float(row.target_body_height)!=47.0:return _fail("invalid_density")
		if not row.get("dataset_id") is String or str(row.dataset_id).is_empty() or not row.get("equipment_projection_id") is String or str(row.equipment_projection_id).is_empty():return _fail("missing_dataset")
		if not row.get("layers") is Dictionary or row.layers.size()!=5:return _fail("invalid_layers")
		for key: String in ["body","rod","head","fararm","neararm"]:
			if not row.layers.get(key) is String or str(row.layers[key])!="exports/"+str(row.id)+"/"+key+".png" or not textures.has(BASE+str(row.layers[key])):return _fail("invalid_layer_source")
		if not row.get("layer_order") is Array or row.layer_order.size()!=5:return _fail("invalid_layer_order")
		for i: int in range(5):
			if str(row.layer_order[i])!=["body","rod","head","fararm","neararm"][i]:return _fail("invalid_layer_order")
		if row.get("equipment_path")!=row.layers.rod or vector(row.get("equipment_origin"))!=Vector2.ZERO or not number(row.get("equipment_rotation_degrees")) or float(row.equipment_rotation_degrees)!=0.0:return _fail("invalid_rigid_equipment")
		if not row.get("anchors_native") is Dictionary or row.anchors_native.size()!=5:return _fail("invalid_anchors")
		for key: String in ["primary","support","reel","line_tip","butt"]:
			var point: Vector2=vector(row.anchors_native.get(key))
			if not point.is_finite() or not Rect2(0,0,64,64).has_point(point):return _fail("invalid_anchor")
		poses[row.id]=row.duplicate(true)
	if textures.size()!=14:return _fail("incomplete_texture_cache")
	error="";return true

func source_pair(id: String) -> Dictionary:
	if not error.is_empty() or not poses.has(id):return {"valid":false,"reason_code":"static_pose_unavailable"}
	var row: Dictionary=poses[id]
	var anchor: Dictionary=row.anchors_native
	var layers: Array[Dictionary]=[]
	var depths: Dictionary={"body":0,"head":20,"fararm":30,"neararm":40}
	for key: String in ["body","head","fararm","neararm"]:
		layers.append({"path":BASE+str(row.layers[key]),"rect":Rect2(0,0,64,64),"depth":int(depths[key])})
	var sample: Dictionary={"valid":true,"family":"rod","direction":"right","dataset_id":str(row.dataset_id),"canvas":Vector2(64,64),"pivot":Vector2(32,60),"registration_offset":Vector2.ZERO,"scale_height":56.0,"contact_native":vector(anchor.line_tip),"layers":layers,"sockets":{"primary_hand":vector(anchor.primary),"secondary_hand":vector(anchor.support),"secondary_active":true},"tool":{"origin":vector(anchor.primary),"rotation":0.0,"depth":10,"visible":true}}
	# working_edge is only the renderer's generic anchor field. Here it denotes
	# the real line eyelet, never a gameplay contact/WorkIntent or a water target.
	var equipment: Dictionary={"valid":true,"dataset_id":str(row.dataset_id),"path":BASE+str(row.equipment_path),"rect":Rect2(0,0,64,64),"scale_height":56.0,"grip_primary":vector(anchor.primary),"grip_secondary":vector(anchor.support),"working_edge":vector(anchor.line_tip)}
	return {"valid":true,"sample":sample,"equipment":equipment,"anchors":anchor.duplicate(true)}

func prepare(id: String,feet: Vector2,height: float=47.0) -> Dictionary:
	var pair: Dictionary=source_pair(id)
	if not pair.valid:return pair
	var pose: Dictionary=Renderer.prepare(pair.sample,pair.equipment,feet,height)
	if not pose.valid:return pose
	var gear_command: Dictionary={}
	var body_command: Dictionary={}
	for command: Dictionary in pose.commands:
		if command.kind=="equipment":gear_command=command
		elif int(command.depth)==0:body_command=command
	if gear_command.is_empty() or body_command.is_empty():return {"valid":false,"reason_code":"missing_prepared_command"}
	# Exactly the transform submitted by Renderer.draw_commands / draw_set_transform.
	# Vector2/Transform2D are native F32; do not substitute offline ideal equations.
	var transform:=Transform2D(float(gear_command.rotation),Vector2.ONE*float(gear_command.factor),0.0,Vector2(gear_command.origin))
	var anchors: Dictionary={}
	for key: String in ["primary","support","reel","line_tip","butt"]:
		anchors[key]=transform*(vector(pair.anchors[key])-Vector2(pair.equipment.grip_primary))
	var rect: Rect2=body_command.destination
	pose["pose_id"]=id
	pose["feet"]=feet
	pose["height"]=height
	pose["equipment_transform"]=transform
	pose["anchors_world"]=anchors
	pose["line_tip"]=anchors.line_tip
	pose["body_rect"]=rect
	pose["body_primary"]=rect.position+Vector2(pair.sample.sockets.primary_hand)*rect.size/Vector2(64,64)
	pose["body_secondary"]=rect.position+Vector2(pair.sample.sockets.secondary_hand)*rect.size/Vector2(64,64)
	pose["scope"]="static_source_only_no_session_or_work_intent"
	return pose

func draw_pose(canvas: CanvasItem,pose: Dictionary,tint: Color=Color.WHITE,diagnostic: bool=false) -> bool:
	if not pose.get("valid",false):return false
	var commands: Array[Dictionary]=[]
	for command: Dictionary in pose.commands:
		if not diagnostic or command.kind=="equipment" or int(command.depth) in [30,40]:commands.append(command)
	return Renderer.draw_commands(canvas,Renderer.resolve_commands(commands,Callable(self,"texture")),tint)
