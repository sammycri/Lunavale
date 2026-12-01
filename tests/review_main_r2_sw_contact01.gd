extends "res://tests/review_main_r2_mining8_02.gd"
## SW source03 ONLY K2 / starter; all other keys/views inherit mining8_02.
const SWSource=preload("res://scripts/review/mining_sw_ground_source01.gd")
var sw_source: RefCounted
var sw_last_error:=""

func _ready() -> void:
	var startup: Dictionary=initialize_mining8_sources()
	if not startup.get("valid",false):push_error("Parent mining8 sources refused:"+str(startup));return
	if sw_source==null:sw_source=SWSource.new()
	if not sw_source.snapshot().get("valid",false):push_error("SW03 source refused:"+str(sw_source.snapshot()));return
	# Observer8 keeps its literal official head/metal/depth definition. Close only
	# the additional body sources; no observation can authorize native damage.
	for path: String in sw_source.authority:
		if diagnostic8.pins.has(path) and str(diagnostic8.pins[path])!=str(sw_source.authority[path].sha256):push_error("SW diagnostic authority collision");return
		diagnostic8.pins[path]=str(sw_source.authority[path].sha256)
	super._ready()

func _sw_domain(id: String,view: Vector2,family: String,height: float,tier: int) -> bool:
	return id=="hero" and family=="pickaxe" and actor_direction(view)=="down_left" and height==47.0 and tier==0 and active_mining_family!=null and tool_action_timer>0 and active_work_intent.get("tier") is int and int(active_work_intent.tier)==0 and action_equipment_tier==0 and active_mining_family.key_for_elapsed(tool_timeline_elapsed())==2

func _sw_pose(at: Vector2) -> Dictionary:
	var result: Dictionary=sw_source.pose(at)
	if not result.get("valid",false):sw_last_error=str(result.get("reason_code","SW_prepare"))
	return result

func draw_semantic_action(id: String,at: Vector2,view: Vector2,family: String,phase: float,height: float=47.0,tint: Color=Color.WHITE,tier: int=0,allow_pending: bool=false) -> bool:
	if not _sw_domain(id,view,family,height,tier):return super.draw_semantic_action(id,at,view,family,phase,height,tint,tier,allow_pending)
	var prepared: Dictionary=_sw_pose(at)
	if not prepared.get("valid",false):return false
	var commands: Array[Dictionary]=SERender.resolve_commands(prepared.commands,Callable(sw_source,"texture"))
	if commands.size()!=prepared.commands.size():sw_last_error="SW_missing_texture";return false
	return SERender.draw_commands(self,commands,tint)

func semantic_mining_layers(motion: Dictionary) -> Dictionary:
	if not _sw_domain("hero",motion.get("vector",facing),str(motion.get("equipment_kind","")),47,int(motion.get("equipment_tier",-1))):return super.semantic_mining_layers(motion)
	if not active_mining_contact.get("allowed",false):return {}
	var target: Dictionary={}
	for resource: Dictionary in world.resources:
		if str(resource.id)==str(active_mining_contact.get("resource_id","")):target=resource;break
	if target.is_empty() or Game.removed.has(target.id) or Vector2(target.pos)!=Vector2(active_mining_contact.resource_position):return {}
	var target_y: float=mineral_sort_position(target).y
	if target_y<=hero.y:return {}
	var prepared: Dictionary=_sw_pose(hero)
	if not prepared.get("valid",false):return {}
	var commands: Array[Dictionary]=SERender.resolve_commands(prepared.commands,Callable(sw_source,"texture"))
	if commands.size()!=prepared.commands.size():sw_last_error="SW_missing_partition_texture";return {}
	var partition: Dictionary=SERender.world_partition(commands,hero.y,target_y)
	return partition if partition.split else {}

func mining8_pose_snapshot() -> Dictionary:
	var result: Dictionary=super.mining8_pose_snapshot()
	if _sw_domain("hero",tool_action_facing,"pickaxe",47,action_equipment_tier):
		result["pose"]=_sw_pose(hero);result["equipment"]=sw_source.equipment.duplicate(true);result["mode"]="approved_SW03_K2_only"
	result["last_error"]=str(result.get("last_error",""))+sw_last_error
	result["cycle_accepted"]=false
	return result

