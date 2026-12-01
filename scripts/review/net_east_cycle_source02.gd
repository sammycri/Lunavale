extends RefCounted
## Own E/starter net source cycle. No Main, Game, capture target/WorkIntent binding.
const Render = preload("res://scripts/semantic_renderer.gd")
const Actions = preload("res://scripts/action_definitions.gd")
const FIXTURE := "res://assets/art/action_v6/net_east_cycle01/rig_cycle01/fixture_pending01.json"
const FIXTURE_SHA := "50959c82586f137b22d76ba8b2b364f5ad36444e2dec1cd9cc1eaa7512d103a2"
const START_MS := [0,16,40,80,160,200,240,280,310]
const DURATION := 0.32
const CONTACT := 0.16
var valid := false
var error := ""
var raw: Dictionary = {}
var textures: Dictionary = {}
var images: Dictionary = {}
var samples: Array[Dictionary] = []
var gears: Array[Dictionary] = []
var loads := 0

func _init() -> void:
	_load_once()

func _fail(reason: String) -> bool:
	error = reason
	return false

func _v(value: Array) -> Vector2:
	return Vector2(float(value[0]),float(value[1]))

func _rect(value: Array) -> Rect2:
	return Rect2(float(value[0]),float(value[1]),float(value[2]),float(value[3]))

func _load_once() -> bool:
	loads += 1
	if loads != 1: return _fail("load_once")
	if FileAccess.get_sha256(FIXTURE)!=FIXTURE_SHA: return _fail("fixture_hash")
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	if not parsed is Dictionary: return _fail("fixture_dictionary")
	raw = parsed
	if raw.get("schema") != "lv_net_E_starter_cycle01" or raw.get("status") != "pending_native_and_independent_review": return _fail("fixture_schema")
	if _v(raw.canvas)!=Vector2(64,64) or _v(raw.pivot)!=Vector2(32,60) or _v(raw.registration_offset)!=Vector2.ZERO or float(raw.scale_height)!=56.0: return _fail("fixed_registration")
	if float(raw.get("duration_ms",0)) != 320.0 or float(raw.get("contact_ms",0)) != 160.0 or float(raw.get("input_recovery_ms",0)) != 360.0: return _fail("native_clock")
	if Actions.duration("net") != DURATION or Actions.contact_time("net") != CONTACT: return _fail("native_definition_changed")
	var definition: Dictionary=Actions.definition("net")
	if float(definition.lock_duration)!=0.36 or float(definition.movement_lock_duration)!=0.32 or float(definition.energy_cost)!=3.0 or definition.energy_when!="contact_on_success": return _fail("native_recovery_cost_contract")
	if not raw.get("source_authority") is Dictionary or raw.source_authority.size() != 17: return _fail("source_authority")
	for path: String in raw.source_authority:
		var declared: Dictionary = raw.source_authority[path]
		if FileAccess.get_sha256(path) != str(declared.sha256): return _fail("source_hash:"+path)
		var image := Image.new()
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path)) != OK: return _fail("source_png:"+path)
		if image.get_size() != Vector2i(int(declared.size[0]),int(declared.size[1])): return _fail("source_size:"+path)
		images[path] = image
		textures[path] = ImageTexture.create_from_image(image)
	var anchors: Dictionary = raw.get("accepted_anchors",{})
	if FileAccess.get_sha256(str(anchors.get("fixture",""))) != str(anchors.get("sha256","")): return _fail("anchor_fixture_hash")
	if FileAccess.get_sha256(str(anchors.get("source_gate",""))) != str(anchors.get("sha256_gate","")): return _fail("anchor_gate_hash")
	var accepted: Variant = JSON.parse_string(FileAccess.get_file_as_string(str(anchors.fixture)))
	if not accepted is Dictionary or not accepted.get("rows") is Array or accepted.rows.size() != 2: return _fail("accepted_rows")
	if not raw.get("rows") is Array or raw.rows.size() != START_MS.size(): return _fail("nine_keys")
	for index: int in range(START_MS.size()):
		var timed: Dictionary = raw.rows[index]
		var expected_end: int = START_MS[index+1] if index+1<START_MS.size() else 320
		if int(timed.visual_index) != index or float(timed.start_ms) != float(START_MS[index]) or float(timed.end_ms) != float(expected_end): return _fail("clock_row:"+str(index))
		var row: Dictionary = timed.pose
		if index in [2,4]:
			var anchor_index: int = 0 if index == 2 else 1
			if timed.get("anchor_row_literal") != accepted.rows[anchor_index] or row != accepted.rows[anchor_index]: return _fail("anchor_not_literal")
		if row.secondary_active != false or row.tool_origin != row.hand: return _fail("single_real_grip")
		var layers: Array[Dictionary] = []
		for layer: Dictionary in row.body_layers:
			if not textures.has(str(layer.path)): return _fail("body_authority")
			var rect := _rect(layer.rect)
			if rect.size != Vector2(64,64) or not Rect2(Vector2.ZERO,images[layer.path].get_size()).encloses(rect): return _fail("body_rect")
			layers.append({"path":str(layer.path),"rect":rect,"depth":int(layer.depth)})
		var visible: bool = bool(row.get("tool_visible",true))
		if visible != (index not in [0,8]): return _fail("idle_bookend_visibility")
		if index in [0,8]:
			if layers.size()!=1 or layers[0].path!=str(raw.idle_reference) or layers[0].rect!=Rect2(0,0,64,64): return _fail("idle_bookend_literal")
		var hand := _v(row.hand)
		var tip: Vector2 = hand+_v(row.opening_centre)-_v(row.gear_grip)
		var sample: Dictionary = {"valid":true,"dataset_id":"hero_net_E_cycle01","family":"net","direction":"right","canvas":Vector2(64,64),"pivot":Vector2(32,60),"registration_offset":Vector2.ZERO,"scale_height":56.0,"contact_native":tip,"layers":layers,"sockets":{"primary_hand":hand,"secondary_hand":_v(row.counterbalance_hand),"secondary_active":false},"tool":{"origin":hand,"rotation":0.0,"depth":10,"visible":visible}}
		var segments: Array[Dictionary] = []
		for segment: Dictionary in row.tool_segments:
			segments.append({"rect":_rect(segment.rect),"depth_offset":int(segment.depth)-10})
		var gear: Dictionary = {"valid":true,"dataset_id":"hero_net_E_cycle01","scale_height":56.0,"path":str(row.gear_path),"rect":Rect2(0,0,80,48),"grip_primary":_v(row.gear_grip),"grip_secondary":_v(row.gear_grip),"working_edge":_v(row.opening_centre),"segments":segments}
		if not textures.has(gear.path): return _fail("gear_authority")
		if images[gear.path].get_pixelv(Vector2i(int(row.gear_grip[0]),int(row.gear_grip[1]))).a != 1.0: return _fail("grip_not_opaque")
		# Hollow opening marker is allowed to be transparent; it has no capture authority.
		if visible and roundi(images[gear.path].get_pixelv(Vector2i(_v(row.opening_centre))).a*255.0)!=int(row.opening_centre_alpha): return _fail("opening_alpha")
		if visible:
			if layers.size()!=6: return _fail("six_body_layers")
			var palm: Image=images[layers[5].path]
			var far_palm: Image=images[layers[3].path]
			if palm.get_pixelv(Vector2i(layers[5].rect.position+hand)).a!=1.0: return _fail("real_dominant_palm")
			if far_palm.get_pixelv(Vector2i(layers[3].rect.position+_v(row.counterbalance_hand))).a!=1.0: return _fail("real_counterbalance_palm")
		var prepared: Dictionary = Render.prepare(sample,gear,Vector2(120.25,220.375),47)
		if not prepared.get("valid",false): return _fail("prepare:"+str(prepared.get("reason_code")))
		samples.append(sample)
		gears.append(gear)
	valid = true
	return true

