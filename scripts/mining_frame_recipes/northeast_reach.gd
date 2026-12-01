extends RefCounted
## Northeast reach and release for the signed foreground copper 2×2 contact.
const Grid = preload("res://scripts/world_grid.gd")
const IMPACT_ATLAS := "res://assets/art/action_v6/mining_frame_family_candidate01/northeast_reach01/impact_grips01.png"
const RECOVERY_ATLAS := "res://assets/art/action_v6/mining_frame_family_candidate01/northeast_reach01/recovery_grips01.png"
const TEXTURES := {
	IMPACT_ATLAS:{"size":[192, 60],"sha256":"06a0b820b722d88690a42801ee76f105d079e95c12700ddfeccda060c4813a17",
		"pixel_sha256":"1a4af124d545d583eec3162a068db101d75e70d99db38ccf5c8893f8fabb721e"},
	RECOVERY_ATLAS:{"size":[384, 240],"sha256":"77d78f83369eebad6da65287e7c048a9a52189a0553c2a3775414fb18e9b4719",
		"pixel_sha256":"dbe0067dca5d7b67113908a8b3105c3de8c031b553f3dda5264b379e53fc6bdc"},
}
const RECOVERY_SLOTS := {
	"2,-2|43,42|48,39|44,43|49,41":Vector2i(0,0),
	"3,-2|43,42|48,39|44,43|49,42":Vector2i(64,0),
	"3,-2|43,42|48,39|45,43|50,42":Vector2i(128,0),
	"3,-2|43,42|48,39|45,43|51,42":Vector2i(192,0),
	"3,-2|44,42|49,39|44,42|50,41":Vector2i(256,0),
	"3,-2|44,42|49,39|45,43|50,41":Vector2i(320,0),
	"3,-2|44,42|49,39|45,43|50,42":Vector2i(0,60),
	"3,-2|44,42|49,39|46,43|51,42":Vector2i(64,60),
	"3,-2|44,42|49,39|46,43|52,42":Vector2i(128,60),
	"3,-2|44,43|49,40|44,43|49,42":Vector2i(192,60),
	"3,-2|44,43|49,40|44,43|50,42":Vector2i(256,60),
	"3,-3|43,41|48,38|45,42|51,41":Vector2i(320,60),
	"3,-3|44,41|49,38|44,41|50,40":Vector2i(0,120),
	"3,-3|44,41|49,38|46,42|52,41":Vector2i(64,120),
	"3,-3|44,42|49,39|44,42|50,41":Vector2i(128,120),
	"4,-3|44,41|49,38|46,42|52,41":Vector2i(192,120),
	"4,-3|45,41|50,38|45,41|51,40":Vector2i(256,120),
	"4,-3|45,41|50,38|47,42|53,41":Vector2i(320,120),
	"4,-3|45,42|50,39|45,42|51,41":Vector2i(0,180),
}
const Source := "res://assets/art/tile_resources_v1/large_family01/copper_2x2/take02/source.png"
const SourcePin := "23d03a8ba3aa15884fa96380487502bec368d1243af687cadfee5c56d7a8b93f"
const Variant := "copper_2x2_large01_take02"
const GripDelta := Vector2(3,-6)
const SKIN := [0xf8c17dff,0xfcad6dff,0xfea15bff,0xf38743ff]
const Options := [
	["short08",8.0,Vector2.ZERO,-1],
	["short18",18.0,Vector2.ZERO,-1],
	["wrist22",22.0,Vector2.ZERO,0],
	["wrist28",28.0,Vector2.ZERO,1],
	["reach28",28.0,Vector2(2,1),2],
]

