extends "res://scripts/review/main_sword_E_materials01.gd"
## Experimental E/four-material four-species contact revision. NOT production publication.
## Own source cycle inherited; native event/AI/cost/rewards otherwise preserved.
const MeleeContact=preload("res://scripts/review/melee_contact_e05.gd")
const Feedback=preload("res://scripts/review/combat_feedback_layout01.gd")
var combat_feedback_layout_enabled:=false
var _combat_feedback:=Feedback.new()
var _combat_feedback_frame:=false
var melee_profile: Dictionary={}
var melee_origin:=Vector2.ZERO
var melee_sequence:=0
var melee_records: Array[Dictionary]=[]
var melee_errors: Array[String]=[]

func attack() -> void:
	var selected: Dictionary=MeleeContact.capture(actor_direction(facing),Game.equipment)
	var energy_before: float=Game.energy
	super.attack()
	if sword_active and sword_pending and Game.energy==energy_before-5:
		melee_profile=selected.duplicate(true)
		melee_origin=hero
		melee_sequence+=1

func draw_melee_feedback(at: Vector2) -> void:
	if melee_profile.is_empty():
		# Old presentation is kept only for explicitly unsupported pilot scopes.
		if sword_active and attack_timer<0.23 and attack_timer>0.08:
			var center:=sword_facing.angle()
			var sweep:=1.0-attack_timer/0.34
			draw_arc(at,48,center-0.9+sweep,center+0.2+sweep,16,Color(0.97,0.9,0.65,attack_timer*2),3)
		return
	if not sword_active: return # Keep the accepted04 immediate-cancellation fix.
	var action_elapsed: float=Actions.duration("sword")-attack_timer
	if sword_active and action_elapsed>=0.12 and action_elapsed<0.175:
		var opacity: float=(0.175-action_elapsed)/0.055
		draw_line(at+MeleeContact.A,at+MeleeContact.B,Color(0.97,0.9,0.65,opacity*0.35),6.0)
	for record: Dictionary in melee_records:
		var age: float=elapsed-float(record.created_elapsed)
		if bool(record.admitted) and record.sequence==melee_sequence and age>=0 and age<0.08:
			var point: Vector2=record.point_before_knockback
			draw_circle(point,2.0,Color(1.0,0.94,0.75,(1.0-age/0.08)*0.9))

func resolve_sword_hit() -> void:
	if melee_profile.is_empty():
		super.resolve_sword_hit()
		return # Explicitly outside E/four-material four-species pilot, not an approved new profile.
	var hit_any:=false
	var seen: Dictionary={}
	for enemy in enemies:
		var identity: String=str(enemy.id)
		if seen.has(identity):
			melee_errors.append("duplicate_enemy_id:"+identity)
			continue
		seen[identity]=true
		var offset: Vector2=enemy.pos-hero
		var evaluated: Dictionary=MeleeContact.evaluate(melee_profile,hero,str(enemy.kind),Vector2(enemy.pos))
		var los: bool=world.has_line_of_sight(hero,enemy.pos)
		var admitted: bool=bool(evaluated.get("valid",false)) and bool(evaluated.get("hit",false)) and los
		melee_records.append({"sequence":melee_sequence,"id":identity,"kind":str(enemy.kind),"origin":hero,"captured_origin":melee_origin,"enemy_before":Vector2(enemy.pos),"hp_before":float(enemy.hp),"profile":melee_profile.duplicate(true),"geometry":evaluated,"LOS":los,"admitted":admitted,"created_elapsed":elapsed,"native_contact_elapsed":Actions.duration("sword")-attack_timer,"point_before_knockback":evaluated.get("impact_point",Vector2.INF) if admitted else Vector2.INF})
		if admitted:
			hit_any=true
			enemy.hp-=action_damage
			enemy.hurt=0.18
			enemy.pos=world.move_actor(enemy.pos,offset.normalized()*12)
			emit_sword_feedback_number(enemy)
	if hit_any: sfx("hit")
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

