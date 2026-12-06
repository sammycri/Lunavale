extends SceneTree
## Two editions in one isolated profile. Walk from home, wait for opening,
## talk, play, trade, eat, display, sleep, reload and hear an afterword.
## --event=<id> --try=<list> --photos. --first or --days-fixture for diagnostics.
const Trial:=preload("res://tests/fixtures/festival_trial.gd")
const Driver:=preload("res://tests/real_input_driver.gd")
const Player:=preload("res://tests/fixtures/festival_player.gd")
const Catalog:=preload("res://scripts/festivals/catalog.gd")
const Residents:=preload("res://scripts/festivals/residents.gd")
const AlbumWords:=preload("res://scripts/festivals/album_words.gd")
const INBOX:=Vector2(765,463)
const SHELF:=Vector2(306,248)
const REACTION:={"linen":"flora","boats":"iara","stones":"mara","broth":"joana"}
var id:="linen"
var first_only:=false
var fast_days:=false
var photos:=false
var flags:PackedStringArray
var game
var app
var def: Dictionary
var driver:Driver
var person:Player
var report:Array[Dictionary]
var checks:=0
var failures:Array[String]
var output:=OS.get_environment("LUNAVALE_E8_OUTPUT")
var directory: String
var arms:=0
var seconds:=0.0
var nights:=0
var edition_year:=1
var last_piece:Dictionary
var first_piece:Dictionary
var visited:Array[String]
var absent:Array[String]
var economy:=0


func _initialize() -> void:
	flags=OS.get_cmdline_user_args()
	if not Trial.from_args():
		quit(1)
		return
	for arg:String in flags:
		if arg.begins_with("--event="): id=arg.trim_prefix("--event=")
	first_only="--first" in flags
	fast_days="--days-fixture" in flags
	photos="--photos" in flags and not output.is_empty() and DisplayServer.get_name()!="headless"
	if id not in Catalog.ids() or not REACTION.has(id):
		push_error("Pass --event=<available id>. Private profile needed for --try.")
		quit(1)
		return
	def=Catalog.get_event(id)
	_run.call_deferred()


func _run() -> void:
	game=root.get_node("Game")
	directory="user://festive-journey-%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	_boot()
	var ok:=await _journey()
	check(ok,"Whole journey complete")
	_halt()
	if not output.is_empty():
		var data:={"id":id,"published":id in Catalog.AVAILABLE,"flags":Array(flags),"checks":checks,"failures":failures,
				"nights":nights,"initial_funds":economy,"inputs":arms,"seconds":snappedf(seconds,.01),
				"steps":report,"people":visited,"story_gated":absent,"growth":game.festival_history(id)}
		var f:=FileAccess.open(output.path_join(id+"-route.json"),FileAccess.WRITE)
		if f:
			f.store_string(JSON.stringify(data,"  ")+"\n")
			f.close()
	for file in DirAccess.get_files_at(directory):
		DirAccess.remove_absolute(directory.path_join(file))
	DirAccess.remove_absolute(directory)
	for msg in failures:push_error(msg)
	print("Seasonal journey · %s · %d nights · %d moments · %d checks · %d failures · %d inputs · %.1f simulated s"%[id,nights,report.size(),checks,failures.size(),arms,seconds])
	quit(0 if failures.is_empty() else 1)


func check(ok:bool,msg:String) -> bool:
	checks+=1
	if not ok:failures.append(msg)
	return ok


func _boot() -> void:
	app=(load("res://scenes/release.tscn") as PackedScene).instantiate()
	app.save_directory=directory
	root.add_child(app)
	app.set_process(false)
	driver=Driver.new(app,1/30.0)
	person=Player.new(driver,_mark)


func _halt() -> void:
	arms+=driver.event_count
	seconds+=driver.simulated_seconds
	driver.release_all()
	failures.append_array(driver.failures)
	driver=null
	person=null
	app.ui.close()
	app.free()


func _reload(after_echo:=false) -> bool:
	_halt()
	await process_frame
	_boot()
	if not await _button("Continuar"):return false
	await _mark(("eco-guardado-%d" if after_echo else "retomada-%d")%game.day)
	return true


func _screen(expected:String) -> bool:
	return check(app.ui.modal and app.ui.screen_id==expected,"Expected %s. Got '%s'."%[expected,app.ui.screen_id])


func _view() -> Control:
	return app.ui.panel.get_child(0)


func _button(label:String) -> bool:
	return await driver.activate_button(label)


func _press() -> void:
	await driver.tap_key(KEY_E)


