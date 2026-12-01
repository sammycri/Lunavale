extends "res://tests/review_main_cell_reach_r8.gd"
## PROPOSED FILE, not registered while release80 is frozen.
## Contact-STILL review only. The actual family/intent/clock/tier remain native.
const AuthoredStill=preload("res://scripts/review/authored_contact_pose.gd")
const StillRenderer=preload("res://scripts/semantic_renderer.gd")
const StillMotion=preload("res://scripts/semantic_motion.gd")
const STILL_FIXTURE="res://assets/art/action_v6/mining_reach_pilot01/body/down/manual03/rig_still_pending01.json"
const STILL_FIXTURE_SHA="da9750d6de058b383169d8124ea2fb9248f3ab23e7533a03287472213f294430"
const STILL_PROFILE="res://assets/art/action_v6/mining_lunavale_family02/full_approved01/profile_approved01.json"
const STILL_PROFILE_SHA="fca2d75ca6387a7f968bec3388907cdaf00d1b24a3a83be9cc3dcb16c85682ae"
const STILL_LAYER_PINS={"res://assets/art/action_v6/mining_reach_pilot01/body/down/manual03/render02/body_base.png":"5e54412d0e4fa3ec2a7faa38ac845504f32fdc071c4d4919ee78a0bc6284ca18","res://assets/art/action_v6/mining_reach_pilot01/body/down/manual03/render02/hands_front.png":"9e380d3cd9a373347e07a6aada595067709edaebfd5d0f402e5d6c9f827d1933"}
const DISPLAY_MATERIALS=["starter","copper","iron","lunar"]
var review_display_material:=0 # Only a source bitmap choice, NEVER Game.equipment.
var _still_raw: Dictionary={}
var _still_profile: Dictionary={}
var still_last_error:=""
var still_last_pipeline:=""
var still_draw_count:=0

func _s03_active(id: String,view: Vector2,family: String,height: float) -> bool:
	return id=="hero" and family=="pickaxe" and actor_direction(view)=="down" and height==47.0 and active_mining_family!=null and not active_work_intent.is_empty() and active_mining_family.key_for_elapsed(tool_timeline_elapsed())==2

func _load_still() -> bool:
	if not _still_raw.is_empty():return true
	if FileAccess.get_sha256(STILL_FIXTURE)!=STILL_FIXTURE_SHA or FileAccess.get_sha256(STILL_PROFILE)!=STILL_PROFILE_SHA:still_last_error="fixture_or_profile_changed";return false
	for path: String in STILL_LAYER_PINS:
		if FileAccess.get_sha256(path)!=STILL_LAYER_PINS[path]:still_last_error="body_source_changed";return false
	_still_raw=JSON.parse_string(FileAccess.get_file_as_string(STILL_FIXTURE))
	_still_profile=JSON.parse_string(FileAccess.get_file_as_string(STILL_PROFILE))
	return true

func _decode_still(raw: Dictionary) -> Dictionary:
	var sample: Dictionary=raw.duplicate(true)
	for key: String in ["canvas","pivot","registration_offset","contact_native"]:sample[key]=StillMotion._v2(raw[key])
	for layer: Dictionary in sample.layers:layer.rect=StillMotion._rect(layer.rect);layer.depth=int(layer.depth)
	for key: String in ["primary_hand","secondary_hand"]:sample.sockets[key]=StillMotion._v2(raw.sockets[key])
	sample.tool.origin=StillMotion._v2(raw.tool.origin);sample.tool.depth=int(raw.tool.depth)
	sample.frame=2
	return sample

