extends SceneTree
## Verifies the approved pixels and standalone Godot package resources.

const FOLDER := "res://assets/art/e7_meadow/"
const RESOURCE_SCRIPT := "res://scripts/e7_farm_raster.gd"
const APPROVED := {
	"primavera": ["9a54e1ffe383f6f8afc381848c10399edb16b41e962a8b14851feefa2ae22df4",
		"1e29ef15af57c0332750257e4f9dff7ab46ea21b4176acdc0f1553044805f93f"],
	"verao": ["1fde92b064486485cc935fe21a202bd1c5e05dce23c304897f961c152d465f01",
		"f9439ab129e5016487fb9916c31de01d5e658e1b7e73074313f8ce701fad08f3"],
	"outono": ["ef0102e747a6ffe24326246fc6e00253d25b12ca0df293175e5f479dd4976187",
		"9e162419d5335a421daaccee8fb30c4959b859da03077f0a003745f236e953e0"],
	"inverno": ["fedc523d799f7f39d3fda185d071ee8f89d355040b8861751356f70b5e68a02b",
		"b1fcc42e6b9461389a99afdf23219fa6d50517a9a9cb0a8a03411e4ff7dfd224"],
}

func _initialize() -> void:
	_verify.call_deferred()

func _verify() -> void:
	var input := OS.get_environment("LUNAVALE_E7_FARM_PACK_IN")
	var output := OS.get_environment("LUNAVALE_E7_FARM_PACK_OUT")
	if not input.is_empty():
		if ResourceLoader.exists(FOLDER + "primavera.res") or not ProjectSettings.load_resource_pack(input):
			push_error("O PCK deve ser a única fonte de arte nesta prova.")
			quit(1)
			return
	var paths: Array[String] = [RESOURCE_SCRIPT]
	var combined := 0
	for season: String in APPROVED:
		var path := FOLDER + season + ".res"
		var start := Time.get_ticks_usec()
		var data := ResourceLoader.load(path, "Resource", ResourceLoader.CACHE_MODE_IGNORE)
		var load_ms := (Time.get_ticks_usec() - start) / 1000.0
		if data == null or not data.ground is PortableCompressedTexture2D or data.corners.size() != 50 * 34:
			push_error("Recurso ou grade de terreno inválida em " + season)
			quit(1)
			return
		var ground: Image = data.ground.get_image()
		var border: Image = data.border_tiles
		if ground == null or border == null or ground.get_size() != Vector2i(1600, 1088) \
				or border.get_size() != Vector2i(128, 128) or _sha256(ground) != APPROVED[season][0] \
				or _sha256(border) != APPROVED[season][1]:
			push_error("O raster precisa conservar os pixels aprovados em " + season)
			quit(1)
			return
		var bytes := FileAccess.get_file_as_bytes(path).size()
		combined += bytes
		paths.append(path)
		print("%s · chão e borda idênticos · %d B · carga %.3f ms" % [season, bytes, load_ms])
	if not output.is_empty() and not _make_pack(output, paths):
		push_error("Não foi possível gravar o PCK de verificação.")
		quit(1)
		return
	print("PASS: oito rasters idênticos, %d B em quatro estações." % combined)
	quit()

static func _sha256(image: Image) -> String:
	image.convert(Image.FORMAT_RGBA8)
	var hash := HashingContext.new()
	hash.start(HashingContext.HASH_SHA256)
	hash.update(image.get_data())
	return hash.finish().hex_encode()

static func _make_pack(output: String, paths: Array[String]) -> bool:
	var pck := PCKPacker.new()
	if pck.pck_start(output) != OK:
		return false
	for path in paths:
		if pck.add_file(path, ProjectSettings.globalize_path(path)) != OK:
			return false
	return pck.flush() == OK