func _back() -> void:
	await driver.tap_key(KEY_ESCAPE)


func _mark(tag_name:String) -> void:
	var tag:="%s-%d-%s"%[id,edition_year,tag_name]
	var rendered_region:String=app.world.region
	var row:={"step":tag_name,"year":edition_year,"day":game.day,"time":snappedf(game.minutes,.01),
			"region":rendered_region,"position":[roundi(app.hero.x),roundi(app.hero.y)],"purse":game.money,
			"food":game.count(def.market.food),"screen":app.ui.screen_id,
			"seconds":snappedf(driver.simulated_seconds+seconds,.01),"inputs":driver.event_count+arms}
	if app.ui.modal:
		if _view().has_method("snapshot"):
			row["panel"]=_view().snapshot()
		elif app.ui.screen_id=="village_conversation":
			var lines:PackedStringArray
			for label:Label in app.ui.panel.find_children("*","Label",true,false):
				if label.visible and not label.text.is_empty():lines.append(label.text)
			row["voice"]=lines
	row["memory"]=game.festival_display(id)
	if photos:
		await driver.settle(2)
		await RenderingServer.frame_post_draw
		var filename:="%s.png"%tag
		var image:=root.get_texture().get_image()
		check(image.save_png(output.path_join(filename))==OK,"Captured "+tag)
		row["image"]=filename
	report.append(row)
	print(tag," ",game.day," ",floori(game.minutes)," ",app.hero," ",app.ui.screen_id)


func _stay_in_house() -> bool:
	if app.world.region=="farm_house":return true
	return await driver.travel("farm_house")


func _leave() -> bool:
	if not await driver.travel("farm"):return false
	return await driver.walk_to(Vector2(800,530))


func _night() -> bool:
	if not await _stay_in_house() or not await driver.walk_to_marker("bed",Vector2(3,20)):return false
	var day_before:int=game.day
	await _press()
	if not await _button("Descansar até amanhã"):return false
	nights+=1
	return check(game.day==day_before+1 and game.last_save_result.success,
			"Bed failed on day %d: %s"%[day_before,str(game.last_save_result)])


func _pass_days(target:int) -> bool:
	if not await _stay_in_house():return false
	while game.day<target:
		if fast_days:
			var old:int=game.day
			game.sleep_day()
			if game.day!=old+1:return false
			nights+=1
			if game.day%5==0:await driver.settle(1)
		else:
			if not await _night():return false
	return true


func _station(at:Vector2, role:String) -> bool:
	for off: Vector2 in [Vector2.ZERO,Vector2(8,0),Vector2(-8,0),Vector2(0,8)]:
		var place:=at+off
		if not app.world.walkable(place):continue
		if not await driver.walk_to(place):return false
		driver.step()
		if app.nearest.get("role")==role:
			await _press()
			return true
	return driver.fail("Not standing near %s at %s. Found %s." % [role,str(at),str(app.nearest)])


func _until_time(minutes:float) -> void:
	if game.minutes>=minutes:return
	# Only the stationary wait uses 10 Hz. The clock and schedules run
	# normally. Walking and the activity remain fixed at 30 Hz.
	driver.dt=.1
	await driver.advance((minutes-float(game.minutes))/1.35)
	driver.dt=1.0/30


func _arrive(date:int) -> bool:
	if not await _pass_days(date-1) or not await _leave():return false
	var state:Dictionary=game.festival_display(id)
	check(not state.participated,"No automatic participation")
	if not await _station(INBOX,"invite") or not _screen("festival_invite"):return false
	check(_view().snapshot().words.title==def.name,"Correct invitation")
	await _mark("convite")
	if not await _button("Dobrar convite") or not await _night() or not await _leave():return false
	await _mark("partida")
	if not await driver.travel(def.region):return false
	var point: Vector2=def.game_pos+Vector2(0,15)
	if not await _station(point,"game"):return false
	if not _screen("festival_schedule"):return false
	await _mark("preparo")
	if not await _button("Seguir passeio"):return false
	await _until_time(float(def.opens)+.05)
	if not check(game.minutes>=def.opens and game.minutes<=def.opens+1,"Expected opening"):return false
	await _mark("largada")
	return true