func _draw() -> void:
	if art==null or world==null: return
	var font:=ThemeDB.fallback_font
	if world.region=="farm":
		for key in Game.plots:
			var xy: PackedStringArray=str(key).split(",")
			var p:=Vector2(int(xy[0])*32,int(xy[1])*32)
			var plot: Dictionary=Game.plots[key]
			draw_rect(Rect2(p,Vector2(30,30)),Color("584b3a") if plot.watered else Color("7a5438"))
			for j in range(3): draw_line(p+Vector2(3,6+j*8),p+Vector2(27,6+j*8),Color("342c2a"),1)
		if started and not ui.modal and (active_work_intent.get("family","") in ["hoe","seed","watering"] or (active_work_intent.is_empty() and tool in [0,1,2])):
			var aimed: Vector2i=active_work_intent.get("cell",farm_target_cell())
			if is_farm_cell(aimed):
				var selected: int={"hoe":0,"seed":1,"watering":2}.get(str(active_work_intent.get("family","")),tool)
				var request: Dictionary=ToolRules.farm_request(Game,aimed,selected,false,str(pending_tool_action.get("seed_id","")))
				draw_rect(Rect2(Vector2(aimed)*32+Vector2.ONE,Vector2(29,29)),Color("b9d990") if request.allowed else Color("ae976e"),false,1)
				draw_circle(WorldGridScript.center(aimed),2,Color("e7ce9d"))
	# The work cell belongs to the ground plane, below resources and actors.
	draw_mining_target_cell()
	draw_contact_marks("ground")
	for marker in world.interactions:
		var p: Vector2=marker.pos
		var shrine: bool=str(marker.id).begins_with("shrine") or marker.id=="core"
		if shrine:
			draw_circle(p,25,Color(0.27,0.8,0.85,0.10))
			draw_arc(p,22,0,TAU,24,Color("85dadd"),2)
			draw_colored_polygon(PackedVector2Array([p+Vector2(0,-32),p+Vector2(10,-15),p+Vector2(0,0),p+Vector2(-10,-15)]),Color("92e4ef"))
		elif marker.id in ["descend","ascend"]:
			draw_rect(Rect2(p-Vector2(13,15),Vector2(26,26)),Color("274957"))
			for i in range(4): draw_line(p+Vector2(-10,-10+i*6),p+Vector2(10,-10+i*6),Color("e6ca85"),2)
		elif p.distance_to(hero)<86:
			draw_circle(p+Vector2(0,-10),5,Color("ebcb84"))
	for route in world.exits:
		var p: Vector2=route.pos
		draw_rect(Rect2(p-Vector2(3,24),Vector2(6,25)),Color("665640"))
		draw_style_box(sign_box(),Rect2(p-Vector2(64,45),Vector2(128,25)))
		draw_string(font,p+Vector2(-60,-27),route.label,HORIZONTAL_ALIGNMENT_CENTER,120,12,Color("f3dfb4"))
		if route.target=="stone": DungeonLandmarks.draw_sign(self,p+Vector2(0,30),"Mina da Aurora ↑")
	if world.region=="stone":
		DungeonLandmarks.draw_sign(self,Vector2(846,640),"Mina da Aurora ↗")
		DungeonLandmarks.draw_sign(self,Vector2(1164,338),"Mina · siga os trilhos ↑")
	for resource in world.resources:
		if Game.removed.has(resource.id): continue
		if ResourceGeometry.supports(str(resource.kind)): continue
		var p: Vector2=resource.pos
		if resource.kind=="wood":
			draw_line(p-Vector2(12,6),p+Vector2(10,0),Color("54392b"),8)
			draw_line(p-Vector2(12,8),p+Vector2(10,-2),Color("ae8351"),3)
		elif resource.kind=="chest":
			draw_rect(Rect2(p-Vector2(12,20),Vector2(24,20)),Color("b57f45"))
			draw_rect(Rect2(p-Vector2(3,20),Vector2(6,20)),Color("e0bc73"))
		else:
			draw_sprite("shrub",p,Vector2(31,32),Color("ecc79f") if resource.kind=="flower" else Color.WHITE)
	var ordered: Array=world.props.duplicate()
	for resource: Dictionary in world.resources:
		if Game.removed.has(resource.id) or not ResourceGeometry.supports(str(resource.kind)): continue
		ordered.append({"mineral":resource,"pos":resource.pos,"sort_y":mineral_sort_position(resource).y})
	if world.region=="farm":
		for key: String in Game.plots:
			var plot: Dictionary=Game.plots[key]
			if not bool(plot.get("planted",false)): continue
			var xy := key.split(",")
			ordered.append({"crop":plot,"cell":Vector2i(int(xy[0]),int(xy[1])),"pos":Vector2(int(xy[0])*32+16,int(xy[1])*32+25)})
	for npc in available_npcs(): ordered.append({"npc":npc,"pos":npc_position(npc)})
	for enemy in enemies: ordered.append({"enemy":enemy,"pos":enemy.pos})
	var hero_motion:=motion_snapshot()
	begin_combat_feedback(hero_motion)
	var hero_tint:=Color(1,0.65,0.6) if damage_flash_timer>0 and int(elapsed*15)%2==0 else Color.WHITE
	var mining_layers:=semantic_mining_layers(hero_motion)
	ordered.append({"hero":true,"pos":hero})
	if not mining_layers.is_empty():
		ordered.append({"semantic_foreground":mining_layers.foreground,"pos":hero,"sort_y":mining_layers.sort_y,"sort_phase":1})
	if Game.pet and world.region!="mine": ordered.append({"pet":true,"pos":world.move_actor(hero,Vector2(-32,18)) if not world.interior_data.is_empty() else hero+Vector2(-32,18)})
	for index: int in ordered.size(): ordered[index]["stable_index"]=index
	ordered.sort_custom(func(a,b):
		var ay:=float(a.get("sort_y",a.pos.y)); var by:=float(b.get("sort_y",b.pos.y))
		if ay!=by: return ay<by
		var ap:=int(a.get("sort_phase",0)); var bp:=int(b.get("sort_phase",0))
		return ap<bp if ap!=bp else int(a.stable_index)<int(b.stable_index))
	for object in ordered:
		var p: Vector2=object.pos
		if object.has("semantic_foreground"):
			SemanticRendererScript.draw_commands(self,object.semantic_foreground,hero_tint)
		elif object.has("native_visual"):
			draw_visual_prop(object)
		elif object.has("mineral"):
			draw_mineral(object.mineral)
		elif object.has("crop"):
			draw_crop(object.crop,object.cell,p)
		elif object.get("asset","")=="dungeon_entry":
			DungeonLandmarks.draw_entry(self,p,bool(object.endless),Game.flag("home" if object.endless else "talk_rony"))
		elif object.has("asset") and not world.interior_data.is_empty():
			world.interior_renderer.draw_prop(self,object,art)
		elif object.has("furnishing"):
			world.draw_furnishing(self,object.furnishing,p)
		elif object.has("asset"):
			var object_tint: Color = object.get("tint",Color.WHITE)
			object_tint.a *= float(object.get("occlusion_alpha",1.0))
			draw_sprite(object.asset,p,object.size,object_tint)
		elif object.has("hero"):
			draw_set_transform(p,0,Vector2(1,0.35)); draw_circle(Vector2.ZERO,13,Color(0.06,0.13,0.13,0.35)); draw_set_transform(Vector2.ZERO)
			var tint:=hero_tint
			for trail in dash_trails:
				draw_character("hero",trail.pos,trail.direction,"dash",float(trail.phase),47,Color(0.55,0.83,0.9,float(trail.life)*2))
			var motion := hero_motion
			var held_behind: bool = bool(held_hand_pose(p,motion).behind) if net_timer>0 or fishing!=null or motion.equipment_kind=="rod" else false
			if held_behind:
				draw_net(p)
				draw_fishing()
			if not mining_layers.is_empty():
				SemanticRendererScript.draw_commands(self,mining_layers.behind,tint)
			else:
				draw_character("hero",p,motion.vector,str(motion.state),float(motion.phase),47,tint,str(motion.equipment_kind),int(motion.equipment_tier),tool_action_target)
			if not held_behind:
				draw_net(p)
				draw_fishing()
			draw_melee_feedback(p)
		elif object.has("npc"):
			var npc: Dictionary=object.npc
			var state: Dictionary = npc_states.get(npc.id,{"facing":Vector2.DOWN,"time":0.0,"moving":false})
			var npc_phase := fposmod(float(state.time),1.0) if state.moving else fposmod(float(state.get("idle_time",0.0))/2.5,1.0)
			draw_character(str(npc.id),p,state.facing,"walk" if state.moving else "idle",npc_phase,52 if npc.id in ["rony","clovis"] else 48)
			if p.distance_to(hero)<150:
				draw_string(font,p+Vector2(-60,-59),npc.name,HORIZONTAL_ALIGNMENT_CENTER,120,13,Color("fff1c9"))
		elif object.has("enemy"):
			var enemy: Dictionary=object.enemy
			var boss: bool=enemy.kind=="guardian"
			if float(enemy.windup)>0:
				draw_circle(p,90 if boss else 38,Color(0.9,0.32,0.25,0.15))
				draw_arc(p,90 if boss else 38,0,TAU,32,Color("ef9679"),2)
			var frame: String="crystal_crab" if enemy.kind=="machine" else str(enemy.kind)
			var animation_time: float=elapsed+posmod(str(enemy.id).hash(),13) if enemy.kind=="bat" else float(enemy.get("anim_time",0.0))
			draw_actor(frame,p,p.direction_to(hero),animation_time,bool(enemy.get("moving",false)),72 if boss else 36,Color("ffb5a1") if enemy.hurt>0 else Color.WHITE)
			draw_combat_feedback_bar(enemy,frame,p,animation_time,boss)
		elif object.has("pet"):
			draw_sprite("lume",p,Vector2(19,31))
	if started and not ui.modal and (active_work_intent.get("family","")=="pickaxe" or (active_work_intent.is_empty() and tool==3)):
		var candidate:=mining_preview(active_work_intent)
		if not candidate.is_empty():
			if not mining_stroke_review_profile.is_empty():
				if candidate.intersection.size()>=3: draw_colored_polygon(candidate.intersection,Color(0.95,0.79,0.42,0.35))
				else: draw_circle(candidate.impact_point,1,Color(0.95,0.79,0.42,0.6))
				draw_arc(Vector2(candidate.head_center).round(),3,0,TAU,12,Color("e7ce9d"),1)
	for bug in world.bugs:
		if Game.removed.has(bug.id): continue
		var p:=bug_position(bug)
		var firefly: bool=bug_species(bug).category=="firefly"
		var color:=Color("e9e895") if firefly else Color("d3b1e2")
		if firefly: draw_circle(p,10,Color(0.8,0.9,0.3,0.12))
		var wings := 2.0+absf(sin(elapsed*18+float(bug.phase)))*4
		draw_rect(Rect2(p-Vector2(wings,2),Vector2(wings-1,4)),color)
		draw_rect(Rect2(p+Vector2(1,-3),Vector2(wings-1,4)),color)
		draw_line(p-Vector2(0,2),p+Vector2(0,3),Color("545642"),1)
	if world.region=="mine":
		for i in range(14):
			var p:=hero+Vector2(sin(elapsed*0.1+i*7)*350,cos(elapsed*0.15+i*3)*240)
			draw_circle(p,1.5,Color(0.5,0.9,1,0.3))
	elif Game.is_raining():
		for i in range(90):
			var p:=hero+Vector2(posmod(i*127,1050)-525,fposmod(elapsed*210+i*39,640)-320)
			draw_line(p,p+Vector2(-4,13),Color(0.7,0.85,0.9,0.32),1)
	draw_contact_marks("foreground")
	for p in particles:
		draw_combat_feedback_particle(font,p)

