extends "res://docs/evidence/e8_festivais/paisagem/portatil/festas/visita.gd"
## Director of this one campaign visit. Chronology, inventory, input, camera,
## panel animations, music and set dressing come from the playable release.
## The harness fast-forwards off-camera days and chooses a mark to walk from.
const RoomMarks = preload("res://scripts/festivals/stage.gd")
const DT:=1./30
var clock_f:=0
var film_marks:Dictionary
var film_cues:Array
var take:bool
var film_path:String
var story_input:String
var film_origin:int
var coords:Dictionary
var alarms:Array
var attendees:Dictionary
var screens:Array
var archive_path:String
var raw_video:FileAccess
func visit_timeout()->float:return 560.

func sfx(kind:String)->void:
	film_cues.append([clock_f,kind])
	super(kind)

func still(key:String)->void:
	if take:return
	get_viewport().get_texture().get_image().save_png(film_path.path_join(key+".png"))

func shoot(count:int,name_:String="")->void:
	var label=current+"_"+name_
	if name_:
		film_marks[label]=clock_f
		coords[label]=[Game.day,Game.minutes,world.region,hero.x,hero.y,ui.screen_id]
		print("%s %d" % [label,clock_f])
	for ix in count:
		var pivot:=not name_.is_empty() and ix==mini(15,count-1)
		var due:=take or pivot or ix==count-1 or clock_f%12==0
		if due:await get_tree().process_frame
		_process(DT)
		var panel:=screen_now()
		if panel and panel.has_method("advance_time"):
			panel.set_process(false)
			panel.advance_time(DT)
		ui.hud.hide()
		ui.toast_timer=0
		ui.toast_label.hide()
		ui.hint_label.hide()
		queue_redraw()
		if due:
			await RenderingServer.frame_post_draw
			if raw_video:
				var img:=get_viewport().get_texture().get_image()
				img.convert(Image.FORMAT_RGB8)
				raw_video.store_buffer(img.get_data())
			if take:
				var pt:=get_global_transform_with_canvas()*hero
				screens.append([roundi(pt.x),roundi(pt.y)])
			if clock_f==0:film_origin=Engine.get_frames_drawn()
			if take and Engine.get_frames_drawn()!=film_origin+clock_f:alarms.append(clock_f)
			if pivot:still(label)
		clock_f+=1

func stage_wait(want:String,delay:int,name_:String="")->void:
	var n:=0
	while str(screen_now().snapshot().phase)!=want and n<200:
		await shoot(1)
		n+=1
	if not require(n<200,"Can't find stage "+want):report_result();return
	await shoot(delay,name_)

func opening_scene()->void:
	current="opening"
	Game.minutes=406
	set_region("farm",Vector2(800,510),false)
	await shoot(48,"farm")
	Input.action_press("move_right")
	await shoot(75,"farm_path")
	Input.action_release("move_right")
	await shoot(45,"farm_after")
	Game.minutes=408
	set_region("forest",Vector2(650,610),false)
	await shoot(120,"wood")
	Game.minutes=546
	set_region("grove",Vector2(594,704),false)
	await shoot(120,"grove")
	Game.minutes=400
	set_region("lake",Vector2(1150,600),false)
	await shoot(120,"lake")
	Game.minutes=1230
	set_region("lake",Vector2(1182,652),false)
	await shoot(128,"lights")
	if "--sample" in OS.get_cmdline_user_args():report_result()

