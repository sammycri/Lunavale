extends RefCounted
## Native assets for the working farmyard and the east side of the square.

const SOURCE := "res://assets/art/e2_route/%s.geometry.json"
const PLACEMENTS := {
	"farm": {
		"coop": {"id": "farm_coop", "pivot": Vector2(1152, 416), "reservation": Rect2i(34, 12, 4, 1)},
		"well": {"id": "farm_well", "pivot": Vector2(1184, 624), "reservation": Rect2i(36, 19, 2, 1)},
	},
	"town": {
		"home_2": {"id": "town_east_shop", "pivot": Vector2(1216, 416), "reservation": Rect2i(36, 12, 5, 1)},
	},
}

static func placement_for(region: String, asset: String) -> Dictionary:
	var region_placements: Dictionary = PLACEMENTS.get(region, {})
	var placement: Dictionary = region_placements.get(asset, {})
	if placement.is_empty():
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(SOURCE % placement.id))
	if not parsed is Dictionary:
		push_error("Fatia E2: fonte de apoio %s indisponível." % placement.id)
		return {}
	return {"id": placement.id, "entry": parsed, "pivot": placement.pivot, "reservation": placement.reservation}
