extends "res://scripts/release_campaign.gd"
## BL-106 blocking rehearsal. It is loaded only by circulacao.gd, never by release.
const BLOCK_ROLES := {
	"baltazar": {"label":"Separando a mala do correio", "slots":[[530,735,Vector2(52,516)],[735,815,Vector2(68,518)],[815,960,Vector2(52,516)]]},
	"amelia": {"label":"Guardando o papel seco", "slots":[[560,690,Vector2(324,529)],[690,850,Vector2(325,501)],[850,960,Vector2(324,529)]]},
	"teo": {"label":"Carimbando o coreto", "slots":[[566,655,Vector2(192,508)],[655,748,Vector2(199,521)]]},
	"celia": {"label":"Trazendo panos secos", "slots":[[730,840,Vector2(192,508)],[840,960,Vector2(198,516)]]},
}

func rehearsal_role(id: String, minute: float) -> Dictionary:
	if not BLOCK_ROLES.has(id):
		return {}
	for i in BLOCK_ROLES[id].slots.size():
		var slot: Array = BLOCK_ROLES[id].slots[i]
		if minute>=slot[0] and minute<slot[1]:
			return {"area":"town","key":"rehearsal:%s:%d"%[id,i],"target":slot[2],"label":BLOCK_ROLES[id].label}
	return {}

func _resident_goal(npc: Dictionary, raining: bool) -> Dictionary:
	var goal := rehearsal_role(npc.id,Game.minutes)
	if Game.day==4 and not goal.is_empty():
		return goal
	return super._resident_goal(npc,raining)

func update_npcs(delta: float) -> void:
	super.update_npcs(delta)
	for id: String in BLOCK_ROLES:
		var state: Dictionary=npc_states.get(id,{})
		if str(state.get("routine_key","")).begins_with("rehearsal:") and not state.moving:
			state.facing=Vector2(1 if id=="baltazar" else -1,1).normalized()
