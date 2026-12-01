extends "res://scripts/review/main_melee_feedback_e01.gd"
## Private eight-view sword family trial. E path inherited; no new _draw or history.
const SwordS=preload("res://scripts/review/sword_s_material_source01.gd")
const ContactS=preload("res://scripts/review/melee_contact_s_arc6_01.gd")
const ArcSource=preload("res://scripts/review/sword_own_arc6_source03.gd")
var sword_arc_enabled: bool=false
var sword_arc_source: RefCounted
var sword_s_enabled: bool=false
var sword_s_source: RefCounted
var sword_s_errors: Array[String]=[]
var sword_s_draws: int=0
var sword_s_sequence: int=0
var _s_action: Dictionary={}
func _ready() -> void:
	super._ready()
	if sword_s_enabled:
		sword_s_source=SwordS.new()
		if not sword_s_source.valid or not sword_s_source.material_valid:sword_s_errors.append("source:"+str(sword_s_source.error))
	if sword_arc_enabled:
		sword_arc_source=ArcSource.new()
		if not sword_arc_source.valid:sword_s_errors.append("arc_source:"+str(sword_arc_source.error))
func _own_scope(view: String) -> bool:
	return (view=="down" and sword_s_enabled) or (sword_arc_enabled and ArcSource.DIRECTIONS.has(view))
func _s_context_valid() -> bool:
	return not _s_action.is_empty() and started and sword_active and _own_scope(actor_direction(sword_facing)) and actor_direction(sword_facing)==_s_action.profile.view and ContactS.supports_tier(action_equipment_tier) and action_equipment_tier==_s_action.captured_tier and world.region==_s_action.region and world.floor_index==_s_action.floor and world.endless==_s_action.endless and Game.current_dungeon_namespace()==_s_action["namespace"]
func _process(delta: float) -> void:
	super._process(delta)
	if not _s_action.is_empty() and not _s_context_valid():_s_action.clear()
func set_region(region: String,arrival: Vector2,save: bool=true,floor_index: int=1,endless: bool=false) -> void:
	_s_action.clear() # Same-call invalidation; no one-frame ghost after cancellation.
	super.set_region(region,arrival,save,floor_index,endless)
func show_title() -> void:
	_s_action.clear()
	super.show_title()
func attack() -> void:
	var view: String=actor_direction(facing)
	var selected: Dictionary=ContactS.capture(view,Game.equipment) if _own_scope(view) else {}
	var energy_before: float=Game.energy
	super.attack()
	if sword_active and sword_pending and Game.energy==energy_before-5:
		_s_action.clear()
		if not selected.is_empty():
			sword_s_sequence+=1
			_s_action={"sequence":sword_s_sequence,"profile":selected.duplicate(true),"origin_at_begin":hero,"captured_damage":action_damage,"captured_tier":action_equipment_tier,"captured_facing":sword_facing,"region":world.region,"floor":world.floor_index,"endless":world.endless,"namespace":Game.current_dungeon_namespace(),"token_pending":true,"resolve_count":0,"contacts":[]}
func sword_s_snapshot(at: Vector2=Vector2.INF,height: float=47.0) -> Dictionary:
	var enabled: bool=_s_context_valid() and height==47.0
	var elapsed_seconds: float=Actions.duration("sword")-attack_timer
	var result: Dictionary={"enabled":enabled,"valid":false,"frame":-1,"elapsed":elapsed_seconds,"phase":Actions.body_phase("sword",elapsed_seconds),"captured_tier":action_equipment_tier,"captured_damage":action_damage,"pose":{},"state":_s_action.duplicate(true),"error":"","source_loads":0,"material_loads":0,"cached_sources":0}
	if not enabled:return result
	var feet: Vector2=hero if not at.is_finite() else at
	var view: String=_s_action.profile.view
	var reader: RefCounted=sword_s_source if view=="down" else sword_arc_source
	if reader==null or not reader.valid or (view=="down" and not reader.material_valid):
		result.error="selected_direction_source_unavailable"
		return result
	var pose: Dictionary
	if view=="down":
		pose=reader.prepare_tier(elapsed_seconds,feet,action_equipment_tier,height)
		result.material_loads=reader.material_loads
	else:
		pose=reader.prepare(view,elapsed_seconds,feet,action_equipment_tier,height)
		result.material_loads=reader.loads
	result.pose=pose;result.valid=bool(pose.get("valid",false));result.frame=int(pose.get("frame",-1));result.source_loads=reader.loads;result.cached_sources=reader.textures.size();result.error=str(pose.get("reason_code",""))
	return result
func draw_character(id: String,at: Vector2,direction: Vector2,state: String,phase: float,height: float=47.0,tint: Color=Color.WHITE,equipment_kind: String="",tier: int=0,action_target: Vector2=Vector2.INF) -> void:
	var view: String=actor_direction(direction)
	if id=="hero" and equipment_kind=="sword" and _own_scope(view) and height==47.0 and sword_active:
		var shown: Dictionary=sword_s_snapshot(at,height)
		var reader: RefCounted=sword_s_source if view=="down" else sword_arc_source
		if tier!=action_equipment_tier or not shown.valid or reader==null or not reader.draw_pose(self,shown.pose,tint):
			var reason: String=str(shown.get("error","S_draw_failed"))
			if reason.is_empty():reason="S_draw_failed"
			if not sword_s_errors.has(reason):sword_s_errors.append(reason)
			draw_rect(Rect2(at-Vector2(9,height),Vector2(18,height)),Color("d24d95"),false,1)
		else:sword_s_draws+=1
		return
	super.draw_character(id,at,direction,state,phase,height,tint,equipment_kind,tier,action_target)
