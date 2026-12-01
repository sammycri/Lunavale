extends "res://scripts/review/main_rod_east_cast_hold01.gd"
## PRIVATE E/starter exit presentation. Native Session/fee/reward/cooldown remain synchronous.
const ExitSource = preload("res://scripts/review/rod_east_exit_source03.gd")
var rod_exit_source: RefCounted
# One bounded value packet. Never Session, WeakRef, Callable, receipt or target ownership.
var rod_exit_values: Dictionary = {}
var rod_exit_draws: int = 0
var rod_exit_last_tint: Color = Color.WHITE

func _ready() -> void:
	super._ready()
	if not rod_review_enabled:return
	rod_exit_source=ExitSource.new()
	if not rod_exit_source.valid:_rod_error("exit_source:"+str(rod_exit_source.error));return
	# Share the accepted cast reader/resources; final strong union is exactly 55 PNGs.
	rod_review_source=rod_exit_source.cast

func finish_fishing(session: ValeFishingSession, success: bool, reason: String) -> void:
	var selected: bool=fishing==session and _rod_owned() and rod_exit_source!=null and rod_exit_source.valid
	var entry: int=rod_review_source.frame_for_elapsed(float(session.elapsed)) if selected else -1
	var origin: Vector2=hero
	var heading: Vector2=facing
	var region: String=str(world.region) if selected else ""
	var tier: int=action_equipment_tier
	# Transient strings only; the native transaction below is the sole reward authority.
	var receipt_id: String="fishing:"+fishing_session_id if selected else ""
	super.finish_fishing(session,success,reason)
	if not selected or fishing!=null:return
	rod_review_capture.clear();rod_review_session=null
	var caught: bool=success and reason=="caught" and Game.reward_receipts.has(receipt_id)
	var path: String=rod_exit_source.select_path(entry,caught)
	if path.is_empty():_rod_error("exit_entry_outside_source");return
	rod_exit_values={"path":path,"entry_key":entry,"caught":caught,"started_elapsed":elapsed,"origin":origin,"facing":heading,"tier":tier,"region":region}
	_rod_exit_validate()

func _rod_exit_validate() -> bool:
	if rod_exit_values.is_empty():return false
	var age: float=elapsed-float(rod_exit_values.started_elapsed)
	var invalid: bool=not started or world==null or str(world.region)!=str(rod_exit_values.region) or hero!=Vector2(rod_exit_values.origin) or facing!=Vector2(rod_exit_values.facing) or fishing!=null or tool_action_timer>0 or sword_active or net_timer>0 or dash_visual_timer>0 or Game.hp<=0 or age<0
	if invalid or age>=float(rod_exit_source.paths[rod_exit_values.path].duration_ms)/1000.0:
		rod_exit_values.clear();return false
	return true

func rod_exit_snapshot() -> Dictionary:
	var enabled: bool=_rod_exit_validate()
	var packet: Dictionary=rod_exit_values.duplicate(true)
	var pose: Dictionary={}
	if enabled:pose=rod_exit_source.prepare_path(str(packet.path),elapsed-float(packet.started_elapsed),hero,47.0)
	return {"enabled":enabled,"valid":enabled and bool(pose.get("valid",false)),"values":packet,"pose":pose,"source_loads":rod_exit_source.textures.size() if rod_exit_source!=null else 0,"clock":elapsed}

func _process(delta: float) -> void:
	super._process(delta)
	_rod_exit_validate() # No independent timer, lock, movement, cooldown or Session tick.

func _unhandled_input(event: InputEvent) -> void:
	# Clear a PREEXISTING exit before a new gameplay command. Never clear the exit
	# that this same reel/Esc input may synchronously create inside super.
	if not rod_exit_values.is_empty() and started and not ui.modal:
		var clears: bool=false
		for action: String in ["move_left","move_right","move_up","move_down","dash","use_tool","interact","next_tool"]:
			if event.is_action_pressed(action):clears=true
		if event is InputEventMouseButton and event.pressed:clears=true
		if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode>=KEY_1 and event.physical_keycode<=KEY_7:clears=true
		if clears:rod_exit_values.clear()
	super._unhandled_input(event)

func set_region(region: String, arrival: Vector2, save: bool=true, floor_index: int=1, endless: bool=false) -> void:
	super.set_region(region,arrival,save,floor_index,endless)
	rod_exit_values.clear() # Includes a cancellation emitted inside native region change.

func show_title() -> void:
	super.show_title()
	rod_exit_values.clear()

func continue_game() -> void:
	rod_exit_values.clear()
	super.continue_game()

func draw_character(id: String, at: Vector2, direction: Vector2, state: String, phase: float, height: float=47.0, tint: Color=Color.WHITE, equipment_kind: String="", tier: int=0, action_target: Vector2=Vector2.INF) -> void:
	if id=="hero" and at==hero and height==47.0 and _rod_exit_validate():
		var shown: Dictionary=rod_exit_snapshot()
		if not shown.valid:_rod_error("exit_selected_pose_invalid");return
		if not rod_exit_source.draw_pose(self,shown.pose,tint):_rod_error("exit_selected_draw_failed");return
		rod_exit_draws+=1;rod_exit_last_tint=tint
		return
	super.draw_character(id,at,direction,state,phase,height,tint,equipment_kind,tier,action_target)
