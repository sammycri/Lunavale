extends RefCounted
const SERender = preload("res://scripts/semantic_renderer.gd")
const WorldGridScript = preload("res://scripts/world_grid.gd")

# Fixture values consumed by the exact private reference functions.
var hero := Vector2.ZERO
var active_mining_contact: Dictionary = {}
var world := {"resources":[]}
var Game := {"removed":{}}
var head: Dictionary = {}
var is_contact_key := false
var ne_windup_ready := true
var ne_windup_frames: Array[Dictionary] = []
var ne_windup_gears: Array[Dictionary] = []

func _ne_intent() -> Dictionary:
	return {"family":"pickaxe"}

func _ne_contact_for_pose(_intent: Dictionary) -> Dictionary:
	return active_mining_contact

func _ne_tier_head() -> Dictionary:
	return head

func _native_starter_hit_domain() -> bool:
	return is_contact_key

func tile_resource_pose(resource: Dictionary) -> Dictionary:
	return resource.geometry

const NE_GEAR_VIEW := "ne_contact"
const NE_ANGLES := [1.95, 1.55]
const NE_SHIFTS := [Vector2(3, 9), Vector2(0, 11)]
const NE_PALMS := [Vector2(44.575, 33.723), Vector2(42, 37.106)]
const NE_OTHER_PALMS := [Vector2(45, 39), Vector2(48.061, 39.981)]
const NE_DENSITY := 47.0 / 56.0
const NE_ART_PIVOT := Vector2(32, 60)
const NE_SIZE := Vector2(64, 64)
const INK := Color("#142527")
const SHADE := Color("#1b3e3e")
const CLOTH := Color("#255650")
const LIT_CLOTH := Color("#35634f")
const WRIST := Color("#683b29")
const SKIN := Color("#fea15b")
const SKIN_LIGHT := Color("#f8c17d")
const REACH_STEP := Vector2(4, -3)
const REACH_START := 0.100
const REACH_CONTACT := 0.140
const REACH_HOLD := 0.180
const REACH_RETURN := 0.246
const UPPER_ROW := 42.0
const PLANTED_ROW := 50.0

func _ne_joint_polygon(image: Image, vertices: Array[Vector2], ink: Color) -> void:
	var points := PackedVector2Array(vertices)
	for y: int in range(25, 43):
		for x: int in range(34, 57):
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), points):
				image.set_pixel(x, y, ink)

func _ne_joint_hand(body: Image, center: Vector2, narrow: bool) -> void:
	var a := center.round()
	var width := 2.0 if narrow else 3.0
	_ne_joint_polygon(body, [a+Vector2(-width,-1), a+Vector2(-1,-3), a+Vector2(1,-3), a+Vector2(width+1,-1),
		a+Vector2(width+1,1), a+Vector2(1,3), a+Vector2(-2,2), a+Vector2(-width,1)], WRIST)
	_ne_joint_polygon(body, [a+Vector2(-width+1,-1), a+Vector2(0,-2), a+Vector2(width,-1),
		a+Vector2(width,1), a+Vector2(0,2), a+Vector2(-width+1,1)], SKIN)
	body.set_pixelv(Vector2i(a+Vector2(0,-1)),SKIN_LIGHT)
	body.set_pixelv(Vector2i(a),SKIN)

