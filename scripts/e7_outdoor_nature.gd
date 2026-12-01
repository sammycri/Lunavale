extends RefCounted
## Small ground accents authored around the geography of each exterior.

const REGIONS := {
	"farm": {"plant": "meadow", "palette": ["485534", "718046", "9ca860", "e6c279"],
		"sites": [Vector2(555, 321), Vector2(401, 640), Vector2(177, 742), Vector2(1165, 238), Vector2(1276, 724), Vector2(1010, 925)]},
	"town": {"plant": "meadow", "palette": ["485c40", "6a8250", "9ba865", "e5b187"],
		"sites": [Vector2(300, 276), Vector2(515, 222), Vector2(1270, 246), Vector2(410, 811), Vector2(1010, 820), Vector2(1270, 741)]},
	"forest": {"plant": "fern", "palette": ["344c39", "4c7148", "72a062", "bc9682"],
		"sites": [Vector2(334, 335), Vector2(487, 367), Vector2(976, 363), Vector2(1260, 359), Vector2(366, 810), Vector2(658, 787), Vector2(1224, 835)]},
	"lake": {"plant": "sedge", "palette": ["425c47", "668058", "a0a562", "d7bc83"],
		"sites": [Vector2(574, 681), Vector2(828, 752), Vector2(1053, 743), Vector2(1115, 844), Vector2(1068, 963), Vector2(1333, 515)]},
	"marsh": {"plant": "sedge", "palette": ["384f41", "587552", "8a985b", "b18a64"],
		"sites": [Vector2(294, 625), Vector2(483, 683), Vector2(1004, 605), Vector2(1076, 768), Vector2(1100, 864), Vector2(968, 930)]},
	"stone": {"plant": "lichen", "palette": ["565c4c", "788164", "a2a58a", "cab58d"],
		"sites": [Vector2(236, 346), Vector2(443, 576), Vector2(617, 880), Vector2(1070, 677), Vector2(1186, 781), Vector2(1436, 620)]},
	"grove": {"plant": "fern", "palette": ["455e3d", "64864d", "a1a86b", "d4a1b0"],
		"sites": [Vector2(264, 440), Vector2(394, 375), Vector2(561, 471), Vector2(917, 349), Vector2(1289, 475), Vector2(622, 866), Vector2(1124, 831)]},
}

const MOTIFS := {
	"meadow": [
		["........+....", "....+...*....", "....*..*.....", ".+..**.*..+..", "..**+*+*.*...", "...**++***...", "..++*****++..", "...-*****-..."],
		[".........+...", ".+...+...*...", "..*..*..*....", "..*.+*..*....", "...**+***..+..", ".++******+*...", "..---****--..."],
		["......+......", "..+...*...+..", "...*..*..*...", "...*.+*.*....", ".+..*++**..+.", "..**++****...", "...-***-....."],
	],
	"fern": [
		[".......++......", "..++...+*......", "...*+.+*..++...", "....*++*.++....", "..++.*++**.....", "...***++*.++...", "....**+****....", "......****.....", ".....--*---...."],
		[".....++........", ".....*+...++...", "..++.**..+*....", "...++**.+*.....", "....*++**..++..", "..+**+**.++*...", "...********....", ".....-***-....."],
		["........++.....", "....++..*+.....", ".....*+.**..+..", "..++.***++.*...", "...**+***+**...", "....**+****....", "......***......", ".....--*--....."],
	],
	"sedge": [
		[".........o.....", ".........o.....", "...+.....*.....", "...++....*..+..", "....**...*.*...", ".....*..**.*...", "....**..****...", ".....******....", "....--***---..."],
		[".....o.........", "....oo..o......", ".....*..o......", ".+...*..*...+..", "..*.**..*..*...", "...***..**.*...", "....**.*****...", ".....******....", ".....-***--...."],
		[".......o.......", ".......o....+..", "....+..*....*..", "....*..*..+*...", "..+..*.*..**...", "...*.*.****....", "....******.....", "....--***-....."],
	],
	"lichen": [
		["....++.........", "...+*++..++....", "..****++**++...", "..-****+****-..", "....--*****-..."],
		["........++.....", "...+...+**+....", "..+*++**++**...", ".**++*******-..", "..--***-......."],
		[".......+.......", ".....+**+..++..", "..++**+***+*...", ".-**++*****--..", "...---***......"],
	],
}
const CARPET_SIZE := Vector2i(60, 36)
static var _textures := {}

