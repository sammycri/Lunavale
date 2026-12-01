extends "res://scripts/main.gd"
## Full eight-view candidate only. Native action/seed/contact transactions inherited.
## Execution depends on differential reader/family gate; never normal selection.
const SeedBody=preload("res://scripts/review/body_action_family02.gd")
const SEED_PROFILE="res://assets/art/action_v6/seed_family_envelope01/profile_candidate02.json"
var seed_review_enabled:=false
var seed_body: RefCounted
var seed_review_errors: Array[String]=[]
var seed_review_draws:=0
var _seed_presence_capture: Dictionary={}

func begin_tool_action(action_name: String,pending: Dictionary) -> bool:
	# Read-only snapshot BEFORE the native transaction. Do not reserve, consume
	# or inspect terrain; absence affects presentation only, never free gesture.
	var is_seed: bool=action_name.trim_prefix("hero_")=="seed"
	var seed_id: String=str(pending.get("seed_id","")) if is_seed else ""
	var available: bool=is_seed and Game.count(seed_id)>0
	var proposed_cell: Variant=pending.get("cell")
	var planted_before: bool=true # Unknown context must never hide a crop.
	if is_seed and proposed_cell is Vector2i:planted_before=bool(Game.plot_status(proposed_cell).planted)
	var began: bool=super.begin_tool_action(action_name,pending)
	if began:
		if is_seed:
			_seed_presence_capture={"seed_id":seed_id,"available":available,"sequence":int(active_work_intent.get("sequence",-1)),"region":str(active_work_intent.get("region","")),"cell":active_work_intent.get("cell"),"planted_before":planted_before or proposed_cell!=active_work_intent.get("cell")}
		else:_seed_presence_capture.clear()
	return began # A rejected begin must preserve the already captured presence.

func cancel_tool_action() -> void:
	super.cancel_tool_action()
	_seed_presence_capture.clear()

func seed_review_presence() -> Dictionary:
	return _seed_presence_capture.duplicate(true)

func seed_review_grains_available() -> bool:
	return not _seed_presence_capture.is_empty() and active_work_intent.get("family")=="seed" and int(active_work_intent.get("sequence",-1))==int(_seed_presence_capture.get("sequence",-2)) and str(active_work_intent.get("region",""))==str(_seed_presence_capture.get("region","")) and world.region==str(_seed_presence_capture.get("region","")) and bool(_seed_presence_capture.available)

func seed_review_crop_deferred(cell: Vector2i) -> bool:
	# Game's plant/cost event remains160ms. Only its NEW sprout presentation
	# waits for this action's own original grain landing, never a stored plot.
	if not seed_review_enabled or not started or tool_action_timer<=0 or not seed_review_grains_available():return false
	if bool(_seed_presence_capture.get("planted_before",true)) or _seed_presence_capture.get("cell")!=cell or active_work_intent.get("cell")!=cell:return false
	if seed_body==null or not seed_body.clips.has(actor_direction(tool_action_facing)):return false
	var status: Dictionary=Game.plot_status(cell)
	var captured_crop: Dictionary=Crops.from_seed(str(_seed_presence_capture.seed_id))
	if captured_crop.is_empty() or not bool(status.planted) or str(status.crop_id)!=str(captured_crop.id):return false
	# Share the actual body presenter flight flag, including its original
	# phase/float predicate. Never duplicate a clock or infer landing from Game.
	var pose: Dictionary=seed_review_pose(float(motion_snapshot().phase),hero)
	return bool(pose.get("valid",false)) and bool(pose.get("grain",{}).get("visible",false))

func draw_crop(plot: Dictionary,cell: Vector2i,at: Vector2) -> void:
	if seed_review_crop_deferred(cell):return
	super.draw_crop(plot,cell,at)

func _ready() -> void:
	super._ready()
	if seed_review_enabled:
		seed_body=SeedBody.new()
		var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(SEED_PROFILE))
		if not raw is Dictionary or not seed_body.configure(raw,Callable(art,"motion_texture")):seed_review_errors.append("body_only_family_source_unavailable")

func seed_review_pose(phase: float,feet: Vector2,height: float=47.0) -> Dictionary:
	if not seed_review_enabled or seed_body==null:return {}
	var view: Vector2=tool_action_facing if tool_action_timer>0 and active_work_intent.get("family")=="seed" else facing
	return seed_body.prepare(actor_direction(view),phase,feet,height,seed_review_grains_available())

func draw_character(id: String,at: Vector2,direction: Vector2,state: String,phase: float,height: float=47.0,tint: Color=Color.WHITE,equipment_kind: String="",tier: int=0,action_target: Vector2=Vector2.INF) -> void:
	if seed_review_enabled and id=="hero" and equipment_kind=="seed" :
		if seed_body==null or not seed_body.draw(self,actor_direction(direction),phase,at,height,tint,seed_review_grains_available()):
			if not seed_review_errors.has("body_only_draw_failed"):seed_review_errors.append("body_only_draw_failed")
		else:seed_review_draws+=1
		return
	super.draw_character(id,at,direction,state,phase,height,tint,equipment_kind,tier,action_target)

func contact_mark_plane(mark: Dictionary) -> String:
	# Presentation plane only; native soil event/point/life are unchanged.
	# Water, mineral and every unknown mark keep the normal Core policy.
	if seed_review_enabled and str(mark.get("kind",""))=="soil" and str(mark.get("body_action_family",""))=="seed":return "ground"
	return super.contact_mark_plane(mark)

func apply_farm_action(cell: Vector2i,selected_tool: int,work_point: Vector2=Vector2.INF,seed_id: String="") -> void:
	# Tag only marks appended by this native seed transaction. No position,
	# lifetime, success, cost or Game outcome changes; hoe marks stay untagged.
	var first_new_mark: int=contact_marks.size()
	super.apply_farm_action(cell,selected_tool,work_point,seed_id)
	if seed_review_enabled and selected_tool==1:
		for index: int in range(first_new_mark,contact_marks.size()):
			if str(contact_marks[index].get("kind",""))=="soil":contact_marks[index]["body_action_family"]="seed"
