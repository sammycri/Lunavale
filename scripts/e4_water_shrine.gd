extends RefCounted

const Catalog := preload("res://scripts/interior_catalog.gd")

const AREA := "water_shrine"
const NAME := "Santuário das Águas"
const EXTERIOR := "lake"
const SIGNAL := "shrine_water"
const CONTROL_FLAG := "e3_water_controls"
const LOW := 0b01
const RETURN := 0b10
const ALL := LOW | RETURN
const ENTRANCE := Rect2(1262, 445, 36, 16)
const ARRIVAL_OUTSIDE := Vector2(1280, 491)
const ENTRY := Vector2(224, 526)
const EXIT := Rect2(192, 549, 64, 19)
const QUAY := Rect2(128, 224, 224, 352)
const ISLAND := Rect2(480, 256, 160, 192)
const NURSERY := Rect2(768, 192, 192, 320)
const BASIN := Rect2(320, 248, 480, 276)
const FORD := Rect2(352, 384, 128, 64)
const FLOAT := Rect2(640, 320, 128, 32)
const CURRENT := Rect2(353, 390, 126, 52)
const METER_ID := "water_gauge"
const METER := Vector2(182, 471)
const LEVEL_ID := "water_tide_wheel"
const LEVEL := Vector2(249, 422)
const RETURN_ID := "water_return_gate"
const GATE := Vector2(539, 396)
const ALTAR_ID := "water_fish_nursery"
const ALTAR := Vector2(863, 287)
const ALTAR_FOOT := Vector2(863, 257)
const GUIDE_GAUGE := Vector2(194, 410)
const GUIDE_FLOW := Vector2(302, 361)
const ASSET_ROOT := "res://assets/art/e4_waters/"
const ASSETS := {"paving": "waters_lockstone.png", "pontoon": "waters_pontoon.png"}
const NURSERY_TEXTURE := ASSET_ROOT + "waters_nursery.png"
const IARA_RESTORED := "Voltei a ver os peixinhos entre os juncos. Hoje a água corre de volta por aqui, devagar."
const NARA_RESTORED := "O retorno está livre. O flutuante sobe com a água e as cordas não esticam à toa."

static func mask(flags: Dictionary) -> int:
	return RETURN if flags.get(SIGNAL, false) else int(flags.get(CONTROL_FLAG, 0)) & ALL

static func crossing_ready(state: int) -> bool:
	return state == RETURN

static func current_at(at: Vector2, state: int) -> Vector2:
	if not CURRENT.has_point(at) or not (state & LOW):
		return Vector2.ZERO
	return Vector2.DOWN * (12.0 if state & RETURN else 31.0)

static func rooms(state: int) -> Array[Rect2]:
	var plan: Array[Rect2] = [QUAY, ISLAND, NURSERY]
	if state != 0:
		plan.append(FORD)
	if crossing_ready(state):
		plan.append(FLOAT)
	return plan

static func build_room(state: int, restored: bool) -> Dictionary:
	var nursery := Catalog._prop(ALTAR_ID, ALTAR_ID, ALTAR_FOOT, Vector2(108, 66), Rect2(-40, -18, 80, 16))
	return {"region": AREA, "bounds": Catalog.BOUNDS, "rooms": rooms(state),
		"obstacles": nursery.footprints.duplicate(), "props": [nursery],
		"markers": [
			_marker(METER_ID, "Régua da água · ler", METER),
			_marker(LEVEL_ID, "Volante do nível", LEVEL),
			_marker(RETURN_ID, "Comporta de retorno", GATE),
			_marker(ALTAR_ID, "Viveiro das Águas", ALTAR),
		], "portals": [{"id": "exit_" + AREA, "target": EXTERIOR, "label": "Voltar ao Lago Sereno",
			"trigger": EXIT, "arrival": ARRIVAL_OUTSIDE}], "spawn": ENTRY, "frame_color": Color("13232c"),
		"state": state, "restored": restored}

