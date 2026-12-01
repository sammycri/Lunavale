extends "res://tests/review_main_s5_fx_combined01.gd"
## New opt-in four-material successor. All accepted ancestors stay byte-exact.
const Materials=preload("res://scripts/review/mining_s_materials_source01.gd")
var material_source: RefCounted

func _init() -> void:material_source=Materials.new(cycle_source)

func _s5_active(id: String,view: Vector2,family: String,height: float,tier: int) -> bool:
	# Selection is intentionally absent. A committed gesture owns its material.
	return id=="hero" and family=="pickaxe" and actor_direction(view)=="down" and height==47.0 and tier>=0 and tier<4 and active_mining_family!=null and tool_action_timer>0 and active_work_intent.get("tier") is int and int(active_work_intent.tier)==tier and action_equipment_tier==tier

func _s5_pose(at: Vector2) -> Dictionary:
	var tier: int=int(active_work_intent.get("tier",-1))
	if not _s5_active("hero",tool_action_facing,"pickaxe",47,tier):return {"valid":false,"reason_code":"captured_material_domain_mismatch"}
	var pose: Dictionary=material_source.pose(Cycle.key_for_elapsed(tool_timeline_elapsed()),at,tier)
	if not pose.get("valid",false):cycle_last_error=str(pose.get("reason_code","invalid_material_pose"))
	return pose

func draw_semantic_action(id: String,at: Vector2,view: Vector2,family: String,phase: float,height: float=47.0,tint: Color=Color.WHITE,tier: int=0,allow_pending: bool=false) -> bool:
	if not _s5_active(id,view,family,height,tier):return super.draw_semantic_action(id,at,view,family,phase,height,tint,tier,allow_pending)
	var pose: Dictionary=_s5_pose(at)
	if not pose.get("valid",false):return false
	var commands: Array[Dictionary]=CycleRender.resolve_commands(pose.commands,Callable(material_source,"texture"))
	if commands.size()!=pose.commands.size():cycle_last_error="missing_material_texture";return false
	var okay: bool=CycleRender.draw_commands(self,commands,tint)
	cycle_last_pipeline="four_material_captured_tier_prepare_cached_resolve_draw"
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
	var commands: Array[Dictionary]=CycleRender.resolve_commands(pose.commands,Callable(material_source,"texture"))
	if commands.size()!=pose.commands.size():cycle_last_error="missing_material_texture";return {}
	var partition: Dictionary=CycleRender.world_partition(commands,hero.y,target_y)
	cycle_last_pipeline="four_material_captured_tier_prepare_cached_resolve_world_partition"
	return partition if partition.split else {}

func s5_cycle_snapshot() -> Dictionary:
	var tier: int=int(active_work_intent.get("tier",-1))
	var active: bool=_s5_active("hero",tool_action_facing,"pickaxe",47,tier)
	var elapsed: float=tool_timeline_elapsed() if active else -1.0
	return {"enabled":active,"review_only":true,"publication":false,"actual_elapsed":elapsed,"source_key":Cycle.key_for_elapsed(elapsed),"native_key":active_mining_family.key_for_elapsed(elapsed) if active else -1,"mechanical_tier":tier,"selected_tier":Game.equipment,"display_tier":tier if active else -1,"display_material":Materials.MATERIALS[tier] if active else "none","native_intent":active_work_intent.duplicate(true),"pose":_s5_pose(hero) if active else {},"last_pipeline":cycle_last_pipeline,"draw_count":cycle_draw_count,"last_error":cycle_last_error,"source":material_source.snapshot(),"scope":"Full S5 four own materials, selected tier cannot replace captured tier. All other views/actions normal. No publication."}

func _fx_texture(path: String) -> Texture2D:
	var texture: Texture2D=material_source.texture(path)
	return texture if texture!=null else super._fx_texture(path)

func _fx_source_image(path: String) -> Image:
	var image: Image=material_source.source_image(path)
	return image if image!=null else super._fx_source_image(path)

func _fx_at_contact(resource: Dictionary) -> Dictionary:
	var tier: int=int(active_work_intent.get("tier",-1))
	if actor_direction(tool_action_facing)!="down":
		# Preserve the accepted ancestor's separate starter witness path. Other
		# materials/views cannot borrow a starter mask from that ancestor.
		if tier==0:return super._fx_at_contact(resource)
		return {"valid":false,"witness":false,"reason_code":"PresentationRefused:unreviewed_other_view_material"}
	if not _s5_active("hero",tool_action_facing,"pickaxe",47,tier) or active_mining_family.key_for_elapsed(tool_timeline_elapsed())!=2:return {"valid":false,"witness":false,"reason_code":"PresentationRefused:unreviewed_material_view_or_key"}
	var head: Dictionary=material_source.head(tier)
	if head.is_empty() or FileAccess.get_sha256(FX_ROCK)!=FX_ROCK_SHA:return {"valid":false,"witness":false,"reason_code":"PresentationRefused:material_or_rock_source"}
	var prepared: Dictionary=_s5_pose(hero)
	if not prepared.get("valid",false):return {"valid":false,"witness":false,"reason_code":"PresentationRefused:material_prepare"}
	var pose: Dictionary=tile_resource_pose(resource)
	if not pose.get("valid",false):return {"valid":false,"witness":false,"reason_code":"PresentationRefused:resource_source"}
	var commands: Array[Dictionary]=CycleRender.resolve_commands(prepared.commands,Callable(self,"_fx_texture"))
	if commands.size()!=prepared.commands.size():return {"valid":false,"witness":false,"reason_code":"PresentationRefused:resolve_material_sources"}
	var partition: Dictionary=CycleRender.world_partition(commands,hero.y,float(pose.sort_position.y))
	if not partition.split:return {"valid":false,"witness":false,"reason_code":"PresentationRefused:unreviewed_sort_plane"}
	var surface: Dictionary={"source":FX_ROCK,"source_sha256":FX_ROCK_SHA,"variant_id":"copper_2x2_large01_take02","native_canvas":Vector2(80,80),"shadow_policy":"authored_source_has_no_shadow_layer","excluded_native_rects":[]}
	var witness: Dictionary=fx_witness.evaluate(commands,pose,Callable(self,"_fx_source_image"),head,surface,prepared.working_edge)
	witness["pose_freshly_prepared_at_hit"]=true;witness["body_source_mode"]="S5_full_cycle_K2"
	witness["direction"]="down";witness["elapsed"]=tool_timeline_elapsed();witness["intent"]=active_work_intent.duplicate(true)
	witness["captured_tier"]=tier;witness["display_tier"]=tier;witness["material"]=Materials.MATERIALS[tier];witness["metal_palette"]=head.metal_rgba32.duplicate()
	return witness
