extends RefCounted

const Catalog := preload("res://scripts/interior_catalog.gd")

const AREA := "echo_shrine"
const NAME := "Santuário dos Ecos"
const EXTERIOR := "stone"
const SIGNAL := "shrine_echoes"
const READ_FLAG := "e3_echoes_read"
const CHORD_FLAG := "e3_echoes_chord"
const GLYPHS := ["Losango", "Círculo", "Triângulo"]
const ECHO_COUNTS := [2, 3, 1]
const ALL_READ := 0b111
const ARCH := Vector2(384, 730)
const ENTRANCE := Rect2(365, 721, 38, 18)
const ARRIVAL_OUTSIDE := Vector2(384, 768)
const ENTRY := Vector2(512, 541)
const EXIT := Rect2(480, 565, 64, 17)
const HALL := Rect2(320, 336, 384, 249)
const WEST := Rect2(144, 274, 176, 150)
const WEST_PASSAGE := Rect2(288, 366, 66, 54)
const NORTHWEST := Rect2(306, 232, 70, 112)
const EAST := Rect2(704, 351, 176, 141)
const EAST_PASSAGE := Rect2(675, 405, 74, 51)
const CHAMBER := Rect2(400, 108, 224, 174)
const DOOR := Rect2(480, 275, 64, 63)
const READINGS := [Vector2(218, 348), Vector2(341, 290), Vector2(804, 422)]
const CONTROLS := [Vector2(418, 453), Vector2(512, 453), Vector2(606, 453)]
const READER_IDS := ["echo_west", "echo_upper", "echo_east"]
const CONTROL_IDS := ["echo_diamond", "echo_circle", "echo_triangle"]
const INSCRIPTION_ID := "echo_inscription"
const INSCRIPTION := Vector2(466, 526)
const ALTAR_ID := "echo_memory_archive"
const ALTAR := Vector2(512, 229)
const ALTAR_FOOT := Vector2(512, 200)
const GUIDE_START := Vector2(560, 504)
const GUIDE_DOOR := Vector2(560, 360)
const FOLDER := "res://assets/art/e4_echoes/"
const FLOOR_TEXTURE := FOLDER + "echo_slate.png"
const RESONATOR_ID := "echo_resonator"
const RESONATOR_TEXTURE := FOLDER + "echo_resonator.png"
const ALTAR_TEXTURE := FOLDER + "echo_archive.png"
const MARA_RESTORED := "O registro deixou de repetir a mesma nota. Agora dá para sentir o intervalo entre um eco e outro."

static func recorded(flags: Dictionary) -> int:
	return ALL_READ if flags.get(SIGNAL, false) else int(flags.get(READ_FLAG, 0)) & ALL_READ

static func chord(flags: Dictionary) -> int:
	if flags.get(SIGNAL, false):
		return GLYPHS.size()
	if recorded(flags) != ALL_READ:
		return 0
	return clampi(int(flags.get(CHORD_FLAG, 0)), 0, GLYPHS.size())

static func listening_instruction(flags: Dictionary) -> String:
	var read := recorded(flags)
	if read != ALL_READ:
		return "Examine as três pedras das galerias (%d/3)." % (int(bool(read & 1)) + int(bool(read & 2)) + int(bool(read & 4)))
	var progress := chord(flags)
	if progress < GLYPHS.size():
		return "Faça os ecos responderem do primeiro ao terceiro no salão (%d/3)." % progress
	return "Atravesse a porta e use 1 engrenagem e 2 cristais no arquivo."

static func rooms(open: bool) -> Array[Rect2]:
	var plan: Array[Rect2] = [HALL, WEST, WEST_PASSAGE, NORTHWEST, EAST, EAST_PASSAGE, CHAMBER]
	if open:
		plan.append(DOOR)
	return plan

