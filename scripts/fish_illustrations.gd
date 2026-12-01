extends RefCounted
## Four rows across two field plates. The original lake and marsh portraits keep their cells.
const SHEET := preload("res://assets/art/e3_lago_sereno/peixes_do_vale.png")
const EXPANSION_SHEET := preload("res://assets/art/e7_aurora_fishing/peixes_da_aurora.png")
const CELL := Vector2i(48,32)
const LANDING_SECONDS := 1.45
const PLATES := {
	"fish_lambari_cobre":Vector2i(0,0), "fish_carpa_espelho":Vector2i(1,0),
	"fish_lanterna_lunar":Vector2i(2,0), "fish_acara_vidro":Vector2i(3,0),
	"fish_bagre_barro":Vector2i(0,1), "fish_cascudo_junco":Vector2i(1,1),
	"fish_enguia_fita":Vector2i(2,1), "fish_douradinho_chuva":Vector2i(3,1),
	"fish_pirapitinga_ipe":Vector2i(0,2), "fish_traira_sereno":Vector2i(1,2),
	"fish_folha_brejo":Vector2i(2,2), "fish_piaba_ambar":Vector2i(3,2),
	"fish_bagre_calcita":Vector2i(0,3), "fish_cascudo_mica":Vector2i(1,3),
	"fish_mussum_obsidiana":Vector2i(2,3), "fish_tetra_opala":Vector2i(3,3),
}
static var _icons: Dictionary = {}

static func portrait(id: String) -> AtlasTexture:
	if not PLATES.has(id):
		return null
	if not _icons.has(id):
		var icon := AtlasTexture.new()
		var cell: Vector2i = PLATES[id]
		icon.atlas = EXPANSION_SHEET if cell.y >= 2 else SHEET
		icon.region = Rect2(Vector2i(cell.x, cell.y % 2) * CELL, CELL)
		icon.filter_clip = true
		_icons[id] = icon
	return _icons[id]

static func draw_landing(canvas: CanvasItem, fish: Texture2D, water: Vector2, hero: Vector2, age: float) -> void:
	if age < 0.0 or age >= LANDING_SECONDS:
		return
	var progress := clampf(age / 0.43, 0.0, 1.0)
	var side := -1.0 if water.x < hero.x else 1.0
	var near_hand := hero + Vector2(side * 29.0,-42.0)
	var point := water.lerp(near_hand, progress)
	point.y -= 26.0 * sin(PI * progress)
	var size := Vector2(CELL) * lerpf(0.56,0.80,progress)
	var opacity := 1.0 - smoothstep(1.10,LANDING_SECONDS,age)
	canvas.draw_texture_rect(fish,Rect2((point - size * 0.5).round(),size.round()),false,Color(1,1,1,opacity))

