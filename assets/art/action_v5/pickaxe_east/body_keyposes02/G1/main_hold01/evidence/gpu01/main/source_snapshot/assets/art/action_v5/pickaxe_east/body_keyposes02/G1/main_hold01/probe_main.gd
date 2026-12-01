extends "res://scripts/main.gd"
## Static selector only; action and MiningVisual holder are committed by Main.
## This does not advance the action clock or certify animation/physical contact.
const HOLD_PHASE:=0.451
var render_calls:=0
var world_layer_calls:=0
var original_motion_phase: float=NAN
var original_motion_snapshot: Dictionary={}

func motion_snapshot() -> Dictionary:
	var motion:=super.motion_snapshot()
	original_motion_snapshot=motion.duplicate(true)
	original_motion_phase=float(motion.phase)
	if active_mining_visual!=null and tool_action=="hero_pickaxe": motion.phase=HOLD_PHASE
	return motion

func draw_semantic_action(id: String,at: Vector2,direction: Vector2,family: String,phase: float,height: float=47.0,tint: Color=Color.WHITE,tier: int=0,allow_pending: bool=false) -> bool:
	render_calls+=1
	return super.draw_semantic_action(id,at,direction,family,phase,height,tint,tier,allow_pending)

func semantic_mining_layers(motion: Dictionary) -> Dictionary:
	world_layer_calls+=1
	return super.semantic_mining_layers(motion)