func _play() -> bool:
	var point:Vector2=def.game_pos+Vector2(0,15)
	if not await _station(point,"game") or not _screen("festival_game"):return false
	var before:Dictionary=game.festival_display(id)
	var start_time:float=game.minutes
	if edition_year==2:
		check(before.had_previous and before.previous_work==first_piece,"Previous year present")
		check(_view().activity.previous==first_piece,"Game received the previous work")
	else:
		await _back()
		check(not game.festival_display(id).participated and not app.ui.modal,"No reward on cancel")
		if not await _station(point,"game") or not _screen("festival_game"):return false
		start_time=game.minutes
	var round_set:Array=[0,1,2] if edition_year==1 else [3]
	var older: Dictionary
	for index:int in round_set:
		if not await person.play(id,index):return false
		if not older.is_empty() and older!=person.last_work:
			if not _screen("festival_compare"):return false
			await _mark("escolha-%d"%index)
			if not await _button("Manter" if index==1 else "Expor"):return false
		if not _screen("festival_receipt"):return false
		var stored:Dictionary=game.festival_display(id)
		var desired:Dictionary=older if index==1 else person.last_work
		if not check(stored.participated and stored.work==desired, "Authorship accepted"):return false
		check(is_equal_approx(game.minutes,start_time),"Clock stopped on the table")
		older=stored.work
		await _mark("recibo-%d"%index)
		if index!=round_set[-1] and not await _button("Jogar de novo"):return false
	last_piece=older
	if edition_year==1:first_piece=last_piece
	return await _button("Seguir passeio")


func _market() -> bool:
	if not await _station(def.stall_pos+Vector2(0,16),"stall") or not _screen("festival_market"):return false
	var start:int=game.money
	var item: String=def.market.food
	await _mark("banca")
	if not await _button("Ver "+str(def.market.piece).get_slice(" ",0).to_lower()):return false
	check(game.money==start,"Inspection free")
	if edition_year==1:
		if not await _button("Pagar 48") or not _screen("festival_bought"):return false
		check(game.money==start-48 and game.festival_display(id).piece,"One permanent purchase")
		await _mark("peca")
	else:
		check(_view()._actions.size()==1 and not _view().data.reason.piece.is_empty(),"Paper remains sold")
	if not await _button("Voltar à banca"):return false
	if not await _button("Ver "+str(game.item_name(item)).get_slice(" ",0).to_lower()):return false
	var purse: int=game.money
	check(_view().data.state.food_left==3,"Three snacks on fresh edition")
	await _mark("lanche")
	if not await _button("Pagar 24") or not _screen("festival_bought"):return false
	check(game.money==purse-24 and game.count(item)==1,"Snack carried")
	return await _button("Seguir passeio")


func _consume() -> bool:
	await driver.tap_key(KEY_I)
	if not _screen("inventory"):return false
	var item:String=def.market.food
	var found:Button
	for node:Button in app.ui.panel.find_children("*","Button",true,false):
		if node.get_meta("item_id","")==item and node.is_visible_in_tree():
			found=node
			break
	if not found:return driver.fail("No snack icon in inventory")
	var center:=root.get_final_transform()*(found.get_global_transform_with_canvas()*(found.size*.5))
	await driver.mouse_click(center)
	await _mark("na-mochila")
	var present:float=game.hunger
	var chosen:Button
	for node:Button in app.ui.panel.find_children("*","Button",true,false):
		if node.text=="Consumir 1" and node.is_visible_in_tree():
			chosen=node
	if not chosen:
		var all:=PackedStringArray()
		for node:Button in app.ui.panel.find_children("*","Button",true,false):
			if node.is_visible_in_tree() and not node.text.is_empty():all.append(node.text)
		return driver.fail("No food action. Visible: "+", ".join(all))
	center=root.get_final_transform()*(chosen.get_global_transform_with_canvas()*(chosen.size*.5))
	await driver.mouse_click(center)
	if not check(game.count(item)==0 and game.hunger>=present,"Ate snack"):return false
	if app.ui.modal:await _back()
	return true


func _public() -> bool:
	# Discover the mounting through the public world target interface.
	# All four guests have different physical arrangements.
	var site:=Vector2.INF
	var score:=INF
	var pos:Vector2=def.game_pos
	for y in range(int(pos.y)-210,int(pos.y)+211,8):
		for x in range(int(pos.x)-290,int(pos.x)+291,8):
			var p:=Vector2(x,y)
			var target:Dictionary=app.world.festival_target(p,game.day,game.minutes)
			if target.get("role")!="shelf" or not app.world.walkable(p):continue
			var d:float=target.pos.distance_to(p)
			if d<score:
				score=d
				site=p
	if not check(site!=Vector2.INF,"Mount found"):return false
	if not await _station(site,"shelf") or not _screen("festival_album"):return false
	check(_view().snapshot().work==last_piece and _view().options.public_site,"Public piece matches")
	await _mark("na-festa")
	await _back()
	return true


