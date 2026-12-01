extends RefCounted
## Three own complete source cycles, same non-upgradable net. No Main/capture volume.
const Render = preload("res://scripts/semantic_renderer.gd")
const Actions = preload("res://scripts/action_definitions.gd")
const FIXTURE = "res://assets/art/action_v6/net_w_se_sw_cycle01/rig_cycle01/fixture01.json"
const FIXTURE_SHA = "8245492d3398fd68d69de6b618eba05d6dd8d0bb11bcc5f1c8a9b3be8df949ff"
const VIEWS = ["left","down_right","down_left"]
const START_MS = [0,16,40,80,160,200,240,280,310]
const LAYERS = ["far_arm","far_hand","body_base","torso","near_arm","near_hand"]
const DEPTHS = [-30,-20,0,1,5,20]
const DURATION = 0.32
const CONTACT = 0.16
var valid: bool=false
var error: String=""
var raw: Dictionary={}
var textures: Dictionary={}
var images: Dictionary={}
var samples: Dictionary={}
var gears: Dictionary={}
var loads: int=0
var png_reads: int=0

func _init() -> void:
	_load_once()

func _fail(reason: String) -> bool:
	valid=false;error=reason;return false

static func _number(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value))

static func _integer(value: Variant) -> bool:
	return _number(value) and floorf(float(value))==float(value)

static func _v(value: Variant) -> Vector2:
	if not value is Array or value.size()!=2:return Vector2.INF
	if not _number(value[0]) or not _number(value[1]):return Vector2.INF
	return Vector2(float(value[0]),float(value[1]))

static func _rect(value: Variant) -> Rect2:
	if not value is Array or value.size()!=4:return Rect2()
	for number: Variant in value:
		if not _number(number):return Rect2()
	return Rect2(float(value[0]),float(value[1]),float(value[2]),float(value[3]))

