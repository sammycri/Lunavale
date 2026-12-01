extends "res://tests/review_main_mining_joint_lateral_west_tiers01.gd"

func configure_west_lattice_review() -> bool:
	var definitions: Array[Dictionary] = []
	var surfaces: Dictionary = {}
	for path: String in ["res://assets/art/tile_resources_v1/private_east_contact_pilot01/small/variant_pending01.json", "res://assets/art/tile_resources_v1/private_east_contact_pilot01/large/variant_pending01.json"]:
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
	west_lattice_surfaces = surfaces
	return true