static func _marker(id: String, label: String, at: Vector2) -> Dictionary:
	return {"id": id, "label": label, "pos": at, "kind": "interact", "scene_landmark": true}

static func sync(world: Node, state: int, restored: bool) -> void:
	world.interior_data.rooms = rooms(state)
	world.interior_data.state = state
	world.interior_data.restored = restored
	world.navigation_revision += 1
	world.queue_redraw()

static func instruction(state: int) -> String:
	match state:
		0: return "Baixe o nível no cais oeste para revelar o leito."
		LOW: return "Atravesse o leito e abra a comporta de retorno."
		ALL: return "Volte ao cais e suba o nível para erguer o flutuante."
		_: return "Atravesse pelo flutuante e devolva dois peixes ao viveiro."

static func draw_floor(canvas: Node2D, state: int, restored: bool, textures: Dictionary) -> void:
	var paving: Texture2D = textures.get("paving")
	var low := bool(state & LOW)
	var outlet := bool(state & RETURN)
	# The exposed waterline is part of the basin, independent of floor support.
	canvas.draw_rect(BASIN.grow(12), Color("21333a"))
	canvas.draw_rect(BASIN.grow(6), Color("576966"))
	canvas.draw_rect(BASIN, Color("4a727c") if low else Color("426c7c"))
	canvas.draw_rect(BASIN.grow(-10), Color("3d6370") if low else Color("365b6f"))
	_draw_basin_reflections(canvas, low)
	for bank: Rect2 in [QUAY, ISLAND, NURSERY]:
		_draw_bank(canvas, bank, paving)
	if state != 0:
		_draw_ford(canvas, low)
	_draw_gate(canvas, outlet, low)
	_draw_wheel(canvas, low)
	_draw_waste_channel(canvas, outlet)
	if crossing_ready(state):
		canvas.draw_rect(FLOAT.grow(-2), Color("746d5c"))
		var pontoon: Texture2D = textures.get("pontoon")
		if pontoon:
			canvas.draw_texture_rect(pontoon, FLOAT, false)
	else:
		# The deck is visibly below the raised landings.
		var submerged := Rect2(FLOAT.position + Vector2(4, 15), FLOAT.size - Vector2(8, 6))
		canvas.draw_rect(submerged, Color("344b4e"))
		for slab in 8:
			canvas.draw_line(submerged.position + Vector2(slab * 15, 2),
				submerged.position + Vector2(slab * 15, submerged.size.y - 3), Color("4e6867"), 2)
		_draw_small_label(canvas, FLOAT.get_center() - Vector2(0, 9), "Flutuante baixo")
	_draw_exit(canvas)
	if restored:
		_draw_nursery_reeds(canvas, ALTAR + Vector2(-55, 6))
		_draw_nursery_reeds(canvas, ALTAR + Vector2(52, 9))

static func _draw_basin_reflections(canvas: Node2D, low: bool) -> void:
	var bounds := BASIN.grow(-8)
	var shade := Color("497780") if low else Color("426c7a")
	for row in range(10):
		var y := bounds.position.y + 9.0 + 25.0 * row
		for column in range(8):
			var x := bounds.position.x + 58.0 * column + posmod(row * 21 + column * 17, 26)
			var length := 14 + posmod(row * 7 + column * 11, 26)
			canvas.draw_line(Vector2(x, y), Vector2(minf(x + length, bounds.end.x), y), shade)
			if (column + row) % 3 == 0:
				canvas.draw_line(Vector2(x + 5.0, y + 2.0), Vector2(minf(x + length * 0.7, bounds.end.x), y + 2.0), shade)
	for bank: Rect2 in [QUAY, ISLAND, NURSERY]:
		var reflection := Rect2(Vector2(bank.position.x + 3.0, bank.end.y),
			Vector2(bank.size.x - 6.0, 14.0)).intersection(bounds)
		if reflection.has_area():
			canvas.draw_rect(reflection, Color(0.12, 0.21, 0.25, 0.33))
			canvas.draw_line(reflection.position + Vector2(3, 10),
				Vector2(reflection.end.x - 3, reflection.position.y + 10), shade)

