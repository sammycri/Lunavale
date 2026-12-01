extends "res://scripts/main.gd"
# Declared static selector only. Main._draw and native world queue are inherited.
# No input, clock, trajectory, physics, interpolation or action proof.
var static_selector: float=0.0
var render_calls:=0
var world_layer_calls:=0

func motion_snapshot() -> Dictionary:
	return {"state":"heavy_strike","direction":"up","vector":Vector2.UP,"phase":static_selector,
		"walk_distance":0.0,"running":false,"dash_remaining":0.0,"equipment_kind":"pickaxe","equipment_tier":0}

func draw_semantic_action(id: String,at: Vector2,direction: Vector2,family: String,phase: float,height: float=47.0,tint: Color=Color.WHITE,tier: int=0,allow_pending: bool=false) -> bool:
	render_calls+=1
	return super.draw_semantic_action(id,at,direction,family,phase,height,tint,tier,allow_pending)

func semantic_mining_layers(motion: Dictionary) -> Dictionary:
	world_layer_calls+=1
	return super.semantic_mining_layers(motion)
