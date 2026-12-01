extends "res://tests/review_main_neighbor8_EW01.gd"
## R3/context/FX inherited literally. Only SW presentation is the private eight-key candidate.
## All native damage/energy/target logic is inherited; FX point presentation only.
const SW5=preload("res://scripts/review/mining_sw8_source02.gd")
const DepthWitness=preload("res://scripts/review/contact_fx_witness_depth01.gd")
const HEAD_DEPTHS={"down":10,"down_right":10,"right":10,"up_right":-10,"up":-10,"up_left":-10,"left":10,"down_left":10}
var sw5_source: RefCounted
var depth_witness: RefCounted
var all8_fx_events: Array[Dictionary]=[]
var all8_visual_findings: Array[Dictionary]=[]
var sw5_last_error:=""

func _ready() -> void:
	var startup: Dictionary=initialize_mining8_sources()
	if not startup.get("valid",false):push_error("Base source bootstrap refused:"+str(startup));return
	if sw5_source==null:sw5_source=SW5.new()
	if depth_witness==null:depth_witness=DepthWitness.new()
	if not sw5_source.snapshot().get("valid",false):push_error("SW5 source refused:"+str(sw5_source.snapshot()));return
	for path: String in sw5_source.authority:
		if diagnostic8.pins.has(path) and str(diagnostic8.pins[path])!=str(sw5_source.authority[path].sha256):push_error("SW5 closed authority collision");return
		diagnostic8.pins[path]=str(sw5_source.authority[path].sha256)
	super._ready()

func _sw5_active(id: String,view: Vector2,family: String,height: float,tier: int) -> bool:
	return id=="hero" and actor_direction(view)=="down_left" and family=="pickaxe" and height==47.0 and tier==0 and active_mining_family!=null and tool_action_timer>0 and active_work_intent.get("tier") is int and int(active_work_intent.tier)==0 and action_equipment_tier==0

func _sw5_pose(at: Vector2) -> Dictionary:
	var key: int=SW5.Authored.key_for_elapsed(tool_timeline_elapsed())
	var result: Dictionary=sw5_source.pose(key,at)
	if not result.get("valid",false):sw5_last_error=str(result.get("reason_code","SW5_prepare"))
	return result

func draw_semantic_action(id: String,at: Vector2,view: Vector2,family: String,phase: float,height: float=47.0,tint: Color=Color.WHITE,tier: int=0,allow_pending: bool=false) -> bool:
	if not _sw5_active(id,view,family,height,tier):return super.draw_semantic_action(id,at,view,family,phase,height,tint,tier,allow_pending)
	var prepared: Dictionary=_sw5_pose(at)
	if not prepared.get("valid",false):return false
	var commands: Array[Dictionary]=SERender.resolve_commands(prepared.commands,Callable(sw5_source,"texture"))
	if commands.size()!=prepared.commands.size():sw5_last_error="SW5_missing_texture";return false
	return SERender.draw_commands(self,commands,tint)

func semantic_mining_layers(motion: Dictionary) -> Dictionary:
	if not _sw5_active("hero",motion.get("vector",facing),str(motion.get("equipment_kind","")),47,int(motion.get("equipment_tier",-1))):return super.semantic_mining_layers(motion)
	if not active_mining_contact.get("allowed",false):return {}
	var target: Dictionary={}
	for resource: Dictionary in world.resources:
		if str(resource.id)==str(active_mining_contact.get("resource_id","")):target=resource;break
	if target.is_empty() or Game.removed.has(target.id) or Vector2(target.pos)!=Vector2(active_mining_contact.resource_position):return {}
	var target_y: float=mineral_sort_position(target).y
	if target_y<=hero.y:return {}
	var prepared: Dictionary=_sw5_pose(hero)
	if not prepared.get("valid",false):return {}
	var commands: Array[Dictionary]=SERender.resolve_commands(prepared.commands,Callable(sw5_source,"texture"))
	if commands.size()!=prepared.commands.size():sw5_last_error="SW5_missing_partition_texture";return {}
	var partition: Dictionary=SERender.world_partition(commands,hero.y,target_y)
	return partition if partition.split else {}

