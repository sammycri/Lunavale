extends RefCounted

const Grid := preload("res://scripts/world_grid.gd")
const DoraKitchen := preload("res://scripts/e3_dora_kitchen.gd")
const AmeliaArchive := preload("res://scripts/e3_amelia_archive.gd")
const AmeliaHome := preload("res://scripts/e3_amelia_home.gd")
const PostOffice := preload("res://scripts/e3_lunavale_post.gd")
const School := preload("res://scripts/e3_community_school.gd")
const NiloShop := preload("res://scripts/e3_nilo_shop.gd")
const GARDEN_REQUEST := "s01"
const GARDEN_PLANTED_DAY := "e3_celia_garden_planted_day"
const GARDEN_MARKER := "town_community_garden"
const GARDEN_BED := "town_community_garden_bed"
const GARDEN_APPROACH := Vector2(976, 720)
const GARDEN_BED_SIZE := Vector2i(3, 1)
const GARDEN_BED_CELLS := [Vector2i(29, 21), Vector2i(29, 23)]
const WELL_REPAIR_TITLE := "Balde de volta ao poço"
const WELL_COPPER_REQUEST := "s02"
const WELL_KIT_ACCEPTED := "e3_bento_well_kit"
const WELL_REPAIR_RECEIPT := "side:e3:bento_balde_poco"
const WELL_BUCKET := "town_well_bucket"
const WELL_BUCKET_FOOT := Vector2(870, 650)
const WELL_REPAIR_APPROACH := Vector2(848, 666)
const WELL_REPAIR_FARE := 80
const WELL_REPAIR_XP := 18

const TABLE_ID := "lunavale_community_table"
const TABLE_SOURCE := "res://assets/art/e3_lunavale/community_table.geometry.json"
const LEGACY_TABLE := Vector2(928, 538)
const TABLE_FOOT := Vector2(928, 550)
const TABLE_APPROACH := TABLE_FOOT + Vector2(0, 22)
const WELL_COURT := [Vector2(764, 581), Vector2(913, 581), Vector2(933, 628),
	Vector2(900, 681), Vector2(782, 681), Vector2(751, 636)]
const SIGNPOSTS := {
	"town_west_post": {"foot": Vector2(477, 615), "label": "Fazenda", "direction": Vector2.LEFT,
		"width": 73, "stones": [Vector2(477, 567), Vector2(146, 544)]},
	"town_north_post": {"foot": Vector2(682, 241), "label": "Pedra Clara", "direction": Vector2.UP,
		"width": 100, "subline": "Mina da Aurora", "stones": [Vector2(641, 266), Vector2(684, 152)]},
	"town_east_post": {"foot": Vector2(1124, 608), "label": "Lago Sereno", "direction": Vector2.RIGHT,
		"width": 93, "stones": [Vector2(1132, 540), Vector2(1457, 544)]},
	"town_south_post": {"foot": Vector2(809, 824), "label": "Bosque", "direction": Vector2.DOWN,
		"width": 72, "stones": [Vector2(765, 814), Vector2(798, 946)]},
}
const SEED_PLAQUE := "town_seed_plaque"
const SERVICE_SIGNS := {
	DoraKitchen.SIGN_ID: {"foot": DoraKitchen.SIGN_FOOT, "label": "Cozinha de Dora", "width": 105, "icon": "bowl"},
	AmeliaArchive.SIGN_ID: {"foot": AmeliaArchive.SIGN_FOOT, "label": "Arquivo de Amélia", "width": 114, "icon": "book"},
	AmeliaHome.SIGN_ID: {"foot": AmeliaHome.SIGN_FOOT, "label": "Casa de Amélia", "width": 99, "icon": "home"},
	PostOffice.SIGN_ID: {"foot": PostOffice.SIGN_FOOT, "label": "Correio", "width": 67, "icon": "mail"},
	School.SIGN_ID: {"foot": School.SIGN_FOOT, "label": "Escola Comunitária", "width": 116, "icon": "bell"},
	SEED_PLAQUE: {"foot": NiloShop.SILL + Vector2(57, -9), "label": "Sementes",
		"width": 74, "subline": "de Nilo", "icon": "seed", "mounted": true},
}

static func waymark(id: String) -> Dictionary:
	return SIGNPOSTS.get(id, SERVICE_SIGNS.get(id, {}))

static func draw_meal_servings(canvas: CanvasItem, bowl: Texture2D, served: int, opacity: float) -> void:
	if bowl == null:
		return
	for index in served:
		var origin := TABLE_FOOT + Vector2(-25 + index * 17, -37)
		canvas.draw_texture_rect(bowl, Rect2(origin, Vector2(16, 16)), false, Color(1, 1, 1, opacity))

