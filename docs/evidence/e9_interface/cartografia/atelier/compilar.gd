extends SceneTree
## Compiles the paint and the survey records into native drawing sheets.
## No gameplay state or personal files enter a drawing.
const PAINT := "res://docs/evidence/e9_interface/cartografia/atelier/"
const FACES := "res://assets/art/landscape/settlement/"
const ORDER := [
	["compass", "you", "flag", "locked"],
	["up", "down", "pool", "gate"],
	["door", "festival", "walk", "chart"]
]
# Each landmark miniature keeps the actual facade's aspect ratio.
# [identity, centre x, ground contact y, height] within an 88 x 64px stamp.
const VILLAGES := {
	"farm": [["house", 36, 60, 58], ["timberwell", 67, 61, 21]],
	"town": [["post", 22, 42, 34], ["forge", 55, 53, 48], ["well", 20, 60, 21]],
	"stone": [["station", 27, 52, 43], ["hoist", 58, 58, 38]],
	"mine": [["aurora", 44, 56, 46]],
	"grove": [["glass", 30, 47, 42], ["apiary", 58, 56, 34]],
	"forest": [["atlas", 40, 58, 48]],
	"lake": [["shipyard", 39, 57, 45]],
	"marsh": [["tides", 23, 50, 35], ["warden", 55, 57, 43]],
}
var dst: String
var aux: String
var records: String
var issues: Array
var checks: Dictionary
var parts: Dictionary
const DIM := Vector2i(544, 370)


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	dst = OS.get_environment("LUNAVALE_CARTA_DEST")
	aux = OS.get_environment("LUNAVALE_CARTA_PREVIEW")
	records = OS.get_environment("LUNAVALE_CARTA_SURVEY")
	if dst.is_empty() or aux.is_empty() or records.is_empty():
		push_error("Defina as pastas de destino, prova e levantamento.")
		quit(2)
		return
	for dir in [dst, aux]:
		if DirAccess.make_dir_recursive_absolute(dir) != OK:
			push_error("Não foi possível criar " + dir)
			quit(2)
			return
	var chars := read(PAINT + "marcas.png")
	for y: int in 3:
		for x: int in 4:
			var dim := Vector2i(chars.get_width() / 4, chars.get_height() / 3)
			var piece := chars.get_region(Rect2i(Vector2i(x, y) * dim, dim))
			for row in piece.get_height():
				for col in piece.get_width():
					if piece.get_pixel(col, row).a < .20:
						piece.set_pixel(col, row, Color.TRANSPARENT)
			var shape := piece.get_region(piece.get_used_rect())
			for size: int in [12, 16, 20, 24, 30, 36]:
				parts[str(ORDER[y][x]) + str(size)] = fit(shape, Vector2i(size, size))
	for id: String in VILLAGES:
		var place := Image.create_empty(352, 256, false, Image.FORMAT_RGBA8)
		for mark: Array in VILLAGES[id]:
			var source := read(FACES + str(mark[0]) + ".png")
			var center := int(mark[1])
			var tile := fit(source, Vector2i(2 * mini(center, 88 - center), int(mark[3])) * 4)
			place.blend_rect(
				tile,
				Rect2i(Vector2i.ZERO, tile.get_size()),
				Vector2i(center * 4 - tile.get_width() / 2, int(mark[2]) * 4 - tile.get_height())
			)
		place = place.get_region(place.get_used_rect())
		for size: int in [22, 29, 39, 49, 59]:
			var stamp := fit(place, Vector2i(int(size * 1.6), size))
			carve(stamp)
			parts[id + str(size)] = stamp
	atlas()
	for name: String in ["territorio", "geologia"]:
		var paint := read(PAINT + name + ".png")
		save(name, fit(paint, Vector2i(648, 364)), {})
	for name: String in VILLAGES:
		if name == "mine":
			continue
		var place := read(records.path_join(name + ".png"))
		if place.is_empty():
			continue
		var bounds := place.get_size()
		var step := 16
		var bits := FileAccess.get_file_as_bytes(records.path_join(name + ".walk"))
		var dims := Vector2i(ceili(float(bounds.x) / step), ceili(float(bounds.y) / step))
		if bits.size() != dims.x * dims.y:
			issues.append("Células inválidas " + name)
			continue
		var record := fit(place, DIM)
		lithograph(record)
		save(
			"arredores_" + name, record, {"bounds": bounds, "grid_size": dims, "step": step, "terrain": bits}
		)
	var stream := FileAccess.open(aux.path_join("indice.json"), FileAccess.WRITE)
	stream.store_string(JSON.stringify(checks, "  "))
	stream.close()
	for error in issues:
		push_error(error)
	print(checks.size(), " cadernos, ", issues.size(), " falhas.")
	quit(0 if issues.is_empty() else 1)


