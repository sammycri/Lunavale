extends "res://tests/review_main_r2_se_materials01.gd"
const Diagnostic8=preload("res://scripts/review/mining8_contact_diagnostic01.gd")
const S8Source=preload("res://scripts/review/mining_s_cycle_source01.gd")
const S8Materials=preload("res://scripts/review/mining_s_materials_source01.gd")
var s8_source=S8Source.new()
var s8_material_source: RefCounted
var s8_last_error:=""
var s8_last_pipeline:=""
var s8_draw_count:=0
var s8_cpu_images: Dictionary={}
var diagnostic8=Diagnostic8.new()
var mining8_hit_events: Array[Dictionary]=[]

var sources8_initialized:=false
var sources8_initialization: Dictionary={}

func _ready() -> void:
	# Scene.instantiate()+set_script() left an _init-only shelf Nil in run01.
	# Bootstrap only after member initialization and BEFORE normal Main._ready.
	var startup8: Dictionary=initialize_mining8_sources()
	if not startup8.get("valid",false):
		push_error("MINING8 source initialization refused: "+JSON.stringify(startup8))
		return
	super._ready()

func initialize_mining8_sources() -> Dictionary:
	if sources8_initialized:return sources8_initialization.duplicate(true)
	# Never replace a non-null invalid shelf or reread to conceal source errors.
	if se_source==null:se_source=SECache.new()
	if material_source==null:material_source=Materials.new(se_source)
	if s8_source==null:s8_source=S8Source.new()
	if s8_material_source==null:s8_material_source=S8Materials.new(s8_source)
	if diagnostic8==null:diagnostic8=Diagnostic8.new()
	var s_status8: Dictionary=_source_status8(s8_material_source,"S")
	var se_status8: Dictionary=_source_status8(material_source,"SE")
	var d_status8: Dictionary=_source_status8(diagnostic8,"diagnostic")
	var okay8: bool=bool(s_status8.get("valid",false)) and bool(se_status8.get("valid",false)) and bool(d_status8.get("valid",false))
	sources8_initialization={"valid":okay8,"S":s_status8,"SE":se_status8,"diagnostic":d_status8,"stage":"before_normal_Main_ready","reason_code":"" if okay8 else "source_initialization_failed"}
	sources8_initialized=okay8
	return sources8_initialization.duplicate(true)

func _source_status8(shelf8: RefCounted,name8: String) -> Dictionary:
	if shelf8==null or not shelf8.has_method("snapshot"):return {"valid":false,"error":"uninitialized_cache:"+name8,"present":false}
	var raw8: Variant=shelf8.snapshot()
	if not raw8 is Dictionary:return {"valid":false,"error":"snapshot_not_dictionary:"+name8,"present":true}
	return raw8.duplicate(true)

func _s8_active(id: String,view: Vector2,family: String,height: float,tier: int) -> bool:
	# Selection is intentionally absent. A committed gesture owns its material.
	return id=="hero" and family=="pickaxe" and actor_direction(view)=="down" and height==47.0 and tier>=0 and tier<4 and active_mining_family!=null and tool_action_timer>0 and active_work_intent.get("tier") is int and int(active_work_intent.tier)==tier and action_equipment_tier==tier

func _s8_pose(at: Vector2) -> Dictionary:
	var tier: int=int(active_work_intent.get("tier",-1))
	if not _s8_active("hero",tool_action_facing,"pickaxe",47,tier):return {"valid":false,"reason_code":"captured_material_domain_mismatch"}
	var pose: Dictionary=s8_material_source.pose(S8Source.Authored.key_for_elapsed(tool_timeline_elapsed()),at,tier)
	if not pose.get("valid",false):s8_last_error=str(pose.get("reason_code","invalid_material_pose"))
	return pose

