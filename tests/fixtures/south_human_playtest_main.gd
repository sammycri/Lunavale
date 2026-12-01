extends "res://tests/fixtures/north_human_playtest_main.gd"
## S/starter presentation only. Reuses drawing, texture and close callbacks;
## normal Main remains owner of the captured action, collision and clock.
const SouthReviewSource=preload("res://tests/mining_direction_review_source.gd")

func configure_north_review(raw: Dictionary) -> Dictionary:
	if _north_configured or active_mining_family!=null: return _north_invalid("already_configured_or_busy")
	if raw.get("direction")!="down" or raw.get("tier")!="starter" or raw.get("tier_index",-1)!=0: return _north_invalid("south_starter_required")
	var read: Dictionary=SouthReviewSource.validate_fixture(raw)
	if not read.get("valid",false): return read
	_north_fixture=read.fixture;_north_equipment=read.equipment;_north_textures=read.textures
	_north_configured=true
	return {"valid":true,"reason_code":"","direction":"down","tier":"starter","keys":5}

func _north_selected(id: String, family: String, direction: Vector2, tier: int) -> bool:
	return _north_configured and id=="hero" and family=="pickaxe" and active_mining_family!=null and tier==0 and actor_direction(direction)=="down" and active_work_intent.get("family","")=="pickaxe" and active_work_intent.get("tier",-1)==0 and active_work_intent.get("heading",Vector2.ZERO)==Vector2.DOWN

func semantic_action_pose(id: String, at: Vector2, direction: Vector2, family: String, phase: float, height: float=47.0, tier: int=0, allow_pending: bool=false) -> Dictionary:
	if not _north_selected(id,family,direction,tier): return super.semantic_action_pose(id,at,direction,family,phase,height,tier,allow_pending)
	if height!=47.0 or not is_finite(phase) or phase<0 or phase>1 or tool_timeline_duration()!=0.475 or tool_timeline_contact()!=0.190:
		_north_fail("south_presentation_or_normal_clock_mismatch");return {}
	var checked:=WorkIntentScript.revalidate(active_work_intent,at,world.region)
	if not checked.allowed: _north_fail(str(checked.reason_code));return {}
	var action_id: int=active_mining_family.get_instance_id()
	if not _north_seen_actions.has(action_id):
		for path: String in _north_fixture.source_hashes:
			if FileAccess.get_sha256(path)!=str(_north_fixture.source_hashes[path]): _north_fail("south_source_changed:"+path);return {}
		_north_seen_actions[action_id]=true
		_north_observed_actions.append({"sequence":active_work_intent.sequence,"region":world.region,"origin":[at.x,at.y],"cell":[active_work_intent.cell.x,active_work_intent.cell.y],"direction":"down","tier":"starter","duration_seconds":0.475,"contact_seconds":0.190,"scope":"Observed start only; no art or completed-cycle approval."})
	var sample:=SemanticMotionScript.decode_sample("hero","pickaxe","down",phase,_north_fixture.clip)
	var equipment: Dictionary=_north_equipment[str(sample.tool.view_id)]
	var prepared:=SemanticRendererScript.prepare(sample,equipment,at,height)
	if not prepared.get("valid",false): _north_fail(str(prepared.get("reason_code","invalid_south_pose")));return {}
	return {"valid":true,"sample":sample,"equipment":equipment,"prepared":prepared,"source_mode":"isolated_south_starter_review"}

func semantic_mining_layers(motion: Dictionary) -> Dictionary:
	if not _north_selected("hero","pickaxe",motion.get("vector",Vector2.ZERO),int(motion.get("equipment_tier",-1))): return super.semantic_mining_layers(motion)
	if motion.get("equipment_kind","")!="pickaxe" or not active_mining_contact.get("allowed",false): return {}
	var target: Dictionary={}
	for resource: Dictionary in world.resources:
		if str(resource.id)==str(active_mining_contact.get("resource_id","")): target=resource;break
	if target.is_empty() or Game.removed.has(target.id) or Vector2(target.pos)!=Vector2(active_mining_contact.resource_position): return {}
	var target_y:=mineral_sort_position(target).y
	if target_y<=hero.y: return {}
	var pose:=semantic_action_pose("hero",hero,Vector2.DOWN,"pickaxe",float(motion.phase),47,0,true)
	if pose.is_empty(): return {}
	# Resolve the whole candidate once with its own textures, then partition.
	var commands:=SemanticRendererScript.resolve_commands(pose.prepared.commands,Callable(self,"_north_texture"))
	if commands.is_empty(): _north_fail("south_partition_sources_unavailable");return {}
	var partition:=SemanticRendererScript.world_partition(commands,hero.y,target_y)
	return partition if partition.split else {}

func north_review_snapshot() -> Dictionary:
	return {"pilot_id":_north_fixture.get("dataset_id",""),"direction":"down","tier":"starter","duration_seconds":0.475,"contact_seconds":0.190,"source_mode":"isolated_south_starter_review","source_hashes":_north_fixture.get("source_hashes",{}).duplicate(true),"observed_started_actions":_north_observed_actions.duplicate(true),"error":north_review_error,"scope":"S/starter presentation only; other directions/tiers normal. No family/publication approval."}