func mining8_source_snapshot() -> Dictionary:
	var result: Dictionary=super.mining8_source_snapshot()
	result["SW03"]=sw_source.snapshot() if sw_source!=null else {"valid":false,"error":"uninitialized_SW_source"}
	result["valid"]=bool(result.get("valid",false)) and bool(result.SW03.get("valid",false))
	return result

func _observe_image(path: String) -> Image:
	var image: Image=sw_source.source_image(path) if sw_source!=null else null
	return image if image!=null else super._observe_image(path)

func _fx_at_contact(resource: Dictionary) -> Dictionary:
	if actor_direction(tool_action_facing)!="down_left":return super._fx_at_contact(resource)
	if not _sw_domain("hero",tool_action_facing,"pickaxe",47,action_equipment_tier):return {"valid":false,"witness":false,"reason_code":"PresentationRefused:outside_SW03_K2"}
	# Fresh event preparation, independent of diagnostic8/draw snapshots.
	var prepared: Dictionary=_sw_pose(hero)
	var geometry: Dictionary=tile_resource_pose(resource)
	if not prepared.get("valid",false) or not geometry.get("valid",false):return {"valid":false,"witness":false,"reason_code":"PresentationRefused:SW_context"}
	var commands: Array[Dictionary]=SERender.resolve_commands(prepared.commands,Callable(sw_source,"texture"))
	if commands.size()!=prepared.commands.size():return {"valid":false,"witness":false,"reason_code":"PresentationRefused:SW_resolve"}
	var partition: Dictionary=SERender.world_partition(commands,hero.y,float(geometry.sort_position.y))
	if not partition.split:return {"valid":false,"witness":false,"reason_code":"PresentationRefused:SW_sort_plane"}
	var head: Dictionary=diagnostic8.heads["down_left"].duplicate(true)
	var surface: Dictionary={"source":ROCK,"source_sha256":ROCK_SHA,"variant_id":"copper_2x2_large01_take02","native_canvas":Vector2(80,80),"shadow_policy":"authored_source_has_no_shadow_layer","excluded_native_rects":[]}
	var witness: Dictionary=_pixel_observer.evaluate(commands,geometry,Callable(self,"_observe_image"),head,surface,prepared.working_edge)
	witness["pose_freshly_prepared_at_hit"]=true;witness["body_source_mode"]="approved_SW03_K2_only";witness["direction"]="down_left";witness["elapsed"]=tool_timeline_elapsed();witness["intent"]=active_work_intent.duplicate(true)
	return witness

func resolve_resource_hit(resource: Dictionary,strength: int=-1,energy_cost: float=4.0,impact_point: Vector2=Vector2.INF) -> bool:
	if not _sw_domain("hero",tool_action_facing,"pickaxe",47,action_equipment_tier):return super.resolve_resource_hit(resource,strength,energy_cost,impact_point)
	var witness: Dictionary=_fx_at_contact(resource)
	var replacement: Vector2=witness.point if witness.get("witness",false) else Vector2.INF
	var hp_before: int=Game.get_resource_hp(str(resource.id),int(resource.get("hp",2)))
	var energy_before: float=Game.energy
	var marks_before: int=contact_marks.size()
	# Parent8 SW is inactive for S/SE branches: native Game callback ONCE.
	# Parent records genuine hit before/after; only impact presentation changes.
	var success: bool=super.resolve_resource_hit(resource,strength,energy_cost,replacement)
	fx_events.append({"schema":PixelObserver.SCHEMA,"is_gate":false,"publication":false,"success":success,"original_impact_point":impact_point,"replacement":replacement,"PresentationRefused":not witness.get("witness",false),"witness":witness,"hp_before":hp_before,"hp_after":Game.get_resource_hp(str(resource.id),int(resource.get("hp",2))),"energy_before":energy_before,"energy_after":Game.energy,"marks_before":marks_before,"marks_after":contact_marks.size(),"strength":strength,"energy_cost":energy_cost,"geometry":tile_resource_pose(resource),"scope":"SW03 K2 presentation only; R2/damage/cost/native token unchanged."})
	return success
