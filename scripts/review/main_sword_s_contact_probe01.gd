extends "res://scripts/review/main_melee_contact_s01.gd"
## Read-only draw/callback observer except explicit adversarial resolver reentry.
## State is cleared each action; no retained attack history or alternate predicate.
var s_probe_reenter: bool=false
var s_probe_callbacks: Array[Dictionary]=[]
var s_probe_reentered: int=0
var s_probe_last_draw: Dictionary={}
func attack() -> void:
	var sequence_before: int=sword_s_sequence
	super.attack()
	if sword_s_sequence!=sequence_before:s_probe_callbacks.clear();s_probe_reentered=0;s_probe_last_draw.clear()
func float_text(at: Vector2,value: String,color: Color) -> void:
	if not _s_action.is_empty() and value==str(int(action_damage)):
		s_probe_callbacks.append({"sequence":sword_s_sequence,"token_pending":_s_action.token_pending,"resolve_count":_s_action.resolve_count,"contacts":_s_action.contacts.size(),"energy":Game.energy})
		if s_probe_reenter:
			s_probe_reenter=false;s_probe_reentered+=1
			resolve_sword_hit() # One deliberately hostile callback; must be inert.
	super.float_text(at,value,color)
func draw_character(id: String,at: Vector2,direction: Vector2,state: String,phase: float,height: float=47.0,tint: Color=Color.WHITE,equipment_kind: String="",tier: int=0,action_target: Vector2=Vector2.INF) -> void:
	if sword_s_enabled and id=="hero" and equipment_kind=="sword" and actor_direction(direction)=="down" and tier==0 and sword_active:
		s_probe_last_draw={"tier":tier,"direction":direction,"tint":tint,"height":height,"phase":phase,"frame":sword_s_snapshot(at,height).frame,"draw_before":sword_s_draws}
	super.draw_character(id,at,direction,state,phase,height,tint,equipment_kind,tier,action_target)
