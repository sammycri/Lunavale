extends "res://scripts/main.gd"
## Isolated R2/partial-step/SE02 K2 diagnostic. Never normal publication.
## No inheritance from R8 Main; own R2 schema, actual committed native binding.
const RangeR2=preload("res://scripts/review/cell_reach_r2.gd")
const PartialWorld=preload("res://scripts/review/world_partial_step01.gd")
const SECache=preload("res://scripts/review/mining_se02_still_source.gd")
const SERender=preload("res://scripts/semantic_renderer.gd")
const PixelObserver=preload("res://scripts/review/contact_fx_witness.gd")
const ROCK="res://assets/art/tile_resources_v1/large_family01/copper_2x2/take02/source.png"
const ROCK_SHA="23d03a8ba3aa15884fa96380487502bec368d1243af687cadfee5c56d7a8b93f"
var _r2_binding: Dictionary={}
var _r2_admission: Dictionary={}
var _r2_admitting:=false
var se_source=SECache.new()
var se_last_error:=""
var se_last_pipeline:=""
var se_draw_count:=0
var _pixel_observer=PixelObserver.new()
var _rock_image: Image=null

func create_world() -> ValeWorld:
	return PartialWorld.new()

func begin_tool_action(action_name: String,pending: Dictionary) -> bool:
	if action_name!="hero_pickaxe":return super.begin_tool_action(action_name,pending)
	var previous: Dictionary=_r2_binding
	var requested_pointer: Vector2=pointer_work_point
	var candidate: Dictionary=pending.get("intent",work_intent("pickaxe"))
	# Admission exists only during the synchronous super call. Main invokes its
	# virtual mining_preview after assigning active_work_intent, before return.
	_r2_admission=RangeR2.capture(candidate,requested_pointer)
	_r2_admitting=true
	var began: bool=super.begin_tool_action(action_name,pending)
	# Commit from Main's ACTUAL immutable intent, not a reconstructed next intent.
	if began:_r2_binding=RangeR2.capture(active_work_intent,requested_pointer)
	else:_r2_binding=previous
	_r2_admission={}
	_r2_admitting=false
	return began

func mining_preview(intent: Dictionary={}) -> Dictionary:
	var native: Dictionary=active_work_intent if intent.is_empty() and not active_work_intent.is_empty() else work_intent("pickaxe") if intent.is_empty() else intent
	var status: Dictionary=r2_snapshot(native)
	if not status.get("eligible",false):return {}
	return super.mining_preview(native)

func mining_target_cell_snapshot() -> Dictionary:
	if not started or ui.modal or (active_work_intent.is_empty() and tool!=3) or (not active_work_intent.is_empty() and active_work_intent.get("family","")!="pickaxe"):return {}
	var status: Dictionary=r2_snapshot()
	if not status.rect.has_area():return {}
	return {"cell":status.cell,"rect":status.rect.grow(-1),"tint":Color("d2bd77") if status.eligible else Color("a27373"),"eligible":status.eligible,"reason_code":status.reason_code,"review_only":true}

func r2_snapshot(intent: Dictionary={}) -> Dictionary:
	var native: Dictionary=active_work_intent if intent.is_empty() and not active_work_intent.is_empty() else work_intent("pickaxe") if intent.is_empty() else intent
	if not active_work_intent.is_empty():
		var binding: Dictionary={}
		var stage:=""
		# Current admission wins over an old binding even after a new game resets
		# sequence/origin to values identical to a prior session.
		if _r2_admitting and RangeR2.matches(_r2_admission,native,hero,world.region):
			binding=_r2_admission;stage="synchronous_admission"
		elif RangeR2.matches(_r2_binding,native,hero,world.region):
			binding=_r2_binding;stage="committed_actual_native_intent"
		if binding.is_empty():
			var refused: Dictionary=RangeR2.denied("active_binding_mismatch");refused.binding_active=false
			return refused
		var frozen: Dictionary=binding.decision.duplicate(true);frozen.binding_active=true;frozen.binding_stage=stage
		return frozen
	var live: Dictionary=RangeR2.assess(native,pointer_work_point);live.binding_active=false;live.binding_stage="live_preview"
	return live

func r2_binding_snapshot() -> Dictionary:
	return {"committed":_r2_binding.duplicate(true),"admission":_r2_admission.duplicate(true),"admitting":_r2_admitting,"native_intent":active_work_intent.duplicate(true),"publication":false}

func _se02_active(id: String,view: Vector2,family: String,height: float,tier: int) -> bool:
	return id=="hero" and family=="pickaxe" and actor_direction(view)=="down_right" and height==47.0 and tier==0 and action_equipment_tier==0 and active_work_intent.get("tier") is int and active_work_intent.tier==0 and active_mining_family!=null and tool_action_timer>0 and active_mining_family.key_for_elapsed(tool_timeline_elapsed())==2

func _se02_pose(at: Vector2) -> Dictionary:
	var result: Dictionary=se_source.pose(at)
	if not result.get("valid",false):se_last_error=str(result.get("reason_code","source_prepare"))
	return result

func draw_semantic_action(id: String,at: Vector2,view: Vector2,family: String,phase: float,height: float=47.0,tint: Color=Color.WHITE,tier: int=0,allow_pending: bool=false) -> bool:
	if not _se02_active(id,view,family,height,tier):return super.draw_semantic_action(id,at,view,family,phase,height,tint,tier,allow_pending)
	var pose: Dictionary=_se02_pose(at)
	if not pose.get("valid",false):return false
	var commands: Array[Dictionary]=SERender.resolve_commands(pose.commands,Callable(se_source,"texture"))
	if commands.size()!=pose.commands.size():se_last_error="missing_cached_SE_texture";return false
	var okay: bool=SERender.draw_commands(self,commands,tint)
	se_last_pipeline="SE02_still_prepare_cached_resolve_draw"
	if okay:se_draw_count+=1
	return okay

