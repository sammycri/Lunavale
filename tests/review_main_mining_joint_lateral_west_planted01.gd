extends "res://tests/review_main_mining_joint_lateral_west_lattice01.gd"
## Preserve the complete lattice transform on gear and palms; restore only the grounded body.
const PLANTED_BODY := "res://assets/art/action_v6/mining_west_grounded01/contact01/body.png"
const PLANTED_HANDS := "res://assets/art/action_v6/mining_west_grounded01/contact01/hands.png"

func _west_grounded_pose(at: Vector2) -> Dictionary:
	var prepared := super._west_grounded_pose(at)
	if not prepared.get("valid", false):
		return prepared
	var shift: Vector2 = prepared.get("west_lattice_shift", Vector2.ZERO)
	if shift == Vector2.ZERO:
		return prepared
	var planted := prepared.duplicate(true)
	var body_count := 0
	var hands_count := 0
	for command: Dictionary in planted.commands:
		if command.kind != "body":
			continue
		if command.path == PLANTED_BODY and command.depth == 0:
			var destination: Rect2 = command.destination
			destination.position -= shift
			command.destination = destination
			body_count += 1
		elif command.path == PLANTED_HANDS and command.depth == 20:
			hands_count += 1
		else:
			return {"valid":false, "reason_code":"unexpected_planted_west_body_layer"}
	if body_count != 1 or hands_count != 1:
		return {"valid":false, "reason_code":"incomplete_planted_west_body_layers"}
	planted["west_planted_body"] = true
	return planted
