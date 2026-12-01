extends "res://tests/review_main_mining_joint_lateral_east_lanes01.gd"
## Private E K2 candidate. Body and logical work origin remain untouched.
const EastGrip = preload("res://tests/east_grip_presentation01.gd")
const EAST_PILOT_SMALL := "res://assets/art/tile_resources_v1/private_east_contact_pilot01/small/variant_pending01.json"
const EAST_PILOT_LARGE := "res://assets/art/tile_resources_v1/private_east_contact_pilot01/large/variant_pending01.json"
var east_pilot_surfaces: Dictionary = {}

func configure_east_grip_review() -> bool:
	var definitions: Array[Dictionary] = []
	var surfaces: Dictionary = {}
	for path: String in [EAST_PILOT_SMALL, EAST_PILOT_LARGE]:
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if not raw is Dictionary or raw.get("review_status") != "pending" or not raw.get("fixture", false):
			return false
		definitions.append(raw)
		var surface: Dictionary = diagnostic8.surface.duplicate(true)
		surface.source = raw.path
		surface.source_sha256 = raw.source_sha256
		surface.variant_id = raw.variant_id
		surface.native_canvas = Vector2(float(raw.native_canvas[0]), float(raw.native_canvas[1]))
		diagnostic8.pins[raw.path] = raw.source_sha256
		var image: Image = diagnostic8.source_image(raw.path)
		if image == null or Vector2(image.get_size()) != surface.native_canvas:
			return false
		surfaces[raw.path] = surface
	if not configure_tile_resource_review(definitions).get("valid", false):
		return false
	east_pilot_surfaces = surfaces
	return true

func _sw_surface(geometry: Dictionary) -> Dictionary:
	var source: String = geometry.get("source", "")
	return east_pilot_surfaces[source] if east_pilot_surfaces.has(source) else super._sw_surface(geometry)

func _east_pose(at: Vector2, native: Dictionary) -> Dictionary:
	var prepared := super._east_pose(at, native)
	if east_pilot_surfaces.is_empty() or not prepared.get("valid", false):
		return prepared
	var current := mining_head_cell_snapshot(native)
	if not current.get("head") is Vector2:
		return {"valid": false, "reason_code": "east_presentation_no_original_work_head"}
	return EastGrip.prepare_east_k2(prepared, current.head)
