extends "res://tests/review_main_r2_se_cycle01.gd"
## Own SE four-material successor; accepted R2/World/bindings inherited literally.
## A committed native intent owns its material independently of selected tier.
const Materials=preload("res://scripts/review/mining_se_materials_source01.gd")
var material_source: RefCounted

func _init() -> void:material_source=Materials.new(se_source)

func _se_cycle_active(id: String,view: Vector2,family: String,height: float,tier: int) -> bool:
	return id=="hero" and family=="pickaxe" and actor_direction(view)=="down_right" and height==47.0 and tier>=0 and tier<4 and active_mining_family!=null and tool_action_timer>0 and active_work_intent.get("tier") is int and int(active_work_intent.tier)==tier and action_equipment_tier==tier

func _se_cycle_pose(at: Vector2,key: int=-1) -> Dictionary:
	var tier: int=int(active_work_intent.get("tier",-1))
	if not _se_cycle_active("hero",tool_action_facing,"pickaxe",47,tier):return {"valid":false,"reason_code":"captured_material_domain_mismatch"}
	var index: int=SECache.Authored.key_for_elapsed(tool_timeline_elapsed()) if key<0 else key
	var result: Dictionary=material_source.pose(index,at,tier)
	if not result.get("valid",false):se_last_error=str(result.get("reason_code","invalid_material_pose"))
	return result


func draw_semantic_action(id: String,at: Vector2,view: Vector2,family: String,phase: float,height: float=47.0,tint: Color=Color.WHITE,tier: int=0,allow_pending: bool=false) -> bool:
	if not _se_cycle_active(id,view,family,height,tier):return super.draw_semantic_action(id,at,view,family,phase,height,tint,tier,allow_pending)
	var pose: Dictionary=_se_cycle_pose(at)
	if not pose.get("valid",false):return false
	var commands: Array[Dictionary]=SERender.resolve_commands(pose.commands,Callable(material_source,"texture"))
	if commands.size()!=pose.commands.size():se_last_error="missing_cached_SE_cycle_texture";return false
	var okay: bool=SERender.draw_commands(self,commands,tint)
	se_last_pipeline="SE_four_material_captured_tier_prepare_cached_resolve_draw"
	if okay:se_draw_count+=1
	return okay

func semantic_mining_layers(motion: Dictionary) -> Dictionary:
	if not _se_cycle_active("hero",motion.get("vector",facing),str(motion.get("equipment_kind","")),47,int(motion.get("equipment_tier",-1))):return super.semantic_mining_layers(motion)
	if not active_mining_contact.get("allowed",false):return {}
	var target: Dictionary={}
	for resource: Dictionary in world.resources:
		if str(resource.id)==str(active_mining_contact.get("resource_id","")):target=resource;break
	if target.is_empty() or Game.removed.has(target.id) or Vector2(target.pos)!=Vector2(active_mining_contact.resource_position):return {}
	var target_y: float=mineral_sort_position(target).y
	if target_y<=hero.y:return {}
	var pose: Dictionary=_se_cycle_pose(hero)
	if not pose.get("valid",false):return {}
	var commands: Array[Dictionary]=SERender.resolve_commands(pose.commands,Callable(material_source,"texture"))
	if commands.size()!=pose.commands.size():se_last_error="missing_cached_SE_cycle_texture";return {}
	var partition: Dictionary=SERender.world_partition(commands,hero.y,target_y)
	se_last_pipeline="SE_four_material_captured_tier_prepare_cached_resolve_world_partition"
	return partition if partition.split else {}

func se_cycle_snapshot() -> Dictionary:
	var tier: int=int(active_work_intent.get("tier",-1))
	var enabled: bool=_se_cycle_active("hero",tool_action_facing,"pickaxe",47,tier)
	var elapsed: float=tool_timeline_elapsed() if enabled else -1.0
	return {"enabled":enabled,"publication":false,"contact_still_only":false,"cycle_accepted":false,"mechanical_tier":tier,"selected_tier":Game.equipment,"display_tier":tier if enabled else -1,"display_material":Materials.MATERIALS[tier] if enabled else "none","actual_key":active_mining_family.key_for_elapsed(elapsed) if enabled else -1,"source_key":SECache.Authored.key_for_elapsed(elapsed),"actual_elapsed":elapsed,"native_intent":active_work_intent.duplicate(true),"pose":_se_cycle_pose(hero) if enabled else {},"last_error":se_last_error,"last_pipeline":se_last_pipeline,"draw_count":se_draw_count,"source":material_source.snapshot(),"scope":"Only five own SE keys plus four published rigid tools, captured tier, no other views/publication."}