func semantic_mining_layers(motion: Dictionary) -> Dictionary:
	if not _se02_active("hero",motion.get("vector",facing),str(motion.get("equipment_kind","")),47,int(motion.get("equipment_tier",-1))):return super.semantic_mining_layers(motion)
	if not active_mining_contact.get("allowed",false):return {}
	var target: Dictionary={}
	for resource: Dictionary in world.resources:
		if str(resource.id)==str(active_mining_contact.get("resource_id","")):target=resource;break
	if target.is_empty() or Game.removed.has(target.id) or Vector2(target.pos)!=Vector2(active_mining_contact.resource_position):return {}
	var target_y: float=mineral_sort_position(target).y
	if target_y<=hero.y:return {}
	var pose: Dictionary=_se02_pose(hero)
	if not pose.get("valid",false):return {}
	var commands: Array[Dictionary]=SERender.resolve_commands(pose.commands,Callable(se_source,"texture"))
	if commands.size()!=pose.commands.size():se_last_error="missing_cached_SE_texture";return {}
	var partition: Dictionary=SERender.world_partition(commands,hero.y,target_y)
	se_last_pipeline="SE02_still_prepare_cached_resolve_world_partition"
	return partition if partition.split else {}

func se02_still_snapshot() -> Dictionary:
	var enabled: bool=_se02_active("hero",tool_action_facing,"pickaxe",47,action_equipment_tier)
	return {"enabled":enabled,"publication":false,"contact_still_only":true,"cycle_accepted":false,"mechanical_tier":int(active_work_intent.get("tier",-1)),"actual_key":active_mining_family.key_for_elapsed(tool_timeline_elapsed()) if active_mining_family!=null else -1,"actual_elapsed":tool_timeline_elapsed() if active_mining_family!=null else -1.0,"native_intent":active_work_intent.duplicate(true),"pose":_se02_pose(hero) if enabled else {},"last_error":se_last_error,"last_pipeline":se_last_pipeline,"draw_count":se_draw_count,"source":se_source.snapshot(),"scope":"Diagnostic SE starter K2 only. K0/K1/K3/K4 literal normal; no cycle transition acceptance."}

func _observe_image(path: String) -> Image:
	if path==ROCK:
		if _rock_image==null:
			if FileAccess.get_sha256(ROCK)!=ROCK_SHA:return null
			var image:=Image.new()
			if image.load_png_from_buffer(FileAccess.get_file_as_bytes(ROCK))!=OK:return null
			_rock_image=image
		return _rock_image
	return se_source.source_image(path)

func se02_pixel_observation(resource: Dictionary) -> Dictionary:
	if not _se02_active("hero",tool_action_facing,"pickaxe",47,action_equipment_tier):return {"enabled":false,"scope":"Only authored SE02 K2 is observed"}
	# These observations have NO callback into damage, FX, motion or targeting.
	# Even no closed contact / a visible gap remains a retained diagnostic result.
	var prepared: Dictionary=_se02_pose(hero)
	var geometry: Dictionary=tile_resource_pose(resource)
	if not prepared.get("valid",false) or not geometry.get("valid",false):return {"enabled":true,"observer_context_valid":false,"reason":"pose_or_geometry"}
	var commands: Array[Dictionary]=SERender.resolve_commands(prepared.commands,Callable(se_source,"texture"))
	if commands.size()!=prepared.commands.size():return {"enabled":true,"observer_context_valid":false,"reason":"resolve_sources"}
	var head: Dictionary={"source":str(se_source.equipment.path),"source_sha256":str(se_source.authority[str(se_source.equipment.path)].sha256),"command_source":Rect2(80,0,40,33),"command_destination":Rect2(-14,-32,40,33),"rotation":2.2655346029916,"factor":47.0/56.0,"head_region":Rect2(88,10,13,9),"metal_rgba32":[0x242a2aff,0x49585dff,0x788c8fff,0xb9c8bdff]}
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
	return {"enabled":true,"observer_context_valid":true,"pose_freshly_prepared":true,"prepared":prepared,"feet":hero,"intrinsic_native_edge":prepared.native_working_edge,"rendered_landmark":prepared.working_edge,"head_definition":head,"surface_definition":surface,"resource_geometry":geometry,"closed_pixel_source_witness":witness,"visible_metal_pixels_after_own_actor":visible,"own_actor_hidden_metal_pixels":hidden,"actual_target_opaque_cover_pixels":target_covers,"surface_opaque_pixels":sm.size(),"nearest_closed_source_pixel_gap":sqrt(minimum) if is_finite(minimum) else null,"closest_pair_not_contact":closest,"actual_applied_partition":{"split":not applied.is_empty(),"behind":applied.get("behind",[]).size(),"foreground":applied.get("foreground",[]).size(),"sort_y":applied.get("sort_y",null)},"source_partition_if_target_bound":{"split":partition.get("split",false),"behind":partition.get("behind",[]).size(),"foreground":partition.get("foreground",[]).size(),"sort_y":partition.get("sort_y",null)},"target_drawn_after_unpartitioned_hero":target_drawn_after_unpartitioned_hero,"normal_FX_unchanged":contact_marks.duplicate(true),"observer_cache":_pixel_observer.cache_snapshot(),"logical_or_FX_authority":false,"general_world_occlusion_claim":false,"scope":"Read-only source metal/opaque rock/own-actor visibility/nearest-gap diagnostic; source witness is not final scene visibility. Actual partition and opaque target cover counts are separate. No movement, pose solve, damage or FX edits, even when a gap exists."}
