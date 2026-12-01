extends RefCounted
## Private West K2 rendering experiment. Work cell remains the caller's existing immutable cell.
const Grid := preload("res://scripts/world_grid.gd")

static func prepare_west_k2(prepared: Dictionary, existing_work_cell: Vector2i, key_index: int) -> Dictionary:
	if not prepared.get("valid", false) or not prepared.get("working_edge") is Vector2:
		return {}
	if key_index != 2:
		return {"valid": true, "pose": prepared, "visual_shift": Vector2.ZERO}
	var edge: Vector2 = prepared.working_edge
	var drawn_cell := Grid.cell_at(edge)
	if drawn_cell == Grid.INVALID_CELL or existing_work_cell == Grid.INVALID_CELL:
		return {}
	if drawn_cell.x == existing_work_cell.x:
		return {"valid": true, "pose": prepared, "visual_shift": Vector2.ZERO}
	var difference := existing_work_cell.x - drawn_cell.x
	if absi(difference) != 1:
		return {}
	var shift := Vector2(float(difference), 0.0)
	if Grid.cell_at(edge + shift).x != existing_work_cell.x:
		return {}
	var out := prepared.duplicate(true)
	for command: Dictionary in out.commands:
		if command.kind == "equipment":
			command.origin = Vector2(command.origin) + shift
		elif command.kind == "body":
			var destination: Rect2 = command.destination
			destination.position += shift
			command.destination = destination
		else:
			return {}
	out.working_edge = edge + shift
	out.contact_error = Vector2(out.working_edge).distance_to(Vector2(out.contact_expected))
	# Translate the complete pose. Relative palms, edge rotation, grip lengths,
	# actor feet, world position, selection and action clock retain their inputs.
	return {"valid": true, "pose": out, "visual_shift": shift}
