extends "res://tests/review_main_mining_joint_all_tiers_se01.gd"

func _native_starter_hit_domain() -> bool:
	# The established South callback owns all four materials. Include its
	# event in the combined stream at the same contact tick.
	return _south_contact_active() or super._native_starter_hit_domain()
