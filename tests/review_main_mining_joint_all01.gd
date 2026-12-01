extends "res://tests/review_main_mining_joint_all_nw_recovery01.gd"

const SouthBridgeLayer = preload("res://tests/mining_south_bridge_layer01.gd")
var south_bridge: RefCounted

func _ready() -> void:
	super._ready()
	south_bridge = SouthBridgeLayer.new(s8_material_source)

func south_bridge_is_live() -> bool:
	return south_bridge != null and south_bridge.ready \
		and _s8_active("hero", tool_action_facing, "pickaxe", 47.0, action_equipment_tier) \
		and tool_timeline_elapsed() >= .164 and tool_timeline_elapsed() < .190

func _s8_pose(at: Vector2) -> Dictionary:
	if south_bridge_is_live():
		var pose: Dictionary = south_bridge.pose_for_elapsed(at, action_equipment_tier, tool_timeline_elapsed())
		if not pose.is_empty():
			return pose
	return super._s8_pose(at)
