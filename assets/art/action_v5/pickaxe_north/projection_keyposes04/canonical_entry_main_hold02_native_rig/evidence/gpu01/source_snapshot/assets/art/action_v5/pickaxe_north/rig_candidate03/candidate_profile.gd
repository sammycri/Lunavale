extends RefCounted
## North isolated rigid guide only. No normal catalog or body clip.
const DATA="res://assets/art/action_v5/pickaxe_north/rig_candidate03/trajectory.json"

static func profile() -> Dictionary:
	var data: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(DATA))
	var keys: Array[Dictionary]=[]
	for item: Dictionary in data.keys:
		keys.append({"phase":float(item.phase),"tip":Vector2(item.tip[0],item.tip[1]),"rotation":deg_to_rad(float(item.rotation_degrees))})
	return {"schema_version":1,"revision":str(data.revision),"duration":float(data.duration_seconds),"directions":{
		"6":{"active_from":float(data.active_from_phase),"active_to":float(data.active_to_phase),"keys":keys,
			"tool":{"path":"res://assets/art/action_v5/pickaxe_north/static_01/pickaxe_starter_north.png",
				"canvas":Vector2(40,40),"grip_primary":Vector2(14,22),"grip_secondary":Vector2(17,18),"working_edge":Vector2(13,11)}}}}
