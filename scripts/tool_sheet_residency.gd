extends RefCounted
## Called only after the whole published family has passed its usual validation.
## Cardinal actions keep the original, strongly held Texture2D. A historical
## diagonal may be opened in a review, in which case its original imported
## sheet is recovered once. Coordinates, draw commands and samplers never change.

const CARDINAL := ["right", "left", "up", "down"]
const DIAGONAL := ["up_left", "up_right", "down_left", "down_right"]

class Archived extends Texture2D:
	var source: String
	var sha: String
	var size_native: Vector2
	var original: Texture2D

	func _get_width() -> int:
		return int(size_native.x)

	func _get_height() -> int:
		return int(size_native.y)

	func _has_alpha() -> bool:
		return true

	func _get_rid() -> RID:
		var resolved := restore()
		return resolved.get_rid() if resolved else RID()

	func restore() -> Texture2D:
		if original:
			return original
		if not ResourceLoader.exists(source, "Texture2D"):
			return null
		if not OS.has_feature("template"):
			if not FileAccess.file_exists(source) or FileAccess.get_sha256(source) != sha:
				return null
		var image := ResourceLoader.load(source, "Texture2D") as Texture2D
		if not image or image.get_size() != size_native:
			return null
		original = image
		return original

static func fetch(bank: Dictionary, path: String) -> Texture2D:
	var value: Texture2D = bank.get(path)
	if value is Archived:
		var image: Texture2D = value.restore()
		if image:
			bank[path] = image
		return image
	return value

static func add_layers(sources: Dictionary, layers: Array) -> void:
	for layer: Dictionary in layers:
		sources[layer.path] = true

static func archive(bank: Dictionary, views: Dictionary, signatures: Dictionary, cache: Dictionary) -> int:
	var hot: Dictionary = {}
	var cold: Dictionary = {}
	for view: String in CARDINAL:
		if not views.has(view):
			return 0
		hot.merge(views[view])
	for view: String in DIAGONAL:
		cold.merge(views.get(view, {}))
	var bytes := 0
	for path: String in cold:
		if hot.has(path) or not signatures.has(path):
			continue
		# Locomotion and shared world art remain available in all eight views.
		if not path.begins_with("res://assets/art/action_v6/") and not path.begins_with("res://assets/art/rod_actions_v1/"):
			continue
		var image: Texture2D = bank.get(path)
		if not image or image.resource_path != path:
			continue
		var archived := Archived.new()
		archived.source = path
		archived.size_native = image.get_size()
		archived.sha = signatures[path]
		bank[path] = archived
		if cache.get(path) == image:
			cache.erase(path)
		bytes += image.get_width() * image.get_height() * 4
	return bytes