static func build_room(read: int, progress: int, restored: bool) -> Dictionary:
	var props: Array[Dictionary] = []
	var markers: Array[Dictionary] = [_marker(INSCRIPTION_ID, "Inscrição de escuta", INSCRIPTION)]
	var obstacles: Array[Rect2] = []
	for index in GLYPHS.size():
		var probe: Vector2 = READINGS[index]
		var control: Vector2 = CONTROLS[index]
		markers.append(_marker(READER_IDS[index], "Ler pedra · " + GLYPHS[index], probe))
		markers.append(_marker(CONTROL_IDS[index], "Tocar ressonador · " + GLYPHS[index], control))
		var stone := Catalog._prop(READER_IDS[index], RESONATOR_ID, probe - Vector2(0, 28),
			Vector2(62, 74), Rect2(-22, -12, 44, 12))
		var pedestal := Catalog._prop(CONTROL_IDS[index], RESONATOR_ID, control - Vector2(0, 30),
			Vector2(70, 84), Rect2(-27, -12, 54, 12))
		props.append_array([stone, pedestal])
		obstacles.append_array(stone.footprints)
		obstacles.append_array(pedestal.footprints)
	var archive := Catalog._prop(ALTAR_ID, ALTAR_ID, ALTAR_FOOT, Vector2(132, 62), Rect2(-54, -13, 108, 12))
	props.append(archive)
	obstacles.append_array(archive.footprints)
	markers.append(_marker(ALTAR_ID, "Arquivo dos Ecos", ALTAR))
	return {"region": AREA, "bounds": Catalog.BOUNDS, "rooms": rooms(progress == GLYPHS.size()),
		"obstacles": obstacles, "props": props, "markers": markers,
		"portals": [{"id": "exit_" + AREA, "target": EXTERIOR, "label": "Voltar a Pedra Clara",
			"trigger": EXIT, "arrival": ARRIVAL_OUTSIDE}], "spawn": ENTRY, "frame_color": Color("201f28"),
		"read": read, "progress": progress, "restored": restored}

static func _marker(id: String, label: String, point: Vector2) -> Dictionary:
	return {"id": id, "label": label, "pos": point, "kind": "interact", "scene_landmark": true}

static func sync(world: Node, flags: Dictionary) -> void:
	var data: Dictionary = world.interior_data
	var progress := chord(flags)
	var open := progress == GLYPHS.size()
	if (data.progress == GLYPHS.size()) != open:
		data.rooms = rooms(open)
		world.navigation_revision += 1
	data.read = recorded(flags)
	data.progress = progress
	data.restored = bool(flags.get(SIGNAL, false))
	world.queue_redraw()

static func draw_room(canvas: Node2D, data: Dictionary, slate: Texture2D) -> void:
	for area: Rect2 in [HALL, WEST, NORTHWEST, EAST, CHAMBER]:
		var wall := Rect2(area.position - Vector2(0, 19), Vector2(area.size.x, 19))
		canvas.draw_rect(area.grow(5), Color("2d2b35"))
		_draw_slate(canvas, wall, slate, Color("87798e"))
		canvas.draw_line(wall.position, wall.position + Vector2(wall.size.x, 0), Color("80727c"), 3)
	for area: Rect2 in rooms(data.progress == GLYPHS.size()):
		_draw_slate(canvas, area, slate, Color("ded7cf"))
	_draw_conduits(canvas, data.progress)
	if data.progress < GLYPHS.size():
		_draw_screen(canvas, data.progress)
	for x: int in [482, 536]:
		var frame := Rect2(x, 285, 8, 46)
		canvas.draw_rect(frame, Color("443943"))
		canvas.draw_rect(Rect2(frame.position + Vector2(1, 0), Vector2(2, 46)), Color("a38b79"))
		canvas.draw_rect(Rect2(frame.end - Vector2(9, 6), Vector2(10, 6)), Color("62545d"))
	for steps in range(4):
		var at := Vector2(481 - steps * 2, 574 + steps * 5)
		canvas.draw_rect(Rect2(at, Vector2(62 + steps * 4, 4)), Color("67606e").darkened(steps * 0.08))
	_draw_label(canvas, Vector2(512, 561), "Pedra Clara ↓", Color("d0c0a0"))
	var plaque := Rect2(INSCRIPTION + Vector2(-23, -11), Vector2(46, 8))
	canvas.draw_rect(plaque, Color("534950"))
	for offset: int in [3, 13, 23, 33]:
		canvas.draw_line(plaque.position + Vector2(offset, 3), plaque.position + Vector2(offset + 6, 3), Color("ac9a82"))
	_draw_label(canvas, INSCRIPTION + Vector2(-14, -15), "Inscrição", Color("d0c0a0"))
	for index in GLYPHS.size():
		var clues: String = " · %d" % ECHO_COUNTS[index] if data.read & (1 << index) else ""
		_draw_label(canvas, READINGS[index] + Vector2(0, 18), GLYPHS[index] + clues, Color("dfd0bb"))
		_draw_label(canvas, CONTROLS[index] + Vector2(0, 18), GLYPHS[index], Color("dfd0bb"))
	if data.restored:
		for x: int in [441, 583]:
			canvas.draw_line(Vector2(x, 183), Vector2(x, 241), Color("ac829f"), 2)
			canvas.draw_circle(Vector2(x, 241), 3, Color("e4b8c8"))

