extends "res://scripts/main.gd"
## Three review-only overrides. No native intent, validator, clock or hit rewrite.
const ReachR8=preload("res://scripts/review/cell_reach_r8.gd")
var _r8_binding: Dictionary={}

func begin_tool_action(action_name: String,pending: Dictionary) -> bool:
	var previous: Dictionary=_r8_binding
	if action_name=="hero_pickaxe":
		var native: Dictionary=pending.get("intent",work_intent("pickaxe"))
		_r8_binding=ReachR8.capture(native,pointer_work_point)
	var began: bool=super.begin_tool_action(action_name,pending)
	if not began:_r8_binding=previous
	return began

func mining_preview(intent: Dictionary={}) -> Dictionary:
	var native: Dictionary=active_work_intent if intent.is_empty() and not active_work_intent.is_empty() else work_intent("pickaxe") if intent.is_empty() else intent
	var status: Dictionary=r8_snapshot(native)
	if not status.get("eligible",false):return {}
	return super.mining_preview(native)

func mining_target_cell_snapshot() -> Dictionary:
	if not started or ui.modal or (active_work_intent.is_empty() and tool!=3) or (not active_work_intent.is_empty() and active_work_intent.get("family","")!="pickaxe"):return {}
	var status: Dictionary=r8_snapshot()
	if not status.rect.has_area():return {}
	return {"cell":status.cell,"rect":status.rect.grow(-1),"tint":Color("d2bd77") if status.eligible else Color("a27373"),"eligible":status.eligible,"reason_code":status.reason_code,"review_only":true}

func r8_snapshot(intent: Dictionary={}) -> Dictionary:
	var native: Dictionary=active_work_intent if intent.is_empty() and not active_work_intent.is_empty() else work_intent("pickaxe") if intent.is_empty() else intent
	if not active_work_intent.is_empty():
		if not ReachR8.matches(_r8_binding,native,hero,world.region):
			var refused: Dictionary=ReachR8.denied("active_binding_mismatch");refused.binding_active=false
			return refused
		var frozen: Dictionary=_r8_binding.decision.duplicate(true);frozen.binding_active=true
		return frozen
	var live: Dictionary=ReachR8.assess(native,pointer_work_point);live.binding_active=false
	return live

func r8_binding_snapshot() -> Dictionary:return _r8_binding.duplicate(true)
