extends RefCounted
## Signed small-deposit NE impact and timed recoil.
const ATLAS := "res://assets/art/action_v6/mining_frame_family_candidate01/northeast_wrist01/impact_recovery_authored.png"
const ATLAS_COLUMNS := 8
const TEXTURES := {
	ATLAS:{"sha256":"c68afca918f5d25335378ab9394d6620b894de54b56449e8d547a3e7531e1953",
		"pixel_sha256":"484c907ea7b2113520e32161f6dd73fc9313545f2fe0370298386331221f714a"}
}
const TEXTURE_SIZES := {ATLAS:Vector2(512,256)}
const OPTIONS := [
	[
		{"slot":0,"degrees":8,"shift":Vector2(0,0),"grips":[Vector2i(36,39), Vector2i(36,40), Vector2i(37,39), Vector2i(37,40)]},
		{"slot":1,"degrees":8,"shift":Vector2(0,0),"grips":[Vector2i(36,40), Vector2i(36,41), Vector2i(37,40), Vector2i(37,41)]},
		{"slot":1,"degrees":5.333333,"shift":Vector2(0,0),"grips":[Vector2i(36,40), Vector2i(36,41), Vector2i(37,40), Vector2i(37,41)]},
		{"slot":1,"degrees":2.666667,"shift":Vector2(0,0),"grips":[Vector2i(36,40), Vector2i(36,41), Vector2i(37,40), Vector2i(37,41)]},
	],
	[
		{"slot":2,"degrees":0,"shift":Vector2(1,0),"grips":[Vector2i(37,39), Vector2i(37,40), Vector2i(38,39), Vector2i(38,40)]},
		{"slot":3,"degrees":0,"shift":Vector2(1,0),"grips":[Vector2i(37,40), Vector2i(37,41), Vector2i(38,40), Vector2i(38,41)]},
		{"slot":3,"degrees":0.0,"shift":Vector2(1,0),"grips":[Vector2i(37,40), Vector2i(37,41), Vector2i(38,40), Vector2i(38,41)]},
		{"slot":1,"degrees":0.0,"shift":Vector2(0,0),"grips":[Vector2i(36,40), Vector2i(36,41), Vector2i(37,40), Vector2i(37,41)]},
	],
	[
		{"slot":0,"degrees":12,"shift":Vector2(0,0),"grips":[Vector2i(36,39), Vector2i(36,40), Vector2i(37,39), Vector2i(37,40)]},
		{"slot":1,"degrees":12,"shift":Vector2(0,0),"grips":[Vector2i(36,40), Vector2i(36,41), Vector2i(37,40), Vector2i(37,41)]},
		{"slot":1,"degrees":8.0,"shift":Vector2(0,0),"grips":[Vector2i(36,40), Vector2i(36,41), Vector2i(37,40), Vector2i(37,41)]},
		{"slot":1,"degrees":4.0,"shift":Vector2(0,0),"grips":[Vector2i(36,40), Vector2i(36,41), Vector2i(37,40), Vector2i(37,41)]},
	],
	[
		{"slot":4,"degrees":0,"shift":Vector2(1,-1),"grips":[Vector2i(37,38), Vector2i(37,39), Vector2i(38,38), Vector2i(38,39)]},
		{"slot":5,"degrees":0,"shift":Vector2(1,-1),"grips":[Vector2i(37,39), Vector2i(37,40), Vector2i(38,39), Vector2i(38,40)]},
		{"slot":5,"degrees":0.0,"shift":Vector2(1,-1),"grips":[Vector2i(37,39), Vector2i(37,40), Vector2i(38,39), Vector2i(38,40)]},
		{"slot":1,"degrees":0.0,"shift":Vector2(0,0),"grips":[Vector2i(36,40), Vector2i(36,41), Vector2i(37,40), Vector2i(37,41)]},
	],
	[
		{"slot":6,"degrees":0,"shift":Vector2(2,0),"grips":[Vector2i(38,39), Vector2i(38,40), Vector2i(39,39), Vector2i(39,40)]},
		{"slot":7,"degrees":0,"shift":Vector2(2,0),"grips":[Vector2i(38,40), Vector2i(38,41), Vector2i(39,40), Vector2i(39,41)]},
		{"slot":3,"degrees":0.0,"shift":Vector2(1,0),"grips":[Vector2i(37,40), Vector2i(37,41), Vector2i(38,40), Vector2i(38,41)]},
		{"slot":3,"degrees":0.0,"shift":Vector2(1,0),"grips":[Vector2i(37,40), Vector2i(37,41), Vector2i(38,40), Vector2i(38,41)]},
	],
	[
		{"slot":8,"degrees":0,"shift":Vector2(1,-2),"grips":[Vector2i(37,37), Vector2i(37,38), Vector2i(38,37), Vector2i(38,38)]},
		{"slot":9,"degrees":0,"shift":Vector2(1,-2),"grips":[Vector2i(37,38), Vector2i(37,39), Vector2i(38,38), Vector2i(38,39)]},
		{"slot":5,"degrees":0.0,"shift":Vector2(1,-1),"grips":[Vector2i(37,39), Vector2i(37,40), Vector2i(38,39), Vector2i(38,40)]},
		{"slot":10,"degrees":0.0,"shift":Vector2(0,-1),"grips":[Vector2i(36,39), Vector2i(36,40), Vector2i(37,39), Vector2i(37,40)]},
	],
	[
		{"slot":11,"degrees":0,"shift":Vector2(2,-2),"grips":[Vector2i(38,37), Vector2i(38,38), Vector2i(39,37), Vector2i(39,38)]},
		{"slot":12,"degrees":0,"shift":Vector2(2,-2),"grips":[Vector2i(38,38), Vector2i(38,39), Vector2i(39,38), Vector2i(39,39)]},
		{"slot":5,"degrees":0.0,"shift":Vector2(1,-1),"grips":[Vector2i(37,39), Vector2i(37,40), Vector2i(38,39), Vector2i(38,40)]},
		{"slot":5,"degrees":0.0,"shift":Vector2(1,-1),"grips":[Vector2i(37,39), Vector2i(37,40), Vector2i(38,39), Vector2i(38,40)]},
	],
	[
		{"slot":6,"degrees":12,"shift":Vector2(2,0),"grips":[Vector2i(38,39), Vector2i(38,40), Vector2i(39,39), Vector2i(39,40)]},
		{"slot":7,"degrees":12,"shift":Vector2(2,0),"grips":[Vector2i(38,40), Vector2i(38,41), Vector2i(39,40), Vector2i(39,41)]},
		{"slot":3,"degrees":8.0,"shift":Vector2(1,0),"grips":[Vector2i(37,40), Vector2i(37,41), Vector2i(38,40), Vector2i(38,41)]},
		{"slot":3,"degrees":4.0,"shift":Vector2(1,0),"grips":[Vector2i(37,40), Vector2i(37,41), Vector2i(38,40), Vector2i(38,41)]},
	],
	[
		{"slot":13,"degrees":0,"shift":Vector2(2,-3),"grips":[Vector2i(38,36), Vector2i(38,37), Vector2i(39,36), Vector2i(39,37)]},
		{"slot":14,"degrees":0,"shift":Vector2(2,-3),"grips":[Vector2i(38,37), Vector2i(38,38), Vector2i(39,37), Vector2i(39,38)]},
		{"slot":9,"degrees":0.0,"shift":Vector2(1,-2),"grips":[Vector2i(37,38), Vector2i(37,39), Vector2i(38,38), Vector2i(38,39)]},
		{"slot":5,"degrees":0.0,"shift":Vector2(1,-1),"grips":[Vector2i(37,39), Vector2i(37,40), Vector2i(38,39), Vector2i(38,40)]},
	],
	[
		{"slot":15,"degrees":0,"shift":Vector2(2,-4),"grips":[Vector2i(38,35), Vector2i(38,36), Vector2i(39,35), Vector2i(39,36)]},
		{"slot":16,"degrees":0,"shift":Vector2(2,-4),"grips":[Vector2i(38,36), Vector2i(38,37), Vector2i(39,36), Vector2i(39,37)]},
		{"slot":17,"degrees":0.0,"shift":Vector2(1,-3),"grips":[Vector2i(37,37), Vector2i(37,38), Vector2i(38,37), Vector2i(38,38)]},
		{"slot":5,"degrees":0.0,"shift":Vector2(1,-1),"grips":[Vector2i(37,39), Vector2i(37,40), Vector2i(38,39), Vector2i(38,40)]},
	],
	[
		{"slot":18,"degrees":0,"shift":Vector2(3,-4),"grips":[Vector2i(39,35), Vector2i(39,36), Vector2i(40,35), Vector2i(40,36)]},
		{"slot":19,"degrees":0,"shift":Vector2(3,-4),"grips":[Vector2i(39,36), Vector2i(39,37), Vector2i(40,36), Vector2i(40,37)]},
		{"slot":14,"degrees":0.0,"shift":Vector2(2,-3),"grips":[Vector2i(38,37), Vector2i(38,38), Vector2i(39,37), Vector2i(39,38)]},
		{"slot":5,"degrees":0.0,"shift":Vector2(1,-1),"grips":[Vector2i(37,39), Vector2i(37,40), Vector2i(38,39), Vector2i(38,40)]},
	],
	[
		{"slot":20,"degrees":0,"shift":Vector2(4,-4),"grips":[Vector2i(40,35), Vector2i(40,36), Vector2i(41,35), Vector2i(41,36)]},
		{"slot":21,"degrees":0,"shift":Vector2(4,-4),"grips":[Vector2i(40,36), Vector2i(40,37), Vector2i(41,36), Vector2i(41,37)]},
		{"slot":22,"degrees":0.0,"shift":Vector2(3,-3),"grips":[Vector2i(39,37), Vector2i(39,38), Vector2i(40,37), Vector2i(40,38)]},
		{"slot":5,"degrees":0.0,"shift":Vector2(1,-1),"grips":[Vector2i(37,39), Vector2i(37,40), Vector2i(38,39), Vector2i(38,40)]},
	],
	[
		{"slot":23,"degrees":0,"shift":Vector2(5,-6),"grips":[Vector2i(41,33), Vector2i(41,34), Vector2i(42,33), Vector2i(42,34)]},
		{"slot":24,"degrees":0,"shift":Vector2(5,-6),"grips":[Vector2i(41,34), Vector2i(41,35), Vector2i(42,34), Vector2i(42,35)]},
		{"slot":19,"degrees":0.0,"shift":Vector2(3,-4),"grips":[Vector2i(39,36), Vector2i(39,37), Vector2i(40,36), Vector2i(40,37)]},
		{"slot":12,"degrees":0.0,"shift":Vector2(2,-2),"grips":[Vector2i(38,38), Vector2i(38,39), Vector2i(39,38), Vector2i(39,39)]},
	],
]
const CRYSTAL_HOLDOUT := "crystal_1x1_small02_take02"
const CRYSTAL_HOLDOUT_TURN := [16.0,16.0,32.0/3.0,16.0/3.0]
const STAGES := [140,180,213,246]
const RESTORE_MS := 279
const BODY_PATH := "res://assets/art/action_v6/mining_northeast_lowered_pilot01/atlas03/body_full.png"
const MAX_RELEASE_STEP := 4.0
const MAX_EXTRA_DOWNSWING_STEP := 2.0