func _observe_image(path: String) -> Image:
	var image: Image=material_source.source_image(path)
	return image if image!=null else super._observe_image(path)

func se_cycle_pixel_observation(resource: Dictionary) -> Dictionary:
	if not _se_cycle_active("hero",tool_action_facing,"pickaxe",47,action_equipment_tier) or SECache.Authored.key_for_elapsed(tool_timeline_elapsed())!=2:return {"enabled":false,"scope":"Only full-cycle authored SE K2 is observed"}
	# These observations have NO callback into damage, FX, motion or targeting.
	# Even no closed contact / a visible gap remains a retained diagnostic result.
	var prepared: Dictionary=_se_cycle_pose(hero,2)
	var geometry: Dictionary=tile_resource_pose(resource)
	if not prepared.get("valid",false) or not geometry.get("valid",false):return {"enabled":true,"observer_context_valid":false,"reason":"pose_or_geometry"}
	var commands: Array[Dictionary]=SERender.resolve_commands(prepared.commands,Callable(material_source,"texture"))
	if commands.size()!=prepared.commands.size():return {"enabled":true,"observer_context_valid":false,"reason":"resolve_sources"}
	var tier: int=int(active_work_intent.get("tier",-1))
	var head: Dictionary=material_source.head(tier)
	var surface: Dictionary={"source":ROCK,"source_sha256":ROCK_SHA,"variant_id":"copper_2x2_large01_take02","native_canvas":Vector2(80,80),"shadow_policy":"authored_source_has_no_shadow_layer","excluded_native_rects":[]}
	var witness: Dictionary=_pixel_observer.evaluate(commands,geometry,Callable(self,"_observe_image"),head,surface,prepared.working_edge)
	var selected: Dictionary={}
	for command: Dictionary in commands:
		if command.kind=="equipment" and command.path==head.source and command.source==head.command_source and command.depth==10:selected=command
	var tool: Image=_pixel_observer._image(str(head.source),Callable(self,"_observe_image"))
	var rock: Image=_pixel_observer._image(ROCK,Callable(self,"_observe_image"))
	if selected.is_empty() or tool==null or rock==null:return {"enabled":true,"observer_context_valid":false,"reason":"source_definition"}
	var hm: Dictionary=_pixel_observer._head_mask(selected,head,tool)
	var sm: Dictionary=_pixel_observer._surface_mask(geometry.draw_rect,surface,rock)
	var closest: Dictionary={};var minimum:=INF;var visible:=0;var hidden:=0;var target_covers:=0
	var head_origin:=Vector2i(selected.origin);var surface_origin:=Vector2i(geometry.draw_rect.position)
	var applied: Dictionary=semantic_mining_layers(motion_snapshot())
	var target_drawn_after_unpartitioned_hero: bool=applied.is_empty() and float(geometry.sort_position.y)>hero.y
	for local: Vector2i in hm:
		var hp: Vector2i=local+head_origin
		var visibility: Dictionary=_pixel_observer._head_visible(hp,commands,selected,Callable(self,"_observe_image"))
		if not visibility.get("valid",false):return {"enabled":true,"observer_context_valid":false,"reason":"own_actor_occlusion"}
		if not visibility.visible:
			hidden+=1
			continue
		visible+=1
		if target_drawn_after_unpartitioned_hero and sm.has(hp-surface_origin):target_covers+=1
		for cell: Vector2i in sm:
			var rp: Vector2i=cell+surface_origin
			var dx: float=maxf(0,absf(float(hp.x-rp.x))-1);var dy: float=maxf(0,absf(float(hp.y-rp.y))-1)
			var squared: float=dx*dx+dy*dy
			if squared<minimum:
				minimum=squared
				var hc:=Vector2(hp)+Vector2(.5,.5);var rc:=Vector2(rp)+Vector2(.5,.5)
				closest={"head_world_pixel":hp,"rock_world_pixel":rp,"head_source_pixel":hm[local],"rock_source_pixel":sm[cell],"point_on_closed_head_cell":Vector2(clampf(rc.x,hp.x,hp.x+1),clampf(rc.y,hp.y,hp.y+1)),"point_on_closed_rock_cell":Vector2(clampf(hc.x,rp.x,rp.x+1),clampf(hc.y,rp.y,rp.y+1)),"scope":"Closest pair is a distance measurement; it is not an invented contact/FX point."}
	var partition: Dictionary=SERender.world_partition(commands,hero.y,float(geometry.sort_position.y))
	return {"enabled":true,"observer_context_valid":true,"pose_freshly_prepared":true,"prepared":prepared,"feet":hero,"intrinsic_native_edge":prepared.native_working_edge,"rendered_landmark":prepared.working_edge,"head_definition":head,"surface_definition":surface,"resource_geometry":geometry,"closed_pixel_source_witness":witness,"visible_metal_pixels_after_own_actor":visible,"own_actor_hidden_metal_pixels":hidden,"actual_target_opaque_cover_pixels":target_covers,"surface_opaque_pixels":sm.size(),"nearest_closed_source_pixel_gap":sqrt(minimum) if is_finite(minimum) else null,"closest_pair_not_contact":closest,"actual_applied_partition":{"split":not applied.is_empty(),"behind":applied.get("behind",[]).size(),"foreground":applied.get("foreground",[]).size(),"sort_y":applied.get("sort_y",null)},"source_partition_if_target_bound":{"split":partition.get("split",false),"behind":partition.get("behind",[]).size(),"foreground":partition.get("foreground",[]).size(),"sort_y":partition.get("sort_y",null)},"target_drawn_after_unpartitioned_hero":target_drawn_after_unpartitioned_hero,"presentation_FX":contact_marks.duplicate(true),"observer_cache":_pixel_observer.cache_snapshot(),"logical_or_FX_authority":false,"general_world_occlusion_claim":false,"scope":"Read-only source metal/opaque rock/own-actor visibility/nearest-gap diagnostic. Actual partition/target cover separate. This diagnostic never authorizes hits; contact FX calls its own fresh K2 preparation at event."}