func _s03_pose(at: Vector2) -> Dictionary:
	if not _load_still() or review_display_material<0 or review_display_material>3:return {"valid":false,"reason_code":"invalid_still_source_or_material"}
	var material: String=DISPLAY_MATERIALS[review_display_material]
	var equipment_raw: Dictionary=_still_profile.equipment[material].south_contact
	if FileAccess.get_sha256(str(equipment_raw.path))!=_still_profile.source_hashes.get(str(equipment_raw.path),""):return {"valid":false,"reason_code":"own_tool_source_changed"}
	var sample: Dictionary=_decode_still(_still_raw.sample)
	var equipment: Dictionary=StillMotion.decode_equipment(equipment_raw)
	var contract: Dictionary=_still_raw.contract.duplicate(true)
	var dataset: String="S03_MAIN_CONTACT_STILL_REVIEW_material_"+material
	sample.dataset_id=dataset;equipment.dataset_id=dataset;contract.dataset_id=dataset;contract.review_id=dataset
	var prepared: Dictionary=AuthoredStill.prepare(sample,equipment,at,contract,47)
	return {"valid":prepared.get("valid",false),"reason_code":prepared.get("reason_code",""),"sample":sample,"equipment":equipment,"prepared":prepared,"material_display_only":material,"mechanical_tier":int(active_work_intent.get("tier",-1)),"review_only":true,"publication":false}

func _still_texture(path: String) -> Texture2D:return art.motion_texture(path)

func draw_semantic_action(id: String,at: Vector2,view: Vector2,family: String,phase: float,height: float=47.0,tint: Color=Color.WHITE,tier: int=0,allow_pending: bool=false) -> bool:
	if not _s03_active(id,view,family,height):return super.draw_semantic_action(id,at,view,family,phase,height,tint,tier,allow_pending)
	var pose: Dictionary=_s03_pose(at)
	if not pose.valid:still_last_error=str(pose.reason_code);return false
	# No call to canonical Renderer.draw/prepare with this authored sample.
	var commands: Array[Dictionary]=StillRenderer.resolve_commands(pose.prepared.commands,Callable(self,"_still_texture"))
	var okay: bool=StillRenderer.draw_commands(self,commands,tint)
	still_last_pipeline="authored_prepare_resolve_draw_commands"
	if okay:still_draw_count+=1
	return okay

func semantic_mining_layers(motion: Dictionary) -> Dictionary:
	var view: Vector2=motion.get("vector",facing)
	if not _s03_active("hero",view,str(motion.get("equipment_kind","")),47):return super.semantic_mining_layers(motion)
	if not active_mining_contact.get("allowed",false):return {}
	var target: Dictionary={}
	for resource: Dictionary in world.resources:
		if str(resource.id)==str(active_mining_contact.get("resource_id","")):target=resource;break
	if target.is_empty() or Game.removed.has(target.id) or Vector2(target.pos)!=Vector2(active_mining_contact.resource_position):return {}
	var target_y: float=mineral_sort_position(target).y
	if target_y<=hero.y:return {}
	var pose: Dictionary=_s03_pose(hero)
	if not pose.valid:still_last_error=str(pose.reason_code);return {}
	var commands: Array[Dictionary]=StillRenderer.resolve_commands(pose.prepared.commands,Callable(self,"_still_texture"))
	if commands.size()!=pose.prepared.commands.size():still_last_error="missing_still_texture";return {}
	var partition: Dictionary=StillRenderer.world_partition(commands,hero.y,target_y)
	still_last_pipeline="authored_prepare_resolve_world_partition_returned_to_normal_Main_draw"
	return partition if partition.split else {}

func s03_still_snapshot() -> Dictionary:
	var active: bool=_s03_active("hero",tool_action_facing,"pickaxe",47)
	var material: String=DISPLAY_MATERIALS[review_display_material] if review_display_material>=0 and review_display_material<4 else "invalid"
	var result: Dictionary={"enabled":active,"contact_still_review_only":true,"cycle_accepted":false,"publication":false,"material_display_only":material,"mechanical_tier":int(active_work_intent.get("tier",-1)),"actual_key":active_mining_family.key_for_elapsed(tool_timeline_elapsed()) if active_mining_family!=null else -1,"native_intent":active_work_intent.duplicate(true),"last_pipeline":still_last_pipeline,"draw_count":still_draw_count,"last_error":still_last_error}
	if active:
		var pose: Dictionary=_s03_pose(hero)
		result.pose=pose
		result.scope="Only S03 K2 presented; native family type/clock/tier/intent/mechanics untouched. K1/K3/transition not approved."
	return result
