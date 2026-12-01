extends RefCounted
## Signed NE preparation variants. Each registration is a native gear origin relative to the body.
const ATLAS := "res://assets/art/action_v6/mining_frame_family_candidate01/northeast_wrist01/windup_stone_corridors.png"
const ATLAS_COLUMNS := 8
const STONE_ONLY_FROM := 5
const TEXTURES := {
	ATLAS:{"sha256":"7b3f5b60838194f6e23311caf040ff9ff2db8ba9a5edc210b2cd75c4205f65a4",
		"pixel_sha256":"1af7c0a0d7fcf7b4c10b84a4a4174366ec4abac4a411fd62d5f52cedcaae9c5c"}
}
const TEXTURE_SIZES := {ATLAS:Vector2(512,192)}
const OPTIONS := [
	[
		{"slot":0,"degrees":-8,"shift":Vector2(0,0),"grip_origins":[Vector2i(34,19), Vector2i(34,20), Vector2i(35,19), Vector2i(35,20)]},
		{"slot":1,"degrees":-12,"shift":Vector2(0,0),"grip_origins":[Vector2i(35,20), Vector2i(36,20)]},
		{"slot":2,"degrees":-12,"shift":Vector2(-4,0),"grip_origins":[Vector2i(31,20), Vector2i(32,20)]},
	],
	[
		{"slot":3,"degrees":-10,"shift":Vector2(0,-1),"grip_origins":[Vector2i(34,18), Vector2i(34,19), Vector2i(35,18), Vector2i(35,19)]},
		{"slot":4,"degrees":-14,"shift":Vector2(-2,-1),"grip_origins":[Vector2i(33,19), Vector2i(34,19)]},
		{"slot":5,"degrees":-14,"shift":Vector2(-5,1),"grip_origins":[Vector2i(30,21), Vector2i(31,21)]},
	],
	[
		{"slot":3,"degrees":-10,"shift":Vector2(0,-1),"grip_origins":[Vector2i(34,18), Vector2i(34,19), Vector2i(35,18), Vector2i(35,19)]},
		{"slot":6,"degrees":-14,"shift":Vector2(-4,-1),"grip_origins":[Vector2i(31,19), Vector2i(31,20), Vector2i(32,19), Vector2i(32,20)]},
		{"slot":7,"degrees":-14,"shift":Vector2(-6,1),"grip_origins":[Vector2i(29,21), Vector2i(29,22), Vector2i(30,21), Vector2i(30,22)]},
	],
	[
		{"slot":0,"degrees":-4,"shift":Vector2(0,0),"grip_origins":[Vector2i(34,19), Vector2i(34,20), Vector2i(35,19), Vector2i(35,20)]},
		{"slot":8,"degrees":-12,"shift":Vector2(0,-1),"grip_origins":[Vector2i(35,19), Vector2i(35,20), Vector2i(36,19), Vector2i(36,20)]},
		{"slot":9,"degrees":-12,"shift":Vector2(-2,0),"grip_origins":[Vector2i(33,20), Vector2i(33,21), Vector2i(34,20), Vector2i(34,21)]},
	],
	[
		{"slot":0,"degrees":-20,"shift":Vector2(0,0),"grip_origins":[Vector2i(35,19), Vector2i(35,20)]},
		{"slot":10,"degrees":-14,"shift":Vector2(-2,-2),"grip_origins":[Vector2i(33,18), Vector2i(34,18)]},
		{"slot":11,"degrees":-14,"shift":Vector2(-4,1),"grip_origins":[Vector2i(31,21), Vector2i(32,21)]},
	],
	[
		{"slot":0,"degrees":-20,"shift":Vector2(0,0),"grip_origins":[Vector2i(35,19), Vector2i(35,20)]},
		{"slot":12,"degrees":-14,"shift":Vector2(-4,-1),"grip_origins":[Vector2i(31,19), Vector2i(32,19)]},
		{"slot":13,"degrees":-14,"shift":Vector2(-7,1),"grip_origins":[Vector2i(28,21), Vector2i(29,21)]},
	],
	[
		{"slot":0,"degrees":-16,"shift":Vector2(0,0),"grip_origins":[Vector2i(35,19), Vector2i(35,20)]},
		{"slot":6,"degrees":-20,"shift":Vector2(-4,-1),"grip_origins":[Vector2i(31,19), Vector2i(31,20), Vector2i(32,19), Vector2i(32,20)]},
		{"slot":14,"degrees":-20,"shift":Vector2(-6,2),"grip_origins":[Vector2i(29,22), Vector2i(29,23), Vector2i(30,22), Vector2i(30,23)]},
	],
	[
		{"slot":15,"degrees":-10,"shift":Vector2(-1,0),"grip_origins":[Vector2i(33,19), Vector2i(33,20), Vector2i(34,19), Vector2i(34,20)]},
		{"slot":16,"degrees":-14,"shift":Vector2(-5,-1),"grip_origins":[Vector2i(30,19), Vector2i(31,19)]},
		{"slot":17,"degrees":-14,"shift":Vector2(-7,2),"grip_origins":[Vector2i(28,22), Vector2i(29,22)]},
	],
]
const BASE_BODY := "res://assets/art/action_v6/mining_northeast_lowered_pilot01/atlas03/body_full.png"
const SURFACE_SHA := {
	"stone_1x1_tile01":"293cdd956925e1c817d73275271c39cbe2c0ecf02ca01a5a78bd7dae336df300",
	"copper_1x1_small02_take01":"08a10229373f9d9c94dd103dcbda6834c536ac7a162ffc0a7cc66f06e75f53c2",
	"iron_1x1_small02_take01":"7bf7aa027f8b394009d13d55917ca784e0e9d48701246c9da105f552bc52975b",
	"crystal_1x1_small02_take02":"63073664953e32e5cb47bbd6355f7a1929c071ae293d2bd944ba0ab325b8025e",
}
const BASE_AGES: Array[float] = [0.0,.100]
const REVISED_AGES: Array[float] = [0.0,.100,.124]
const KEY_TIMES := [0,100,124]
const EDGE_STEP_ALLOWANCE := 2.0