func mining8_pose_snapshot() -> Dictionary:
	var display: Dictionary=super.mining8_pose_snapshot()
	if _sw5_active("hero",tool_action_facing,"pickaxe",47,action_equipment_tier):
		var key: int=SW5.Authored.key_for_elapsed(tool_timeline_elapsed())
		display["pose"]=_sw5_pose(hero);display["equipment"]=sw5_source.equipment[key].duplicate(true);display["source_key"]=key;display["mode"]="candidate_SW8_starter_source"
	display["last_error"]=str(display.get("last_error",""))+sw5_last_error
	display["SW_Main_cycle_accepted"]=false
	return display

func mining8_source_snapshot() -> Dictionary:
	var result: Dictionary=super.mining8_source_snapshot()
	result["SW5"]=sw5_source.snapshot() if sw5_source!=null else {"valid":false,"error":"uninitialized_SW5"}
	result["valid"]=bool(result.get("valid",false)) and bool(result.SW5.get("valid",false))
	result["all8_head_depths"]=HEAD_DEPTHS.duplicate(true)
	return result

func _observe_image(path: String) -> Image:
	var image: Image=sw5_source.source_image(path) if sw5_source!=null else null
	if image!=null:return image
	image=super._observe_image(path)
	return image if image!=null else diagnostic8.source_image(path)

func _fx_texture(path: String) -> Texture2D:
	var texture: Texture2D=sw5_source.texture(path)
	return texture if texture!=null else art.motion_texture(path)

func _native_starter_hit_domain() -> bool:
	return active_mining_family!=null and tool_action_timer>0 and active_work_intent.get("family","")=="pickaxe" and active_work_intent.get("tier") is int and int(active_work_intent.tier)==0 and action_equipment_tier==0 and active_mining_family.key_for_elapsed(tool_timeline_elapsed())==2

func _fresh_other_fx(resource: Dictionary) -> Dictionary:
	# Recompose at the NATIVE hit event. No diagnostic result is a point oracle.
	var display: Dictionary=mining8_pose_snapshot()
	var direction: String=actor_direction(tool_action_facing)
	var prepared: Dictionary=display.get("pose",{})
	var geometry: Dictionary=tile_resource_pose(resource)
	if not prepared.get("valid",false) or not geometry.get("valid",false) or not HEAD_DEPTHS.has(direction):return {"valid":false,"witness":false,"reason_code":"PresentationRefused:source_context"}
	var commands: Array[Dictionary]=SERender.resolve_commands(prepared.commands,Callable(self,"_fx_texture"))
	if commands.size()!=prepared.commands.size():return {"valid":false,"witness":false,"reason_code":"PresentationRefused:source_resolution"}
	var head: Dictionary=diagnostic8.heads[direction].duplicate(true)
	var surface: Dictionary={"source":ROCK,"source_sha256":ROCK_SHA,"variant_id":"copper_2x2_large01_take02","native_canvas":Vector2(80,80),"shadow_policy":"authored_source_has_no_shadow_layer","excluded_native_rects":[]}
	var applied: Dictionary=semantic_mining_layers(motion_snapshot())
	var target_after: bool=applied.is_empty() and float(geometry.sort_position.y)>hero.y
	var witness: Dictionary=depth_witness.evaluate(commands,geometry,Callable(self,"_observe_image"),head,surface,prepared.working_edge,int(HEAD_DEPTHS[direction]),target_after)
	witness["pose_freshly_prepared_at_hit"]=true;witness["body_source_mode"]=display.mode;witness["direction"]=direction;witness["elapsed"]=tool_timeline_elapsed();witness["intent"]=active_work_intent.duplicate(true)
	witness["actual_expected_head_depth"]=int(HEAD_DEPTHS[direction]);witness["target_after_actor"]=target_after
	return witness

