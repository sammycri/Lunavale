extends "res://docs/evidence/e8_festivais/paisagem/portatil/festas/visita.gd"
const Stove=preload("res://scripts/festivals/broth_street.gd")
func draw_winter()->void:
	lightkit.field.queue_redraw()
	lightkit.view.render_target_update_mode=SubViewport.UPDATE_ONCE
	queue_redraw()
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
func place(p:Vector2)->Array:
	var screen:=get_global_transform_with_canvas()*p
	return [roundi(screen.x),roundi(screen.y)]
func pair(key:String,minute:float,expect_gain:float)->void:
	Game.minutes=minute
	# Keep pose, snow pixels and time of day invariant in the A/B pair.
	update_camera(0.,true)
	for i in 24:
		_process(1./30.)
		Game.minutes=minute
	lightkit.hour=-2000.
	sync_lighting()
	ui.hud.hide()
	ui.toast_timer=0.
	ui.toast_label.hide()
	var court=lightkit.field.winter
	if expect_gain<0:
		require(court.sources.is_empty(),key+" sources should have left")
	else:
		require(court.sources.size()==6,key+" expected six actual lights")
		require(abs(court.gain-expect_gain)<.07,key+" unexpected intensity "+str(court.gain))
	var data:={"minute":minute,"gain":court.gain,"day":Game.day,"region":world.region,"slots":{},"physical":[]}
	data["slots"]["traveler"]=place(hero)
	for guest:String in _roster_goals:
		if npc_states.has(guest):data["slots"][guest]=place(npc_states[guest].pos)
	for wick:Vector2 in court.sources:data["physical"].append(place(wick))
	delivery.runs[key]=data
	for pass_:String in ["com","sem"]:
		if pass_=="sem":court.gain=0.
		await draw_winter()
		await draw_winter()
		var im:=get_viewport().get_texture().get_image()
		require(im.save_png(OS.get_environment("LUNAVALE_E8_OUTPUT").path_join(key+"_"+pass_+".png"))==OK,"Missing PNG")
	court.gain=data.gain
func begin_visits()->void:
	change_preference("touch_controls","off")
	new_game()
	if ui.modal:ui.close()
	set_process(false)
	var center:=Vector2(804,635)
	while Game.day<45:Game.sleep_day()
	Game.minutes=1212.
	set_region("marsh",center,false)
	await pair("vespera",1212.,-1.)
	Game.sleep_day()
	Game.minutes=923
	set_region("marsh",center,false)
	npc_states.clear()
	for i in 80:update_npcs(.35)
	await pair("preparo",923.,0.)
	await pair("acendendo",960.45,.5)
	await pair("aberto",992.,1.)
	await pair("tarde",1110.,1.)
	npc_states.clear()
	Game.minutes=1211.
	for i in 90:update_npcs(.35)
	await pair("noite",1211.,1.)
	use_touch=false
	if await booth_front(Festivals.get_event("broth"),"game"):
		if await broth_session():
			await quiet()
			press()
			print("RESULT ",ui.screen_id)
			await quiet()
			press()
	hero=center
	require(Game.festival_display("broth").has_keepsake,"No winter work")
	await pair("caneca",1212.,1.)
	change_preference("reduced_effects",true)
	await pair("calmo",1212.,1.)
	await pair("apagando",1259.55,.5)
	await pair("fechado",1288.,0.)
	Game.sleep_day()
	await pair("amanheceu",1212.,-1.)
	set_region("marsh",center,false)
	await pair("depois",1212.,-1.)
	set_region("lake",Vector2(1114,681),false)
	await pair("cais",1212.,-1.)
	while Game.day<102:Game.sleep_day()
	set_region("marsh",center,false)
	await pair("segundo_ano",1212.,1.)
	report_result()