func emit_sword_feedback_number(enemy: Dictionary) -> void:
	var before: int=particles.size()
	float_text(enemy.pos,str(int(action_damage)),Color("f7e1a0"))
	if combat_feedback_layout_enabled and particles.size()==before+1:
		particles[before]["sword_feedback_enemy"]=str(enemy.id)

func _feedback_pose() -> Dictionary:
	return sword_review_snapshot()

func _feedback_contact_visuals() -> Dictionary:
	if not sword_active or melee_profile.is_empty():
		return {}
	var marks: Array[Dictionary]=[]
	for i: int in range(melee_records.size()-1,-1,-1):
		var record: Dictionary=melee_records[i]
		if record.sequence!=melee_sequence:
			break
		marks.append(record)
	return {"shape":{"a":MeleeContact.A,"b":MeleeContact.B,"radius":MeleeContact.RADIUS},"marks":marks}

func begin_combat_feedback(motion: Dictionary) -> void:
	_combat_feedback_frame=combat_feedback_layout_enabled and started and ui.hud.visible
	if not _combat_feedback_frame:
		return
	if enemies.is_empty():
		_combat_feedback_frame=false
		for particle: Dictionary in particles:
			if particle.has("sword_feedback_enemy"):
				_combat_feedback_frame=true
				break
		if not _combat_feedback_frame:
			return
	var safe: Rect2=ui.safe_ui_rect().intersection(get_viewport_rect())
	_combat_feedback.begin(get_global_transform_with_canvas(),safe)
	var resolver:=Callable(art,"motion_texture")
	var shown: Dictionary=_feedback_pose() if sword_active else {}
	if shown.get("valid",false):
		for bounds: Rect2 in _combat_feedback.hero_bounds(shown.pose.commands,resolver):
			_combat_feedback.block(_combat_feedback.screen(bounds))
	else:
		var source: Dictionary=art.motion_sample("hero",motion.state,motion.direction,motion.phase)
		if not source.is_empty():
			var scale: float=47.0/float(source.scale_height)
			var area: Rect2=source.rect
			var place:=Rect2((hero+(Vector2(source.get("registration_offset",Vector2.ZERO))-Vector2(source.pivot))*scale).round(),(area.size*scale).round())
			var bounds: Rect2=_combat_feedback.image_bounds(source.path,area,place,resolver)
			_combat_feedback.block(_combat_feedback.screen(bounds))
	var fx: Dictionary=_feedback_contact_visuals()
	if not fx.is_empty():
		var age: float=Actions.duration("sword")-attack_timer
		if age>=.12 and age<.175:
			var a: Vector2=hero+fx.shape.a
			var b: Vector2=hero+fx.shape.b
			var zone:=Rect2(a.min(b),a.max(b)-a.min(b)).grow(float(fx.shape.radius))
			_combat_feedback.block(_combat_feedback.screen(zone))
		for mark: Dictionary in fx.marks:
			var life: float=elapsed-float(mark.created_elapsed)
			if mark.admitted and life>=0.0 and life<.08:
				_combat_feedback.block(_combat_feedback.screen(Rect2(mark.point_before_knockback-Vector2(2,2),Vector2(4,4))))
	for child: Node in ui.hud.get_children():
		if not child is Control or not child.is_visible_in_tree() or child==overlay:
			continue
		if child is Label and child.text.is_empty():
			continue
		_combat_feedback.block(child.get_global_transform_with_canvas()*Rect2(Vector2.ZERO,child.size))
	if is_instance_valid(touch_controls):
		var touch: Dictionary=touch_controls.snapshot()
		if touch.enabled and touch.gameplay_active:
			var tx: Transform2D=touch_controls.get_global_transform_with_canvas()
			for control: Rect2 in touch.controls.values():
				_combat_feedback.block(tx*control)
	_combat_feedback.seal_blockers()

