extends "res://scripts/main.gd"
## Runtime-loaded routing observer, avoiding early autoload compilation.
var semantic_routes:=0
var equipment_routes:=0

func draw_semantic_action(_id: String,_at: Vector2,_direction: Vector2,_family: String,_phase: float,_height: float=47.0,_tint: Color=Color.WHITE,_tier: int=0,_allow_pending: bool=false) -> bool:
	# No Canvas, altered source or geometric decision: observe selection only.
	semantic_routes+=1
	return true

func draw_equipment(_at: Vector2,_grip: Dictionary,_kind: String,_tier: int,_tint: Color,_body_scale: float=1.0) -> void:
	equipment_routes+=1
