extends RefCounted

const Catalog := preload("res://scripts/interior_catalog.gd")

const AREA := "leaves_shrine"
const NAME := "Santuário das Folhas"
const EXTERIOR := "grove"
const ENTRY := Vector2(512, 636)
const ARRIVAL_OUTSIDE := Vector2(384, 753)
const ENTRANCE := Rect2(365, 684, 38, 19)
const EXIT := Rect2(480, 666, 64, 16)
const SIGNAL := "shrine_leaves"
const CONTROL_FLAG := "e3_leaves_controls"
const FLOW := 0b0111
const LIGHT := 0b1000
const ALL := FLOW | LIGHT
const NORTH := Rect2(352, 128, 320, 160)
const WEST := Rect2(192, 352, 256, 224)
const CENTER := Rect2(416, 352, 192, 224)
const EAST := Rect2(576, 352, 256, 224)
const FOYER := Rect2(416, 576, 192, 128)
const POOL := Rect2(352, 288, 320, 64)
const BRIDGE := Rect2(480, 288, 64, 64)
const CONTROL_POINTS := [Vector2(512, 603), Vector2(343, 483), Vector2(681, 483), Vector2(759, 410)]
const CONTROL_IDS := ["leaves_splitter", "leaves_west", "leaves_east", "leaves_light"]
const CONTROL_NAMES := ["Registro da cisterna", "Registro do canteiro oeste", "Registro do canteiro leste", "Veneziana de luz"]
const NOTES_ID := "leaves_inscription"
const NOTES_POS := Vector2(458, 624)
const ALTAR_ID := "leaves_altar"
const ALTAR_POS := Vector2(512, 204)
const ALTAR_FOOT := Vector2(512, 178)
const GUIDE_READING := Vector2(560, 616)
const GUIDE_GROWTH := Vector2(557, 382)
const GARDEN_BEDS := [Rect2(225, 385, 80, 63), Rect2(709, 468, 80, 63)]
const ASSET_ROOT := "res://assets/art/e4_leaves/"
const ASSETS := {"floor": "leaves_paving.png", "bridge": "leaves_roots.png"}
const ALTAR_TEXTURE := ASSET_ROOT + "leaves_altar.png"

static func mask(flags: Dictionary) -> int:
	return ALL if flags.get(SIGNAL, false) else int(flags.get(CONTROL_FLAG, 0)) & ALL

static func crossing_ready(state: int) -> bool:
	return state == ALL

static func branches_watered(state: int) -> int:
	if not (state & 1):
		return 0
	return int(bool(state & 2)) + int(bool(state & 4))

static func build_room(state: int, restored: bool) -> Dictionary:
	var markers: Array[Dictionary] = []
	for index in CONTROL_IDS.size():
		markers.append(_marker(CONTROL_IDS[index], CONTROL_NAMES[index], CONTROL_POINTS[index]))
	markers.append(_marker(NOTES_ID, "Placa da cisterna · ler", NOTES_POS))
	markers.append(_marker(ALTAR_ID, "Altar das Folhas", ALTAR_POS))
	var bed_obstacles: Array[Rect2] = []
	bed_obstacles.assign(GARDEN_BEDS)
	var props := [Catalog._prop(ALTAR_ID, ALTAR_ID, ALTAR_FOOT, Vector2(96, 72), Rect2(-35, -16, 70, 13))]
	bed_obstacles.append_array(props[0].footprints)
	return {"region": AREA, "bounds": Catalog.BOUNDS, "rooms": _rooms(state), "obstacles": bed_obstacles,
		"props": props, "markers": markers, "spawn": ENTRY, "frame_color": Color("152426"),
		"portals": [{"id": "exit_" + AREA, "target": EXTERIOR, "label": "Voltar a Verdelume",
			"trigger": EXIT, "arrival": ARRIVAL_OUTSIDE}], "state": state, "restored": restored}

static func sync(world: Node, state: int, restored: bool) -> void:
	world.interior_data.rooms = _rooms(state)
	world.interior_data.state = state
	world.interior_data.restored = restored
	world.navigation_revision += 1
	world.queue_redraw()

static func _rooms(state: int) -> Array[Rect2]:
	var rooms: Array[Rect2] = [NORTH, WEST, CENTER, EAST, FOYER]
	if crossing_ready(state):
		rooms.append(BRIDGE)
	return rooms

static func _marker(id: String, label: String, position: Vector2) -> Dictionary:
	return {"id": id, "label": label, "pos": position, "kind": "interact", "scene_landmark": true}