func _feedback_enemy_bounds(id: String, p: Vector2, time: float, moving: bool, height: float) -> Rect2:
	var catalog: Script=art.actor_catalog(id)
	if catalog==null:
		return Rect2()
	var data: Dictionary=catalog.visual(id)
	if data.is_empty():
		return Rect2()
	var direction:=p.direction_to(hero)
	var cardinal: String="left" if direction.x<0 else "right"
	if absf(direction.y)>=absf(direction.x):
		cardinal="up" if direction.y<0 else "down"
	var frame: int=catalog.animation_frame(id,cardinal,time,moving)
	var size: Vector2=catalog.draw_size(id,frame,height)
	var pivot:=Vector2(size.x/2.0,size.y)
	if data.has("pivots"):
		var anchor: Array=data.pivots[frame]
		pivot=Vector2(anchor[0],anchor[1])*height/float(data.source_height)
	var src:=Rect2(catalog.frame_rect(id,frame))
	return _combat_feedback.image_bounds(data.path,src,Rect2((p-pivot).round(),size.round()),Callable(art,"motion_texture"))

func draw_combat_feedback_bar(enemy: Dictionary, frame: String, p: Vector2, time: float, boss: bool) -> void:
	var rect:=Rect2(p-Vector2(18,81 if boss else 45),Vector2(36,4))
	if _combat_feedback_frame:
		var target:=_feedback_enemy_bounds(frame,p,time,bool(enemy.get("moving",false)),72 if boss else 36)
		rect=_combat_feedback.place_bar(str(enemy.id),rect,target)
		if not rect.has_area():
			return
	var fraction: float=maxf(0,float(enemy.hp)/float(enemy.max_hp))
	draw_rect(rect,Color("223d3e"))
	draw_rect(Rect2(rect.position,Vector2(rect.size.x*fraction,rect.size.y)),Color("e39c81"))

func draw_combat_feedback_particle(font: Font, particle: Dictionary) -> void:
	var text: String=str(particle.text)
	var size: Vector2=font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,14)
	var baseline: Vector2=Vector2(particle.pos)-Vector2(size.x*.5,0)
	if _combat_feedback_frame and particle.has("sword_feedback_enemy"):
		var ascent: float=font.get_ascent(14)
		var desired:=Rect2(baseline-Vector2(0,ascent),Vector2(size.x,font.get_height(14)))
		var picked: Rect2=_combat_feedback.place_number(str(particle.sword_feedback_enemy),desired)
		if not picked.has_area():
			return
		baseline=picked.position+Vector2(0,ascent)
	elif _combat_feedback_frame:
		_combat_feedback.legacy_texts+=1
	draw_string(font,baseline,text,HORIZONTAL_ALIGNMENT_LEFT,-1,14,particle.color)

func combat_feedback_snapshot() -> Dictionary:
	return _combat_feedback.snapshot() if _combat_feedback_frame else {}