func _annotate_visual(event: Dictionary,diagnostic: Dictionary) -> void:
	# Read-only BEFORE-HIT diagnosis; NEVER chooses the FX point or permits HP.
	var witness: Dictionary=event.get("witness",{})
	var reason: String=str(witness.get("reason_code",""))
	var protocol: bool=bool(diagnostic.get("observer_context_valid",false)) and bool(witness.get("pose_freshly_prepared_at_hit",false)) and (bool(witness.get("witness",false)) or reason=="PresentationRefused:no_closed_pixel_contact")
	var status: String="closed_contact" if witness.get("witness",false) else "technical_refusal"
	var gap: Variant=0.0 if witness.get("witness",false) else null
	if protocol and not witness.get("witness",false):
		var visible: int=int(diagnostic.metal.get("visible_after_own_actor",0))
		var covered: int=int(diagnostic.metal.get("covered_by_later_target",0))
		if visible==0 or int(witness.get("target_hidden_head_pixels",0))>0 and int(witness.get("visible_head_pixels",0))==0:status="indeterminate_occluded"
		elif covered>0:status="indeterminate_target_occlusion"
		else:
			gap=diagnostic.get("nearest_closed_source_pixel_gap",null)
			status="visible_gap" if gap!=null and float(gap)>0 else "visual_refusal_definition_disagreement"
	event["protocol_valid"]=protocol;event["visual_status"]=status;event["visual_gate_passed"]=status=="closed_contact";event["visual_failure"]=status!="closed_contact";event["measured_visible_gap"]=gap
	event["diagnostic_only_not_point_authority"]=diagnostic
	event["source_palette_policy"]="Accepted regional head metal palette includes authored contour; steel-fill-only sensitivity remains separate diagnostic, never HP authority."
	if status!="closed_contact":all8_visual_findings.append({"direction":witness.get("direction",actor_direction(tool_action_facing)),"status":status,"gap":gap,"feet":hero,"intent":active_work_intent.duplicate(true),"protocol_valid":protocol,"source_witness":witness.duplicate(true),"scope":"Explicit visual failure/indeterminacy, not denied native damage; occluded is never zero gap."})
	all8_fx_events.append(event)

func resolve_resource_hit(resource: Dictionary,strength: int=-1,energy_cost: float=4.0,impact_point: Vector2=Vector2.INF) -> bool:
	if not _native_starter_hit_domain():return super.resolve_resource_hit(resource,strength,energy_cost,impact_point)
	var direction: String=actor_direction(tool_action_facing)
	if direction in ["down","down_right"]:
		# Existing accepted S/SE fresh witness + native callback path ONCE.
		var accepted_diagnostic: Dictionary=mining8_pixel_observation(resource)
		var before_count: int=fx_events.size()
		var accepted_success: bool=super.resolve_resource_hit(resource,strength,energy_cost,impact_point)
		var accepted_event: Dictionary=fx_events[-1].duplicate(true) if fx_events.size()==before_count+1 else {"success":accepted_success,"witness":{},"protocol_error":"accepted_S_SE_event_count"}
		accepted_event["presentation_policy"]="literal_accepted_S_SE_path"
		_annotate_visual(accepted_event,accepted_diagnostic)
		return accepted_success
	var witness: Dictionary=_fresh_other_fx(resource)
	var diagnostic_at_hit: Dictionary=mining8_pixel_observation(resource)
	var replacement: Vector2=witness.point if witness.get("witness",false) else Vector2.INF
	var hp_before: int=Game.get_resource_hp(str(resource.id),int(resource.get("hp",2)))
	var energy_before: float=Game.energy
	var marks_before: int=contact_marks.size()
	# For the other six views all ancestor S/SE branches are inactive.
	# Native HP/cost/strength/target resolution is forwarded exactly once.
	var success: bool=super.resolve_resource_hit(resource,strength,energy_cost,replacement)
	var event: Dictionary={"schema":DepthWitness.SCHEMA,"is_gate":false,"publication":false,"success":success,"original_impact_point":impact_point,"replacement":replacement,"PresentationRefused":not witness.get("witness",false),"witness":witness,"hp_before":hp_before,"hp_after":Game.get_resource_hp(str(resource.id),int(resource.get("hp",2))),"energy_before":energy_before,"energy_after":Game.energy,"marks_before":marks_before,"marks_after":contact_marks.size(),"strength":strength,"energy_cost":energy_cost,"geometry":tile_resource_pose(resource),"presentation_policy":"fresh_closed_source_expected_depth","scope":"FX point only; no witness suppresses only distant fallback spark. Native neighbor/context/HP/cost unchanged."}
	_annotate_visual(event,diagnostic_at_hit)
	return success

func contact_fx_snapshot() -> Dictionary:
	return {"events":all8_fx_events.duplicate(true),"visual_findings":all8_visual_findings.duplicate(true),"cache":depth_witness.cache_snapshot(),"is_gate":false,"publication":false,"all8_optical_accepted":false}
