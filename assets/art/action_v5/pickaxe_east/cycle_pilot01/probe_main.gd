extends "res://scripts/main.gd"
# Passive observation only. All selection, action, draw and timing are inherited.
var effect_records: Array[Dictionary]=[]
func resolve_resource_hit(resource: Dictionary,strength: int=-1,energy_cost: float=4.0,impact_point: Vector2=Vector2.INF) -> bool:
	var row: Dictionary={"id":resource.id,"kind":resource.kind,"at":hero,"contact_elapsed":mining_stroke_contact_elapsed,"contact":active_mining_contact.duplicate(true),"hp_before":resource.hp,"pending_consumed":pending_tool_action.is_empty(),"energy_before_callback":Game.energy,"declared_energy_cost":energy_cost}
	var success:=super.resolve_resource_hit(resource,strength,energy_cost,impact_point)
	row.success=success;row.hp_after=resource.hp;row.energy_after_callback=Game.energy;effect_records.append(row)
	return success