func _ne_joint_body_for_key(source: Image, layers: Array, key: int) -> Image:
	var original: Array = layers[key].layers[0].rect
	var torso: Array = layers[2].layers[0].rect
	var body := source.get_region(Rect2i(int(original[0]),int(original[1]),64,64))
	# Keep head, torso core, back strap and planted lower art. Rebuild the
	# elevated right silhouette at the shoulder using the literal K2 sleeve.
	for y: int in range(11, 37):
		var left := 43 if y < 26 else 42
		for x: int in range(left, 56):
			var fill := source.get_pixel(int(torso[0])+x,int(torso[1])+y) if y >= 28 else Color.TRANSPARENT
			body.set_pixel(x,y,fill)
	var primary: Vector2 = NE_PALMS[key]
	var other: Vector2 = NE_OTHER_PALMS[key]
	_ne_joint_polygon(body, [Vector2(38,28), Vector2(43,27), Vector2(47,29),primary+Vector2(1,-2),
		primary+Vector2(2,2),Vector2(42,37),Vector2(38,34)], INK)
	_ne_joint_polygon(body, [Vector2(39,29),Vector2(43,28),Vector2(46,30),primary+Vector2(0,-1),
		primary+Vector2(1,1),Vector2(42,36),Vector2(39,33)], CLOTH)
	_ne_joint_polygon(body, [Vector2(40,29),Vector2(43,29),Vector2(45,31),primary+Vector2(-1,-1),
		Vector2(43,34),Vector2(41,32)], LIT_CLOTH)
	_ne_joint_polygon(body, [Vector2(43,30),Vector2(46,29),Vector2(50,31),other+Vector2(3,-2),
		other+Vector2(3,2),other+Vector2(-1,3),Vector2(43,35)], INK)
	_ne_joint_polygon(body, [Vector2(44,30),Vector2(46,30),Vector2(49,32),other+Vector2(2,-1),
		other+Vector2(2,1),other+Vector2(-1,2),Vector2(44,34)], SHADE)
	_ne_joint_polygon(body, [Vector2(45,30),Vector2(47,31),Vector2(49,33),other+Vector2(1,-1),other+Vector2(-1,-2)], CLOTH)
	_ne_joint_hand(body,other,true)
	_ne_joint_hand(body,primary,false)
	return body

func ne_windup_pose(key: int, feet: Vector2, tier: int) -> Dictionary:
	if not ne_windup_ready or key not in [0,1] or tier not in [0,1,2,3]:
		return {"valid":false}
	var frame: Dictionary = ne_windup_frames[key]
	var gear: Dictionary = ne_windup_gears[tier]
	var angle: float = NE_ANGLES[key]
	var primary: Vector2 = NE_PALMS[key]
	var original_origin: Vector2 = (feet+(frame.old_origin-NE_ART_PIVOT)*NE_DENSITY).round()
	var world_origin: Vector2 = original_origin + NE_SHIFTS[key]
	var tool_origin: Vector2 = NE_ART_PIVOT + (world_origin-feet)/NE_DENSITY
	var sample := {"valid":true,"family":"ne_free_windup_review","direction":"up_right","dataset_id":gear.dataset_id,
		"canvas":NE_SIZE,"pivot":NE_ART_PIVOT,"scale_height":56.0,"contact_native":tool_origin+(gear.working_edge-gear.grip_primary).rotated(angle),
		"layers":[{"path":frame.body,"rect":Rect2(Vector2.ZERO,NE_SIZE),"depth":0}],
		"sockets":{"primary_hand":primary,"secondary_hand":NE_OTHER_PALMS[key],"secondary_active":key==1},
		"tool":{"visible":true,"depth":-10,"rotation":angle,"origin":tool_origin}}
	var pose := SERender.prepare(sample,gear,feet,47.0)
	pose.merge({"ne_windup_key":key,"gear_source":gear.path,"source_gear":NE_GEAR_VIEW,
		"primary_native":primary,"secondary_native":NE_OTHER_PALMS[key],"secondary_active":key==1},true)
	return pose

func _ne_is_big(hit: Dictionary) -> bool:
	var area: Variant = hit.get("footprint")
	return hit.get("allowed", false) and area is Rect2i and area.size == Vector2i(2, 2)

func _ne_admitted_big() -> bool:
	var intent := _ne_intent()
	return not intent.is_empty() and _ne_is_big(_ne_contact_for_pose(intent))

