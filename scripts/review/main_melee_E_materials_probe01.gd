extends "res://scripts/review/main_melee_contact_e06.gd"
## Read-only draw-call observer for the private tier integration test.
## Delegates every draw exactly once; no combat, input, timer, source or Game writes.
var material_probe_draws := 0
var material_probe_last: Dictionary = {}

func draw_character(id: String,at: Vector2,direction: Vector2,state: String,phase: float,height: float=47.0,tint: Color=Color.WHITE,equipment_kind: String="",tier: int=0,action_target: Vector2=Vector2.INF) -> void:
	if id=="hero" and equipment_kind=="sword" and actor_direction(direction)=="right" and sword_active and tier>=0 and tier<=3:
		material_probe_draws+=1
		material_probe_last={"tier":tier,"tint":tint,"direction":direction,"state":state,"phase":phase,"height":height,"draw_number":material_probe_draws}
	super.draw_character(id,at,direction,state,phase,height,tint,equipment_kind,tier,action_target)
