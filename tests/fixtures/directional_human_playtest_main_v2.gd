extends "res://tests/fixtures/north_human_playtest_main.gd"
## One explicitly configured starter direction. Frozen N/S pilots stay intact.
const DirectionSource=preload("res://tests/mining_direction_review_source.gd")
const REVIEW_DIRECTIONS:=["right","down_right","down","down_left","left","up_left","up_right"]
var review_direction:=""
var review_heading:=Vector2.ZERO
var review_contact:=0.0
var review_duration:=0.0

func configure_north_review(raw: Dictionary) -> Dictionary:
	if _north_configured or active_mining_family!=null: return _north_invalid("already_configured_or_busy")
	if raw.get("direction","") not in REVIEW_DIRECTIONS or raw.get("tier")!="starter" or raw.get("tier_index",-1)!=0: return _north_invalid("one_remaining_starter_direction_required")
	var read: Dictionary=DirectionSource.validate_fixture(raw)
	if not read.get("valid",false): return read
	review_direction=str(read.direction)
	review_heading=WorkIntentScript.DIRECTIONS[SemanticRendererScript.DIRECTIONS.find(review_direction)]
	review_contact=float(read.contact_seconds);review_duration=float(read.duration_seconds)
	_north_fixture=read.fixture;_north_equipment=read.equipment;_north_textures=read.textures;_north_configured=true
	return {"valid":true,"reason_code":"","direction":review_direction,"tier":"starter","keys":5}

func _north_selected(id: String, family: String, direction: Vector2, tier: int) -> bool:
	return _north_configured and id=="hero" and family=="pickaxe" and active_mining_family!=null and tier==0 and actor_direction(direction)==review_direction and active_work_intent.get("family","")=="pickaxe" and active_work_intent.get("tier",-1)==0 and active_work_intent.get("heading",Vector2.ZERO)==review_heading

func semantic_action_pose(id: String, at: Vector2, direction: Vector2, family: String, phase: float, height: float=47.0, tier: int=0, allow_pending: bool=false) -> Dictionary:
	if not _north_selected(id,family,direction,tier): return super.semantic_action_pose(id,at,direction,family,phase,height,tier,allow_pending)
	if height!=47.0 or not is_finite(phase) or phase<0 or phase>1 or tool_timeline_duration()!=review_duration or tool_timeline_contact()!=review_contact:
		_north_fail("directional_presentation_or_normal_clock_mismatch");return {}
	var checked:=WorkIntentScript.revalidate(active_work_intent,at,world.region)
	if not checked.allowed: _north_fail(str(checked.reason_code));return {}
	var action_id: int=active_mining_family.get_instance_id()
	if not _north_seen_actions.has(action_id):
		for path: String in _north_fixture.source_hashes:
			if FileAccess.get_sha256(path)!=str(_north_fixture.source_hashes[path]): _north_fail("directional_source_changed:"+path);return {}
		_north_seen_actions[action_id]=true
		_north_observed_actions.append({"sequence":active_work_intent.sequence,"region":world.region,"origin":[at.x,at.y],"cell":[active_work_intent.cell.x,active_work_intent.cell.y],"direction":review_direction,"tier":"starter","duration_seconds":review_duration,"contact_seconds":review_contact,"scope":"Observed start only, not completed cycle/art approval."})
	var sample:=SemanticMotionScript.decode_sample("hero","pickaxe",review_direction,phase,_north_fixture.clip)
	var equipment: Dictionary=_north_equipment[str(sample.tool.view_id)]
	var prepared:=SemanticRendererScript.prepare(sample,equipment,at,height)
	if not prepared.get("valid",false): _north_fail(str(prepared.get("reason_code","invalid_directional_pose")));return {}
	return {"valid":true,"sample":sample,"equipment":equipment,"prepared":prepared,"source_mode":"isolated_"+review_direction+"_starter_review"}

func semantic_mining_layers(motion: Dictionary) -> Dictionary:
	if not _north_selected("hero","pickaxe",motion.get("vector",Vector2.ZERO),int(motion.get("equipment_tier",-1))): return super.semantic_mining_layers(motion)
	if motion.get("equipment_kind","")!="pickaxe" or not active_mining_contact.get("allowed",false): return {}
	var target: Dictionary={}
	for resource: Dictionary in world.resources:
		if str(resource.id)==str(active_mining_contact.get("resource_id","")): target=resource;break
	if target.is_empty() or Game.removed.has(target.id) or Vector2(target.pos)!=Vector2(active_mining_contact.resource_position): return {}
	var target_y:=mineral_sort_position(target).y
	if target_y<=hero.y: return {}
	var pose:=semantic_action_pose("hero",hero,review_heading,"pickaxe",float(motion.phase),47,0,true)
	if pose.is_empty(): return {}
	var commands:=SemanticRendererScript.resolve_commands(pose.prepared.commands,Callable(self,"_north_texture"))
	if commands.is_empty(): _north_fail("directional_partition_sources_unavailable");return {}
	var partition:=SemanticRendererScript.world_partition(commands,hero.y,target_y)
	return partition if partition.split else {}

func north_review_snapshot() -> Dictionary:
	return {"pilot_id":_north_fixture.get("dataset_id",""),"direction":review_direction,"heading":[review_heading.x,review_heading.y],"tier":"starter","duration_seconds":review_duration,"contact_seconds":review_contact,"source_mode":"isolated_"+review_direction+"_starter_review","source_hashes":_north_fixture.get("source_hashes",{}).duplicate(true),"observed_started_actions":_north_observed_actions.duplicate(true),"error":north_review_error,"scope":"One starter direction only; all others normal. No family/publication approval."}
