extends RefCounted
## Two fixed source poses. Opening is presentation, never capture/range authority.
const Render = preload("res://scripts/semantic_renderer.gd")
const Actions = preload("res://scripts/action_definitions.gd")
const FIXTURE := "res://assets/art/action_v6/net_south_stills01/rig_stills01/fixture_pending01.json"
const FIXTURE_SHA := "52a575003ad7877faced7bc5fafa0d647cbeb3cd5fd41d1fbbaf2f7b73a57097"
var valid := false
var error := ""
var raw: Dictionary = {}
var textures: Dictionary = {}
var images: Dictionary = {}
var samples: Array[Dictionary] = []
var gears: Array[Dictionary] = []
var loads := 0

func _init() -> void: _load_once()
func _fail(reason: String) -> bool:
	error=reason
	return false
func _v(value: Array) -> Vector2: return Vector2(float(value[0]),float(value[1]))
func _rect(value: Array) -> Rect2: return Rect2(float(value[0]),float(value[1]),float(value[2]),float(value[3]))
func _load_once() -> bool:
	loads+=1
	if loads!=1 or FileAccess.get_sha256(FIXTURE)!=FIXTURE_SHA: return _fail("fixture_hash")
	var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	if not parsed is Dictionary: return _fail("fixture_dictionary")
	raw=parsed
	if raw.schema!="lv_net_S_two_stills01" or raw.status!="pending_native_and_independent_review": return _fail("fixture_schema")
	if _v(raw.canvas)!=Vector2(64,64) or _v(raw.pivot)!=Vector2(32,60) or _v(raw.registration_offset)!=Vector2.ZERO or float(raw.scale_height)!=56.0: return _fail("fixed_registration")
	if raw.family!="net" or raw.direction!="down" or int(raw.tier)!=0: return _fail("scope")
	var definition: Dictionary=Actions.definition("net")
	if float(definition.duration)!=0.32 or float(definition.contact_time)!=0.16 or float(definition.lock_duration)!=0.36 or float(definition.movement_lock_duration)!=0.32 or float(definition.energy_cost)!=3.0 or definition.energy_when!="contact_on_success": return _fail("native_clock_contract")
	if raw.source_authority.size()!=9: return _fail("nine_source_PNGs")
	for path: String in raw.source_authority:
		var declared: Dictionary=raw.source_authority[path]
		if FileAccess.get_sha256(path)!=str(declared.sha256): return _fail("source_hash:"+path)
		var image:=Image.new()
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK: return _fail("source_png:"+path)
		if image.get_size()!=Vector2i(int(declared.size[0]),int(declared.size[1])): return _fail("source_size:"+path)
		images[path]=image
		textures[path]=ImageTexture.create_from_image(image)
	if raw.rows.size()!=2: return _fail("two_stills_only")
	for index: int in range(2):
		var row: Dictionary=raw.rows[index]
		if row.anchor_id!=["net-s-load40","net-s-sweep160"][index] or int(row.native_ms_metadata_only)!=[40,160][index] or float(row.body_phase_metadata_only)!=Actions.body_phase("net",float(row.native_ms_metadata_only)/1000.0): return _fail("anchor_clock")
		if row.secondary_active!=false or row.tool_origin!=row.hand or float(row.tool_rotation)!=0.0: return _fail("rig")
		var layers: Array[Dictionary]=[]
		if row.body_layers.size()!=6: return _fail("six_body_layers")
		for layer_index: int in range(6):
			var layer: Dictionary=row.body_layers[layer_index]
			if not textures.has(str(layer.path)) or int(layer.depth)!=[-5,0,1,3,5,20][layer_index]: return _fail("body_authority_order")
			var rect:=_rect(layer.rect)
			if rect!=Rect2(index*64,0,64,64) or not Rect2(Vector2.ZERO,images[layer.path].get_size()).encloses(rect): return _fail("body_rect")
			layers.append({"path":str(layer.path),"rect":rect,"depth":int(layer.depth)})
		var hand:=_v(row.hand)
		var opening:=_v(row.opening_centre)
		var grip:=_v(row.gear_grip)
		var sample: Dictionary={"valid":true,"dataset_id":"hero_net_S_stills01","family":"net","direction":"down","canvas":Vector2(64,64),"pivot":Vector2(32,60),"registration_offset":Vector2.ZERO,"scale_height":56.0,"contact_native":hand+opening-grip,"layers":layers,"sockets":{"primary_hand":hand,"secondary_hand":_v(row.counterbalance_hand),"secondary_active":false},"tool":{"origin":hand,"rotation":0.0,"depth":10,"visible":true}}
		var gear: Dictionary={"valid":true,"dataset_id":"hero_net_S_stills01","scale_height":56.0,"path":str(row.gear_path),"rect":Rect2(0,0,80,112),"grip_primary":grip,"grip_secondary":grip,"working_edge":opening,"segments":[{"rect":Rect2(0,0,80,112),"depth_offset":0}]}
		if not textures.has(gear.path) or _v(row.gear_canvas)!=Vector2(80,112) or row.tool_segments.size()!=1 or _rect(row.tool_segments[0].rect)!=gear.rect or int(row.tool_segments[0].depth)!=10: return _fail("rigid_tool_source")
		var tool_image: Image=images[gear.path]
		if tool_image.get_pixelv(Vector2i(grip)).a!=1.0: return _fail("shaft_grip_opaque")
		if roundi(tool_image.get_pixelv(Vector2i(opening)).a*255.0)!=int(row.opening_centre_alpha): return _fail("opening_marker_declared_alpha")
		var clear_count:=0
		for y: int in range(int(opening.y)-5,int(opening.y)+6):
			for x: int in range(int(opening.x)-5,int(opening.x)+6):
				if tool_image.get_pixel(x,y).a==0.0: clear_count+=1
		if clear_count!=int(row.opening_clear_pixels_in_11x11) or clear_count<80: return _fail("hollow_opening") # Mesh may cross the landmark; alpha is never capture authority.
		var primary_image: Image=images[str(row.body_layers[5].path)]
		var far_image: Image=images[str(row.body_layers[3].path)]
		if primary_image.get_pixelv(Vector2i(hand)+Vector2i(index*64,0)).a!=1.0 or far_image.get_pixelv(Vector2i(_v(row.counterbalance_hand))+Vector2i(index*64,0)).a!=1.0: return _fail("real_palm_pixels")
		var prepared: Dictionary=Render.prepare(sample,gear,Vector2(120.25,220.375),47)
		if not prepared.get("valid",false): return _fail("prepare:"+str(prepared.get("reason_code")))
		samples.append(sample)
		gears.append(gear)
	valid=true
	return true

func prepare(index: int,feet: Vector2,height: float=47.0) -> Dictionary:
	if not valid: return {"valid":false,"reason_code":error}
	if index<0 or index>=2: return {"valid":false,"reason_code":"still_index"}
	return Render.prepare(samples[index],gears[index],feet,height)

func draw_pose(canvas: CanvasItem,prepared: Dictionary,body_only: bool=false) -> bool:
	if not is_instance_valid(canvas) or not valid or not prepared.get("valid",false): return false
	var commands: Array[Dictionary]=[]
	for raw_command: Dictionary in prepared.commands:
		if body_only and raw_command.kind=="equipment": continue
		if not textures.has(str(raw_command.path)): return false
		var command: Dictionary=raw_command.duplicate()
		command.texture=textures[str(command.path)]
		commands.append(command)
	return Render.draw_commands(canvas,commands,Color.WHITE)