static func index_for_elapsed(elapsed: float) -> int:
	if not is_finite(elapsed): return -1
	var index := 0
	for key: int in range(START_MS.size()):
		if elapsed >= float(START_MS[key])/1000.0: index = key
	return index

static func phase_for_elapsed(elapsed: float) -> float:
	return Actions.body_phase("net",elapsed)

func prepare_key(index: int,feet: Vector2,height: float=47.0) -> Dictionary:
	if not valid: return {"valid":false,"reason_code":error}
	if index<0 or index>=samples.size(): return {"valid":false,"reason_code":"key_index"}
	var pose: Dictionary = Render.prepare(samples[index],gears[index],feet,height)
	if pose.get("valid",false):
		pose.frame = index
		pose.key = str(raw.rows[index].key)
	return pose

func prepare(elapsed: float,feet: Vector2,height: float=47.0) -> Dictionary:
	var pose: Dictionary = prepare_key(index_for_elapsed(elapsed),feet,height)
	if pose.get("valid",false):
		pose.elapsed = clampf(elapsed,0.0,DURATION)
		pose.phase = phase_for_elapsed(elapsed)
	return pose

func draw_pose(canvas: CanvasItem,prepared: Dictionary,color: Color=Color.WHITE) -> bool:
	if not is_instance_valid(canvas) or not valid or not prepared.get("valid",false): return false
	var commands: Array[Dictionary] = []
	for raw_command: Dictionary in prepared.commands:
		if not textures.has(str(raw_command.path)): return false
		var command: Dictionary = raw_command.duplicate()
		command.texture = textures[str(command.path)]
		commands.append(command)
	return Render.draw_commands(canvas,commands,color)
