extends RefCounted
## Authored exterior placements used by the E2 preview. A door feeds both the
## rendered recess and the portal. The rear wall keeps a continuous base.
const Kit := preload("res://scripts/production_kit_catalog.gd")
const Grid := preload("res://scripts/world_grid.gd")
const Space := preload("res://scripts/visual_space.gd")
const Interiors := preload("res://scripts/interior_catalog.gd")
const DOOR_RECESS_NATIVE := 14.0
const PLACEMENTS := {
	"farm_house": {"region": "farm", "legacy_anchor": Vector2(800, 438), "sill": Vector2(800, 448),
		"source": "res://assets/art/e2_route/farmhouse_v2.geometry.json"},
	"celia_house": {"region": "town", "legacy_anchor": Vector2(800, 320), "sill": Vector2(800, 352),
		"source": "res://assets/art/e2_route/celia_kitchen_v2.geometry.json"},
	"bento_workshop": {"region": "town", "legacy_anchor": Vector2(384, 384), "sill": Vector2(384, 416), "kit_id": "workshop"},
}

static func for_legacy_prop(region: String, asset: String, at: Vector2) -> Dictionary:
	if region == "farm" and asset.begins_with("home_") and at == PLACEMENTS.farm_house.legacy_anchor:
		return for_target("farm_house")
	if region == "town":
		if asset == "home_1" and at == PLACEMENTS.celia_house.legacy_anchor:
			return for_target("celia_house")
		if asset == "house" and at == PLACEMENTS.bento_workshop.legacy_anchor:
			return for_target("bento_workshop")
	return {}


static func for_target(id: String) -> Dictionary:
	if not PLACEMENTS.has(id):
		return {}
	var placement: Dictionary = PLACEMENTS[id]
	var entry := _source(placement)
	if entry.is_empty():
		push_error("Fatia E2: fonte da fachada %s indisponível." % id)
		return {}
	return with_door(id, placement.region, entry, placement.sill)

static func with_door(id: String, region: String, entry: Dictionary, sill: Vector2) -> Dictionary:
	var native_pivot := Vector2(entry.pivot_native[0], entry.pivot_native[1])
	var native_door := _rect(entry.door_native)
	var door_sill := Vector2(native_door.get_center().x, native_door.end.y)
	var pivot := sill - (door_sill - native_pivot) * Space.WORLD_SCALE
	var base := _rect(entry.footprints_native[0])
	var door := Rect2(native_door.position - native_pivot, native_door.size)
	var world_base := Rect2(pivot + base.position * Space.WORLD_SCALE, base.size * Space.WORLD_SCALE)
	var threshold_width := native_door.size.x * Space.WORLD_SCALE - Interiors.BODY_HALF.x * 2.0
	var threshold := Rect2(sill - Vector2(threshold_width * 0.5, 8.0), Vector2(threshold_width, 12.0))
	var tile_origin := Grid.cell_at(world_base.position)
	var tile_end := Grid.cell_at(world_base.end - Vector2(0.001, 0.001)) + Vector2i.ONE
	entry.footprints_native = _recessed_base(base, door)

	return {
		"id": id,
		"region": region,
		"entry": entry,
		"pivot": pivot,
		"sill": sill,
		"threshold": threshold,
		"arrival": sill + Vector2.DOWN * Grid.SIZE,
		"reservation": Rect2i(tile_origin, tile_end - tile_origin),
	}


static func _source(placement: Dictionary) -> Dictionary:
	if placement.has("kit_id"):
		return Kit.definition(placement.kit_id)
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(placement.source))
	return parsed if parsed is Dictionary else {}


static func _recessed_base(base: Rect2, door: Rect2) -> Array:
	var recess_y := maxf(base.position.y + 1.0, door.end.y - DOOR_RECESS_NATIVE)
	return [
		[base.position.x, base.position.y, base.size.x, recess_y - base.position.y],
		[base.position.x, recess_y, door.position.x - base.position.x, base.end.y - recess_y],
		[door.end.x, recess_y, base.end.x - door.end.x, base.end.y - recess_y],
	]


static func _rect(values: Array) -> Rect2:
	return Rect2(values[0], values[1], values[2], values[3])