func draw_melee_feedback(at: Vector2) -> void:
	if _s_action.is_empty():
		if sword_active and _own_scope(actor_direction(sword_facing)) and ContactS.supports_tier(action_equipment_tier):return
		super.draw_melee_feedback(at)
		return
	if not _s_context_valid():return
	var age: float=Actions.duration("sword")-attack_timer
	if age>=.12 and age<.175:
		var shape: Dictionary=ContactS.local_shape(_s_action.profile)
		if not shape.is_empty():
			draw_line(at+shape.a,at+shape.b,Color(.97,.9,.65,(.175-age)/.055*.35),float(shape.radius)*2)
	for record: Dictionary in _s_action.contacts:
		var life: float=elapsed-float(record.created_elapsed)
		if record.admitted and life>=0 and life<.08:draw_circle(record.point_before_knockback,2,Color(1,.94,.75,(1-life/.08)*.9))
func resolve_sword_hit() -> void:
	if _s_action.is_empty():
		if sword_active and _own_scope(actor_direction(sword_facing)) and ContactS.supports_tier(action_equipment_tier):
			sword_s_errors.append("selected_S_action_missing")
			return
		super.resolve_sword_hit()
		return
	if not _s_context_valid() or sword_pending or Actions.duration("sword")-attack_timer<Actions.contact_time("sword") or not bool(_s_action.token_pending):return
	_s_action.token_pending=false # Consumed BEFORE damage/FX/reward callbacks or reentry.
	_s_action.resolve_count=int(_s_action.resolve_count)+1
	var hit_any: bool=false
	var seen: Dictionary={}
	for enemy in enemies:
		var identity: String=str(enemy.id)
		if seen.has(identity):sword_s_errors.append("duplicate_enemy_id:"+identity);continue
		seen[identity]=true
		var offset: Vector2=enemy.pos-hero
		var evaluated: Dictionary=ContactS.evaluate(_s_action.profile,hero,str(enemy.kind),Vector2(enemy.pos))
		var los: bool=world.has_line_of_sight(hero,enemy.pos)
		var admitted: bool=bool(evaluated.get("valid",false)) and bool(evaluated.get("hit",false)) and los
		_s_action.contacts.append({"sequence":sword_s_sequence,"id":identity,"kind":str(enemy.kind),"origin":hero,"captured_origin":_s_action.origin_at_begin,"enemy_before":Vector2(enemy.pos),"hp_before":float(enemy.hp),"profile":_s_action.profile.duplicate(true),"geometry":evaluated,"LOS":los,"admitted":admitted,"created_elapsed":elapsed,"native_contact_elapsed":Actions.duration("sword")-attack_timer,"token_consumed_before_callbacks":not bool(_s_action.token_pending),"point_before_knockback":evaluated.get("impact_point",Vector2.INF) if admitted else Vector2.INF})
		if admitted:
			hit_any=true
			enemy.hp-=action_damage
			enemy.hurt=.18
			enemy.pos=world.move_actor(enemy.pos,offset.normalized()*12)
			emit_sword_feedback_number(enemy)
	if hit_any:sfx("hit")
	_s_finish_rewards()
func _s_finish_rewards() -> void:
	for enemy in enemies:
		if float(enemy.hp)<=0:
			var guardian: bool=enemy.kind=="guardian"
			var item: String="crystal" if world.floor_index>=5 else "copper"
			var rewards := {item:1}
			var flags := {}
			if guardian:
				rewards["crystal"]=int(rewards.get("crystal",0))+3
				rewards["stew"]=2
				if not world.endless: flags["boss%d"%world.floor_index]=true
			var receipt: String="combat:"+Game.current_dungeon_namespace()+":"+str(enemy.id)
			var result: Dictionary=Game.grant_reward(receipt,{"source":"combat","items":rewards,"money":25 if guardian else 5,"removed_id":str(enemy.id),"xp":{"combat":45 if guardian else 10},"flags":flags},true)
			if not bool(result.success):
				# Keep the creature eligible for another hit if validation ever fails;
				# do not disappear with an uncommitted reward or a story flag missing.
				enemy.hp=1.0
				ui.toast(str(result.message))
				continue
			if bool(result.get("pending",false)):
				ui.toast("Recompensa guardada. Libere espaço e recolha pela mochila.")
			if guardian:
				ui.toast("O guardião repousa. O caminho está aberto."+(" Recompensa guardada na mochila." if bool(result.get("pending",false)) else ""))
				Game.save_game()
	enemies=enemies.filter(func(e): return float(e.hp)>0)


func _feedback_pose() -> Dictionary:
	return super._feedback_pose() if actor_direction(sword_facing)=="right" else sword_s_snapshot()

func _feedback_contact_visuals() -> Dictionary:
	if actor_direction(sword_facing)=="right":
		return super._feedback_contact_visuals()
	if not _s_context_valid():
		return {}
	return {"shape":ContactS.local_shape(_s_action.profile),"marks":_s_action.contacts}
