extends "res://tests/review_main_mining_s_forward01.gd"

const S_FREE_HANDS := Vector2(-5, -7)
const S_CONFIRMED_CONTACT := Vector2.DOWN
const S_HEAD_TILT := -14.0 * PI / 180.0

func _south_contact_committed() -> bool:
	if active_mining_family != null:
		return active_mining_contact.get("allowed", false) and not str(active_mining_contact.get("resource_id", "")).is_empty()
	return not mining_preview().is_empty()

func _south_pose(at: Vector2, key: int, tier: int) -> Dictionary:
	var original: Dictionary = s8_material_source.pose(key, at, tier)
	if key != 2 or not original.get("valid", false):
		return original
	# The two poses share the same rigid tool and keep the body/support fixed.
	# Only a committed native work target takes the one-pixel follow-through.
	var displacement := S_FREE_HANDS + (S_CONFIRMED_CONTACT if _south_contact_committed() else Vector2.ZERO)
	var pose := _shift_pose(original, displacement, true)
	var origin: Vector2 = original.tool_origin + displacement
	for command: Dictionary in pose.commands:
		if command.kind == "equipment":
			command.rotation += S_HEAD_TILT
	pose.tool_origin = origin
	pose.working_edge = origin + (Vector2(original.working_edge) - Vector2(original.tool_origin)).rotated(S_HEAD_TILT)
	return pose

func _south_head(tier: int) -> Dictionary:
	var head: Dictionary = s8_material_source.head(tier)
	head.rotation += S_HEAD_TILT
	return head