static func layout(world: Node) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var profile: Dictionary = REGIONS.get(world.region, {})
	if profile.is_empty():
		return result
	var random := RandomNumberGenerator.new()
	random.seed = int(str(world.region).hash())
	var palette := PackedColorArray()
	for color: String in profile.palette:
		palette.append(Color(color))
	for site: Vector2 in profile.sites:
		if [Vector2.ZERO, Vector2(-28, 0), Vector2(28, 0), Vector2(0, -17), Vector2(0, 17)].all(
				func(offset: Vector2) -> bool: return _fits(world, site + offset, 16.0)):
			var carpet := _carpet(str(world.region), palette)
			result.append({"at": site, "texture": carpet, "carpet": true})
		for index in 12:
			var yaw := float(index) * 2.4
			var extent := 12.0 + sqrt(float(index)) * 17.0
			var point := (site + Vector2(cos(yaw), sin(yaw) * 0.63) * extent).round()
			if not _fits(world, point, 12.0):
				continue
			var variation := random.randi_range(0, 2)
			var texture := _motif(str(world.region), str(profile.plant), variation, palette)
			var shade := palette[0]
			shade.a = 0.16
			result.append({"at": point, "texture": texture, "shadow": shade, "flip": index % 2 == 0})
	return result

static func draw(canvas: CanvasItem, layout_data: Array[Dictionary]) -> void:
	for patch: Dictionary in layout_data:
		var p: Vector2 = patch.at
		var texture: Texture2D = patch.texture
		var size := texture.get_size()
		if patch.get("carpet", false):
			canvas.draw_texture(texture, (p - size * 0.5).round())
			continue
		canvas.draw_rect(Rect2(p - Vector2(5, 0), Vector2(10, 2)), patch.shadow)
		var position := (p - Vector2(size.x * 0.5, size.y - 1)).round()
		if patch.flip:
			canvas.draw_set_transform(position + Vector2(size.x, 0), 0.0, Vector2(-1, 1))
			canvas.draw_texture(texture, Vector2.ZERO)
			canvas.draw_set_transform(Vector2.ZERO)
		else:
			canvas.draw_texture(texture, position)

static func _motif(region: String, plant: String, variation: int, palette: PackedColorArray) -> Texture2D:
	var key := "%s:%d" % [region, variation]
	if _textures.has(key):
		return _textures[key]
	var motif: Array = MOTIFS[plant][variation]
	var width := 0
	for row: String in motif:
		width = maxi(width, row.length())
	var bitmap := Image.create_empty(width, motif.size(), false, Image.FORMAT_RGBA8)
	for y in motif.size():
		var row: String = motif[y]
		for x in row.length():
			var shade := "-*+o".find(row[x])
			if shade >= 0:
				bitmap.set_pixel(x, y, palette[shade])
	var texture := ImageTexture.create_from_image(bitmap)
	_textures[key] = texture
	return texture

static func _fits(world: Node, point: Vector2, margin: float) -> bool:
	return world.distance_to_path(point) >= margin and not world.water_at(point) and world.walkable(point)

static func _carpet(region: String, palette: PackedColorArray) -> Texture2D:
	var key := region + ":carpet"
	if _textures.has(key):
		return _textures[key]
	var bitmap := Image.create_empty(CARPET_SIZE.x, CARPET_SIZE.y, false, Image.FORMAT_RGBA8)
	var center := Vector2(CARPET_SIZE) * 0.5
	for y in range(0, CARPET_SIZE.y, 2):
		for x in range(0, CARPET_SIZE.x, 2):
			var v := (Vector2(x, y) - center) / center
			var outline := 0.90 + sin(y * 0.68 + x * 0.29) * 0.13
			var edge := clampf((outline - v.length()) * 3.0, 0.0, 1.0)
			if edge <= 0.0:
				continue
			var channel := posmod(x * 37 ^ y * 21, 33)
			var color := Color(palette[2] if channel < 7 else palette[0], edge * (0.26 if channel < 7 else 0.18))
			bitmap.fill_rect(Rect2i(x, y, 2, 2), color)
	var texture := ImageTexture.create_from_image(bitmap)
	_textures[key] = texture
	return texture
