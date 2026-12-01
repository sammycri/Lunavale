extends "res://tests/review_main_head_cell_north_tiers01.gd"
## Shared East/West copper art, with the signed North tier rig.
const NORTH_COMMON_VARIANTS := [
	"res://assets/art/tile_resources_v1/private_east_contact_pilot01/small/variant_pending01.json",
	"res://assets/art/tile_resources_v1/private_east_contact_pilot01/large/variant_pending01.json",
]
var north_common_surfaces: Dictionary = {}

func configure_shared_north_review() -> bool:
	var definitions: Array[Dictionary] = []
	var surfaces: Dictionary = {}
	for path: String in NORTH_COMMON_VARIANTS:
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
	north_common_surfaces = surfaces
	return true

func _sw_surface(geometry: Dictionary) -> Dictionary:
	var source: String = geometry.get("source", "")
	return north_common_surfaces[source] if north_common_surfaces.has(source) else super._sw_surface(geometry)
