extends "res://scripts/main.gd"
## STATIC VISUAL REVIEW ONLY. Loaded dynamically after the Game autoload exists.
## The real action clock, captured five-frame clip, input and event stay intact.
var nw_static_mode:="current_k2"
var nw_static_error:=""

func semantic_action_pose(id: String, at: Vector2, direction: Vector2, family: String, phase: float, height: float = 47.0, tier: int = 0, allow_pending: bool = false) -> Dictionary:
	if id!="hero" or family!="pickaxe" or active_mining_family==null or actor_direction(direction)!="up_left":
		return super.semantic_action_pose(id,at,direction,family,phase,height,tier,allow_pending)
	nw_static_error=""
	if nw_static_mode=="current_k2": return super.semantic_action_pose(id,at,direction,family,phase,height,tier,allow_pending)
	if nw_static_mode!="literal_old_k3":
		nw_static_error="unknown_static_mode";return {}
	# Query only the literal source visual. This does NOT assign .6 to the action
	# timer/motion, alter frame starts, install a clip or duplicate a profile frame.
	# The harness reports logical K2/150ms independently from displayed source K3.
	var pose: Dictionary=super.semantic_action_pose(id,at,direction,family,0.6,height,tier,allow_pending)
	if not pose.get("valid",false) or int(pose.get("sample",{}).get("frame",-1))!=3:
		nw_static_error="literal_source_k3_unavailable";return {}
	return pose