static func draw_paving(canvas: Node2D) -> void:
	var rim := PackedVector2Array([Vector2(775, 591), Vector2(897, 591), Vector2(915, 609),
		Vector2(915, 649), Vector2(897, 667), Vector2(775, 667), Vector2(757, 649),
		Vector2(757, 609), Vector2(775, 591)])
	canvas.draw_polyline(rim, Color("837e6a"), 4.0)
	canvas.draw_polyline(rim, Color("c0ae88"), 2.0)
	for at: Vector2 in [Vector2(775, 608), Vector2(897, 608), Vector2(775, 650), Vector2(897, 650)]:
		canvas.draw_colored_polygon(PackedVector2Array([
			at - Vector2(7, 0), at - Vector2(0, 4), at + Vector2(7, 0), at + Vector2(0, 4),
		]), Color("827456"))
		canvas.draw_line(at - Vector2(4, 0), at + Vector2(4, 0), Color("c1ac81"))


static func garden_stage(day: int, planted_day: int, completed: bool) -> String:
	if not completed:
		return ""
	if planted_day <= 0:
		return "mature" # A garden donated before the planting date was tracked.
	return ["sprout", "growing", "mature"][clampi(day - planted_day, 0, 2)]

static func draw_garden_bed(canvas: CanvasItem, bounds: Rect2, stage: String) -> void:
	# Low timber bed. Fixed board edges align with the occupied tiles.
	canvas.draw_rect(bounds, Color("463a2b"))
	var top := bounds.grow_individual(-2, -2, -2, -5)
	canvas.draw_rect(top, Color("9f794e"))
	var soil := top.grow(-4)
	canvas.draw_rect(soil, Color("67513a"))
	canvas.draw_rect(Rect2(soil.position + Vector2(2, 2), soil.size - Vector2(4, 4)), Color("866548"))
	canvas.draw_rect(Rect2(bounds.position + Vector2(4, 2), Vector2(bounds.size.x - 8, 2)), Color("c59b68"))
	canvas.draw_rect(Rect2(bounds.position + Vector2(4, bounds.size.y - 5), Vector2(bounds.size.x - 8, 2)), Color("987045"))
	var crop := {} if stage.is_empty() else FarmVisuals.stage("turnip", stage)
	for index: int in range(GARDEN_BED_SIZE.x):
		var root := bounds.position + Vector2(index + 0.5, 0.5) * Grid.SIZE
		canvas.draw_rect(Rect2(root + Vector2(-10, 6), Vector2(22, 2)), Color("73543c"))
		canvas.draw_rect(Rect2(root + Vector2(6, -5), Vector2(4, 2)), Color("a0805b"))
		if not crop.is_empty():
			canvas.draw_texture_rect(crop.texture, Rect2((root - crop.pivot).round(), crop.size), false)


static func draw_well_bucket(canvas: CanvasItem, at: Vector2, repaired: bool) -> void:
	var rim := at - Vector2(0, 12)
	canvas.draw_rect(Rect2(rim - Vector2(8, 2), Vector2(16, 4)), Color("403b30"))
	canvas.draw_rect(Rect2(rim - Vector2(6, -1), Vector2(12, 11)), Color("4b4132"))
	canvas.draw_rect(Rect2(rim - Vector2(4, -2), Vector2(8, 8)), Color("836745"))
	canvas.draw_rect(Rect2(rim - Vector2(5, -7), Vector2(10, 2)), Color("554e48"))
	canvas.draw_line(rim + Vector2(-1, 3), rim + Vector2(-1, 9), Color("a18456"), 1.0)
	var top := rim - Vector2(0, 7)
	var metal := Color("c48b57") if repaired else Color("756e5a")
	canvas.draw_line(rim + Vector2(-6, -1), top + Vector2(-5, 0), metal, 2.0)
	canvas.draw_line(top + Vector2(-5, 0), top + Vector2(-2, -2), metal, 2.0)
	canvas.draw_line(top + Vector2(2, -2), top + Vector2(5, 0), metal, 2.0)
	canvas.draw_line(top + Vector2(5, 0), rim + Vector2(6, -1), metal, 2.0)
	if repaired:
		canvas.draw_rect(Rect2(top - Vector2(3, 3), Vector2(6, 3)), Color("d7a879"))
	else:
		canvas.draw_line(top + Vector2(-2, -2), top + Vector2(-1, 1), metal, 1.0)