static func _draw_bank(canvas: Node2D, area: Rect2, texture: Texture2D) -> void:
	var wall := Rect2(area.position - Vector2(0, 32), Vector2(area.size.x, 32))
	canvas.draw_rect(wall.grow(4), Color("283941"))
	canvas.draw_rect(wall, Color("565e65"))
	canvas.draw_rect(area.grow(4), Color("253843"))
	canvas.draw_rect(area, Color("687478"))
	if texture:
		_tile(canvas, texture, wall, Color("a3b5be"))
		_tile(canvas, texture, area, Color("d3dbd5"))
	canvas.draw_rect(Rect2(wall.position, Vector2(wall.size.x, 4)), Color("788995"))
	canvas.draw_rect(Rect2(area.position, Vector2(area.size.x, 3)), Color("919e99"))
	canvas.draw_rect(Rect2(Vector2(area.position.x, area.end.y - 5), Vector2(area.size.x, 5)), Color("405358"))

static func _tile(canvas: Node2D, texture: Texture2D, bounds: Rect2, tint: Color) -> void:
	var size := texture.get_size()
	for y in range(int(bounds.position.y), int(bounds.end.y), int(size.y)):
		for x in range(int(bounds.position.x), int(bounds.end.x), int(size.x)):
			var patch := Rect2(Vector2(x, y), size).intersection(bounds)
			canvas.draw_texture_rect_region(texture, patch, Rect2(Vector2.ZERO, patch.size), tint)

static func _draw_ford(canvas: Node2D, low: bool) -> void:
	canvas.draw_rect(FORD, Color("516d68") if low else Color("606c67"))
	canvas.draw_rect(FORD.grow(-4), Color("658481") if low else Color("707e69"))
	for index in range(5):
		var point := FORD.position + Vector2(5 + index * 25, 10)
		canvas.draw_rect(Rect2(point, Vector2(18, 44)), Color("728880") if low else Color("7f887a"))
		canvas.draw_line(point + Vector2(2, 1), point + Vector2(15, 1), Color("91a198"), 1)
	canvas.draw_rect(Rect2(FORD.position, Vector2(FORD.size.x, 3)), Color("80988d"))
	canvas.draw_rect(Rect2(Vector2(FORD.position.x, FORD.end.y - 4), Vector2(FORD.size.x, 4)), Color("40595c"))

static func _draw_gate(canvas: Node2D, outlet: bool, low: bool) -> void:
	var gate := Rect2(GATE + Vector2(-25, -38), Vector2(50, 30))
	canvas.draw_rect(gate.grow(6), Color("3c4b4b"))
	canvas.draw_rect(gate, Color("282f34"))
	canvas.draw_rect(Rect2(gate.position, Vector2(gate.size.x, 5)), Color("808a83"))
	for x in range(5):
		var bar := gate.position + Vector2(5 + x * 9, 7)
		canvas.draw_rect(Rect2(bar, Vector2(4, 11 if outlet else 22)), Color("8d866c"))
	var sign := "Retorno aberto" if outlet else ("Retorno fechado" if low else "Sob pressão")
	_draw_small_label(canvas, GATE - Vector2(0, 45), sign)

static func _draw_wheel(canvas: Node2D, low: bool) -> void:
	var at := LEVEL - Vector2(0, 18)
	canvas.draw_circle(at + Vector2(2, 3), 17.0, Color("39484a"))
	canvas.draw_circle(at, 15.0, Color("997f5b"))
	canvas.draw_circle(at, 11.0, Color("485a53"))
	for i in range(4):
		var shift := Vector2.from_angle(float(i) * PI / 2.0 + (0.45 if low else 0.0))
		canvas.draw_line(at + shift * 3.0, at + shift * 13.0, Color("b8a479"), 3)
	canvas.draw_circle(at, 4.0, Color("b29262"))
	var ruler := Rect2(METER + Vector2(-22, -28), Vector2(44, 16))
	canvas.draw_rect(ruler, Color("343f3f"))
	canvas.draw_rect(ruler.grow(-3), Color("739798"))
	canvas.draw_rect(Rect2(ruler.position + Vector2(7 if low else 32, -4), Vector2(5, 24)), Color("d4c28d"))
	_draw_small_label(canvas, METER - Vector2(0, 34), "Nível baixo" if low else "Nível alto")

