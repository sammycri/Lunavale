extends "res://scripts/main.gd"
## STATIC VISUAL REVIEW ONLY. Dynamically load after Game autoload exists.
## No clip mutation, clock/actor/target override or complete candidate cycle.
var ew_static_mode:="old_k2"
var ew_static_error:=""

func semantic_action_pose(id: String, at: Vector2, direction: Vector2, family: String, phase: float, height: float = 47.0, tier: int = 0, allow_pending: bool = false) -> Dictionary:
	if id!="hero" or family!="pickaxe" or active_mining_family==null or actor_direction(direction) not in ["right","left"]:
		return super.semantic_action_pose(id,at,direction,family,phase,height,tier,allow_pending)
	ew_static_error=""
	if ew_static_mode=="old_k2": return super.semantic_action_pose(id,at,direction,family,phase,height,tier,allow_pending)
	if ew_static_mode not in ["literal_k3","east90"]:
		ew_static_error="unknown_static_mode";return {}
	# Source K3 is fetched from the UNCHANGED original five-body family.
	# This changes only the pose displayed at the frozen logical K2 instant.
	var pose: Dictionary=super.semantic_action_pose(id,at,direction,family,0.6,height,tier,allow_pending)
	if not pose.get("valid",false) or int(pose.get("sample",{}).get("frame",-1))!=3:
		ew_static_error="literal_source_k3_unavailable";return {}
	if ew_static_mode=="literal_k3": return pose
	if actor_direction(direction)!="right":
		ew_static_error="east90_requires_east";return {}
	pose=pose.duplicate(true)
	var sample: Dictionary=pose.sample.duplicate(true)
	sample.sockets={"primary_hand":Vector2(36,40),"secondary_hand":Vector2(44,40),"secondary_active":true}
	sample.tool=sample.tool.duplicate(true)
	sample.tool.origin=Vector2(36,40);sample.tool.rotation=PI/2.0
	var prepared: Dictionary=SemanticRendererScript.prepare(sample,pose.equipment,at,height)
	if not prepared.get("valid",false):
		ew_static_error="east90_"+str(prepared.get("reason_code","invalid"));return {}
	pose.sample=sample;pose.prepared=prepared
	return pose