func _load_once() -> bool:
	loads+=1
	if loads!=1:return _fail("load_once")
	if FileAccess.get_sha256(FIXTURE)!=FIXTURE_SHA:return _fail("fixture_hash")
	var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	if not parsed is Dictionary:return _fail("fixture_dictionary")
	raw=parsed
	if raw.get("schema")!="lv_net_W_SE_SW_full_source_cycles01" or raw.get("status")!="pending_native_and_independent_source_review":return _fail("fixture_schema")
	var equipment: Variant=raw.get("equipment")
	if not equipment is Dictionary or equipment.size()!=4 or equipment.get("id")!="net" or equipment.get("upgradable")!=false or not _integer(equipment.get("tier")) or int(equipment.tier)!=0 or equipment.get("four_materials")!=false:return _fail("one_existing_net_not_material_tiers")
	var definition: Dictionary=Actions.definition("net")
	if float(definition.duration)!=DURATION or float(definition.contact_time)!=CONTACT or float(definition.lock_duration)!=.36 or float(definition.movement_lock_duration)!=.32 or float(definition.energy_cost)!=3.0 or definition.energy_when!="contact_on_success":return _fail("native_clock_cost_metadata")
	if not raw.get("source_authority") is Dictionary or raw.source_authority.size()!=33:return _fail("finite33sources")
	if not raw.get("directions") is Dictionary or raw.directions.size()!=3:return _fail("three_complete_views")
	for direction: String in VIEWS:
		if not raw.directions.has(direction):return _fail("missing_view:"+direction)
	for path: Variant in raw.source_authority:
		if not path is String or not str(path).begins_with("res://assets/art/") or ".." in path or not str(path).ends_with(".png"):return _fail("source_path")
		var declared: Variant=raw.source_authority[path]
		if not declared is Dictionary or not declared.get("sha256") is String or FileAccess.get_sha256(path)!=declared.sha256:return _fail("source_hash")
		var size: Vector2=_v(declared.get("size"))
		if not size.is_finite() or size.x<=0 or size.y<=0 or size!=size.round():return _fail("source_size_metadata")
		var image:=Image.new()
		png_reads+=1
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK or image.get_size()!=Vector2i(size):return _fail("source_decode_or_size")
		images[path]=image;textures[path]=ImageTexture.create_from_image(image)
	var used: Dictionary={}
	for direction: String in VIEWS:
		var clip: Variant=raw.directions[direction]
		if not clip is Dictionary:return _fail("clip_schema")
		if _v(clip.get("canvas"))!=Vector2(64,64) or _v(clip.get("pivot"))!=Vector2(32,60) or _v(clip.get("registration_offset"))!=Vector2.ZERO or not _number(clip.get("scale_height")) or float(clip.scale_height)!=56 or not _number(clip.get("height")) or float(clip.height)!=47:return _fail("fixed_registration")
		if clip.get("family")!="net" or clip.get("direction")!=direction or clip.get("equipment_id")!="net" or clip.get("upgradable")!=false or not _integer(clip.get("tier")) or int(clip.tier)!=0:return _fail("scope")
		if clip.get("duration_ms")!=320 or clip.get("contact_ms")!=160 or clip.get("reuse_ms")!=360:return _fail("fixed_clock")
		if not clip.get("idle_reference") is String or not textures.has(clip.idle_reference) or images[clip.idle_reference].get_size()!=Vector2i(64,64):return _fail("idle_reference")
		if not clip.get("rows") is Array or clip.rows.size()!=9:return _fail("nine_complete_keys")
		var view_samples: Array[Dictionary]=[]
		var view_gears: Array[Dictionary]=[]
		for index: int in range(9):
			var row: Variant=clip.rows[index]
			if not row is Dictionary or not row.get("key") is String:return _fail("row_schema")
			if not _integer(row.get("visual_index")) or int(row.visual_index)!=index or row.get("start_ms")!=START_MS[index] or row.get("end_ms")!=(START_MS[index+1] if index<8 else 320):return _fail("row_clock")
			var hand: Vector2=_v(row.get("hand"))
			var counter: Vector2=_v(row.get("counterbalance_hand"))
			var grip: Vector2=_v(row.get("gear_grip"))
			var opening: Vector2=_v(row.get("opening_centre"))
			if not hand.is_finite() or not counter.is_finite() or not grip.is_finite() or not opening.is_finite():return _fail("finite_anchors")
			if row.get("secondary_active")!=false or _v(row.get("tool_origin"))!=hand or not _number(row.get("tool_rotation")) or float(row.tool_rotation)!=0:return _fail("single_real_grip")
			if not row.get("tool_visible") is bool or bool(row.tool_visible)!=(index not in [0,8]) or not _integer(row.get("tool_depth")) or int(row.tool_depth) not in [-25,10]:return _fail("visibility_depth")
			var layers: Array[Dictionary]=[]
			if not row.get("body_layers") is Array or row.body_layers.size()!=(1 if index in [0,8] else 6):return _fail("body_layer_count")
			for layer_index: int in range(row.body_layers.size()):
				var layer: Variant=row.body_layers[layer_index]
				if not layer is Dictionary or not layer.get("path") is String or not textures.has(layer.path) or not _integer(layer.get("depth")):return _fail("body_layer_schema")
				var rect: Rect2=_rect(layer.get("rect"))
				if rect.size!=Vector2(64,64) or rect.position!=rect.position.round() or not Rect2(Vector2.ZERO,images[layer.path].get_size()).encloses(rect):return _fail("body_rect")
				if index in [0,8]:
					if layer.get("id")!="canonical_idle" or layer.path!=clip.idle_reference or rect!=Rect2(0,0,64,64) or layer.depth!=0:return _fail("literal_idle")
				elif layer.get("id")!=LAYERS[layer_index] or layer.depth!=DEPTHS[layer_index]:return _fail("fixed_perspective_order")
				used[layer.path]=true
				layers.append({"id":str(layer.id),"path":str(layer.path),"rect":rect,"depth":int(layer.depth)})
			var gear_rect: Rect2=_rect(row.get("gear_rect"))
			if not row.get("gear_path") is String or not textures.has(row.gear_path) or gear_rect!=Rect2(0,0,96,112) or not Rect2(Vector2.ZERO,images[row.gear_path].get_size()).encloses(gear_rect):return _fail("rigid_tool_source")
			var tool_image: Image=images[row.gear_path]
			if not Rect2(0,0,96,112).has_point(grip) or not Rect2(0,0,96,112).has_point(opening) or tool_image.get_pixelv(Vector2i(grip)).a!=1:return _fail("opaque_grip_source")
			used[row.gear_path]=true
			if bool(row.tool_visible):
				if roundi(tool_image.get_pixelv(Vector2i(opening)).a*255)!=int(row.opening_centre_alpha):return _fail("mouth_marker_source")
				var primary_found: bool=false
				var counter_found: bool=false
				for layer: Dictionary in layers:
					if layer.id==row.get("primary_layer"):
						primary_found=images[layer.path].get_pixelv(Vector2i(layer.rect.position+hand)).a==1
					if layer.id==row.get("counter_layer"):
						counter_found=images[layer.path].get_pixelv(Vector2i(layer.rect.position+counter)).a==1
				if not primary_found or not counter_found:return _fail("two_real_palms_one_active_grip")
			var id: String="hero_net_front_arc03_"+direction
			var sample: Dictionary={"valid":true,"dataset_id":id,"family":"net","direction":direction,"canvas":Vector2(64,64),"pivot":Vector2(32,60),"registration_offset":Vector2.ZERO,"scale_height":56.0,"contact_native":hand+opening-grip,"layers":layers,"sockets":{"primary_hand":hand,"secondary_hand":counter,"secondary_active":false},"tool":{"origin":hand,"rotation":0.0,"depth":int(row.tool_depth),"visible":bool(row.tool_visible)}}
			var gear: Dictionary={"valid":true,"dataset_id":id,"path":str(row.gear_path),"rect":gear_rect,"scale_height":56.0,"grip_primary":grip,"grip_secondary":grip,"working_edge":opening}
			var pose: Dictionary=Render.prepare(sample,gear,Vector2(120.25,220.375),47)
			if not pose.get("valid",false):return _fail("prepare:"+str(pose.get("reason_code")))
			view_samples.append(sample);view_gears.append(gear)
		samples[direction]=view_samples;gears[direction]=view_gears
	if used.size()!=33:return _fail("all33sources_used")
	valid=true;error="";return true