func read(path: String) -> Image:
	var file := Image.load_from_file(ProjectSettings.globalize_path(path))
	if not file or file.is_empty():
		issues.append("Sem imagem " + path)
		return Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)
	file.convert(Image.FORMAT_RGBA8)
	return file


func fit(raw: Image, target: Vector2i) -> Image:
	var size := Vector2(raw.get_size())
	var ratio := minf(target.x / size.x, target.y / size.y)
	var scaled := raw.duplicate() as Image
	scaled.fix_alpha_edges()
	scaled.resize(maxi(1, roundi(size.x * ratio)), maxi(1, roundi(size.y * ratio)), Image.INTERPOLATE_LANCZOS)
	return scaled


func carve(stamp: Image) -> void:
	var base := stamp.duplicate() as Image
	base.fix_alpha_edges()
	var offsets := [Vector2i.LEFT, Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN]
	for y: int in range(1, stamp.get_height() - 1):
		for x: int in range(1, stamp.get_width() - 1):
			var cell := Vector2i(x, y)
			var c := base.get_pixelv(cell)
			if c.a < .50:
				continue
			var neighbour := Color(0, 0, 0, 0)
			for d: Vector2i in offsets:
				neighbour += base.get_pixelv(cell + d)
			var ink := c + (c - neighbour * .25) * .54
			ink.a = c.a
			stamp.set_pixelv(cell, ink.clamp())


func atlas() -> void:
	const WIDTH := 512
	var pos := Vector2i.ONE
	var height := 0
	var regions: Dictionary = {}
	var list := parts.keys()
	list.sort_custom(
		func(a: String, b: String):
			var aa: Image = parts[a]
			var bb: Image = parts[b]
			return aa.get_height() > bb.get_height() if aa.get_height() != bb.get_height() else a < b
	)
	for id: String in list:
		var dim: Vector2i = parts[id].get_size()
		if pos.x + dim.x + 1 >= WIDTH:
			pos = Vector2i(1, pos.y + height + 1)
			height = 0
		regions[id] = Rect2i(pos, dim)
		height = maxi(height, dim.y)
		pos.x += dim.x + 1
	var plate := Image.create_empty(WIDTH, pos.y + height + 1, false, Image.FORMAT_RGBA8)
	for id: String in list:
		var r: Rect2i = regions[id]
		plate.blit_rect(parts[id], Rect2i(Vector2i.ZERO, r.size), r.position)
	save("marcos", plate, {"parts": regions})


func lithograph(img: Image) -> void:
	# A muted transfer of the surveyed place. Dynamic markers sit above
	# the lithograph and keep more saturated copper/enamel colours.
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			var l := c.r * .299 + c.g * .587 + c.b * .114
			var wash := Color(.19 + .81 * l, .23 + .68 * l, .23 + .51 * l)
			img.set_pixel(x, y, c.lerp(wash, .38))


func save(name: String, img: Image, props: Dictionary) -> void:
	var res := PortableCompressedTexture2D.new()
	res.set_keep_compressed_buffer(true)
	res.create_from_image(img, PortableCompressedTexture2D.COMPRESSION_MODE_LOSSLESS)
	for key: String in props:
		res.set_meta(key, props[key])
	var path := dst.path_join(name + ".res")
	if ResourceSaver.save(res, path) != OK:
		issues.append("Falha ao guardar " + name)
		return
	var copy: Texture2D = ResourceLoader.load(path, "Texture2D", ResourceLoader.CACHE_MODE_IGNORE)
	if not copy or copy.get_image().get_data() != img.get_data():
		issues.append("Conteúdo divergente em " + name)
		return
	for key: String in props:
		if not copy.has_meta(key) or copy.get_meta(key) != props[key]:
			issues.append("Metadado inválido " + key)
	img.save_png(aux.path_join(name + ".png"))
	checks[name] = {
		"width": img.get_width(),
		"height": img.get_height(),
		"sha256": FileAccess.get_sha256(path),
		"pieces": props.get("parts", {}).size(),
		"cells": props.get("terrain", PackedByteArray()).size()
	}
