extends RefCounted
## Candidate global E path. Opt-in study only, no production registration.
const FIXTURE="res://assets/art/action_v5/pickaxe_east/body_keyposes02/main_holds01/fixture.json"

static func _v(value: Array) -> Vector2: return Vector2(value[0],value[1])

static func profile() -> Dictionary:
	var fixture: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	var clip: Dictionary=fixture.actors.hero.families.pickaxe.directions.right
	var equipment: Dictionary=fixture.equipment.pickaxe.starter.carry_whole
	var keys: Array[Dictionary]=[]
	var phases: Array[float]=[0.0,0.2,0.4,0.7]
	for index: int in 4:
		var tool: Dictionary=clip.frames[index].tool
		var tip: Vector2=(_v(tool.origin)-_v(clip.pivot)+(_v(equipment.working_edge)-_v(equipment.grip_primary)).rotated(float(tool.rotation)))*(47.0/56.0)
		keys.append({"phase":phases[index],"tip":tip,"rotation":float(tool.rotation)})
	keys.insert(3,{"phase":0.5,"tip":Vector2(16,-12),"rotation":deg_to_rad(75)})
	return {"schema_version":1,"revision":"pickaxe_e_keyposes02_c1_c2_d2_proposal02","duration":0.42,"directions":{"0":{"active_from":0.4,"active_to":0.7,"keys":keys,"tool":{"path":equipment.path,"canvas":Vector2(equipment.rect[2],equipment.rect[3]),"grip_primary":_v(equipment.grip_primary),"grip_secondary":_v(equipment.grip_secondary),"working_edge":_v(equipment.working_edge)}}}}