static func apply_impact(pose: Dictionary, option: Array, bounds: Rect2) -> Dictionary:
	var result := pose.duplicate(true)
	var angle := deg_to_rad(option[1])
	var offset: Vector2 = option[2]
	var slot: int = option[3]
	var head: Dictionary = result.contact_head.definition
	for command: Dictionary in result.commands:
		if command.kind == "equipment":
			if command.depth == -30:
				result.working_edge = Vector2(command.origin) + offset + (Vector2(result.working_edge)-Vector2(command.origin)).rotated(angle)
			command.origin += offset
			command.rotation += angle
		elif slot >= 0 and command.kind == "body":
			command.path = option[4] if option.size() > 4 else IMPACT_ATLAS
			command.source = Rect2(slot*64,0,64,60)
	head.rotation += angle
	result["contact_bounds"] = bounds
	result["northeast_reach"] = option[0]
	return result

static func _registered(pose: Dictionary, resolver: Callable) -> bool:
	var gear: Dictionary = pose.commands[0]
	var body: Dictionary = {}
	for command: Dictionary in pose.commands:
		if command.kind == "body":
			body = command
			break
	if gear.kind != "equipment" or body.is_empty() or body.destination.size != Vector2(64,60):
		return false
	var source: Texture2D = resolver.call(body.path)
	if source == null:
		return false
	var art := source.get_image()
	var grips := _grips(gear,body)
	var region: Rect2 = body.source
	for grip: Vector2 in grips:
		var pixel := Vector2i(grip.round() + region.position)
		if not region.has_point(Vector2(pixel)) or int(art.get_pixelv(pixel).to_rgba32()) not in SKIN:
			return false
		var skin := 0
		for y: int in range(-1,2):
			for x: int in range(-1,2):
				var neighbor := pixel+Vector2i(x,y)
				if region.has_point(Vector2(neighbor)) and int(art.get_pixelv(neighbor).to_rgba32()) in SKIN:
					skin += 1
		if skin < 3:
			return false
	return true

static func choose(pose: Dictionary, geometry: Dictionary, cell: Vector2i, observer: RefCounted, resolver: Callable) -> Array:
	if geometry.get("variant_id") != Variant or geometry.get("source") != Source or geometry.get("source_sha256") != SourcePin:
		return []
	if pose.get("contact_head",{}).get("expected_depth") != 10:
		return []
	var feet: Vector2 = pose.feet
	var base: Dictionary = observer.evaluate(pose,pose.contact_head,geometry,feet.y,resolver)
	var bounds := Grid.rect(cell)
	if base.get("witness",false):
		return _choose_lower_left(pose,geometry,cell,bounds,base.point,observer,resolver)
	if base.get("reason_code") != "PresentationRefused:no_closed_pixel_contact":
		return []
	for option: Array in Options:
		var candidate := apply_impact(pose,option,bounds)
		if not _registered(candidate,resolver):
			continue
		var test: Dictionary = observer.evaluate(candidate,candidate.contact_head,geometry,feet.y,resolver)
		if test.get("kind") in ["edge","overlap"] and Grid.cell_at(test.point) == cell:
			return option
	return []

static func _choose_lower_left(pose: Dictionary, geometry: Dictionary, cell: Vector2i, bounds: Rect2,
		neighbor_point: Vector2, observer: RefCounted, resolver: Callable) -> Array:
	var footprint: Rect2i = geometry.footprint
	if footprint.size != Vector2i(2,2) or cell != footprint.position+Vector2i.DOWN \
		or Grid.cell_at(neighbor_point) != footprint.position:
		return []
	var bounded := pose.duplicate(true)
	bounded["contact_bounds"] = bounds
	var before: Dictionary = observer.evaluate(bounded,pose.contact_head,geometry,pose.feet.y,resolver)
	if before.get("reason_code") != "PresentationRefused:no_closed_pixel_contact":
		return []
	var option: Array = Options[0]
	var candidate := apply_impact(pose,option,bounds)
	if not _registered(candidate,resolver):
		return []
	var contact: Dictionary = observer.evaluate(candidate,candidate.contact_head,geometry,pose.feet.y,resolver)
	return option if contact.get("kind") in ["edge","overlap"] and Grid.cell_at(contact.point)==cell else []

