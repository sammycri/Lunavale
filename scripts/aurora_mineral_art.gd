extends RefCounted

# These canvases use the approved single-cell anchors and do not take part in
# target admission. WorkIntent and the mining animation still see that surface.
const APPEARANCES := {
	"copper_1x1_small02_take01": "res://assets/art/e4_aurora/aurora_ore_copper.png",
	"iron_1x1_small02_take01": "res://assets/art/e4_aurora/aurora_ore_iron.png",
	"crystal_1x1_small02_take02": "res://assets/art/e4_aurora/aurora_ore_crystal.png",
}
var _loaded: Dictionary = {}

func appearance(surface: Dictionary) -> Dictionary:
	var path: String = APPEARANCES.get(surface.get("variant_id", ""), "")
	if path.is_empty() or not surface.valid:
		return {}
	if not _loaded.has(path):
		_loaded[path] = _load_appearance(path, surface.native_canvas)
	var appearance: Dictionary = _loaded[path]
	if appearance.is_empty():
		return {}
	var draw_geometry := surface.duplicate()
	draw_geometry.source = path
	draw_geometry.alpha_bounds_native = appearance.bounds
	return {"geometry": draw_geometry, "texture": appearance.texture}

func _load_appearance(path: String, expected_size: Vector2i) -> Dictionary:
	var texture := load(path) as Texture2D
	if texture == null or Vector2i(texture.get_size()) != expected_size:
		push_warning("O minério da Aurora não corresponde à tela nativa: " + path)
		return {}
	var pixels := texture.get_image()
	if pixels == null or pixels.is_empty():
		return {}
	if pixels.is_compressed() and pixels.decompress() != OK:
		return {}
	var bounds := pixels.get_used_rect()
	if not bounds.has_area():
		return {}
	return {"texture": texture, "bounds": bounds}