func _home() -> bool:
	if not await driver.travel("farm_house") or not await _station(SHELF,"shelf") or not _screen("festival_album"):return false
	check(_view().snapshot().work==last_piece and not _view().options.public_site,"Chosen work on shelf")
	await _mark("na-estante")
	var verbs:=AlbumWords.verbs(id,false)
	if not await _button(verbs[0]):return false
	_view().advance_time(1.0)
	await _mark("obra")
	if not await _button(verbs[1]):return false
	check(_view().snapshot().piece,"Permanent purchase in album")
	await _mark("compra")
	await _back()
	if not await _night() or not await _reload():return false
	check(game.festival_display(id).work==last_piece,"Exhibit durable")
	check(game.festival_history(id).size()==edition_year,"Each year survives")
	check(game.money==economy-48-edition_year*24 and game.count(def.market.food)==0,"Purchase and use durable")
	return true


func _greet() -> bool:
	var jobs:Array[Dictionary]
	var expected_people:=0
	for npc:String in Residents.cast_members(id):
		if npc in ["rony","clovis"] and app._festival_priority(npc):
			check(not app._resident_at_festival(npc), "Guest awaits campaign introduction")
			absent.append(npc)
			continue
		expected_people+=1
		for minute in range(ceili(game.minutes),int(def.closes)):
			if Residents.goal(def,npc,minute).is_empty():continue
			var end:int=minute
			while end<int(def.closes) and not Residents.goal(def,npc,end).is_empty():end+=1
			jobs.append({"npc":npc,"start":minute,"end":end})
			break
	jobs.sort_custom(func(a:Dictionary,b:Dictionary):return a.end<b.end)
	check(jobs.size()==expected_people and jobs.size()>=3,"All available shifts reachable")
	for job in jobs:
		var npc:String=job.npc
		await _until_time(job.start+0.1)
		# A shift may change pose or station as we walk up to the person.
		for attempt in 3:
			while not app._resident_at_festival(npc) and game.minutes<job.end:
				await driver.advance(1)
			if game.minutes>=job.end:break
			if not await driver.approach_npc(npc):return false
			if app._resident_at_festival(npc):break
		if not check(app._resident_at_festival(npc),"Reached "+npc+" shift"):return false
		await _press()
		if not _screen("village_conversation"):return false
		var ask:String=Residents.dialogue(id,npc,game.festival_display(id)).ask
		await _mark("pessoa-"+npc)
		if not await _button(ask):return false
		if not _screen("village_conversation"):return false
		if not await _button("Até mais"):return false
		visited.append(npc)
	return true


func _react() -> bool:
	return await _afterword(REACTION[id])


func _afterword(who:String) -> bool:
	var arc:=Residents.arc(who)
	var played:int=game.day-1
	if not check(not arc.is_empty() and arc.event==id,"Afterword belongs to reviewed event"):return false
	var loc:String=app.npc_states.get(who,{}).get("area",def.region)
	var ready:=false
	for area: String in [def.region,"town","farm","grove","lake","marsh","stone"]:
		if not await driver.travel(area):return false
		loc=str(app.npc_states.get(who,{}).get("area",loc))
		if loc==area:
			ready=true
			break
		for portal:Dictionary in app.world.portals:
			if portal.target==loc:
				if not await driver.cross_portal(portal):return false
				ready=true
				break
		if ready:break
	if not ready:return driver.fail("No pathway to "+who+" at "+loc)
	if not await driver.approach_npc(who):return false
	await _press()
	if not await _button(arc.label):return false
	await _mark("reencontro")
	if not await _button("Guardar lembrança"):return false
	if not check(game.festival_echo_seen(id,played,arc.key),"Public afterword recorded"):return false
	if not await _reload(true):return false
	check(game.festival_echo_seen(id,played,arc.key),"Read survives reload")
	if app.world.region not in Driver.GRAPH:
		for portal:Dictionary in app.world.portals:
			if portal.target in Driver.GRAPH:
				if not await driver.cross_portal(portal):return false
				break
	return true


func _journey() -> bool:
	if not await _button("Nova história") or not await _button("Abrir a porta"):return false
	check(game.day==1 and app.world.region=="farm","Clean story")
	economy=game.money
	var date:=Catalog.date_in_year(def)
	for year in range(1,2 if first_only else 3):
		edition_year=year
		if not await _arrive(date):return false
		if not await _play():return false
		if not await _market() or not await _consume():return false
		if not await _public():return false
		if not await _greet():return false
		if not await _home():return false
		if not await _react():return false
		date+=56
	return true