## Frame the side approach through an unobstructed lane. The shoulder turn
## follows actual input over the final couple of steps toward the table.
func walk_lane(point:Vector2,role:String,mark_:String,right:bool)->bool:
	var best:=-1.
	var width:=0
	var climb:=0
	var lane:=point
	var final:=point
	var step:=Vector2.RIGHT*WALK_SPEED*DT*(1 if right else -1)
	for dy:int in [29,25,20]:
		hero=point+Vector2.DOWN*dy
		if not world.walkable(hero):continue
		find_nearest()
		if nearest.get("role","")!=role:continue
		for rise:int in [6,4,8,11,3,0,14]:
			var corner:=hero+Vector2.DOWN*rise*WALK_SPEED*DT
			var open:=true
			for i in rise+1:
				if not world.walkable(corner-Vector2.DOWN*i*WALK_SPEED*DT):open=false;break
			if not open:continue
			var reach:=0
			for i in 91:
				if not world.walkable(corner-step*(i+1)):break
				reach+=1
			var rank:=float(reach)-.28*absi(rise-5)
			for guest:String in _roster_goals:
				if npc_states.has(guest):
					var foot:Vector2=npc_states[guest].pos
					var dist:=Geometry2D.get_closest_point_to_segment(foot,corner,corner-step*reach).distance_to(foot)
					if dist<30:rank-=17
			if rank>best:
				width=reach
				climb=rise
				final=hero
				lane=corner
				best=rank
	if width<25:
		print("SHORT LANE ",width)
		return await walk_film(point,role,mark_)
	var verb:="move_right" if right else "move_left"
	hero=lane-step*width
	update_camera(0.,true)
	facing=step.normalized()
	transition_cooldown=5.
	print("LANE ",hero," via ",lane," → ",final)
	await shoot(40,mark_+"_start")
	Input.action_press(verb)
	await shoot(width,mark_)
	Input.action_release(verb)
	Input.action_press("move_up")
	await shoot(climb,mark_+"_turn")
	Input.action_release("move_up")
	if not require(hero.distance_to(final)<5.5,"Lane stuck "+str(hero)+" at "+str(final)):return false
	await shoot(31,mark_+"_end")
	find_nearest()
	if not require(nearest.get("role","")==role,"Can't reach on lane"):return false
	joy(JOY_BUTTON_A)
	return true

func walk_film(point:Vector2,role:String,mark_:String="walk",ideals:Array=[])->bool:
	const vector:=[Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT,Vector2.UP]
	const action:=["move_up","move_right","move_left","move_down"]
	var best:=-1.
	var last:=point
	var heading:=0
	var width:=0
	for delta_y in [30,26,22,19,16]:
		for delta_x in [0,12,-12,23,-23]:
			hero=point+Vector2(delta_x,delta_y)
			if not world.walkable(hero):continue
			find_nearest()
			if nearest.get("role","")!=role:continue
			for j in vector.size():
				var extent:=0
				for step in 68:
					var pos:Vector2=hero+vector[j]*(step+1)*WALK_SPEED*DT
					if not world.walkable(pos):break
					extent+=1
				var start:Vector2=hero+vector[j]*WALK_SPEED*DT*extent
				var rank:=float(extent)+(4 if j in ideals else 0)+(16 if j==0 else 0)
				for guest:String in _roster_goals:
					if npc_states.has(guest):
						var guest_at:Vector2=npc_states[guest].pos
						var gap:=Geometry2D.get_closest_point_to_segment(guest_at,start,hero).distance_to(guest_at)
						if gap<27:rank-=22.
				if rank>best:
					heading=j
					width=extent
					best=rank
					last=hero
	if best<0:return require(false,"No mark "+role)
	hero=last+vector[heading]*width*WALK_SPEED*DT
	update_camera(0.,true)
	transition_cooldown=5.0
	print("WALK ",hero," → ",last)
	facing=-vector[heading]
	await shoot(54,mark_+"_start")
	Input.action_press(action[heading])
	await shoot(width,mark_)
	Input.action_release(action[heading])
	if not require((hero-last).length()<5.5,"Walk ended at "+str(hero)+", expected "+str(last)):return false
	await shoot(50,mark_+"_end")
	find_nearest()
	if not require(nearest.get("role","")==role,"Wrong target "+str(nearest)):return false
	joy(JOY_BUTTON_A)
	return true

func letters_cut()->void:
	for i in 6:
		await stage_wait("sort",33,"sort%d"%i)
		var card:Vector3i=screen_now().snapshot().card
		press(card.x if card.z else card.y)
	await stage_wait("sign",48,"stamp")
	press(1)

