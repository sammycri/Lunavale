extends RefCounted
## Next private visual review. The contact-only scanner retains its exact fixture.
const EastGrip = preload("res://tests/east_grip_presentation01.gd")
const BRIDGE_SOURCE := "res://assets/art/action_v6/private_east_grip_ramp01/K0_palmas_descida.png"
const BRIDGE_SHA := "dc1b7aadd75d7c5332fb8f378e6cbfab29009e4f95cda5952432dc8bf3b83a31"
const PALMS_DEPTH := 20

static func bridge_ready() -> bool:
	return FileAccess.get_sha256(BRIDGE_SOURCE) == BRIDGE_SHA

static func fraction_at(elapsed: float) -> float:
	if elapsed < .14:
		return smoothstep(.04, .14, elapsed)
	if elapsed < .18:
		return 1.0
	return 1.0 - smoothstep(.18, .28, elapsed)

static func prepare(prepared: Dictionary, work_head: Vector2, elapsed: float, key_index: int) -> Dictionary:
	if not prepared.get("valid", false) or not is_finite(elapsed) or not work_head.is_finite() or key_index not in [0, 1, 2, 3, 4]:
		return {"valid": false, "reason_code": "east_grip_ramp_invalid_input"}
	if key_index == 2:
		return EastGrip.prepare_east_k2(prepared, work_head)
	var shift := (EastGrip.offset_from_head(work_head) * fraction_at(elapsed)).round()
	if shift == Vector2.ZERO:
		return prepared
	var out := prepared.duplicate(true)
	var palms := 0
	for command: Dictionary in out.commands:
		if command.kind == "equipment":
			command.origin = Vector2(command.origin) + shift
		elif command.kind == "body" and int(command.depth) == PALMS_DEPTH:
			var rect: Rect2 = command.destination
			rect.position += shift
			command.destination = rect
			if key_index == 0 and shift.y < 0.0:
				# The standalone fixture is the exact first hand crop plus one cuff texel.
				command.path = BRIDGE_SOURCE
				command.source = Rect2(0, 0, 64, 64)
			palms += 1
	if palms != 1:
		return {"valid": false, "reason_code": "east_grip_ramp_unexpected_partition"}
	out["east_grip_shift"] = shift
	out.working_edge = Vector2(out.working_edge) + shift
	out.contact_error = Vector2(out.working_edge).distance_to(Vector2(out.contact_expected))
	return out