static func draw_floor(canvas: Node2D, state: int, restored: bool, textures: Dictionary) -> void:
	var deck := Rect2(192, 352, 640, 224)
	var paving: Texture2D = textures.get("floor")
	for lip: Rect2 in [Rect2(352, 94, 320, 34), Rect2(192, 323, 160, 29), Rect2(672, 323, 160, 29)]:
		_draw_wall(canvas, lip, paving)
	for room: Rect2 in [NORTH, deck, FOYER]:
		canvas.draw_rect(Rect2(room.position + Vector2(-7, -13), room.size + Vector2(14, 20)), Color("202b28"))
		canvas.draw_rect(Rect2(room.position + Vector2(-6, -14), Vector2(room.size.x + 12, 12)), Color("485849"))
	for room: Rect2 in [NORTH, deck, FOYER]:
		canvas.draw_rect(room, Color("6c7460"))
		if paving:
			_tile_floor(canvas, paving, room, Color("c7d0b2") if not restored else Color("d6d7ab"))
		canvas.draw_line(room.position + Vector2(0, room.size.y - 1),
			room.end - Vector2(0, 1), Color("394638"), 2.0)

	canvas.draw_rect(POOL.grow(5), Color("293c39"))
	canvas.draw_rect(POOL, Color("304949"))
	canvas.draw_rect(POOL.grow(-3), Color("3c6664") if state & 1 else Color("3e5755"))
	for row in range(3):
		var at := POOL.position + Vector2(16, 13 + row * 16)
		for index in range(8):
			var ripple := at + Vector2(index * 39 + posmod(index * 23 + row * 7, 17), 0)
			canvas.draw_rect(Rect2(ripple, Vector2(15 + index % 3 * 4, 1)), Color("53736b") if state & 1 else Color("47625d"))

	_draw_water_lines(canvas, state)
	for index in GARDEN_BEDS.size():
		_draw_bed(canvas, GARDEN_BEDS[index], bool(state & 1 and state & (1 << (index + 1))), restored)
	for index in CONTROL_POINTS.size():
		_draw_control(canvas, CONTROL_POINTS[index], index, bool(state & (1 << index)))

	_draw_plaque(canvas, NOTES_POS)
	_draw_exit(canvas)
	if state & LIGHT:
		canvas.draw_colored_polygon(PackedVector2Array([Vector2(772, 366), Vector2(806, 399),
			Vector2(509, 347)]), Color(0.93, 0.84, 0.47, 0.12))
		canvas.draw_colored_polygon(PackedVector2Array([Vector2(739, 372), Vector2(789, 372),
			Vector2(807, 445), Vector2(695, 492), Vector2(629, 417)]), Color(0.98, 0.86, 0.41, 0.17))
	if crossing_ready(state):
		canvas.draw_rect(BRIDGE.grow(-4), Color("706d45"))
		var roots: Texture2D = textures.get("bridge")
		if roots:
			canvas.draw_texture_rect(roots, BRIDGE, false)
	else:
		for side: int in [-1, 1]:
			var end := Vector2(512, POOL.get_center().y + side * 32)
			for offset: int in [-15, -3, 11]:
				var at := end + Vector2(offset, 0)
				canvas.draw_polyline(PackedVector2Array([at - Vector2(0, -side * 7),
					at - Vector2(offset * 0.28, side * 7), at - Vector2(offset * 0.45, side * 15)]), Color("74785b"), 3.0)
	if restored:
		var at := ALTAR_FOOT + Vector2(0, -18)
		canvas.draw_circle(at, 48.0, Color(0.54, 0.74, 0.34, 0.08))
		canvas.draw_arc(ALTAR_POS, 37.0, 0.0, TAU, 48, Color("857e4f"), 1.0)
		for offset: Vector2 in [Vector2(-61, 9), Vector2(-48, 27), Vector2(52, 12), Vector2(67, 26)]:
			_draw_sprout(canvas, ALTAR_POS + offset, true)

static func _draw_wall(canvas: Node2D, area: Rect2, texture: Texture2D) -> void:
	canvas.draw_rect(area.grow(5), Color("252f28"))
	canvas.draw_rect(area, Color("576154"))
	if texture:
		_tile_floor(canvas, texture, area, Color("929c7f"))
	canvas.draw_rect(Rect2(area.position, Vector2(area.size.x, 3)), Color("78836b"))
	canvas.draw_rect(Rect2(area.position + Vector2(0, area.size.y - 5), Vector2(area.size.x, 5)), Color("3d4c3e"))

static func _draw_exit(canvas: Node2D) -> void:
	for step in range(4):
		var size := Vector2(62 + step * 4, 5)
		var position := Vector2(512 - size.x / 2.0, 674 + step * 6)
		canvas.draw_rect(Rect2(position, size), Color("5b6450").lightened(float(3 - step) * 0.04))
		canvas.draw_line(position, position + Vector2(size.x, 0), Color("989777"), 1.0)
	canvas.draw_string(ThemeDB.fallback_font, Vector2(456, 665), "Verdelume ↓",
		HORIZONTAL_ALIGNMENT_CENTER, 112, 12, Color("ded5a9"))