static func prepare_options(base: Array) -> Array[Dictionary]:
	if base.size()<5 or base[2].start_ms!=140 or base[3].start_ms!=180 or base[4].start_ms!=400:
		return []
	for index: int in [2,3]:
		var commands: Array=base[index].commands
		if commands.size()!=3 or commands[0].kind!="equipment" or commands[0].depth!=-30 \
			or commands[1].kind!="equipment" or commands[1].depth!=-10 or commands[2].kind!="body" \
			or commands[2].path!=BODY_PATH or commands[2].source!=Rect2(index*64,0,64,64) \
			or commands[2].destination.size!=Vector2(54,54):
			return []
	var prepared: Array[Dictionary]=[]
	var options := OPTIONS.duplicate()
	var crystal_holdout: Array = OPTIONS[0].duplicate(true)
	for index: int in range(crystal_holdout.size()):
		crystal_holdout[index].degrees = CRYSTAL_HOLDOUT_TURN[index]
	options.append(crystal_holdout)
	for option: Array in options:
		var tail: Array[Dictionary]=[]
		var registrations: Array=[]
		for index: int in range(STAGES.size()):
			var spec: Dictionary=option[index]
			tail.append(_frame(base[2 if index==0 else 3],spec,STAGES[index]))
			registrations.append(spec.grips)
		var restored: Dictionary=base[3].duplicate()
		restored.start_ms=RESTORE_MS
		tail.append(restored)
		for index: int in range(4,base.size()):
			tail.append(base[index])
		prepared.append({"tail":tail,"turn":deg_to_rad(option[0].degrees),"grips":registrations})
	prepared[-1]["surface"] = CRYSTAL_HOLDOUT
	return prepared