static func _draw_waste_channel(canvas: Node2D, outlet: bool) -> void:
	var path := PackedVector2Array([Vector2(539, 426), Vector2(539, 509), Vector2(704, 509)])
	canvas.draw_polyline(path, Color("314951"), 14)
	canvas.draw_polyline(path, Color("77a9a7") if outlet else Color("3e5d67"), 8)
	if outlet:
		canvas.draw_polyline(path, Color("a2caca"), 1)

static func _draw_exit(canvas: Node2D) -> void:
	for index in range(4):
		var at := Vector2(192 - index * 2, 554 + index * 6)
		canvas.draw_rect(Rect2(at, Vector2(64 + index * 4, 5)), Color("637174").lightened(float(3 - index) * 0.05))
	_draw_small_label(canvas, Vector2(224, 542), "Lago Sereno ↓")

static func _draw_small_label(canvas: CanvasItem, at: Vector2, label: String) -> void:
	canvas.draw_string(ThemeDB.fallback_font, at + Vector2(-52, 0), label,
		HORIZONTAL_ALIGNMENT_CENTER, 104, 11, Color("e2d8ad"))

static func draw_currents(canvas: CanvasItem, state: int, elapsed: float) -> void:
	# Ripples run below the walking layer and use the same ford bounds as drift.
	var low := bool(state & LOW)
	for x: int in [363, 384, 411, 438, 466, 650, 679, 710, 747]:
		var near_ford := x < ISLAND.position.x and state != 0
		if (near_ford and not low) or (x > ISLAND.end.x and crossing_ready(state)):
			continue
		var y_base := 396.0 if near_ford else 292.0
		var span := 37.0 if near_ford else 105.0
		var speed := 48.0 if near_ford and (state & RETURN) == 0 else 21.0
		var y := floorf(y_base + fposmod(elapsed * speed + x * 1.71, span))
		canvas.draw_line(Vector2(x, y), Vector2(x + 8, y), Color(0.66, 0.86, 0.88, 0.38), 1.0)
	if low:
		for x: int in [374, 407, 440]:
			var y := 406 + floori(fposmod(elapsed * 22.0 + x * 0.25, 21.0))
			canvas.draw_polyline(PackedVector2Array([Vector2(x - 3, y), Vector2(x, y + 3),
				Vector2(x + 3, y)]), Color(0.68, 0.84, 0.86, 0.65), 1.0)

static func draw_restored_shore(canvas: CanvasItem) -> void:
	var loam := PackedVector2Array([Vector2(1361, 551), Vector2(1369, 562), Vector2(1361, 583)])
	canvas.draw_polyline(loam, Color("576d62"), 13.0)
	canvas.draw_polyline(loam, Color("86b1ad"), 8.0)
	canvas.draw_polyline(loam, Color("add0c1"), 1.0)
	for at: Vector2 in [Vector2(1348, 570), Vector2(1380, 560), Vector2(1390, 577)]:
		_draw_nursery_reeds(canvas, at)
	for at: Vector2 in [Vector2(1355, 588), Vector2(1380, 591), Vector2(1343, 605)]:
		canvas.draw_arc(at, 7.0, 0.0, PI, 8, Color("96bdb8"), 1.0)

static func _draw_nursery_reeds(canvas: CanvasItem, at: Vector2) -> void:
	for offset: int in [-6, 0, 6]:
		var foot := at + Vector2(offset, 0)
		var tip := foot + Vector2(offset * 0.5, -10 - posmod(offset, 7))
		canvas.draw_line(foot, tip, Color("7d9367"), 2.0)
		canvas.draw_rect(Rect2(tip - Vector2(1, 2), Vector2(3, 3)), Color("c0ae78"))

