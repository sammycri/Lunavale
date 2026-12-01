extends "res://tests/review_main_neighbor8_SEfixed06_01.gd"
## Real private Main with the same SE pose, native action clock and transaction.
const HeadCell = preload("res://scripts/review/mining_head_cell_se01.gd")

func _selection_scope(intent: Dictionary) -> bool:
	return intent.get("family") == "pickaxe" and intent.get("heading") == WorkIntentScript.DIRECTIONS[1] and intent.get("tier") == 0

func mining_head_cell_snapshot(intent: Dictionary = {}) -> Dictionary:
	var native: Dictionary = active_work_intent if intent.is_empty() and not active_work_intent.is_empty() else work_intent("pickaxe") if intent.is_empty() else intent
	if not _selection_scope(native):
		return {}
	# Reuse the frozen native context, independently of its historical reach
	# outcome. The contact callback cannot switch to a moved pointer.
	var context: Dictionary = r2_snapshot(native)
	if not context.get("context_valid", false):
		return {}
	return HeadCell.select_cell(native, context.pointer)

func mining_preview(intent: Dictionary = {}) -> Dictionary:
	var native: Dictionary = active_work_intent if intent.is_empty() and not active_work_intent.is_empty() else work_intent("pickaxe") if intent.is_empty() else intent
	if not _selection_scope(native):
		return super.mining_preview(intent)
	var selection: Dictionary = mining_head_cell_snapshot(native)
	if not selection.get("accepted", false):
		return {}
	var cell: Vector2i = selection.reached
	var occupancy: Dictionary = WorldGridScript.resource_at(world.resources, cell, Game.removed)
	if not occupancy.valid or occupancy.status != "found":
		return {}
	var resource: Dictionary = occupancy.resource
	if not ResourceGeometry.supports(str(resource.get("kind", ""))) or float(resource.get("hp", 1)) <= 0:
		return {}
	if not resource.get("pos") is Vector2 or not Vector2(resource.pos).is_finite():
		return {}
	var endpoint: Vector2 = WorldGridScript.center(cell)
	if not world.has_line_of_sight(native.origin, endpoint, str(resource.id)):
		return {}
	return {
		"allowed": true,
		"resource_id": str(resource.id),
		"resource_position": resource.pos,
		"cell": cell,
		"footprint": occupancy.footprint,
		"origin": native.origin,
		"los_to": endpoint,
		"head_center": selection.head,
		"impact_point": Vector2.INF,
		"selection_schema": HeadCell.SCHEMA,
	}

func mining_target_cell_snapshot() -> Dictionary:
	if not started or ui.modal or (active_work_intent.is_empty() and tool != 3):
		return super.mining_target_cell_snapshot()
	var selection: Dictionary = mining_head_cell_snapshot()
	if selection.is_empty():
		return super.mining_target_cell_snapshot()
	var cell: Vector2i = selection.requested
	var rect: Rect2 = WorldGridScript.rect(cell)
	if not rect.has_area():
		return {}
	return {
		"cell": cell,
		"rect": rect.grow(-1),
		"tint": Color("d2bd77") if selection.accepted else Color("a27373"),
		"eligible": selection.accepted,
		"review_only": true,
		"schema": HeadCell.SCHEMA,
	}
