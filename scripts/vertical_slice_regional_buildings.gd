extends RefCounted
## Regional street frontages for the E2 route. Their ground supports are in the
## sprite manifests, with grid reservations derived at the shared world scale.

const Grid := preload("res://scripts/world_grid.gd")
const Interiors := preload("res://scripts/interior_catalog.gd")
const Geometry := preload("res://scripts/visual_prop_geometry.gd")
const Space := preload("res://scripts/visual_space.gd")
const SOURCE := "res://assets/art/e2_route/%s.geometry.json"
const STATION := "quarry_station"
const WEST_SHELTER := "marsh_warden_shelter"
const TIDAL_HOME := "marsh_tidal_cottage"
const MARSH_SILL := Vector2(1216, 408)
const STATION_FOOT := Vector2(501, 384)
const SHELTER_FOOT := Vector2(449, 389)


static func for_legacy_prop(region: String, asset: String, at: Vector2) -> Dictionary:
	if region == "stone" and asset == "house" and at == Vector2(501, 389):
		return _placement(STATION, STATION_FOOT)
	if region == "marsh" and asset == "home_0" and at == Vector2(449, 389):
		return _placement(WEST_SHELTER, SHELTER_FOOT)
	if region == "marsh" and asset == "home_1" and at == Vector2(1216, 400):
		return _placement(TIDAL_HOME, MARSH_SILL)
	return {}


static func apply_marsh_door(portals: Array) -> void:
	# World supplies the actual portal only after the Lume adoption.
	for portal: Dictionary in portals:
		if portal.id == "enter_marsh_house":
			var cottage := _placement(TIDAL_HOME, MARSH_SILL)
			if cottage.has("threshold"):
				portal.trigger = cottage.threshold
			return


static func _placement(id: String, at: Vector2) -> Dictionary:
	var source: Variant = JSON.parse_string(FileAccess.get_file_as_string(SOURCE % id))
	var entry: Dictionary = source if source is Dictionary else {}
	var placed := {"id": id, "entry": entry, "pivot": at, "reservation": Rect2i()}
	var bases := Geometry.footprints(entry, at, Space.WORLD_SCALE)
	if bases.is_empty():
		return placed
	var extent: Rect2 = bases[0]
	for base: Rect2 in bases:
		extent = extent.merge(base)
	var origin := Grid.cell_at(extent.position)
	var last := Grid.cell_at(extent.end - Vector2(0.001, 0.001))
	placed.reservation = Rect2i(origin, last - origin + Vector2i.ONE)
	if id == TIDAL_HOME:
		var door: Array = entry.door_native
		var usable_width := float(door[2]) * Space.WORLD_SCALE - 2.0 * Interiors.BODY_HALF.x
		if usable_width > 0.0:
			placed.sill = at
			placed.threshold = Rect2(at - Vector2(usable_width * 0.5, 8.0), Vector2(usable_width, 12.0))
	return placed
