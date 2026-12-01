class_name ActionDefinitions
extends RefCounted
## Semantic action contract; no dispatcher, assets, Game mutation or reward code.
## body_state is the existing renderer's compatibility state, not approval of its
## artwork. semantic_motion identifies the dedicated gesture required by BL-011.
## Sowing has its own contact timeline; manual gathering remains instantaneous.

const BODY_HEIGHT := 47.0
const DEFINITIONS := {
	"hoe": {"family":"hoe", "semantic_motion":"dig_pull", "body_state":"swing", "duration":0.42, "contact_time":0.21, "lock_duration":0.42, "energy_cost":3.0, "energy_when":"contact", "contact_event":"prepare_soil", "target_kind":"farm_cell", "contact_marker":"ground_work_point"},
	"seed": {"family":"seed", "semantic_motion":"sow", "body_state":"pour", "duration":0.32, "contact_time":0.16, "lock_duration":0.32, "energy_cost":3.0, "energy_when":"contact", "contact_event":"plant", "target_kind":"farm_cell", "contact_marker":"ground_work_point"},
	"pickaxe": {"family":"pickaxe", "semantic_motion":"heavy_strike", "body_state":"swing", "duration":0.42, "contact_time":0.21, "lock_duration":0.42, "energy_cost":4.0, "energy_when":"contact", "contact_event":"mining_hit", "target_kind":"resource_cell", "contact_marker":"mineral_tile"},
	"axe": {"family":"axe", "semantic_motion":"woodcut", "body_state":"swing", "duration":0.48, "contact_time":0.27, "lock_duration":0.48, "energy_cost":4.0, "energy_when":"contact", "contact_event":"wood_hit", "target_kind":"tree_cell", "contact_marker":"trunk"},
	"sword": {"family":"sword", "semantic_motion":"slash", "body_state":"swing", "duration":0.34, "contact_time":0.12, "lock_duration":0.34, "energy_cost":5.0, "energy_when":"start", "contact_event":"damage", "target_kind":"enemy_sweep", "contact_marker":"blade_sweep"},
	"watering": {"family":"watering", "semantic_motion":"pour", "body_state":"pour", "duration":0.42, "contact_time":0.21, "lock_duration":0.42, "energy_cost":3.0, "energy_when":"contact", "contact_event":"water_soil", "target_kind":"farm_cell", "contact_marker":"spout_to_soil"},
	"rod": {"family":"rod", "semantic_motion":"cast_hold_reel", "body_state":"pour", "duration":0.48, "contact_time":-1.0, "lock_duration":0.48, "energy_cost":3.0, "energy_when":"start", "contact_event":"", "target_kind":"shoreline", "contact_marker":"line_and_bobber", "body_end_phase":0.42, "completion":"fishing_session", "reward_gate":"fresh_press_during_bite"},
	"net": {"family":"net", "semantic_motion":"sweep", "body_state":"swing", "duration":0.32, "contact_time":0.16, "lock_duration":0.36, "energy_cost":3.0, "energy_when":"contact_on_success", "contact_event":"capture", "target_kind":"bug_sweep", "contact_marker":"net_opening"},
	"dash": {"family":"dash", "semantic_motion":"dash", "body_state":"dash", "duration":0.30, "contact_time":-1.0, "lock_duration":0.30, "energy_cost":9.0, "energy_when":"start", "contact_event":"", "target_kind":"movement", "contact_marker":"feet_landing", "movement_duration":0.24, "movement_speed":420.0, "cooldown":0.65},
}

static func ids() -> Array[String]:
	var result: Array[String]=[]
	for id: String in DEFINITIONS: result.append(id)
	return result

static func definition(action_id: String) -> Dictionary:
	var id:=_id(action_id)
	if not DEFINITIONS.has(id): return {}
	var result: Dictionary=DEFINITIONS[id].duplicate(true)
	result.id=id
	result.body_height=BODY_HEIGHT
	result.body_end_phase=float(result.get("body_end_phase",1.0))
	result.completion=str(result.get("completion","timeline"))
	result.charge=str(result.energy_when)
	# lock_duration blocks another action. Movement follows the shorter active
	# motion: net unlocks at .32 while its input recovery ends at .36; dash moves
	# for .24 and keeps its visual recovery until .30.
	result.movement_lock_duration=float(result.get("movement_duration",result.duration))
	result.policy={
		"pause":"cancel" if id=="rod" else "freeze",
		"slot_change":"next_action", "tier_change":"next_action",
		"map_change":"cancel", "title_change":"cancel", "death":"cancel",
		"target_invalid":"no_effect", "repeat_press":"ignore_while_locked",
		"movement":"forced_dash" if id=="dash" else "locked",
		"contact_revalidation":id in ["hoe","seed","pickaxe","axe","watering","sword","net"],
		"energy_refund_on_cancel":false,
	}
	return result

static func contact_time(action_id: String) -> float:
	return float(DEFINITIONS.get(_id(action_id),{}).get("contact_time",-1.0))

static func duration(action_id: String) -> float:
	return float(DEFINITIONS.get(_id(action_id),{}).get("duration",0.0))

static func lock_duration(action_id: String) -> float:
	return float(DEFINITIONS.get(_id(action_id),{}).get("lock_duration",0.0))

static func crossed_contact(action_id: String, previous_elapsed: float, elapsed: float) -> bool:
	# Half-open interval (previous, elapsed]. A large update can cross the event,
	# but a frozen clock or repeated interval endpoint cannot cross it again.
	# Caller consumes its pending token BEFORE invoking effects/callbacks.
	var contact:=contact_time(action_id)
	return contact>=0.0 and is_finite(previous_elapsed) and is_finite(elapsed) and previous_elapsed<contact and elapsed>=contact

static func body_phase(action_id: String, elapsed: float) -> float:
	var action: Dictionary=DEFINITIONS.get(_id(action_id),{})
	if action.is_empty() or not is_finite(elapsed): return 0.0
	var duration: float=action.duration
	var time:=clampf(elapsed,0.0,duration)
	var contact: float=action.contact_time
	if contact>0.0 and contact<duration:
		# Authored source-frame mapping remains ActorMotionCatalog's job.
		# Every timed semantic contact is body phase .5 regardless of recovery.
		return 0.5*time/contact if time<=contact else 0.5+0.5*(time-contact)/(duration-contact)
	return time/duration*float(action.get("body_end_phase",1.0))

static func snapshot(action_id: String, direction: Vector2, tier: int, target_context: Dictionary = {}) -> Dictionary:
	## target_context contains values: id, cell, position, region, sequence, etc.
	## Do not pass a live resource Dictionary and then expect its hp to update.
	## Resolve world membership by its stable id at contact in main.
	if not direction.is_finite() or tier<0 or not _values_only(target_context): return {}
	var result:=definition(action_id)
	if result.is_empty(): return {}
	result.direction=direction.normalized() if direction.length_squared()>0.0001 else Vector2.DOWN
	result.equipment_tier=tier
	result.target_context=target_context.duplicate(true)
	return result

static func _id(action_id: String) -> String:
	return action_id.trim_prefix("hero_")

static func _values_only(value: Variant, depth: int = 0) -> bool:
	if depth>16 or typeof(value) in [TYPE_OBJECT,TYPE_CALLABLE,TYPE_SIGNAL]: return false
	if value is Dictionary:
		for key: Variant in value:
			if not _values_only(key,depth+1) or not _values_only(value[key],depth+1): return false
	elif value is Array:
		for item: Variant in value:
			if not _values_only(item,depth+1): return false
	return true