static func _draw_slate(canvas: Node2D, rect: Rect2, slate: Texture2D, tint: Color) -> void:
	if not slate:
		canvas.draw_rect(rect, Color("625964") * tint)
		return
	var size := slate.get_size()
	var start := (rect.position / size).floor() * size
	for y in range(int(start.y), int(rect.end.y), int(size.y)):
		for x in range(int(start.x), int(rect.end.x), int(size.x)):
			var origin := Vector2(x, y)
			var patch := Rect2(origin, size).intersection(rect)
			canvas.draw_texture_rect_region(slate, patch, Rect2(patch.position - origin, patch.size), tint)

static func _draw_conduits(canvas: Node2D, progress: int) -> void:
	for index in GLYPHS.size():
		var control: Vector2 = CONTROLS[index] - Vector2(0, 33)
		var socket := Vector2(491 + index * 21, 329)
		var braid := PackedVector2Array([control, Vector2(control.x, 380), Vector2(socket.x, 367), socket])
		canvas.draw_polyline(braid, Color("392e37"), 5.0)
		var active: bool = progress >= ECHO_COUNTS[index]
		canvas.draw_polyline(braid, Color("b28b9f") if active else Color("77616b"), 2.0)

static func _draw_screen(canvas: Node2D, progress: int) -> void:
	var gate := Rect2(486, 285, 52, 43)
	canvas.draw_rect(gate, Color("3d353d"))
	for y in range(290, 326, 7):
		canvas.draw_rect(Rect2(490, y, 44, 4), Color("74636a"))
	var lintel := Rect2(475, 307, 74, 24)
	canvas.draw_rect(lintel.grow(4), Color("55515b"))
	canvas.draw_rect(lintel, Color("302e39"))
	canvas.draw_line(lintel.position, Vector2(lintel.end.x, lintel.position.y), Color("9a8797"), 2)
	for index in GLYPHS.size():
		var socket := Vector2(491 + index * 21, 319)
		canvas.draw_circle(socket, 5.0, Color("201c25"))
		canvas.draw_circle(socket, 3.0, Color("d9afcf") if progress > index else Color("61565f"))
	_draw_label(canvas, Vector2(512, 296), "Resposta %d/3" % progress, Color("e0cba6"))

static func _draw_label(canvas: CanvasItem, at: Vector2, label: String, ink: Color) -> void:
	var dark := Color("302632")
	var font := ThemeDB.fallback_font
	canvas.draw_string(font, at + Vector2(-69, 1), label, HORIZONTAL_ALIGNMENT_CENTER, 140, 12, dark)
	canvas.draw_string(font, at + Vector2(-70, 0), label, HORIZONTAL_ALIGNMENT_CENTER, 140, 12, ink)

static func draw_face(canvas: CanvasItem, id: String, at: Vector2, read: int, progress: int) -> void:
	var index := READER_IDS.find(id)
	var is_reader := index >= 0
	if not is_reader:
		index = CONTROL_IDS.find(id)
	if index < 0:
		return
	var active: bool = bool(read & (1 << index)) if is_reader else progress >= ECHO_COUNTS[index]
	var ink := Color("e6b7d2") if active else Color("b5a0a7")
	var center := at - Vector2(0, 38 if is_reader else 43)
	canvas.draw_circle(center, 9.0, Color("3c2939"))
	match index:
		0:
			canvas.draw_polyline(PackedVector2Array([center + Vector2(0,-7), center + Vector2(6,0),
				center + Vector2(0,7), center + Vector2(-6,0), center + Vector2(0,-7)]), ink, 2.0)
		1:
			canvas.draw_arc(center, 6.0, 0.0, TAU, 24, ink, 2.0)
		2:
			canvas.draw_polyline(PackedVector2Array([center + Vector2(0,-7), center + Vector2(6,5),
				center + Vector2(-6,5), center + Vector2(0,-7)]), ink, 2.0)

static func draw_pulse(canvas: CanvasItem, point: Vector2, age: float, count: int) -> void:
	# The visible rings share the onset and number of the PCM cue. Readings persist
	# in text too, so neither sight of a moving ring nor timing is required.
	for ring in range(count):
		var phase := (age - 0.20 * ring) / 0.48
		if phase >= 0.0 and phase < 1.0:
			var ink := Color(0.87, 0.64, 0.81, (1.0 - phase) * 0.68)
			canvas.draw_arc(point, 12.0 + phase * 36.0, 0.0, TAU, 36, ink, 2.0)
