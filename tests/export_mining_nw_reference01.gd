extends RefCounted
const SERender = preload("res://scripts/semantic_renderer.gd")
const NW_PRESENTATION_START := .100
const NW_PRESENTATION_CONTACT := .140
const NW_PRESENTATION_RELEASE := .180
const NW_PRESENTATION_END := .246
const NW_LEAN_ROW_START := 19.5
const NW_LEAN_ROW_END := 28.6
const NW_LEAN_SHIFT := Vector2(-4.5,-5.0)
const NW_LEAN_ROTATION := 16.0
const NW_FREE_SHIFT := Vector2(5, 0)
const NW_FREE_ROTATION := 10.0
const NW_UPPER_ROW := 41.0
const NW_PLANTED_ROW := 47.0
const NW_TIER_AUTHORITY := "res://docs/evidence/e1_mining_published_four_20261111/northwest_shared01/branch02/tiers01/nw_tier_geometry01.json"
const NW_TIER_AUTHORITY_PIN := "8e0e3dd7405c06a1f215143818e8a8b161870e92c7d98263cbe1c6f226894228"
const NW_MATERIALS := ["starter","copper","iron","lunar"]
const NW_GEAR_FIELDS := ["rect","grip_primary","grip_secondary","working_edge","working_polygon","segments","scale_height"]
const NW_FREE_FINISH_START := .400
const NW_FREE_FINISH_PLANTED := .450
const NW_FREE_FINISH_WRIST := 42.0

func _nw_weight(age: float) -> float:
	if age <= NW_PRESENTATION_START or age >= NW_PRESENTATION_END:
		return 0.0
	if age < NW_PRESENTATION_CONTACT:
		return smoothstep(NW_PRESENTATION_START, NW_PRESENTATION_CONTACT, age)
	return 1.0 - smoothstep(NW_PRESENTATION_RELEASE, NW_PRESENTATION_END, age)

func _nw_planted_rows(command: Dictionary, shift: Vector2) -> Array[Dictionary]:
	var source: Rect2 = command.source
	var dest: Rect2 = command.destination
	var result: Array[Dictionary] = []
	var old_row := 0
	for y: int in range(int(shift.y), int(dest.size.y)):
		while old_row + 1 < int(dest.size.y):
			var boundary := float(old_row + 1)
			var weight := 1.0 - smoothstep(NW_UPPER_ROW, NW_PLANTED_ROW, boundary)
			if boundary + shift.y * weight > float(y) + .5:
				break
			old_row += 1
		var source_y := floorf((float(old_row) + .5) * source.size.y / dest.size.y)
		var row_shift := roundf(shift.x * (1.0 - smoothstep(NW_UPPER_ROW,NW_PLANTED_ROW,float(old_row) + .5)))
		var line := command.duplicate()
		line.source = Rect2(source.position + Vector2(0,source_y), Vector2(source.size.x,1))
		line.destination = Rect2(dest.position + Vector2(row_shift,y), Vector2(dest.size.x,1))
		result.append(line)
	return result

func _nw_grip_rotation(resolved: Dictionary, at: Vector2, wanted: float) -> Dictionary:
	# Validate the real rounded hand sockets before applying the same upper
	# shift to the actor and tool. If an adjacent key is tightly authored, use
	# the nearest rotation its secondary hand still holds.
	for step: int in range(ceili(wanted) + 1):
		var angle := move_toward(wanted, 0.0, float(step))
		var sample: Dictionary = resolved.sample.duplicate(true)
		sample.tool.rotation += deg_to_rad(angle)
		var prepared := SERender.prepare(sample,resolved.equipment,at,47.0)
		if prepared.get("valid",false):
			return prepared
	return resolved.prepared

func _nw_prepare(resolved: Dictionary, at: Vector2, age: float, plan: Dictionary) -> Dictionary:
	if not resolved.get("valid",false):
		return {}
	var amount := _nw_weight(age) if not plan.is_empty() else 0.0
	var shift := (Vector2(plan.get("shift",Vector2.ZERO)) * amount).round()
	var wanted := roundf(float(plan.get("angle",0.0)) * amount)
	if plan.get("branch") == "free":
		var recovery := _nw_recovery_projection(age)
		shift = recovery.shift
		wanted = recovery.angle
	var original: Dictionary = resolved.prepared
	var rotated := _nw_grip_rotation(resolved, at, wanted) if wanted != 0 else original
	var output := rotated.duplicate(false)
	output["nw_branch"] = plan.get("branch","literal")
	output["nw_shift"] = shift
	output["nw_original"] = original
	output["nw_resolved_sample"] = resolved.sample
	if shift == Vector2.ZERO:
		return output
	var commands: Array[Dictionary] = []
	for command: Dictionary in rotated.commands:
		if command.kind == "equipment":
			var equipment := command.duplicate()
			equipment.origin += shift
			commands.append(equipment)
		else:
			commands.append_array(_nw_planted_rows(command,shift))
	output.commands = commands
	output.working_edge += shift
	output.contact_error = Vector2(output.working_edge).distance_to(Vector2(output.contact_expected))
	return output

func _nw_recovery_projection(age: float) -> Dictionary:
	if age < NW_FREE_FINISH_START - .000000001:
		var approach := smoothstep(NW_PRESENTATION_START,NW_PRESENTATION_CONTACT,age)
		return {"shift":(NW_FREE_SHIFT*approach).round(),"angle":roundf(NW_FREE_ROTATION*approach)}
	var settle := 1.0 - smoothstep(NW_FREE_FINISH_START,NW_FREE_FINISH_PLANTED,age)
	return {"shift":(NW_FREE_SHIFT*settle).round(),"angle":NW_FREE_FINISH_WRIST}