static func index_for_elapsed(seconds: float) -> int:
	if not is_finite(seconds):return -1
	var selected: int=0
	for index: int in range(START_MS.size()):
		if seconds>=float(START_MS[index])/1000.0:selected=index
	return selected

static func phase_for_elapsed(seconds: float) -> float:
	return Actions.body_phase("net",seconds)

func prepare_key(direction: String,index: int,feet: Vector2,height: float=47.0) -> Dictionary:
	if not valid:return {"valid":false,"reason_code":error}
	if direction not in VIEWS:return {"valid":false,"reason_code":"unsupported_view"}
	if index<0 or index>=9:return {"valid":false,"reason_code":"key_index"}
	if height!=47.0:return {"valid":false,"reason_code":"source_height47_only"}
	var pose: Dictionary=Render.prepare(samples[direction][index],gears[direction][index],feet,height)
	if pose.get("valid",false):
		pose.frame=index;pose.key=str(raw.directions[direction].rows[index].key);pose.direction=direction
	return pose

func prepare(direction: String,seconds: float,feet: Vector2,height: float=47.0) -> Dictionary:
	var pose: Dictionary=prepare_key(direction,index_for_elapsed(seconds),feet,height)
	if pose.get("valid",false):
		pose.elapsed=clampf(seconds,0,DURATION);pose.phase=phase_for_elapsed(seconds)
	return pose

func draw_pose(canvas: CanvasItem,pose: Dictionary,tint: Color=Color.WHITE) -> bool:
	if not is_instance_valid(canvas) or not valid or not pose.get("valid",false):return false
	return Render.draw_commands(canvas,Render.resolve_commands(pose.commands,Callable(self,"texture")),tint)

func texture(path: String) -> Texture2D:
	return textures.get(path) as Texture2D