func _ne_eased_shift(age: float) -> Vector2:
	if age <= REACH_START or age >= REACH_RETURN:
		return Vector2.ZERO
	var intent := _ne_intent()
	if intent.is_empty():
		return Vector2.ZERO
	var hit := _ne_contact_for_pose(intent)
	var amount := smoothstep(REACH_START, REACH_CONTACT, age) if age < REACH_CONTACT else 1.0 - smoothstep(REACH_HOLD, REACH_RETURN, age)
	if not hit.get("allowed", false):
		# The complete empty gesture remains available even with no resource.
		# The steel and both hands lower together; feet and R2 never change.
		return Vector2(0, roundf(2.0 * amount))
	if not _ne_is_big(hit):
		return Vector2.ZERO
	var area: Rect2i = hit.footprint
	var width := float(area.size.x * WorldGridScript.SIZE)
	var crossed := (hero.x - float(hit.resource_position.x)) / width
	var horizontal := REACH_STEP.x * (1.0 - smoothstep(0.08, 0.14, crossed))
	return (Vector2(horizontal, REACH_STEP.y) * amount).round()

func _ne_stretched_body(command: Dictionary, shift: Vector2) -> Array[Dictionary]:
	# Reuse each literal atlas row. The upper body and hands translate together;
	# the waist eases back to the exact original lower rows and foot pivot.
	var source: Rect2 = command.source
	var dest: Rect2 = command.destination
	var result: Array[Dictionary] = []
	var old_row := 0
	for y: int in range(int(shift.y), int(dest.size.y)):
		while old_row + 1 < int(dest.size.y):
			var boundary := float(old_row + 1)
			var amount := 1.0 - smoothstep(UPPER_ROW, PLANTED_ROW, boundary)
			if boundary + shift.y * amount > float(y) + 0.5:
				break
			old_row += 1
		var native_y := floorf((float(old_row) + 0.5) * source.size.y / dest.size.y)
		var shift_x := roundf(shift.x * (1.0 - smoothstep(UPPER_ROW, PLANTED_ROW, float(old_row) + 0.5)))
		var line := command.duplicate()
		line.source = Rect2(source.position + Vector2(0, native_y), Vector2(source.size.x, 1))
		line.destination = Rect2(dest.position + Vector2(shift_x, y), Vector2(dest.size.x, 1))
		result.append(line)
	return result

func _ne_apply_lean(base: Dictionary, shift: Vector2) -> Dictionary:
	if not base.get("valid", false) or shift == Vector2.ZERO:
		return base
	var changed: Array[Dictionary] = []
	for command: Dictionary in base.commands:
		if command.kind == "equipment":
			var tool := command.duplicate()
			tool.origin += shift
			changed.append(tool)
		else:
			changed.append_array(_ne_stretched_body(command, shift))
	var output := base.duplicate()
	output.commands = changed
	output.working_edge += shift
	output["ne_visual_shift"] = shift
	return output

func _ne_head_command(command: Dictionary) -> bool:
	var head := _ne_tier_head()
	if head.is_empty():
		return false
	return command.kind == "equipment" and command.path == head.source and command.source == head.command_source

func _ne_target_after() -> Dictionary:
	if not _native_starter_hit_domain() or not _ne_admitted_big():
		return {}
	var hit: Dictionary = active_mining_contact
	for resource: Dictionary in world.resources:
		if resource.id != hit.resource_id or resource.pos != hit.resource_position or Game.removed.has(resource.id):
			continue
		var geometry: Dictionary = tile_resource_pose(resource)
		if geometry.get("valid",false) and geometry.sort_position.y > hero.y:
			return geometry
		break
	return {}

func _ne_raise_head(pose: Dictionary) -> Dictionary:
	if not pose.get("valid",false):
		return pose
	var changed := pose.duplicate(true)
	for command: Dictionary in changed.commands:
		if _ne_head_command(command):
			command.depth = 10
			changed["ne_foreground"] = true
	changed.commands.sort_custom(func(a: Dictionary,b: Dictionary):return a.depth < b.depth)
	return changed
