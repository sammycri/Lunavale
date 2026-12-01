extends RefCounted

const COMPOST := "compost"
const CROSS := "sprinkler_cross"
const RING := "sprinkler_ring"
const ITEMS := [COMPOST, CROSS, RING]
const WELL_ID := "farm_well_workbench"
const WELL_APPROACH := Vector2(1190, 649)
const CULTIVATION_BOUNDS := Rect2i(1, 1, 48, 32)
const COMPOST_BONUS := 0.10
const CARDINAL := [Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]
const DIAGONAL := [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1)]
const ART := {
	"copper_fitting": [
		"................", "...bbbbbbbbbb...", "..byrRRrRRRrb...", "..brhhhhhhhRb...", "..bRhRRRRRhRb...",
		"..bRhRRRRRhRb...", "..bRhRRRRRhRb...", "..bRhhhhhhhRb...", "..bRRRRRRRRRb...", "..bbbbbbbbbbb...",
	],
	"apple_compote": [
		"................", ".....bbbbbb.....", "....byyyyyyb....", "....bRRRRRRb....", "....bhRrRRRb....",
		"...bRhrrRRRRb...", "...bRhhhyRRRb...", "...bRhhhhlRRb...", "...bRhhhhyRRb...", "...bRRRRRRRRb...", "....bbbbbbbb....",
	],
	"wood_bench": [
		"................", "..bbbbbbbbbbbb..", "..bhhhhhhhhtbb..", "..btttttttttbb..", "..b........b.b..",
		"..bbbbbbbbbb.b..", ".bhhhhhhtttbbb..", ".btttttttttbbb..", "..bb......bb....", "..bb......bb....",
	],
	"woven_rug": [
		"................", "................", "..bbbbbbbbbbbb..", "..bihihihihihb..", ".biMMMhMhMMMib..",
		".bhMMhMhMhMMhb..", ".biMhMhMhMhMib..", ".bhMMhMhMhMMhb..", ".biMMMhMhMMMib..", "..bihihihihihb..", "..bbbbbbbbbbbb..",
	],
	"copper_lamp": [
		".......bb.......", "......byyb......", ".....byhhyb.....", "....byhhhyyb....", "....bbbbbbbb....",
		".......Rb.......", ".......Rb.......", ".......Rb.......", "......bRrb......", ".....brrrrb.....", ".....bbbbbb.....",
	],
	"apple": [
		"................", "........b.......", ".......bhbb.....", ".......bhllb....",
		"....bbbbbb......", "...bRrrRRRb.....", "..bRyyRrrRrb....", "..bRyrRrrrRb....",
		"..bRrRrrttRb....", "...bRRRttRb.....", "....bRRRbb......", ".....bbb........",
	],
	COMPOST: [
		"................", ".....bbbbbb.....", "....bhhhhhb.....", ".....bttb.......",
		"....bttttb......", "...btMMMMtb.....", "...btMllMtb.....", "..bttMllMttb....",
		"..bttMMMMttb....", "..bttttttttb....", "...bttttttb.....", "....bbbbbb......",
	],
	CROSS: [
		"................", ".......b........", "......bhb.......", "......bhb.......",
		"...bbbtbtbbb....", "..bhhhMhitthb...", "...bbbMttbbb....", "......bMb.......",
		"......bMb.......", "....bbtitbb.....", "...bittMtttb....", "...bbbbbbbbb....",
	],
	RING: [
		"................", ".....bbbbbb.....", "....bblhhMbb....", "...blhbbbbhMb...",
		"...bhbtMttbMb...", "...bMbihiiMbb...", "...bMbtttMbib...", "....bbMhMbbb....",
		".....bbMbb......", "....bbhihbb.....", "...bhiMMMttb....", "...bbbbbbbbb....",
	],
}
const INK := {"b":"262322", "h":"e5ba77", "t":"8d623e", "M":"567062", "l":"b6cc78", "i":"a4d1cf", "R":"ad4739", "r":"d96843", "y":"f4a967"}
static var _textures: Dictionary = {}

static func is_sprinkler(item: String) -> bool:
	return item == CROSS or item == RING

static func watered_offsets(item: String) -> Array:
	return CARDINAL + DIAGONAL if item == RING else CARDINAL

static func key(cell: Vector2i) -> String:
	return "%d,%d" % [cell.x, cell.y]

static func cell_from_key(value: String) -> Vector2i:
	var coordinates := value.split(",", false)
	if coordinates.size() != 2 or not coordinates[0].is_valid_int() or not coordinates[1].is_valid_int():
		return Vector2i(-1, -1)
	return Vector2i(int(coordinates[0]), int(coordinates[1]))

static func texture(item: String) -> Texture2D:
	if not ART.has(item):
		return null
	if not _textures.has(item):
		var rows: Array = ART[item]
		var icon := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
		for y in range(rows.size()):
			for x in range(rows[y].length()):
				var pixel: String = rows[y][x]
				if INK.has(pixel):
					icon.set_pixel(x, y + 2, Color(INK[pixel]))
		_textures[item] = ImageTexture.create_from_image(icon)
	return _textures[item]
