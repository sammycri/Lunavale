extends "res://tests/review_main_mining_joint_lateral_west_grounded01.gd"
## Private controller for K2 raster alignment. Inherited input, world and work authority.
const WestLattice = preload("res://tests/render_lattice_policy01.gd")
const LATTICE_ART_SMALL := "res://assets/art/tile_resources_v1/private_west_contact_pilot01/small/variant_pending01.json"
const LATTICE_ART_LARGE := "res://assets/art/tile_resources_v1/private_west_contact_pilot01/large/variant_pending01.json"
var west_lattice_surfaces: Dictionary = {}

func configure_west_lattice_review() -> bool:
	var definitions: Array[Dictionary] = []
	var surfaces: Dictionary = {}
	for path: String in [LATTICE_ART_SMALL, LATTICE_ART_LARGE]:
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

func _sw_surface(geometry: Dictionary) -> Dictionary:
	var source: String = geometry.get("source", "")
	return west_lattice_surfaces[source] if west_lattice_surfaces.has(source) else super._sw_surface(geometry)

func _west_grounded_pose(at: Vector2) -> Dictionary:
	var prepared := super._west_grounded_pose(at)
	if west_lattice_surfaces.is_empty() or not prepared.get("valid", false):
		return prepared
	var readback := mining_head_cell_snapshot()
	if not readback.get("reached") is Vector2i:
		return prepared
	# The base controller only calls this override for the authored K2 pose.
	var visual := WestLattice.prepare_west_k2(prepared, readback.reached, 2)
	if not visual.get("valid", false):
		return {"valid": false, "reason_code": "west_lattice_refused_visual_pose"}
	var result: Dictionary = visual.pose.duplicate(false)
	result["west_lattice_shift"] = visual.visual_shift
	result["working_edge_before_west_lattice"] = prepared.working_edge
	return result
