extends "res://tests/review_main_cell_reach_r8.gd"
## Review-only full five-key S starter cycle. Native action/family/intent/clock
## and R8 remain unchanged. Other directions, actions and tiers use super.
const Cycle=preload("res://scripts/review/authored_cycle_pose.gd")
const CycleRender=preload("res://scripts/semantic_renderer.gd")
const Shelf=preload("res://scripts/review/mining_s_cycle_source01.gd")
var cycle_source=Shelf.new()
var cycle_last_error:=""
var cycle_last_pipeline:=""
var cycle_draw_count:=0

func _s5_active(id: String,view: Vector2,family: String,height: float,tier: int) -> bool:
	return id=="hero" and family=="pickaxe" and actor_direction(view)=="down" and height==47.0 and tier==0 and Game.equipment==0 and action_equipment_tier==0 and active_mining_family!=null and tool_action_timer>0 and not active_work_intent.is_empty() and int(active_work_intent.get("tier",-1))==0

func _s5_pose(at: Vector2) -> Dictionary:
	var index: int=Cycle.key_for_elapsed(tool_timeline_elapsed())
	var pose: Dictionary=cycle_source.pose(index,at)
	if not pose.get("valid",false):cycle_last_error=str(pose.get("reason_code","invalid_cycle_pose"))
	return pose

func draw_semantic_action(id: String,at: Vector2,view: Vector2,family: String,phase: float,height: float=47.0,tint: Color=Color.WHITE,tier: int=0,allow_pending: bool=false) -> bool:
	if not _s5_active(id,view,family,height,tier):return super.draw_semantic_action(id,at,view,family,phase,height,tint,tier,allow_pending)
	var pose: Dictionary=_s5_pose(at)
	if not pose.get("valid",false):return false
	var commands: Array[Dictionary]=CycleRender.resolve_commands(pose.commands,Callable(cycle_source,"texture"))
	if commands.size()!=pose.commands.size():cycle_last_error="missing_cached_cycle_texture";return false
	var okay: bool=CycleRender.draw_commands(self,commands,tint)
	cycle_last_pipeline="authored_cycle_prepare_cached_resolve_draw_commands"
	if okay:cycle_draw_count+=1
	return okay

func semantic_mining_layers(motion: Dictionary) -> Dictionary:
	var view: Vector2=motion.get("vector",facing)
	if not _s5_active("hero",view,str(motion.get("equipment_kind","")),47,int(motion.get("equipment_tier",-1))):return super.semantic_mining_layers(motion)
	if not active_mining_contact.get("allowed",false):return {}
	var target: Dictionary={}
	for resource: Dictionary in world.resources:
		if str(resource.id)==str(active_mining_contact.get("resource_id","")):target=resource;break
	if target.is_empty() or Game.removed.has(target.id) or Vector2(target.pos)!=Vector2(active_mining_contact.resource_position):return {}
	var target_y: float=mineral_sort_position(target).y
	if target_y<=hero.y:return {}
	var pose: Dictionary=_s5_pose(hero)
	if not pose.get("valid",false):return {}
	var commands: Array[Dictionary]=CycleRender.resolve_commands(pose.commands,Callable(cycle_source,"texture"))
	if commands.size()!=pose.commands.size():cycle_last_error="missing_cached_cycle_texture";return {}
	var partition: Dictionary=CycleRender.world_partition(commands,hero.y,target_y)
	cycle_last_pipeline="authored_cycle_prepare_cached_resolve_world_partition_returned_to_normal_Main_draw"
	return partition if partition.split else {}

func s5_cycle_snapshot() -> Dictionary:
	var active: bool=_s5_active("hero",tool_action_facing,"pickaxe",47,action_equipment_tier)
	var elapsed: float=tool_timeline_elapsed() if active else -1.0
	var pose: Dictionary=_s5_pose(hero) if active else {}
	return {"enabled":active,"review_only":true,"publication":false,"actual_elapsed":elapsed,"source_key":Cycle.key_for_elapsed(elapsed),"native_key":active_mining_family.key_for_elapsed(elapsed) if active else -1,"mechanical_tier":int(active_work_intent.get("tier",-1)),"selected_tier":Game.equipment,"display_tier":0 if active else -1,"native_intent":active_work_intent.duplicate(true),"pose":pose,"last_pipeline":cycle_last_pipeline,"draw_count":cycle_draw_count,"last_error":cycle_last_error,"source":cycle_source.snapshot(),"scope":"Five S starter keys only, all other actions/views/tiers delegate literally. No range/FX/publication approval."}
