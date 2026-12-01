extends RefCounted
## East K2 presentation only. Existing work head is an input, never written back.
const Grid := preload("res://scripts/world_grid.gd")
const EAST_FRONT_PALMS_DEPTH := 20
const IN_COLUMN_ADVANCE_WINDOW := 3.0
const ROW_EDGE_CLEARANCE_WINDOW := 2.0
const SHIFT_LIMIT := 2.0

static func offset_from_head(head: Vector2) -> Vector2:
	if not head.is_finite():
		return Vector2.ZERO
	var tile := float(Grid.SIZE)
	var local_y := fposmod(head.y + tile * .5, tile) - tile * .5
	var x := SHIFT_LIMIT if fposmod(head.x, tile) < IN_COLUMN_ADVANCE_WINDOW else 0.0
	var y := 0.0
	if -ROW_EDGE_CLEARANCE_WINDOW <= local_y and local_y < 0.0:
		y = -SHIFT_LIMIT
	elif 0.0 <= local_y and local_y < ROW_EDGE_CLEARANCE_WINDOW:
		y = SHIFT_LIMIT
	return Vector2(x, y)

static func prepare_east_k2(prepared: Dictionary, work_head: Vector2) -> Dictionary:
	if not prepared.get("valid", false) or not prepared.get("working_edge") is Vector2 or not work_head.is_finite():
		return {"valid": false, "reason_code": "east_presentation_invalid_input"}
	var offset := offset_from_head(work_head)
	var output := prepared.duplicate(true)
	var front_hands := 0
	var gear_segments := 0
	for command: Dictionary in output.commands:
		if command.kind == "equipment":
			command.origin = Vector2(command.origin) + offset
			gear_segments += 1
		elif command.kind == "body" and int(command.depth) == EAST_FRONT_PALMS_DEPTH:
			var destination: Rect2 = command.destination
			destination.position += offset
			command.destination = destination
			front_hands += 1
	if front_hands != 1 or gear_segments < 1:
		return {"valid": false, "reason_code": "east_presentation_unexpected_partition"}
	output["east_grip_shift"] = offset
	output["working_edge_before_east_presentation"] = prepared.working_edge
	output.working_edge = Vector2(output.working_edge) + offset
	output.contact_error = Vector2(output.working_edge).distance_to(Vector2(output.contact_expected))
	return output