func leaves_cut()->void:
	for pos in [[2,3],[1,8]]:
		await stage_wait("matrix",40,"matrix"+str(pos[0]))
		press(pos[0])
		await stage_wait("position",42,"place"+str(pos[0]))
		press(pos[1])
	for phase in ["ready","closed","printed"]:
		await stage_wait(phase,32,phase)
		press()

func sailing_cut()->void:
	await stage_wait("afloat",0,"sail")
	for i in 1600:
		var state:Dictionary=screen_now().snapshot()
		if state.phase=="review":
			require(state.gates==15 and state.grounded==0,"Unfinished sail")
			return
		if state.phase=="afloat" and i%30==0:
			var adjust:=clampi(roundi(((float(state.target)-float(state.lateral))*.8-.26*float(state.wind)-.35*float(state.speed))/.33),-2,2)
			if adjust!=state.trim:press(1 if adjust>int(state.trim) else 0)
		await shoot(1,"lap"+str(i) if i%90==1 else "")
	require(false,"Dock not reached")

func stones_cut()->void:
	await stage_wait("listening",1,"phrase")
	var prompt:Array=screen_now().snapshot().prompt
	for j in 4:
		await stage_wait("answer",20 if j==0 else 12,"echo%d"%j)
		press(posmod(prompt[j]-1,4))
	await stage_wait("compare",40,"compare")
	require(screen_now().snapshot().matched==4,"Stones differ")
	press()
	await stage_wait("rest",26,"rest")
	press(2)
	for ix in [0,2,1]:
		await stage_wait("compose",15,"compose%d"%ix)
		press(ix)
	await stage_wait("select",37,"select")
	press()

func serving_cut()->void:
	for client in 3:
		var k:=str(client)
		await stage_wait("vessel",45,"vessel"+k)
		var order:Dictionary=screen_now().snapshot().order
		press(order.vessel)
		await stage_wait("measure",24,"measure"+k)
		for i in int(order.level):
			press(0)
			await stage_wait("measure",15)
		press()
		await stage_wait("topping",25,"topping"+k)
		press(order.topping)
		await stage_wait("check",35,"check"+k)
		press()
		await stage_wait("received",85,"serve"+k)
		press()
	
func turn_story(want:String)->void:
	for b:Button in ui.panel.find_children("*","Button",true,false):
		if b.text.contains(want) and b.is_visible_in_tree():
			b.grab_focus()
			b.pressed.emit()
			return
	require(false,"Not found "+want)
	report_result()

func letter_cut()->void:
	if not await walk_lane(RoomMarks.LETTER,"letter","desk",false):return
	for beat in [["message","viagem"],["bus","papel"],["leaf","café"],["invite","Enviar"],["sealed","praça"]]:
		await shoot(135,beat[0])
		turn_story(beat[1])
	require(Game.festival_letter(Game.day).get("intent")=="coffee","Letter unsent")
	
func settle_cast(id:String)->void:
	npc_states.clear()
	for _k in 90:update_npcs(.35)
	var pose:Dictionary
	for who:String in _roster_goals:
		if npc_states.has(who):
			var p:Vector2=npc_states[who].pos
			pose[who]=[p.x,p.y,npc_states[who].area,_resident_at_festival(who)]
	attendees[id]=pose
	print("CAST ",id," ",pose)

func cafe_cut()->void:
	current="coffee"
	Game.sleep_day()
	Game.minutes=480
	npc_states.clear()
	update_npcs(.02)
	var state:Dictionary=npc_states.celia
	set_region(state.area,state.pos+Vector2(0,20),false)
	for d:Vector2 in [Vector2(0,14),Vector2(-16,0),Vector2(16,0),Vector2(0,-17)]:
		hero=npc_states.celia.pos+d
		find_nearest()
		if nearest.get("kind")=="npc" and nearest.get("id")=="celia":break
	update_camera(0.,true)
	facing=Vector2.UP
	joy(JOY_BUTTON_A)
	await shoot(122,"met")
	turn_story("Ficar com Célia")
	for beat in [["town","Continuar"],["sugar","Duas"],["answer","Continuar"],["saudade","Guardar lembrança"]]:
		await shoot(138,beat[0])
		turn_story(beat[1])
	require(Game.festival_echo_seen("post",4,"celia_letter"),"No echo")

