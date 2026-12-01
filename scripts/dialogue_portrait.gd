extends TextureRect
## Plays the gesture once, then holds the last portrait for the rest of the line.

const Residents := preload("res://scripts/npc_visual_catalog.gd")
static var _resident_busts: Dictionary = {}

var frame_index := 0
var _frames: Array[Dictionary] = []
var _elapsed := 0.0

static func resident_bust(id: String, fallback: Texture2D) -> Texture2D:
	if _resident_busts.has(id):
		return _resident_busts[id]
	var original := Residents.visual(id)
	if original.is_empty():
		return fallback
	var atlas := load(str(original.path)) as Texture2D
	if atlas == null:
		return fallback
	var bounds := Residents.frame_rect(id, Residents.idle_index(id))
	if not bounds.has_area():
		return fallback
	# Use the resident's own reviewed front view at source resolution. The
	# shoulders and signature clothing keep the bust tied to the world sprite.
	bounds.size.y = roundi(bounds.size.y * 0.57)
	var pixels := atlas.get_image()
	if pixels == null or pixels.is_empty() or (pixels.is_compressed() and pixels.decompress() != OK):
		return fallback
	var crop := ImageTexture.create_from_image(pixels.get_region(bounds))
	_resident_busts[id] = crop
	return crop

static func load_atlas(manifest: String, sheet: String) -> Dictionary:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(manifest))
	var atlas := load(sheet) as Texture2D
	if not data is Dictionary or not data.has("clips") or atlas == null:
		push_error("Os retratos da conversa não puderam ser carregados de " + manifest)
		return {}
	var result := {}
	for cue: String in data.clips:
		var frames: Array[Dictionary] = []
		for source: Dictionary in data.clips[cue]:
			var bounds: Array = source.rect
			var frame := AtlasTexture.new()
			frame.atlas = atlas
			frame.region = Rect2(bounds[0], bounds[1], bounds[2], bounds[3])
			frame.filter_clip = true
			frames.append({"texture": frame, "seconds": float(source.seconds)})
		result[cue] = frames
	return result

func play(frames: Array[Dictionary]) -> void:
	_frames = frames
	frame_index = 0
	_elapsed = 0.0
	texture = frames[0].texture
	set_process(frames.size() > 1)

func _process(delta: float) -> void:
	_elapsed += delta
	while frame_index + 1 < _frames.size() and _elapsed >= float(_frames[frame_index].seconds):
		_elapsed -= float(_frames[frame_index].seconds)
		frame_index += 1
		texture = _frames[frame_index].texture
	if frame_index + 1 == _frames.size():
		set_process(false)
