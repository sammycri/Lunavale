extends "res://tests/review_main_r2_mining8_02.gd"
## Same mining8_02 scene/art/clock/World/native callbacks; spatial policy only.
## R2 binding stays the immutable validated CONTEXT capsule. Its denied spatial
## decision is never relabeled as allowed. Neighbor8 is a separate assessment.
const Neighbor8=preload("res://scripts/review/cell_neighbor8_01.gd")

func r2_snapshot(intent: Dictionary={}) -> Dictionary:
	var context: Dictionary=super.r2_snapshot(intent)
	# valid is context integrity; eligible is the OLD R2 spatial decision.
	# Even an R2 out_of_range decision is valid. A forged/mismatched capsule is
	# invalid and MUST NOT be reconstructed/accepted by the neighbor candidate.
	if not context.get("valid",false):return context
	var native: Dictionary=active_work_intent if intent.is_empty() and not active_work_intent.is_empty() else work_intent("pickaxe") if intent.is_empty() else intent
	var pointer: Variant=context.get("pointer")
	if not pointer is Vector2:return Neighbor8.denied("missing_frozen_pointer")
	var spatial: Dictionary=Neighbor8.assess(native,pointer)
	spatial["context_snapshot"]=context.duplicate(true)
	spatial["context_valid"]=true
	spatial["context_binding_schema"]=RangeR2.SCHEMA
	spatial["legacy_R2_spatial_eligible"]=bool(context.get("eligible",false))
	spatial["spatial_admission_schema"]=Neighbor8.SCHEMA
	spatial["body_distance_is_admission"]=false
	spatial["binding_active"]=bool(context.get("binding_active",false))
	spatial["binding_stage"]=str(context.get("binding_stage",""))
	return spatial