static func registered_release(poses: Array[Dictionary], registrations: Array,
		preparation_edge: Vector2, base_impact_edge: Vector2) -> bool:
	for index: int in range(STAGES.size()):
		var pose := poses[index]
		if pose.get("start_ms",-1)!=STAGES[index] or pose.get("commands",[]).size()!=3:
			return false
		var gear: Dictionary=pose.commands[0]
		var body: Dictionary=pose.commands[2]
		if Vector2i(Vector2(gear.origin)-body.destination.position) not in registrations[index]:
			return false
	if preparation_edge.distance_to(poses[0].working_edge) \
		>preparation_edge.distance_to(base_impact_edge)+MAX_EXTRA_DOWNSWING_STEP:
		return false
	for index: int in range(1,poses.size()):
		var previous: Vector2=poses[index-1].working_edge
		if previous.distance_to(poses[index].working_edge)>MAX_RELEASE_STEP:
			return false
	return true

static func _frame(base: Dictionary, spec: Dictionary, start_ms: int) -> Dictionary:
	var frame := base.duplicate(true)
	var angle := deg_to_rad(float(spec.degrees))
	var slot: int=spec.slot
	var cell := Vector2(slot % ATLAS_COLUMNS,int(slot / float(ATLAS_COLUMNS)))*64.0
	frame.start_ms=start_ms
	frame.working_edge=Vector2(frame.working_edge).rotated(angle)
	for command: Dictionary in frame.commands:
		if command.kind=="equipment":
			command.origin+=spec.shift
			command.rotation+=angle
		else:
			command.path=ATLAS
			command.source=Rect2(cell,Vector2(64,64))
	return frame

