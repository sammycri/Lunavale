extends "res://tests/review_main_neighbor8_all8_starter01.gd"
## ONE contact-pose substitution only. Native neighbor8/context/HP/cost unchanged.
## Old SE keys0/1/3/4 remain literal, so this is NOT a new temporal cycle gate.
const ContactSource05 = preload("res://scripts/review/mining_se_contact_source05.gd")
var contact_source05: RefCounted

func _ready() -> void:
	var startup: Dictionary=initialize_mining8_sources()
	if not startup.get("valid",false):push_error("SE05 inherited source setup refused");return
	contact_source05=ContactSource05.new()
	if not contact_source05.valid:push_error("SE05 source refused:"+str(contact_source05.error));return
	# Private optical definition only. Frozen old definition file stays literal.
	# Source PNGs/tool geometry are verified before this metadata-only adaptation.
	diagnostic8.heads["down_right"]=contact_source05.head()
	for path: String in contact_source05.authority:
		if diagnostic8.pins.has(path) and diagnostic8.pins[path]!=contact_source05.authority[path].sha256:push_error("SE05 authority collision");return
		diagnostic8.pins[path]=str(contact_source05.authority[path].sha256)
	super._ready()

func _contact05_active() -> bool:
	return contact_source05!=null and _se_cycle_active("hero",tool_action_facing,"pickaxe",47,action_equipment_tier) and action_equipment_tier==0 and SECache.Authored.key_for_elapsed(tool_timeline_elapsed())==2

func _se_cycle_pose(at: Vector2,key: int=-1) -> Dictionary:
	var index: int=SECache.Authored.key_for_elapsed(tool_timeline_elapsed()) if key<0 else key
	if index!=2 or action_equipment_tier!=0 or not _se_cycle_active("hero",tool_action_facing,"pickaxe",47,action_equipment_tier):return super._se_cycle_pose(at,key)
	if contact_source05==null:return {"valid":false,"reason_code":"source05_unavailable"}
	var result: Dictionary=contact_source05.pose(at)
	if not result.get("valid",false):se_last_error=str(result.get("reason_code","SE05_prepare"))
	return result

func _contact05_texture(path: String) -> Texture2D:
	var found: Texture2D=contact_source05.texture(path) if contact_source05!=null else null
	return found if found!=null else material_source.texture(path)

func draw_semantic_action(id: String,at: Vector2,view: Vector2,family: String,phase: float,height: float=47.0,tint: Color=Color.WHITE,tier: int=0,allow_pending: bool=false) -> bool:
	if not _contact05_active() or id!="hero" or actor_direction(view)!="down_right" or family!="pickaxe" or height!=47.0 or tier!=0:return super.draw_semantic_action(id,at,view,family,phase,height,tint,tier,allow_pending)
	var prepared: Dictionary=_se_cycle_pose(at)
	if not prepared.get("valid",false):return false
	var commands: Array[Dictionary]=SERender.resolve_commands(prepared.commands,Callable(self,"_contact05_texture"))
	if commands.size()!=prepared.commands.size():se_last_error="SE05_resolve";return false
	return SERender.draw_commands(self,commands,tint)

func semantic_mining_layers(motion: Dictionary) -> Dictionary:
	if not _contact05_active():return super.semantic_mining_layers(motion)
	if not active_mining_contact.get("allowed",false):return {}
	var target: Dictionary={}
	for resource: Dictionary in world.resources:
		if str(resource.id)==str(active_mining_contact.get("resource_id","")):target=resource;break
	if target.is_empty() or Game.removed.has(target.id) or Vector2(target.pos)!=Vector2(active_mining_contact.resource_position):return {}
	var target_y: float=mineral_sort_position(target).y
	if target_y<=hero.y:return {}
	var prepared: Dictionary=_se_cycle_pose(hero)
	if not prepared.get("valid",false):return {}
	var commands: Array[Dictionary]=SERender.resolve_commands(prepared.commands,Callable(self,"_contact05_texture"))
	if commands.size()!=prepared.commands.size():se_last_error="SE05_partition_resolve";return {}
	var partition: Dictionary=SERender.world_partition(commands,hero.y,target_y)
	return partition if partition.split else {}

func mining8_pose_snapshot() -> Dictionary:
	var result: Dictionary=super.mining8_pose_snapshot()
	if _contact05_active():
		result["mode"]="candidate_SE_source05_contact_only"
		result["equipment"]=contact_source05.equipment.duplicate(true)
		result["native_Q25_work_point"]=active_work_intent.get("work_point",Vector2.INF)
		result["source_visual_edge_native"]=contact_source05.authored_edge
		result["new_temporal_cycle_claim"]=false
	return result

func mining8_source_snapshot() -> Dictionary:
	var result: Dictionary=super.mining8_source_snapshot()
	result["SE_source05"]=contact_source05.snapshot() if contact_source05!=null else {"valid":false,"error":"uninitialized_SE05"}
	result["valid"]=bool(result.get("valid",false)) and bool(result.SE_source05.get("valid",false))
	return result

func _observe_image(path: String) -> Image:
	var found: Image=contact_source05.source_image(path) if contact_source05!=null else null
	return found if found!=null else super._observe_image(path)

func _fx_at_contact(resource: Dictionary) -> Dictionary:
	if not _contact05_active():return super._fx_at_contact(resource)
	# Fresh preparation at the native event. Alpha/witness affects FX only.
	var prepared: Dictionary=_se_cycle_pose(hero,2)
	var geometry: Dictionary=tile_resource_pose(resource)
	if not prepared.get("valid",false) or not geometry.get("valid",false):return {"valid":false,"witness":false,"reason_code":"PresentationRefused:context"}
	var commands: Array[Dictionary]=SERender.resolve_commands(prepared.commands,Callable(self,"_contact05_texture"))
	if commands.size()!=prepared.commands.size():return {"valid":false,"witness":false,"reason_code":"PresentationRefused:source_resolution"}
	var partition: Dictionary=SERender.world_partition(commands,hero.y,float(geometry.sort_position.y))
	if not partition.split:return {"valid":false,"witness":false,"reason_code":"PresentationRefused:sort_plane"}
	var surface: Dictionary={"source":ROCK,"source_sha256":ROCK_SHA,"variant_id":"copper_2x2_large01_take02","native_canvas":Vector2(80,80),"shadow_policy":"authored_source_has_no_shadow_layer","excluded_native_rects":[]}
	var witness: Dictionary=_pixel_observer.evaluate(commands,geometry,Callable(self,"_observe_image"),contact_source05.head(),surface,prepared.working_edge)
	witness["pose_freshly_prepared_at_hit"]=true;witness["body_source_mode"]="SE_source05_contact_only"
	witness["direction"]="down_right";witness["elapsed"]=tool_timeline_elapsed();witness["intent"]=active_work_intent.duplicate(true)
	witness["captured_tier"]=0;witness["display_tier"]=0;witness["material"]="starter"
	witness["native_Q25_work_point"]=active_work_intent.get("work_point",Vector2.INF)
	witness["source_visual_edge_native"]=prepared.native_working_edge
	return witness