static func supports(geometry: Dictionary) -> bool:
	var identity: Variant=geometry.get("variant_id")
	return geometry.get("valid",false) and SURFACE_SHA.has(identity) \
		and SURFACE_SHA[identity]==geometry.get("source_sha256")

static func prepare_options(base: Array) -> Array[Dictionary]:
	if base.size()<3 or base[0].start_ms!=0 or base[1].start_ms!=100 or base[2].start_ms!=140:
		return []
	for index: int in range(2):
		var commands: Array=base[index].commands
		if commands.size()!=3 or commands[0].kind!="equipment" or commands[0].depth!=-30 \
			or commands[1].kind!="equipment" or commands[1].depth!=-10 or commands[2].kind!="body" \
			or commands[2].path!=BASE_BODY or commands[2].source!=Rect2(index*64,0,64,64) \
			or commands[2].destination.size!=Vector2(54,54):
			return []
	var options: Array[Dictionary]=[]
	for option_index: int in range(OPTIONS.size()):
		var entry: Array=OPTIONS[option_index]
		var frames: Array[Dictionary]=[]
		var registration: Array=[]
		for index: int in range(3):
			var spec: Dictionary=entry[index]
			frames.append(_frame(base[mini(index,1)],spec,KEY_TIMES[index]))
			registration.append(spec.grip_origins)
		for index: int in range(2,base.size()):
			frames.append(base[index])
		var surface := "stone_1x1_tile01" if option_index>=STONE_ONLY_FROM else ""
		options.append({"frames":frames,"registration":registration,"surface":surface})
	return options

static func registered_motion(prepared: Array[Dictionary], baseline: Array[Dictionary],
		impact: Dictionary, registration: Array) -> bool:
	for index: int in range(3):
		var pose := prepared[index]
		if pose.get("start_ms",-1)!=KEY_TIMES[index] or pose.get("commands",[]).size()!=3:
			return false
		var tool: Dictionary=pose.commands[0]
		var body: Dictionary=pose.commands[2]
		if Vector2i(Vector2(tool.origin)-body.destination.position) not in registration[index]:
			return false
	var edge: Vector2=impact.working_edge
	var first: Vector2=prepared[0].working_edge
	var second: Vector2=prepared[1].working_edge
	var bridge: Vector2=prepared[2].working_edge
	var old_first: Vector2=baseline[0].working_edge
	var old_second: Vector2=baseline[1].working_edge
	return first.distance_to(second)<=old_first.distance_to(old_second)+EDGE_STEP_ALLOWANCE \
		and bridge.distance_to(edge)<=old_second.distance_to(edge)+EDGE_STEP_ALLOWANCE \
		and first.distance_to(edge)>=second.distance_to(edge) \
		and second.distance_to(edge)>=bridge.distance_to(edge)

static func _frame(base: Dictionary, spec: Dictionary, start_ms: int) -> Dictionary:
	var frame := base.duplicate(true)
	var turn := deg_to_rad(float(spec.degrees))
	var slot: int=spec.slot
	var cell := Vector2(slot % ATLAS_COLUMNS, int(slot / float(ATLAS_COLUMNS)))*64.0
	frame.start_ms=start_ms
	frame.working_edge=Vector2(frame.working_edge).rotated(turn)
	for command: Dictionary in frame.commands:
		if command.kind=="equipment":
			command.origin+=spec.shift
			command.rotation+=turn
		else:
			command.path=ATLAS
			command.source=Rect2(cell,Vector2(64,64))
	return frame