func draw_semantic_action(id: String,at: Vector2,view: Vector2,family: String,phase: float,height: float=47.0,tint: Color=Color.WHITE,tier: int=0,allow_pending: bool=false) -> bool:
	if not _s8_active(id,view,family,height,tier):return super.draw_semantic_action(id,at,view,family,phase,height,tint,tier,allow_pending)
	var pose: Dictionary=_s8_pose(at)
	if not pose.get("valid",false):return false
	var commands: Array[Dictionary]=SERender.resolve_commands(pose.commands,Callable(s8_material_source,"texture"))
	if commands.size()!=pose.commands.size():s8_last_error="missing_material_texture";return false
	var okay: bool=SERender.draw_commands(self,commands,tint)
	s8_last_pipeline="four_material_captured_tier_prepare_cached_resolve_draw"
	if okay:s8_draw_count+=1
	return okay

func semantic_mining_layers(motion: Dictionary) -> Dictionary:
	var view: Vector2=motion.get("vector",facing)
	if not _s8_active("hero",view,str(motion.get("equipment_kind","")),47,int(motion.get("equipment_tier",-1))):return super.semantic_mining_layers(motion)
	if not active_mining_contact.get("allowed",false):return {}
	var target: Dictionary={}
	for resource: Dictionary in world.resources:
		if str(resource.id)==str(active_mining_contact.get("resource_id","")):target=resource;break
	if target.is_empty() or Game.removed.has(target.id) or Vector2(target.pos)!=Vector2(active_mining_contact.resource_position):return {}
	var target_y: float=mineral_sort_position(target).y
	if target_y<=hero.y:return {}
	var pose: Dictionary=_s8_pose(hero)
	if not pose.get("valid",false):return {}
	var commands: Array[Dictionary]=SERender.resolve_commands(pose.commands,Callable(s8_material_source,"texture"))
	if commands.size()!=pose.commands.size():s8_last_error="missing_material_texture";return {}
	var partition: Dictionary=SERender.world_partition(commands,hero.y,target_y)
	s8_last_pipeline="four_material_captured_tier_prepare_cached_resolve_world_partition"
	return partition if partition.split else {}

func _fx_at_contact(resource: Dictionary) -> Dictionary:
	var tier: int=int(active_work_intent.get("tier",-1))
	if actor_direction(tool_action_facing)!="down":return super._fx_at_contact(resource)
	if not _s8_active("hero",tool_action_facing,"pickaxe",47,tier) or active_mining_family.key_for_elapsed(tool_timeline_elapsed())!=2:return {"valid":false,"witness":false,"reason_code":"PresentationRefused:unreviewed_material_view_or_key"}
	var head: Dictionary=s8_material_source.head(tier)
	if head.is_empty() or FileAccess.get_sha256(ROCK)!=ROCK_SHA:return {"valid":false,"witness":false,"reason_code":"PresentationRefused:material_or_rock_source"}
	var prepared: Dictionary=_s8_pose(hero)
	if not prepared.get("valid",false):return {"valid":false,"witness":false,"reason_code":"PresentationRefused:material_prepare"}
	var pose: Dictionary=tile_resource_pose(resource)
	if not pose.get("valid",false):return {"valid":false,"witness":false,"reason_code":"PresentationRefused:resource_source"}
	var commands: Array[Dictionary]=SERender.resolve_commands(prepared.commands,Callable(s8_material_source,"texture"))
	if commands.size()!=prepared.commands.size():return {"valid":false,"witness":false,"reason_code":"PresentationRefused:resolve_s8_material_sources"}
	var partition: Dictionary=SERender.world_partition(commands,hero.y,float(pose.sort_position.y))
	if not partition.split:return {"valid":false,"witness":false,"reason_code":"PresentationRefused:unreviewed_sort_plane"}
	var surface: Dictionary={"source":ROCK,"source_sha256":ROCK_SHA,"variant_id":"copper_2x2_large01_take02","native_canvas":Vector2(80,80),"shadow_policy":"authored_source_has_no_shadow_layer","excluded_native_rects":[]}
	var witness: Dictionary=_pixel_observer.evaluate(commands,pose,Callable(self,"_observe_image"),head,surface,prepared.working_edge)
	witness["pose_freshly_prepared_at_hit"]=true;witness["body_source_mode"]="S5_full_cycle_K2"
	witness["direction"]="down";witness["elapsed"]=tool_timeline_elapsed();witness["intent"]=active_work_intent.duplicate(true)
	witness["captured_tier"]=tier;witness["display_tier"]=tier;witness["material"]=S8Materials.MATERIALS[tier];witness["metal_palette"]=head.metal_rgba32.duplicate()
	return witness

