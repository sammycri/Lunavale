extends "res://tests/test_mining_east_grip_scan01.gd"
## Compare original art with the actual registered K2 pose of the same input.

func _prior_optical(geometry: Dictionary, _feet: Vector2) -> Dictionary:
	# Observe the same in-engine composition at a recorded position without moving the actor or replacing world art.
	var pose: Dictionary = main._published_contact_pose()
	if not pose.get("valid", false):
		return {}
	var observer: RefCounted = main.diagnostic8.raster
	var head: Dictionary = main.diagnostic8.heads.right
	var original: Dictionary = main.diagnostic8.surface.duplicate(true)
	original.source = PRIOR_FACE
	original.source_sha256 = PRIOR_FACE_SHA
	original.variant_id = "copper_2x2_large01_take02"
	var rock: Image = main.diagnostic8.source_image(PRIOR_FACE)
	var metal: Image = main.diagnostic8.source_image(head.source)
	if rock == null or metal == null:
		return {}
	for command: Dictionary in pose.commands:
		if command.kind == "equipment" and command.source == head.command_source:
			return main.diagnostic8._measure(observer._head_mask(command, head, metal),
				observer._surface_mask(geometry.draw_rect, original, rock), command, pose.commands, geometry.draw_rect, pose.working_edge, false)
	return {}
