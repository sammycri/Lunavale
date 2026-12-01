extends "res://scripts/review/main_net_east_cycle01.gd"
## Private E/starter contract successor; normal Main and legacy pilot stay intact.
## One authored opening at the native160ms event, never a shaft/near-feet magnet.
const NetOpening = preload("res://scripts/review/net_opening_e01.gd")
var net_opening_profile: Dictionary = {}
var net_opening_context: Dictionary = {}
var net_opening_sequence := 0
var net_opening_records: Array[Dictionary] = []
var net_opening_errors: Array[String] = []

func swing_net() -> bool:
	var selected: Dictionary = NetOpening.capture(actor_direction(facing),Game.equipment) if net_review_enabled else {}
	var began: bool = super.swing_net()
	if began:
		net_opening_profile = selected.duplicate(true)
		net_opening_sequence += 1
		net_opening_context = {"sequence":net_opening_sequence,"facing":net_facing,"tier":action_equipment_tier,"region":net_region}
	# A failed/repeated begin cannot overwrite the active committed context.
	return began

func resolve_net_contact() -> bool:
	if net_opening_profile.is_empty():
		return super.resolve_net_contact() # Explicitly outside the opted-in E/starter scope.
	if not started or ui.modal or fishing!=null or world.region!=net_region: return false
	if not NetOpening.valid_profile(net_opening_profile) or net_opening_context.get("sequence")!=net_opening_sequence or net_opening_context.get("facing")!=net_facing or net_opening_context.get("tier")!=action_equipment_tier or net_opening_context.get("region")!=net_region:
		net_opening_errors.append("selected_opening_context_invalid")
		return false # Selected invalid cannot recover the old68/12 capture rule.
	var candidates: Array[Dictionary] = []
	for bug: Dictionary in world.bugs:
		var position: Vector2 = bug_position(bug)
		candidates.append({"id":str(bug.id),"position":position,"LOS":world.has_line_of_sight(hero,position),"removed":Game.removed.has(bug.id)})
	var chosen: Dictionary = NetOpening.choose(net_opening_profile,hero,candidates)
	net_opening_records.append({"sequence":net_opening_sequence,"profile":net_opening_profile.duplicate(true),"context":net_opening_context.duplicate(true),"origin":hero,"elapsed":elapsed,"native_contact_elapsed":Actions.duration("net")-net_timer,"candidates":candidates.duplicate(true),"choice":chosen.duplicate(true)})
	if not bool(chosen.get("valid",false)):
		net_opening_errors.append("selected_opening_values_invalid:"+str(chosen.get("reason_code")))
		return false
	if not bool(chosen.found): return false
	var closest: Dictionary = world.bugs[int(chosen.index)]
	if str(closest.id)!=str(chosen.id):
		net_opening_errors.append("selected_opening_identity_changed")
		return false
	# The following native transaction/feedback tail is literal Main0355.
	var species := bug_species(closest)
	var result: Dictionary=Game.catch_insect_result(str(closest.id),str(species.id))
	if not bool(result.success):
		ui.toast(str(result.message))
		return false
	float_text(bug_position(closest),str(species.name),Color("e3d3fa"))
	ui.toast(str(species.name)+" registrado no caderno de campo.")
	sfx("fish")
	return true