static func _tile_floor(canvas: Node2D, texture: Texture2D, area: Rect2, tint: Color) -> void:
	var tile_span := int(texture.get_width())
	for y in range(int(area.position.y), int(area.end.y), tile_span):
		for x in range(int(area.position.x), int(area.end.x), tile_span):
			var patch := Rect2(Vector2(x, y), texture.get_size()).intersection(area)
			canvas.draw_texture_rect_region(texture, patch, Rect2(Vector2.ZERO, patch.size), tint)

static func _draw_water_lines(canvas: Node2D, state: int) -> void:
	var cistern_open := bool(state & 1)
	_channel(canvas, [Vector2(512, 589), Vector2(512, 541)], cistern_open)
	for index in [1, 2]:
		var valve: Vector2 = CONTROL_POINTS[index]
		var garden: Rect2 = GARDEN_BEDS[index - 1]
		var feed := bool(state & (1 << index))
		var gutter := Vector2(206 if index == 1 else 817, 535)
		_channel(canvas, [Vector2(512, 541), Vector2(valve.x, 541), valve], cistern_open)
		_channel(canvas, [valve, Vector2(valve.x, garden.get_center().y), garden.get_center()], cistern_open and feed)
		_channel(canvas, [valve, Vector2(gutter.x, valve.y), gutter], cistern_open and not feed)
	for x: int in [497, 527]:
		var pair_flow := branches_watered(state) == 2
		_channel(canvas, [Vector2(x, 473), Vector2(x, 348)], pair_flow)

static func _channel(canvas: Node2D, vertices: Array[Vector2], active: bool) -> void:
	var line := PackedVector2Array(vertices)
	canvas.draw_polyline(line, Color("778474"), 12)
	canvas.draw_polyline(line, Color("35433d"), 8)
	canvas.draw_polyline(line, Color("6d9790") if active else Color("45504a"), 5)
	if active:
		canvas.draw_polyline(line, Color("9cbcaf"), 1)

static func _draw_bed(canvas: Node2D, area: Rect2, watered: bool, grown: bool) -> void:
	canvas.draw_rect(Rect2(area.position + Vector2(0, 3), area.size), Color("364332"))
	canvas.draw_rect(area, Color("897b54"))
	canvas.draw_rect(area.grow(-3), Color("565849") if watered else Color("655743"))
	for row: int in [0, 1]:
		for column: int in range(4):
			var at := area.position + Vector2(13 + column * 17, 20 + row * 25 + (column % 2) * 2)
			_draw_sprout(canvas, at, grown or watered)

static func _draw_sprout(canvas: Node2D, at: Vector2, alive: bool) -> void:
	var palette := Color("769052") if alive else Color("80744a")
	canvas.draw_rect(Rect2(at - Vector2(5, 1), Vector2(11, 4)), Color("3e4b36"))
	if not alive:
		canvas.draw_polyline(PackedVector2Array([at, at + Vector2(2, -5), at + Vector2(6, -4)]), palette, 1.0)
		canvas.draw_rect(Rect2(at + Vector2(5, -4), Vector2(2, 2)), palette)
		return
	canvas.draw_line(at, at - Vector2(0, 11), palette, 1.0)
	canvas.draw_colored_polygon(PackedVector2Array([at - Vector2(0, 6), at - Vector2(7, 10), at - Vector2(5, 5)]), palette)
	canvas.draw_colored_polygon(PackedVector2Array([at - Vector2(0, 8), at + Vector2(6, -14), at + Vector2(5, -8)]), palette.lightened(0.15))

static func _draw_control(canvas: Node2D, at: Vector2, index: int, active: bool) -> void:
	var base := Rect2(at - Vector2(12, 22), Vector2(24, 19))
	canvas.draw_rect(base.grow(2.0), Color("3e493f"))
	canvas.draw_rect(base, Color("847957"))
	canvas.draw_rect(base.grow(-3.0), Color("4f6553") if active else Color("4d483c"))
	var lever := Vector2(-5, -7) if active else Vector2(6, -3)
	canvas.draw_line(at - Vector2(0, 11), at - Vector2(0, 11) + lever, Color("c4ad77"), 3)
	var glyph: String = ["↔", "◀", "▶", "☀"][index] if active else "−"
	canvas.draw_string(ThemeDB.fallback_font, at + Vector2(-9, -27), glyph,
		HORIZONTAL_ALIGNMENT_CENTER, 18, 13, Color("e4d0a1"))

static func _draw_plaque(canvas: Node2D, at: Vector2) -> void:
	canvas.draw_rect(Rect2(at + Vector2(-13, -17), Vector2(26, 14)), Color("a39262"))
	for line in range(3):
		canvas.draw_rect(Rect2(at + Vector2(-9, -14 + line * 3), Vector2(14 - line, 1)), Color("534d3b"))


static func draw_restored_entrance(canvas: Node2D) -> void:
	for offset: Vector2 in [Vector2(-31, -12), Vector2(-38, 16), Vector2(31, -12), Vector2(38, 17)]:
		_draw_sprout(canvas, Vector2(384, 724) + offset, true)
