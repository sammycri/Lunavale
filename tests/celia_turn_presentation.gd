extends RefCounted
## Maps the shared leg renderer to the temporary catalog used by the historical turn assay.

const Source := "res://docs/evidence/e3_bl025_celia_diagonal01/apoio_curvas01/"
const Footing := preload("res://scripts/resident_footing.gd")
const TEXTURE_KEY := "celia_diagnostic_turn_pose"

var _footing := Footing.new()
var _frames: Array = []
var _replaced_index := -1
var _original_frame: Dictionary = {}

func configure() -> bool:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(Source + "registro.json"))
	return parsed is Dictionary and _footing.configure(parsed, Image.load_from_file(Source + str(parsed.path)))

func restore_frame() -> void:
	if _replaced_index >= 0:
		_frames[_replaced_index] = _original_frame
		_replaced_index = -1
		_frames = []
		_original_frame = {}

func release(scene: Node) -> void:
	restore_frame()
	scene.art.textures.erase(TEXTURE_KEY)
	_footing.reset()

func pose(scene: Node, heading: String, sample: Dictionary, phase: float, natural: Vector2) -> Dictionary:
	var index: int = sample.frame
	var result := _footing.solve(heading, index, phase, natural)
	var shift: Vector2i = result.shift
	result["visible_pixels"] = 0
	if shift == Vector2i.ZERO:
		return result
	var visual := _footing.compose(heading, index, shift)
	scene.art.textures[TEXTURE_KEY] = visual.texture
	_frames = ActorMotionCatalog.visual("celia").states.walk[heading].frames
	_replaced_index = index
	_original_frame = _frames[index]
	_frames[index] = {"path": TEXTURE_KEY, "rect": [0, 0, Footing.SIZE.x, Footing.SIZE.y],
		"pivot": [32 + Footing.MARGIN.x, 60 + Footing.MARGIN.y]}
	result["visible_pixels"] = visual.visible_pixels
	return result
