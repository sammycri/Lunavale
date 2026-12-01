extends RefCounted
## Load the exact private bridge while the normal game keeps only rod/net active.

const Sword = preload("res://scripts/sword_action_family02.gd")
const MAIN := "res://docs/evidence/e1_sword_rod_net_bridge_20261112/main_rod_net_sword_candidate01.gd.txt"
const MAIN_SHA := "8df40020ad84f3e1ec0096ee4f2f2228384425eb0c30bb8039fca9817415ec47"
const LIVE_SHA := "514a4e2232c2d0bc92e024335f5ca946041a9351a65412033be43b7255e1befa"
const PROFILE := "res://assets/art/rigid_actions_v1/sword/profile_candidate01.json"
const PROFILE_SHA := "d3ab419528c5f285514f7b5196f73b4fe597760b5478c0a2eb5fd432a4b75588"

static func new_main() -> Node:
	if (FileAccess.get_sha256(MAIN) != MAIN_SHA or FileAccess.get_sha256("res://scripts/main.gd") != LIVE_SHA
		or FileAccess.get_sha256(PROFILE) != PROFILE_SHA or FileAccess.file_exists(Sword.PUBLICATION)):
		return null
	var script := GDScript.new()
	script.source_code = FileAccess.get_file_as_string(MAIN)
	if script.reload() != OK or not script.can_instantiate():
		return null
	return script.new()

static func select_sword(main: Node) -> bool:
	if (main._sword_selected or main._sword_family != null or not main._rod_selected or main._rod_presentation == null
		or not main._net_selected or main._net_motion == null):
		return false
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(PROFILE))
	var family: RefCounted = Sword.new()
	if not raw is Dictionary or not family.configure(raw, Callable(main.art, "motion_texture")):
		return false
	main._sword_selected = true
	main._sword_family = family
	return true

