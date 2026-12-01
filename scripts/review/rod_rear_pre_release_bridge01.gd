extends "res://scripts/review/rod_pre_release_bridge01.gd"
## Same pose and clock contract with the supporting arm behind the torso.

func _load_pose(row: Variant, hashes: Dictionary) -> bool:
	if direction not in ["up", "up_right", "up_left"] or not row is Dictionary or not row.get("layers") is Array or row.layers.size() != 4:
		return _fail("rear_bridge_scope")
	var far_arm: Variant = row.layers[2]
	if not far_arm is Dictionary or far_arm.get("depth") != -20:
		return _fail("rear_bridge_far_arm_depth")
	# Validate and build the common sampler against its conventional layer slots.
	# Then apply the authored behind-torso depth to that same validated far arm.
	var common: Dictionary = row.duplicate(true)
	common.layers[2].depth = 30
	if not super._load_pose(common, hashes):
		return false
	_sample.layers[2].depth = -20
	return true