func _observe_image(path: String) -> Image:
	var image: Image=s8_material_source.source_image(path)
	if image!=null:return image
	# Own S body layers are not in the SE shelf. Preserve the accepted fresh FX
	# path with a separate pinned CPU-image cache, never diagnostic witness data.
	if s8_material_source.authority.has(path):
		if not s8_cpu_images.has(path):
			if FileAccess.get_sha256(path)!=str(s8_material_source.authority[path].sha256):s8_last_error="S_CPU_source_changed:"+path;return null
			var loaded:=Image.new()
			if loaded.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:s8_last_error="S_CPU_PNG_decode:"+path;return null
			s8_cpu_images[path]=loaded
		return s8_cpu_images[path]
	return super._observe_image(path)

func resolve_resource_hit(resource: Dictionary,strength: int=-1,energy_cost: float=4.0,impact_point: Vector2=Vector2.INF) -> bool:
	if not _s8_active("hero",tool_action_facing,"pickaxe",47,action_equipment_tier):
		# Diagnostic observer never controls this branch or its impact argument.
		var other_before8: Dictionary=_mining8_before_hit(resource,strength,energy_cost,impact_point)
		var success8: bool=super.resolve_resource_hit(resource,strength,energy_cost,impact_point)
		_mining8_after_hit(other_before8,resource,success8)
		return success8
	var before8: Dictionary=_mining8_before_hit(resource,strength,energy_cost,impact_point)
	# Fresh accepted S witness; never reuse mining8 diagnostic draw/cache output.
	var witness: Dictionary=_fx_at_contact(resource)
	var replacement: Vector2=witness.point if witness.get("witness",false) else Vector2.INF
	var hp_before: int=Game.get_resource_hp(str(resource.id),int(resource.get("hp",2)))
	var energy_before: float=Game.energy
	var marks_before: int=contact_marks.size()
	# Parent SE branch is inactive for S, so its super path reaches native Main
	# exactly once; no second witness or duplicate resource_action_result.
	var success: bool=super.resolve_resource_hit(resource,strength,energy_cost,replacement)
	fx_events.append({"schema":PixelObserver.SCHEMA,"is_gate":false,"publication":false,"success":success,"original_impact_point":impact_point,"replacement":replacement,"PresentationRefused":not witness.get("witness",false),"witness":witness,"hp_before":hp_before,"hp_after":Game.get_resource_hp(str(resource.id),int(resource.get("hp",2))),"energy_before":energy_before,"energy_after":Game.energy,"marks_before":marks_before,"marks_after":contact_marks.size(),"strength":strength,"energy_cost":energy_cost,"geometry":tile_resource_pose(resource),"scope":"Fresh accepted S presentation only; R2 whole-cell native hit remains independent."})
	_mining8_after_hit(before8,resource,success)
	return success


