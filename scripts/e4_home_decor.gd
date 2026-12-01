extends RefCounted

const Catalog := preload("res://scripts/interior_catalog.gd")
const Art := preload("res://scripts/farm_supplies.gd")
const MARKER := "home_decoration"
const PIECES := ["wood_bench", "woven_rug", "copper_lamp"]
const MARKERS := {"farm_house":Vector2(606, 512), "marsh_house":Vector2(709, 454)}
const SLOTS := {
	"farm_house": {
		"west_wall":{"name":"Lado oeste da sala", "at":Vector2(344, 444), "level":0},
		"kitchen_corner":{"name":"Canto da cozinha", "at":Vector2(568, 394), "level":0},
		"east_room":{"name":"Sala da primeira reforma", "at":Vector2(795, 382), "level":1},
		"study":{"name":"Escritório ao norte", "at":Vector2(650, 194), "level":2},
	},
	"marsh_house": {
		"reed_corner":{"name":"Canto junto aos juncos", "at":Vector2(386, 443), "level":0},
		"dry_wall":{"name":"Parede seca da cozinha", "at":Vector2(704, 377), "level":0},
		"chest_corner":{"name":"Canto entre a cama e o baú", "at":Vector2(477, 389), "level":0},
	},
}

static func slots_for(region: String, level: int) -> Dictionary:
	var result := {}
	for id: String in SLOTS.get(region, {}):
		var slot: Dictionary = SLOTS[region][id]
		if slot.level <= level:
			result[id] = slot
	return result

static func footprint(slot: Dictionary, item: String) -> Rect2:
	var at: Vector2 = slot.at
	match item:
		"wood_bench": return Rect2(at - Vector2(20, 10), Vector2(40, 10))
		"copper_lamp": return Rect2(at - Vector2(7, 8), Vector2(14, 8))
	return Rect2()

static func can_install(plan: Dictionary, slot: Dictionary, item: String) -> bool:
	var area := footprint(slot, item)
	if not area.has_area():
		return Catalog.walkable(plan, slot.at)
	if not Catalog.walkable(plan, area.get_center()):
		return false
	for obstacle: Rect2 in plan.obstacles:
		if obstacle.intersects(area, true):
			return false
	for marker: Dictionary in plan.markers:
		if area.grow(29.0).has_point(marker.pos):
			return false
	for portal: Dictionary in plan.portals:
		if area.grow(32.0).intersects(portal.trigger, true):
			return false
	return not area.grow(18.0).has_point(plan.spawn)

static func furnish(plan: Dictionary, placements: Dictionary, level: int) -> Dictionary:
	if not MARKERS.has(plan.region):
		return plan
	plan.markers.append({"id":MARKER, "kind":"interact", "label":"Organizar móveis", "pos":MARKERS[plan.region]})
	var slots := slots_for(plan.region, level)
	for id: String in placements:
		var item: String = placements[id]
		if not slots.has(id) or not can_install(plan, slots[id], item):
			continue
		var at: Vector2 = slots[id].at
		var area := footprint(slots[id], item)
		var contact := Rect2(area.position - at, area.size) if area.has_area() else Rect2()
		var prop := Catalog._prop("decor_" + id, item, at, Vector2(32, 32), contact, item == "woven_rug")
		prop["player_decor"] = true
		plan.props.append(prop)
		plan.obstacles.append_array(prop.footprints)
	return plan

static func draw_piece(owner: CanvasItem, prop: Dictionary, region: String) -> void:
	var item: String = prop.asset
	var point: Vector2 = prop.pos
	var size := Vector2(52, 32) if item != "copper_lamp" else Vector2(30, 38)
	if item == "copper_lamp":
		owner.draw_set_transform(point - Vector2(0, 2), 0.0, Vector2(1, 0.48))
		for tier in range(3):
			owner.draw_circle(Vector2.ZERO, 20.0 + tier * 8.0, Color(1.0, 0.75, 0.35, 0.035))
		owner.draw_set_transform(Vector2.ZERO)
	var tint := Color("e3eee0") if region == "marsh_house" else Color("fff1dc")
	owner.draw_texture_rect(Art.texture(item), Rect2(point - Vector2(size.x * 0.5, size.y - 3.0), size), false, tint)
