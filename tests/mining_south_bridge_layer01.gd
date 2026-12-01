extends RefCounted
## Private South intermediate source shelf. The host owns action capture and K2.
const BridgeSource = preload("res://scripts/review/mining_s_cycle_source01.gd")
const BRIDGE_SOURCE := "res://docs/evidence/e1_mining_joint_scene_20261112/south_bridge01/bridge_source01.json"
const BRIDGE_SOURCE_SHA := "120c53a8ca9a894ebebc53c697dcf077489c670e6e1ab345d9647f355f54ab0a"
const BRIDGE_HOME := "res://docs/evidence/e1_mining_joint_scene_20261112/south_bridge01"
const BRIDGE_EPS := .000000001
var ready := false
var materials: RefCounted
var bridge_sample: Dictionary = {}
var bridge_authority: Dictionary = {}
var bridge_start := 0.0
var bridge_end := 0.0

func _init(source: RefCounted) -> void:
	materials = source
	ready = materials != null and _load_south_bridge()

func _load_south_bridge() -> bool:
	if FileAccess.get_sha256(BRIDGE_SOURCE) != BRIDGE_SOURCE_SHA or not materials.valid:
		return false
	var source: Variant = JSON.parse_string(FileAccess.get_file_as_string(BRIDGE_SOURCE))
	if not source is Dictionary or source.schema != "lv_south_hand_drawn_bridge01" or source.normal_publication:
		return false
	var parent_source: RefCounted = materials.base
	bridge_sample = parent_source.samples[1].duplicate(true)
	bridge_authority = materials.authority.duplicate(true)
	var layers: Array[Dictionary] = []
	for item: Array in [["bridge_body01.png",0],["bridge_hands01.png",20]]:
		var path: String = BRIDGE_HOME + "/" + item[0]
		var hash: String = source.layer_sha256[item[0]]
		if FileAccess.get_sha256(path) != hash:
			return false
		var image := Image.new()
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path)) != OK or image.get_size() != Vector2i(64,96):
			return false
		var rect := Rect2(0,0,64,96)
		layers.append({"path":path,"depth":int(item[1]),"rect":rect})
		bridge_authority[path] = {"sha256":hash,"size":[64,96]}
		materials.textures[path] = ImageTexture.create_from_image(image)
		materials.images[path] = image
	bridge_sample.layers = layers
	var primary := Vector2(source.primary[0],source.primary[1])
	var secondary := Vector2(source.secondary[0],source.secondary[1])
	bridge_sample.sockets = {"primary_hand":primary,"secondary_hand":secondary,"secondary_active":true}
	bridge_sample.tool = {"origin":primary,"rotation":float(source.rotation),"depth":10,"visible":true}
	bridge_start = float(source.start_seconds)
	bridge_end = float(source.end_seconds)
	if bridge_start <= .150 or bridge_start > (5.0 / 30.0) or bridge_end != .190:
		return false
	for tier: int in range(4):
		var trial := _s_bridge_prepare(Vector2(120.25,230.375),tier)
		if not trial.get("valid",false):
			return false
	return true

func _s_bridge_prepare(at: Vector2,tier: int) -> Dictionary:
	var source: RefCounted = materials.base
	var pose: Dictionary = BridgeSource.Authored.prepare(bridge_sample,materials.equipment[tier][2],at,
		source.contract,bridge_authority,47.0)
	if pose.get("valid",false):
		pose["bridge"] = true
	return pose

func pose_for_elapsed(at: Vector2, tier: int, age: float) -> Dictionary:
	if not ready or tier < 0 or tier >= 4 or not is_finite(age):
		return {}
	if age + BRIDGE_EPS < bridge_start or age + BRIDGE_EPS >= bridge_end:
		return {}
	return _s_bridge_prepare(at,tier)