## A short turn can close a receding contact while keeping both signed grip points.
static func choose_back_turn(pose: Dictionary, geometry: Dictionary, cell: Vector2i,
	observer: RefCounted, resolver: Callable) -> float:
	if geometry.get("variant_id") != Variant or geometry.get("source") != Source \
		or geometry.get("source_sha256") != SourcePin or pose.get("contact_head",{}).get("expected_depth") != -10:
		return 0.0
	var bounds := Grid.rect(cell)
	var trial := pose.duplicate(true)
	trial["contact_bounds"] = bounds
	var before: Dictionary = observer.evaluate(trial,trial.contact_head,geometry,pose.feet.y,resolver)
	if before.get("reason_code") != "PresentationRefused:no_closed_pixel_contact":
		return 0.0
	for degrees: float in [-2.0,-4.0,-6.0]:
		var candidate := trial.duplicate(true)
		apply_back_turn(candidate,degrees,.140,bounds)
		if not _registered(candidate,resolver):
			continue
		var witness: Dictionary = observer.evaluate(candidate,candidate.contact_head,geometry,pose.feet.y,resolver)
		if witness.get("kind") in ["edge","overlap"] and Grid.cell_at(witness.point) == cell:
			return degrees
	return 0.0

static func apply_back_turn(pose: Dictionary, degrees: float, age: float, bounds: Rect2) -> void:
	var impact: bool = pose.start_ms == 140
	if not impact and (pose.start_ms != 180 or age >= .213):
		return
	var angle := deg_to_rad(degrees)*(1.0 if impact else 1.0-smoothstep(.18,.213,age))
	var pivot: Vector2 = pose.commands[0].origin
	for command: Dictionary in pose.commands:
		if command.kind == "equipment":
			command.rotation += angle
	pose.working_edge = pivot+(Vector2(pose.working_edge)-pivot).rotated(angle)
	if impact:
		pose.contact_head.definition.rotation += angle
		pose["contact_bounds"] = bounds

static func _grips(gear: Dictionary, body: Dictionary) -> Array[Vector2]:
	var first: Vector2 = Vector2(gear.origin)-body.destination.position
	var second := first + GripDelta.rotated(gear.rotation)*float(gear.factor)
	return [first.round(),second.round()]

static func _key(shift: Vector2, before: Array[Vector2], after: Array[Vector2]) -> String:
	return "%d,%d|%d,%d|%d,%d|%d,%d|%d,%d" % [
		int(shift.x),int(shift.y),int(before[0].x),int(before[0].y),int(before[1].x),int(before[1].y),
		int(after[0].x),int(after[0].y),int(after[1].x),int(after[1].y)]

static func apply_recovery(pose: Dictionary, option: Array, plan: Dictionary, age: float,
	extra_slots: Dictionary = {}, extra_atlas: String = "") -> void:
	if age >= .246:
		return
	var weight := 1.0-smoothstep(.18,.246,age)
	var shift := (Vector2(plan.shift)*weight).round()
	var offset := (Vector2(option[2])*weight).round()
	var angle := deg_to_rad(option[1])*weight
	var handle: Dictionary = pose.commands[0]
	var body: Dictionary = pose.commands[2]
	var original := _grips(handle,body)
	pose.working_edge = Vector2(handle.origin)+offset+(Vector2(pose.working_edge)-Vector2(handle.origin)).rotated(angle)
	for command: Dictionary in pose.commands:
		if command.kind == "equipment":
			command.origin += offset
			command.rotation += angle
	var key := _key(shift,original,_grips(handle,body))
	if RECOVERY_SLOTS.has(key):
		body.path = RECOVERY_ATLAS
		body.source = Rect2(Vector2(RECOVERY_SLOTS[key]),Vector2(64,60))
	elif extra_slots.has(key):
		body.path = extra_atlas
		body.source = Rect2(Vector2(extra_slots[key]),Vector2(64,60))
