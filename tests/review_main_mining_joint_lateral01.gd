extends "res://tests/review_main_mining_joint_lateral_west_shared01.gd"

func configure_common_copper() -> bool:
	if not super.configure_common_copper():
		return false
	east_pilot_surfaces = common_surfaces.duplicate(true)
	west_lattice_surfaces = common_surfaces.duplicate(true)
	return east_tiers_ready and west_tiers_ready and configure_east_grip_ramp()