func mining8_pose_snapshot() -> Dictionary:
	if active_mining_family==null or tool_action_timer<=0 or active_work_intent.get("family","")!="pickaxe":return {"enabled":false,"publication":false,"mode":"normal_idle","last_error":s8_last_error+se_last_error}
	var direction8: String=actor_direction(tool_action_facing)
	var tier8: int=int(active_work_intent.get("tier",-1))
	var motion8: Dictionary=motion_snapshot()
	var elapsed8: float=tool_timeline_elapsed()
	var key8: int=active_mining_family.key_for_elapsed(elapsed8)
	var pose8: Dictionary={}
	var source_key8: int=key8
	var mode8: String="literal_published_normal"
	var equipment8: Dictionary={}
	if _s8_active("hero",tool_action_facing,"pickaxe",47,tier8):
		pose8=_s8_pose(hero);source_key8=S8Source.Authored.key_for_elapsed(elapsed8);mode8="accepted_S5"
	elif _se_cycle_active("hero",tool_action_facing,"pickaxe",47,tier8):
		pose8=_se_cycle_pose(hero);source_key8=SECache.Authored.key_for_elapsed(elapsed8);mode8="accepted_SE5"
	else:
		var resolved8: Dictionary=semantic_action_pose("hero",hero,tool_action_facing,"pickaxe",float(motion8.phase),47,tier8,false)
		pose8=resolved8.get("prepared",{})
		equipment8=resolved8.get("equipment",{})
	return {"enabled":true,"mode":mode8,"direction":direction8,"elapsed":elapsed8,"native_key":key8,"source_key":source_key8,"duration":tool_timeline_duration(),"contact_seconds":tool_timeline_contact(),"captured_tier":tier8,"selected_tier":Game.equipment,"intent":active_work_intent.duplicate(true),"pose":pose8,"equipment":equipment8,"last_error":s8_last_error+se_last_error,"publication":false}

func mining8_pixel_observation(resource: Dictionary) -> Dictionary:
	var display8: Dictionary=mining8_pose_snapshot()
	if not display8.enabled or int(display8.native_key)!=2:return {"enabled":false,"scope":"Only actual K2 has a K2 head definition"}
	var geometry8: Dictionary=tile_resource_pose(resource)
	var applied8: Dictionary=semantic_mining_layers(motion_snapshot())
	return diagnostic8.observe(str(display8.direction),display8.pose,geometry8,applied8,hero.y)

func mining8_source_snapshot() -> Dictionary:
	# Snapshot is observational and fail-closed; it never silently bootstraps.
	var s_status8: Dictionary=_source_status8(s8_material_source,"S")
	var se_status8: Dictionary=_source_status8(material_source,"SE")
	var d_status8: Dictionary=_source_status8(diagnostic8,"diagnostic")
	return {"valid":sources8_initialized and bool(s_status8.get("valid",false)) and bool(se_status8.get("valid",false)) and bool(d_status8.get("valid",false)),"initialized_before_Main_ready":sources8_initialized,"initialization":sources8_initialization.duplicate(true),"S":s_status8,"SE":se_status8,"diagnostic":d_status8,"no_R8_Main_inheritance":true,"publication":false}

func _mining8_before_hit(resource: Dictionary,strength: int,cost: float,impact: Vector2) -> Dictionary:
	return {"direction":actor_direction(tool_action_facing),"elapsed":tool_timeline_elapsed(),"intent":active_work_intent.duplicate(true),"strength":strength,"cost":cost,"impact_argument":impact,"hp_before":Game.get_resource_hp(str(resource.id),int(resource.get("hp",2))),"energy_before":Game.energy,"marks_before":contact_marks.size(),"resource_id":str(resource.id),"fresh_K2_diagnostic":mining8_pixel_observation(resource),"native_preview":active_mining_contact.duplicate(true),"diagnostic_has_gameplay_authority":false}

func _mining8_after_hit(before8: Dictionary,resource: Dictionary,success8: bool) -> void:
	before8["success"]=success8
	before8["hp_after"]=Game.get_resource_hp(str(resource.id),int(resource.get("hp",2)))
	before8["energy_after"]=Game.energy
	before8["marks_after"]=contact_marks.size()
	before8["geometry_after"]=tile_resource_pose(resource)
	mining8_hit_events.append(before8)
