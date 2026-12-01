extends "res://tests/review_main_mining_southern_follow01.gd"
## The added silhouette is presentation during authored K1. Original action
## family, admitted cell and every K2 observer remain inherited.
const BRIDGE_SOURCE := "res://docs/evidence/e1_mining_joint_scene_20261112/south_bridge01/bridge_source01.json"
const BRIDGE_SOURCE_SHA := "120c53a8ca9a894ebebc53c697dcf077489c670e6e1ab345d9647f355f54ab0a"
const BRIDGE_HOME := "res://docs/evidence/e1_mining_joint_scene_20261112/south_bridge01"
const BRIDGE_EPS := .000000001
var bridge_ready := false
var bridge_sample: Dictionary = {}
var bridge_authority: Dictionary = {}
var bridge_start := 0.0
var bridge_end := 0.0

func _ready() -> void:
	super._ready()
	bridge_ready = _load_south_bridge()
	if not bridge_ready:
		push_error("Private South intermediate source refused")

func _load_south_bridge() -> bool:
	if FileAccess.get_sha256(BRIDGE_SOURCE) != BRIDGE_SOURCE_SHA or not s8_material_source.valid:
		return false
	var source: Variant = JSON.parse_string(FileAccess.get_file_as_string(BRIDGE_SOURCE))
	if not source is Dictionary or source.schema != "lv_south_hand_drawn_bridge01" or source.normal_publication:
		return false
	var parent_source: RefCounted = s8_material_source.base
	bridge_sample = parent_source.samples[1].duplicate(true)
	bridge_authority = s8_material_source.authority.duplicate(true)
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
		s8_material_source.textures[path] = ImageTexture.create_from_image(image)
		s8_material_source.images[path] = image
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
	var source: RefCounted = s8_material_source.base
	var pose: Dictionary = S8Source.Authored.prepare(bridge_sample,s8_material_source.equipment[tier][2],at,
		source.contract,bridge_authority,47.0)
	if pose.get("valid",false):
		pose["bridge"] = true
	return pose

func _s8_pose(at: Vector2) -> Dictionary:
	var tier: int = int(active_work_intent.get("tier",-1))
	var age := tool_timeline_elapsed()
	if bridge_ready and _s8_active("hero",tool_action_facing,"pickaxe",47.0,tier) \
		and age + BRIDGE_EPS >= bridge_start and age + BRIDGE_EPS < bridge_end:
		return _s_bridge_prepare(at,tier)
	return super._s8_pose(at)

func south_bridge_probe(ore: Dictionary) -> Dictionary:
	var tier: int = int(active_work_intent.get("tier",-1))
	if not _s8_active("hero",tool_action_facing,"pickaxe",47.0,tier):
		return {}
	var age := tool_timeline_elapsed()
	var key: int = active_mining_family.key_for_elapsed(age)
	var pose := _s8_pose(hero)
	if not pose.get("valid",false):
		return {"valid":false}
	var bridge: bool = pose.get("bridge",false)
	var resolved: Array[Dictionary] = SERender.resolve_commands(pose.commands,Callable(s8_material_source,"texture"))
	var result := {"valid":resolved.size() == pose.commands.size(),"age":age,"key":key,"bridge":bridge,
		"feet":pose.feet,"body_origin":pose.body_origin,"body_size":pose.body_size,
		"primary":pose.primary_error,"secondary":pose.secondary_error,
		"clock":active_mining_family.contact_seconds(),"duration":active_mining_family.duration_seconds(),
		"pending":not pending_tool_action.is_empty(),
		"equivalent_original":pose == _south_pose(hero,key,tier)}
	if bridge:
		var geo: Dictionary = tile_resource_pose(ore)
		var head: Dictionary = s8_material_source.head(tier)
		head.rotation = bridge_sample.tool.rotation
		var target_after: bool = semantic_mining_layers(motion_snapshot()).is_empty() and geo.sort_position.y > hero.y
		var witness: Dictionary = depth_witness.evaluate(pose.commands,geo,Callable(self,"_observe_image"),
			head,_sw_surface(geo),pose.working_edge,10,target_after)
		result["early_witness"] = witness.get("witness",false)
		result["early_reason"] = witness.get("reason_code","")
		result["bridge_layers"] = pose.commands.filter(func(c):return c.kind=="body").map(func(c):return c.path)
	return result
