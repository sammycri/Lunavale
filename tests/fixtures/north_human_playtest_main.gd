extends "res://scripts/main.gd"
## Isolated presentation adapter, N/starter only. Logical action, equipment,
## cell, cost, clock, movement, campaign and other views remain normal Main.
## No candidate is enabled until the launcher verifies its independent gate.
signal north_review_abort(reason: String)
signal north_review_close_requested

const NorthReviewSource=preload("res://tests/north_human_review_source.gd")
var _north_configured:=false
var _north_fixture: Dictionary={}
var _north_textures: Dictionary={}
var _north_equipment: Dictionary={}
var _north_seen_actions: Dictionary={}
var _north_observed_actions: Array[Dictionary]=[]
var north_review_error:=""

func configure_north_review(raw: Dictionary) -> Dictionary:
	if _north_configured or active_mining_family!=null: return _north_invalid("already_configured_or_busy")
	var read: Dictionary=NorthReviewSource.validate_fixture(raw)
	if not read.get("valid",false): return read
	_north_fixture=read.fixture
	_north_equipment=read.equipment
	_north_textures=read.textures
	_north_configured=true
	return {"valid":true,"reason_code":"","direction":"up","tier":"starter","keys":5}

func _north_selected(id: String, family: String, direction: Vector2, tier: int) -> bool:
	return _north_configured and id=="hero" and family=="pickaxe" and active_mining_family!=null and tier==0 and actor_direction(direction)=="up" and active_work_intent.get("family","")=="pickaxe" and active_work_intent.get("tier",-1)==0 and active_work_intent.get("heading",Vector2.ZERO)==Vector2.UP

func semantic_action_pose(id: String, at: Vector2, direction: Vector2, family: String, phase: float, height: float=47.0, tier: int=0, allow_pending: bool=false) -> Dictionary:
	if not _north_selected(id,family,direction,tier): return super.semantic_action_pose(id,at,direction,family,phase,height,tier,allow_pending)
	if height!=47.0 or not is_finite(phase) or phase<0 or phase>1 or tool_timeline_duration()!=0.475 or tool_timeline_contact()!=0.140:
		_north_fail("presentation_or_normal_clock_mismatch");return {}
	var checked:=WorkIntentScript.revalidate(active_work_intent,at,world.region)
	if not checked.allowed: _north_fail(str(checked.reason_code));return {}
	var action_id: int=active_mining_family.get_instance_id()
	if not _north_seen_actions.has(action_id):
		for path: String in _north_fixture.source_hashes:
			if FileAccess.get_sha256(path)!=str(_north_fixture.source_hashes[path]): _north_fail("source_changed:"+path);return {}
		_north_seen_actions[action_id]=true
		_north_observed_actions.append({"sequence":active_work_intent.sequence,"region":world.region,"origin":[at.x,at.y],"cell":[active_work_intent.cell.x,active_work_intent.cell.y],"direction":"up","tier":"starter","duration_seconds":0.475,"contact_seconds":0.140,"scope":"Observed start only; not artistic approval or proof of a completed cycle."})
	var sample:=SemanticMotionScript.decode_sample("hero","pickaxe","up",phase,_north_fixture.clip)
	var equipment: Dictionary=_north_equipment[str(sample.tool.view_id)]
	var prepared:=SemanticRendererScript.prepare(sample,equipment,at,height)
	if not prepared.get("valid",false): _north_fail(str(prepared.get("reason_code","invalid_pose")));return {}
	return {"valid":true,"sample":sample,"equipment":equipment,"prepared":prepared,"source_mode":"isolated_north_starter_review"}

func _north_texture(path: String) -> Texture2D:
	return _north_textures.get(path) as Texture2D

func draw_semantic_action(id: String, at: Vector2, direction: Vector2, family: String, phase: float, height: float=47.0, tint: Color=Color.WHITE, tier: int=0, allow_pending: bool=false) -> bool:
	if not _north_selected(id,family,direction,tier): return super.draw_semantic_action(id,at,direction,family,phase,height,tint,tier,allow_pending)
	var pose:=semantic_action_pose(id,at,direction,family,phase,height,tier,allow_pending)
	if pose.is_empty(): return false
	var drawn:=SemanticRendererScript.draw(self,pose.sample,pose.equipment,at,height,tint,Callable(self,"_north_texture"))
	if not drawn: _north_fail("candidate_draw_failed")
	return drawn

func semantic_mining_layers(motion: Dictionary) -> Dictionary:
	if not _north_selected("hero","pickaxe",motion.get("vector",Vector2.ZERO),int(motion.get("equipment_tier",-1))): return super.semantic_mining_layers(motion)
	if motion.get("equipment_kind","")!="pickaxe" or not active_mining_contact.get("allowed",false): return {}
	var target: Dictionary={}
	for resource: Dictionary in world.resources:
		if str(resource.id)==str(active_mining_contact.get("resource_id","")): target=resource;break
	if target.is_empty() or Game.removed.has(target.id) or Vector2(target.pos)!=Vector2(active_mining_contact.resource_position): return {}
	var target_y:=mineral_sort_position(target).y
	if target_y<=hero.y: return {}
	var pose:=semantic_action_pose("hero",hero,Vector2.UP,"pickaxe",float(motion.phase),47,0,true)
	if pose.is_empty(): return {}
	var commands:=SemanticRendererScript.resolve_commands(pose.prepared.commands,Callable(self,"_north_texture"))
	if commands.is_empty(): _north_fail("candidate_partition_sources_unavailable");return {}
	var partition:=SemanticRendererScript.world_partition(commands,hero.y,target_y)
	return partition if partition.split else {}

func show_title() -> void:
	super.show_title()
	# Route the review's title Quit through its own teardown. Other callbacks
	# stay the normal campaign UI; no production interface file is modified.
	if not is_instance_valid(ui): return
	for node: Node in ui.find_children("*","Button",true,false):
		var button:=node as Button
		if button.text!="Sair": continue
		for connection: Dictionary in button.pressed.get_connections(): button.pressed.disconnect(connection.callable)
		button.pressed.connect(func(): north_review_close_requested.emit())

func north_review_snapshot() -> Dictionary:
	return {"pilot_id":_north_fixture.get("pilot_id",_north_fixture.get("dataset_id","")),"source_hashes":_north_fixture.get("source_hashes",{}).duplicate(true),"observed_started_actions":_north_observed_actions.duplicate(true),"error":north_review_error,"scope":"N/starter presentation only; other directions/tiers retain normal production. No family or publication approval."}

func _north_fail(reason: String) -> void:
	if not north_review_error.is_empty(): return
	north_review_error=reason
	push_error("Isolated north review: "+reason)
	north_review_abort.emit(reason)

static func _north_invalid(reason: String) -> Dictionary:
	return {"valid":false,"reason_code":reason}
