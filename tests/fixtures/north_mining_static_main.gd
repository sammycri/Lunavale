extends "res://scripts/main.gd"
## Isolated N/K2 PRESENTATION diagnosis. No profile, clock, target or body edits.
## The primary socket is an authored OCCLUDED GUIDE, never an observed palm.
const MIDDLE_PATH:="res://assets/art/action_v5/equipment/pickaxe_short_tail01/north_middle.png"
const MIDDLE_SHA:="98fefe2a7e97d070f173036a01a1523ea4f0374dabaebb742abdd46819f6dd02"
var north_static_mode:="baseline_off"
var north_static_error:=""
var north_middle_original: Dictionary={}
var north_middle_texture: Texture2D
var north_middle_texture_requests:=0

func configure_north_middle_visual(raw: Dictionary) -> Dictionary:
	if not north_middle_original.is_empty() or active_mining_family!=null: return {"valid":false,"reason_code":"already_configured_or_busy"}
	if raw.get("path")!=MIDDLE_PATH or FileAccess.get_sha256(MIDDLE_PATH)!=MIDDLE_SHA: return {"valid":false,"reason_code":"middle_source_hash_mismatch"}
	var decoded: Dictionary=SemanticMotionScript.decode_equipment(raw)
	if not decoded.get("valid",false) or decoded.rect!=Rect2(0,0,40,44) or decoded.grip_primary!=Vector2(17,29) or decoded.grip_secondary!=Vector2(20,23): return {"valid":false,"reason_code":"unexpected_original_middle_geometry"}
	var imported: Variant=ResourceLoader.load(MIDDLE_PATH,"Texture2D")
	if not imported is Texture2D or imported.get_size()!=Vector2(40,44): return {"valid":false,"reason_code":"middle_native_texture_unavailable"}
	north_middle_texture=imported;north_middle_original=decoded.duplicate(true)
	return {"valid":true,"reason_code":"","path":MIDDLE_PATH,"sha256":MIDDLE_SHA,"original_equipment":north_middle_original.duplicate(true)}

func north_baseline_pose() -> Dictionary:
	var motion: Dictionary=motion_snapshot()
	return super.semantic_action_pose("hero",hero,Vector2.UP,"pickaxe",float(motion.phase),47,0,true)

func semantic_action_pose(id: String, at: Vector2, direction: Vector2, family: String, phase: float, height: float = 47.0, tier: int = 0, allow_pending: bool = false) -> Dictionary:
	var original: Dictionary=super.semantic_action_pose(id,at,direction,family,phase,height,tier,allow_pending)
	if id!="hero" or family!="pickaxe" or active_mining_family==null or actor_direction(direction)!="up" or not original.get("valid",false) or int(original.sample.frame)!=2: return original
	north_static_error=""
	if north_static_mode=="baseline_off": return original
	if north_static_mode not in ["short_on","middle_on"]:
		north_static_error="unknown_north_static_mode";return {}
	var pose: Dictionary=original.duplicate(true)
	pose.sample.tool.visible=true
	if north_static_mode=="middle_on":
		if north_middle_original.is_empty() or north_middle_texture==null or FileAccess.get_sha256(MIDDLE_PATH)!=MIDDLE_SHA:
			north_static_error="middle_source_unavailable_or_changed";return {}
		pose.sample.tool.view_id="up_left_north_middle"
		pose.equipment=north_middle_original.duplicate(true)
		# Explicit diagnostic-only binding: borrow the literal existing middle
		# geometry/pixels, changing ONLY its dataset binding to the N sample.
		# No family/capture view table, PNG or profile is changed.
		pose.equipment.dataset_id=pose.sample.dataset_id
	var prepared: Dictionary=SemanticRendererScript.prepare(pose.sample,pose.equipment,at,height)
	if not prepared.get("valid",false):
		north_static_error="north_static_"+str(prepared.get("reason_code","invalid"));return {}
	pose.prepared=prepared
	return pose

func _north_texture(path: String) -> Texture2D:
	if path==MIDDLE_PATH:
		if north_static_mode!="middle_on" or north_middle_texture==null or FileAccess.get_sha256(path)!=MIDDLE_SHA:
			north_static_error="middle_texture_resolution_refused";return null
		north_middle_texture_requests+=1
		return north_middle_texture
	return active_mining_family.texture(path) if active_mining_family!=null else null

func draw_semantic_action(id: String, at: Vector2, direction: Vector2, family: String, phase: float, height: float = 47.0, tint: Color = Color.WHITE, tier: int = 0, allow_pending: bool = false) -> bool:
	if north_static_mode!="middle_on" or id!="hero" or family!="pickaxe" or active_mining_family==null or actor_direction(direction)!="up":
		return super.draw_semantic_action(id,at,direction,family,phase,height,tint,tier,allow_pending)
	var original: Dictionary=super.semantic_action_pose(id,at,direction,family,phase,height,tier,allow_pending)
	if not original.get("valid",false): north_static_error="source_pose_unavailable";return false
	if int(original.sample.frame)!=2: return super.draw_semantic_action(id,at,direction,family,phase,height,tint,tier,allow_pending)
	var pose: Dictionary=semantic_action_pose(id,at,direction,family,phase,height,tier,allow_pending)
	if pose.is_empty(): return false
	# Main's normal resolver only owns this direction's captured PNGs, so it
	# cannot supply middle. This narrow fixture resolver adds only that pinned
	# original texture; every other request delegates to the immutable capture.
	var drawn: bool=SemanticRendererScript.draw(self,pose.sample,pose.equipment,at,height,tint,Callable(self,"_north_texture"))
	if not drawn: north_static_error="north_diagnostic_draw_failed"
	return drawn