func _fx_at_contact(resource: Dictionary) -> Dictionary:
	if not _se_cycle_active("hero",tool_action_facing,"pickaxe",47,action_equipment_tier) or SECache.Authored.key_for_elapsed(tool_timeline_elapsed())!=2:return {"valid":false,"witness":false,"reason_code":"PresentationRefused:not_SE_material_K2"}
	# Fresh source preparation at this hit event; never reuse a previous draw or
	# post-event diagnostic. No source alpha enters R2/admission/native targeting.
	var prepared: Dictionary=_se_cycle_pose(hero,2)
	var geometry: Dictionary=tile_resource_pose(resource)
	if not prepared.get("valid",false) or not geometry.get("valid",false):return {"valid":false,"witness":false,"reason_code":"PresentationRefused:context"}
	var commands: Array[Dictionary]=SERender.resolve_commands(prepared.commands,Callable(material_source,"texture"))
	if commands.size()!=prepared.commands.size():return {"valid":false,"witness":false,"reason_code":"PresentationRefused:source_resolution"}
	var partition: Dictionary=SERender.world_partition(commands,hero.y,float(geometry.sort_position.y))
	if not partition.split:return {"valid":false,"witness":false,"reason_code":"PresentationRefused:sort_plane"}
	var tier: int=int(active_work_intent.get("tier",-1))
	var definition: Dictionary=material_source.head(tier)
	if definition.is_empty():return {"valid":false,"witness":false,"reason_code":"PresentationRefused:material_definition"}
	var surface: Dictionary={"source":ROCK,"source_sha256":ROCK_SHA,"variant_id":"copper_2x2_large01_take02","native_canvas":Vector2(80,80),"shadow_policy":"authored_source_has_no_shadow_layer","excluded_native_rects":[]}
	var witness: Dictionary=_pixel_observer.evaluate(commands,geometry,Callable(self,"_observe_image"),definition,surface,prepared.working_edge)
	witness["pose_freshly_prepared_at_hit"]=true
	witness["body_source_mode"]="SE_full_cycle_source02_K2"
	witness["direction"]="down_right"
	witness["elapsed"]=tool_timeline_elapsed()
	witness["intent"]=active_work_intent.duplicate(true)
	witness["captured_tier"]=tier
	witness["display_tier"]=tier
	witness["material"]=Materials.MATERIALS[tier]
	witness["metal_palette"]=definition.metal_rgba32.duplicate()
	return witness
