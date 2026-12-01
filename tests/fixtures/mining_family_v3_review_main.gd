extends "res://tests/fixtures/north_human_playtest_main.gd"
## Only the family factory changes. Main still captures WorkIntent, owns the
## clock/effects and calls the inherited family resolve/Renderer/partition path.
const FamilyV3=preload("res://scripts/review/mining_family_v3.gd")

func configure_mining_family_review(raw: Dictionary) -> Dictionary:
	if tool_action_timer>0 or attack_timer>0 or net_timer>0 or fishing!=null or dash_visual_timer>0:return {"valid":false,"reason_code":"action_busy"}
	if art==null:return {"valid":false,"reason_code":"art_not_ready"}
	if not _mining_east_pilot_review_profile.is_empty() or not mining_stroke_review_profile.is_empty() or _north_configured:return {"valid":false,"reason_code":"conflicting_mining_reviews"}
	var candidate:=FamilyV3.new()
	# Production-shaped resolver deliberately requires normal Godot imports.
	var checked:=candidate.configure_family(raw,Callable(art,"motion_texture"))
	if not checked.valid:return checked
	_mining_family_review=candidate;mining_family_last_error=""
	return checked

func north_review_snapshot() -> Dictionary:
	var profile:=mining_family_review_snapshot()
	return {"family_id":profile.get("family_id",""),"source_hashes":profile.get("source_hashes",{}).duplicate(true),"available_pairs":profile.get("available_pairs",[]).duplicate(),"complete_four_tiers":profile.get("complete_four_tiers",false),"error":mining_family_last_error,"scope":"Explicit v3 review family only; normal pointer unchanged. No completed-cycle, visual, contact or publication acceptance."}
