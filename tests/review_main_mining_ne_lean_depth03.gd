extends "res://tests/review_main_mining_ne_common01.gd"
## Private NE starter follow-through. No selection, tile, energy or target lookup changes.
const REACH_STEP := Vector2(4, -3)
const REACH_START := 0.100
const REACH_CONTACT := 0.140
const REACH_HOLD := 0.180
const REACH_RETURN := 0.246
const UPPER_ROW := 42.0
const PLANTED_ROW := 50.0

func _ne_big_contact() -> Dictionary:
	if common_ne_surfaces.is_empty():
		return {}
	var intent: Dictionary = active_work_intent if active_mining_family != null else work_intent("pickaxe")
	if intent.get("family") != "pickaxe" or intent.get("tier") != 0 or actor_direction(intent.get("heading", Vector2.ZERO)) != "up_right":
		return {}
	var hit: Dictionary = active_mining_contact if active_mining_family != null else mining_preview(intent)
	var area: Variant = hit.get("footprint")
	return hit if hit.get("allowed", false) and area is Rect2i and area.size == Vector2i(2, 2) else {}

func _ne_admitted_big() -> bool:
	return not _ne_big_contact().is_empty()

func _ne_eased_shift(age: float) -> Vector2:
	if age <= REACH_START or age >= REACH_RETURN:
		return Vector2.ZERO
	var hit := _ne_big_contact()
	if hit.is_empty():
		return Vector2.ZERO
	var area: Rect2i = hit.footprint
	var width := float(area.size.x * WorldGridScript.SIZE)
	var crossed := (hero.x - float(hit.resource_position.x)) / width
	var horizontal := REACH_STEP.x * (1.0 - smoothstep(0.08, 0.14, crossed))
	var amount := smoothstep(REACH_START, REACH_CONTACT, age) if age < REACH_CONTACT else 1.0 - smoothstep(REACH_HOLD, REACH_RETURN, age)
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

func _published_contact_pose() -> Dictionary:
	var base := super._published_contact_pose()
	var age := tool_timeline_elapsed() if active_mining_family != null else REACH_CONTACT
	var shifted := _ne_apply_lean(base, _ne_eased_shift(age))
	return _ne_raise_head(shifted) if not _ne_target_after().is_empty() else shifted

func draw_semantic_action(id: String, at: Vector2, direction: Vector2, family: String, phase: float,
	height: float = 47.0, tint: Color = Color.WHITE, tier: int = 0, allow_pending: bool = false) -> bool:
	if id == "hero" and family == "pickaxe" and tier == 0 and height == 47.0 and actor_direction(direction) == "up_right" and active_mining_family != null:
		var shift := _ne_eased_shift(tool_timeline_elapsed())
		if shift != Vector2.ZERO:
			var authored := semantic_action_pose(id, at, direction, family, phase, height, tier, allow_pending)
			if authored.is_empty():
				return false
			var base := SERender.prepare(authored.sample, authored.equipment, at, height)
			var pose := _ne_apply_lean(base, shift)
			if not _ne_target_after().is_empty():
				pose = _ne_raise_head(pose)
			if not pose.get("valid", false):
				return false
			var commands := SERender.resolve_commands(pose.commands, Callable(active_mining_family, "texture"))
			return SERender.draw_commands(self, commands, tint)
	return super.draw_semantic_action(id, at, direction, family, phase, height, tint, tier, allow_pending)

func ne_presentation_probe() -> Dictionary:
	var current := _published_contact_pose()
	var baseline := super._published_contact_pose()
	var shift: Vector2 = current.get("ne_visual_shift", Vector2.ZERO)
	if shift == Vector2.ZERO:
		return {"shift":shift,"rigid_tool":true,"planted_feet":true,"valid":current.get("valid",false)}
	var old_tools: Array[Dictionary] = []
	var new_tools: Array[Dictionary] = []
	var old_body: Dictionary
	var new_body: Array[Dictionary] = []
	for command: Dictionary in baseline.commands:
		if command.kind == "equipment": old_tools.append(command)
		else: old_body = command
	for command: Dictionary in current.commands:
		if command.kind == "equipment": new_tools.append(command)
		else: new_body.append(command)
	var rigid := old_tools.size() == new_tools.size() and not new_tools.is_empty()
	for index: int in range(old_tools.size()):
		var original: Dictionary = old_tools[index].duplicate()
		original.origin += shift
		if current.get("ne_foreground", false) and _ne_head_command(original):
			original.depth = 10
		rigid = rigid and original == new_tools[index]
	var planted := not old_body.is_empty()
	var bottom_rows := 0
	for line: Dictionary in new_body:
		var y: float = line.destination.position.y - old_body.destination.position.y
		if y < PLANTED_ROW: continue
		bottom_rows += 1
		var expected: float = old_body.source.position.y + floorf((y+.5) * old_body.source.size.y / old_body.destination.size.y)
		planted = planted and is_equal_approx(line.destination.position.x, old_body.destination.position.x) and is_equal_approx(line.source.position.y, expected)
	planted = planted and bottom_rows == 4
	return {"shift":shift,"rigid_tool":rigid,"planted_feet":planted,"valid":current.valid,
		"head_only_overlay":current.get("ne_foreground",false),"primary_error":current.primary_error,"secondary_error":current.secondary_error}


func _ne_head_command(command: Dictionary) -> bool:
	var head: Dictionary = diagnostic8.heads.up_right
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

func semantic_mining_layers(motion: Dictionary) -> Dictionary:
	var target := _ne_target_after()
	if target.is_empty():
		return super.semantic_mining_layers(motion)
	var pose := _published_contact_pose()
	if not pose.get("ne_foreground",false):
		return {}
	var commands := SERender.resolve_commands(pose.commands, Callable(active_mining_family,"texture"))
	var split := SERender.world_partition(commands, hero.y, target.sort_position.y)
	return split if split.split else {}

func _fresh_other_fx(resource: Dictionary) -> Dictionary:
	if not _native_starter_hit_domain() or not _ne_admitted_big():
		return super._fresh_other_fx(resource)
	var geometry: Dictionary = tile_resource_pose(resource)
	var pose := _published_contact_pose()
	if not pose.get("valid",false) or not geometry.get("valid",false):
		return {"witness":false,"reason_code":"PresentationRefused:NE_grounding"}
	var partition := semantic_mining_layers(motion_snapshot())
	var overlay: bool = pose.get("ne_foreground",false) and partition.get("split",false) and partition.foreground.size() == 1
	var target_after: bool = not overlay and geometry.sort_position.y > hero.y
	var witness: Dictionary = depth_witness.evaluate(pose.commands,geometry,Callable(self,"_observe_image"),
		diagnostic8.heads.up_right,_sw_surface(geometry),pose.working_edge,10 if overlay else -10,target_after)
	witness.merge({"pose_freshly_prepared_at_hit":true,"body_source_mode":"NE_admitted_lean_depth03",
		"direction":"up_right","elapsed":tool_timeline_elapsed(),"intent":active_work_intent.duplicate(true),
		"captured_tier":0,"head_only_overlay":overlay,"target_after_actor":target_after},true)
	return witness