func market_cut(event:Dictionary)->void:
	if not await walk_film(event.stall_pos,"stall","market",[0]):return
	await shoot(105,"counter")
	press()
	await shoot(92,"goods")
	press()
	require(Game.festival_display(event.id).piece,"Missing piece")
	await shoot(101,"bought")
	press(101)

func annual_visit(id:String)->void:
	var event:Dictionary=Festivals.get_event(id)
	current=id
	if ui.modal:ui.close()
	while Game.day<FestivalDates[id]:Game.sleep_day()
	Game.minutes={"post":620,"linen":560,"boats":970,"stones":1063,"broth":1212}[id]
	set_region(event.region,event.game_pos+Vector2.DOWN*24,false)
	settle_cast(id)
	if id=="stones":await market_cut(event)
	if id in ["post","linen","broth"]:
		if not await walk_lane(event.game_pos,"game","walk",id=="linen"):return
	elif not await walk_film(event.game_pos,"game","walk",[1,2]):return
	await shoot(78,"welcome")
	press()
	match id:
		"post":await letters_cut()
		"linen":await leaves_cut()
		"boats":await sailing_cut()
		"stones":await stones_cut()
		"broth":await serving_cut()
	await stage_wait("review",88,"review")
	press()
	await shoot(118,"keep")
	require(ui.screen_id=="festival_receipt" and Game.festival_display(id).has_keepsake,"No receipt")
	press()
	await shoot(65,"farewell")
	if id=="post":
		await letter_cut()
		await cafe_cut()

func album_cut()->void:
	current="home"
	Game.minutes=1176
	set_region("farm_house",RoomMarks.SHELF_CONTACT,false)
	if not await walk_film(RoomMarks.SHELF_CONTACT,"shelf"):return
	await shoot(83,"shelf")
	for i in 5:
		press(i)
		await shoot(65,"page"+str(i))
		press()
		await shoot(81,"turn"+str(i))
	ui.close()
	await shoot(144,"home")

func begin_visits()->void:
	film_path=OS.get_environment("LUNAVALE_E8_OUTPUT")
	take="--take" in OS.get_cmdline_user_args()
	if "--rgb" in OS.get_cmdline_user_args():
		raw_video=FileAccess.open(film_path.path_join("cor.rgb"),FileAccess.WRITE)
		if not raw_video:get_tree().quit(2);return
	AudioServer.set_bus_mute(0,false)
	change_preference("touch_controls","off")
	new_game()
	if ui.modal:ui.close()
	music_volume=0.
	effects_volume=1.
	music._in_focus=true
	music._resumed=true
	start_audio()
	set_process(false)
	var segment:="whole"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--part="):segment=arg.trim_prefix("--part=")
	archive_path=film_path.get_base_dir().path_join("year.json")
	if segment=="home":
		var err:=DirAccess.copy_absolute(archive_path,ProjectSettings.globalize_path(Game.save_override))
		if not require(err==OK and Game.load_game(),"Previous year's progress missing"):report_result();return
	else:
		if segment!="lanes":await opening_scene()
		for id in FestivalDates:
			if segment=="lanes" and id in ["boats","stones"]:continue
			await annual_visit(id)
			if delivery.status!="ok":break
		if take and segment=="year" and delivery.status=="ok":
			require(Game.save_game(),"Can't save year")
			require(DirAccess.copy_absolute(ProjectSettings.globalize_path(Game.save_override),archive_path)==OK,"Can't copy year")
	if delivery.status=="ok" and segment not in ["year","lanes"]:await album_cut()
	if raw_video:raw_video.close()
	delivery["screen_points"]=screens
	delivery["cast"]=attendees
	delivery["cues"]=film_cues
	delivery["marks"]=film_marks
	delivery["locations"]=coords
	delivery["origin"]=film_origin
	delivery["total"]=clock_f
	delivery["dropped"]=alarms
	delivery["engine"]=Engine.get_version_info().string
	delivery["gpu"]=RenderingServer.get_video_adapter_name()
	report_result()
