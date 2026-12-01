extends "res://scripts/interior_renderer.gd"
## Walkable rooms at the square. Talk and service schedules are authored separately.

const FORGE := preload("res://assets/art/e2_route/bento_forge.png")
const ANVIL := preload("res://assets/art/e2_route/bento_anvil.png")
const WORKBENCH := preload("res://assets/art/e2_route/bento_workbench.png")
const TEA_COUNTER := preload("res://assets/art/e2_route/celia_tea_counter.png")
const HEARTH_PAD := Rect2(288, 224, 192, 208)
const TEA_TILES := Rect2(556, 240, 168, 128)
const STONE_FACE := [Color("686e64"), Color("73776b"), Color("6c7167"), Color("76796b")]


static func plan(id: String, outside: Vector2) -> Dictionary:
	var workshop := id == "bento_workshop"
	var room := Rect2(256, 224, 512, 320) if workshop else Rect2(288, 224, 448, 320)
	var props: Array[Dictionary] = []
	if workshop:
		var bench_size := (WORKBENCH.get_size() * ValeVisualSpace.WORLD_SCALE).round()
		props.append(Catalog._prop("workbench", "bento_workbench", Vector2(599, 308), bench_size, Rect2(-47, -20, 94, 19)))
		props.append(Catalog._prop("iron_stock", "chest", Vector2(696, 432), Vector2(54, 48), Rect2(-22, -16, 44, 16)))
		props.append(Catalog._prop("rest_cot", "bed", Vector2(720, 310), Vector2(58, 80), Rect2(-23, -40, 46, 40)))
		props.append(Catalog._prop("forge", "bento_forge", Vector2(384, 332), FORGE.get_size(), Rect2(-36, -25, 72, 25)))
		props.append(Catalog._prop("anvil", "bento_anvil", Vector2(416, 395), ANVIL.get_size(), Rect2(-16, -14, 34, 13)))
	else:
		props.append(Catalog._prop("tea_rug", "rug", Vector2(516, 459), Vector2(142, 78), Rect2(), true))
		var counter_size := (TEA_COUNTER.get_size() * ValeVisualSpace.WORLD_SCALE).round()
		props.append(Catalog._prop("tea_counter", "celia_tea_counter", Vector2(638, 346), counter_size, Rect2(-47, -20, 94, 19)))
		props.append(Catalog._prop("armchair", "chair", Vector2(656, 407), Vector2(42, 53), Rect2(-17, -15, 34, 15)))
		props.append(Catalog._prop("books", "bookshelf", Vector2(382, 278), Vector2(56, 72), Rect2(-24, -16, 48, 16)))
		props.append(Catalog._prop("bed", "bed", Vector2(356, 400), Vector2(71, 100), Rect2(-29, -46, 58, 46)))
		props.append(Catalog._prop("window", "window", Vector2(542, 216), Vector2(64, 56), Rect2(), true))
	var obstacles: Array[Rect2] = []
	for prop: Dictionary in props:
		obstacles.append_array(prop.footprints)
	return {
		"region": id, "bounds": Catalog.BOUNDS, "rooms": [room], "props": props, "obstacles": obstacles, "markers": [],
		"outline": PackedVector2Array([room.position, Vector2(room.end.x, room.position.y), room.end, Vector2(room.position.x, room.end.y)]),
		"spawn": Vector2(512, 484),
		"portals": [{"id": "exit_" + id, "label": "Sair para a praça", "target": "town",
			"trigger": Rect2(480, room.end.y - 24, 64, 24), "arrival": outside}],
		"wall_height": 64.0,
		"floor_palette": [Color("827965"), Color("796e5b"), Color("887a64"), Color("756955")] if workshop else
			[Color("b19163"), Color("aa875b"), Color("b49466"), Color("a5845d")],
		"wall_color": Color("a9aa96") if workshop else Color("d1c8a6"),
		"wall_shade": Color("757d73") if workshop else Color("97a689"),
		"wood_color": Color("635647") if workshop else Color("785941"),
		"void_color": Color("182725")
	}

func texture(asset: String) -> Texture2D:
	match asset:
		"bento_forge": return FORGE
		"bento_anvil": return ANVIL
		"bento_workbench": return WORKBENCH
		"celia_tea_counter": return TEA_COUNTER
		_: return super.texture(asset)

func draw_floor(owner: CanvasItem, data: Dictionary) -> void:
	super.draw_floor(owner, data)
	if data.region == "bento_workshop":
		_draw_hearth_flagstones(owner)
	elif data.region == "celia_house":
		_draw_tea_tiles(owner)

func _draw_tea_tiles(owner: CanvasItem) -> void:
	owner.draw_rect(TEA_TILES, Color("877b62"))
	for row in 5:
		for column in 7:
			var origin := TEA_TILES.position + Vector2(1 + column * 24, 2 + row * 25)
			var face := Color("a2aaa0") if (row + column) % 2 == 0 else Color("c5bda2")
			owner.draw_rect(Rect2(origin, Vector2(23,24)), face)
			owner.draw_rect(Rect2(origin, Vector2(23,1)), face.lightened(0.16))
			owner.draw_rect(Rect2(origin + Vector2(0,23), Vector2(23,1)), face.darkened(0.15))

func _draw_hearth_flagstones(owner: CanvasItem) -> void:
	# A fireproof work area. The original walkable room supplies its contact.
	owner.draw_rect(HEARTH_PAD, Color("4f554f"))
	var inset := HEARTH_PAD.grow(-2)
	for row in 8:
		for column in range(-1, 5):
			var origin := HEARTH_PAD.position + Vector2(column * 48 + (row % 2) * 24, row * 26)
			var stone := Rect2(origin, Vector2(47, 25)).intersection(inset)
			if not stone.has_area():
				continue
			var face: Color = STONE_FACE[posmod(row * 13 + column * 17 + row * column, STONE_FACE.size())]
			owner.draw_rect(stone, face)
			owner.draw_rect(Rect2(stone.position, Vector2(stone.size.x, 1)), face.lightened(0.13))
			owner.draw_rect(Rect2(stone.position + Vector2(0, stone.size.y - 1), Vector2(stone.size.x, 1)), face.darkened(0.16))
			if stone.size.x > 36 and row % 2 == 1:
				var chip := stone.position + Vector2(14, 15 + column % 3)
				owner.draw_rect(Rect2(chip, Vector2(7, 1)), face.darkened(0.08))
