extends "../base/festas_atuais.gd"
## Actual walks through the campaign. The controlled date uses daily sleep
## and an opening hour. Inputs travel, select and commit the activities.
const VISITS := [
	[7,570,"town",ReturnFair.ID],
	[23,1020,"lake",SeasonalFestivals.LIGHTS],
	[39,960,"marsh",SeasonalFestivals.VIGIL],
	[55,540,"town",SeasonalFestivals.ROOTS]
]
var _index:=0
var _page:=""
var _motion:bool
var _film:FileAccess
var _movie:Dictionary={}
var _log:Array=[]
var _thumbs:Array=[]

func _walk_festival_calendar(driver:Driver)->bool:
	_motion="--film" in OS.get_cmdline_user_args()
	if _motion:
		var dims:=root.get_texture().get_size()
		_movie={"width":int(dims.x),"height":int(dims.y),"fps":15,"frames":0,"segments":[]}
		_film=FileAccess.open(capture_dir.path_join("rgb.bin"),FileAccess.WRITE)
		if not _check(_film!=null,"Armazenamento do filme."):return false
	var scene:=driver.main
	var game:=root.get_node("Game")
	var rows:=VISITS.duplicate()
	if "--fair-only" in OS.get_cmdline_user_args():rows=rows.slice(0,1)
	if rows.size()>1:
		if not await driver.travel("lake") or not await _borrow_rod(driver):return false
	for entry: Array in rows:
		_page=str(entry[3])
		if not await driver.travel("farm") or not _advance_festival_day(game,entry[0]):return false
		game.minutes=entry[1]
		# Morning notices run on a UI clock independent of explicit simulation.
		if not await driver.travel(entry[2]):return false
		if scene.ui.toast_label.is_visible_in_tree():await create_timer(4.6).timeout
		var meeting:Vector2=ReturnFair.BOARD if _page==ReturnFair.ID else SeasonalFestivals.SITES[_page].board
		if not await _shot(driver,"entrada"):return false
		var pos:Vector2=meeting-Vector2(57,0)
		if not await driver.walk_to(scene.world.nearest_walkable(pos)):return false
		if not await _shot(driver,"posto"):return false
		if not await driver.walk_to(meeting):return false
		await driver.tap_key(KEY_E)
		if not _check(scene.ui.screen_id=="tradition_board","Posto de "+_page):return false
		var d:float=game.minutes
		if not await _cut(driver,"convite",1.76):return false
		if not _check(game.minutes==d,"Tempo da campanha suspenso na mesa."):return false
		await driver.tap_key(KEY_ESCAPE)
		if not _check(not scene.ui.modal and not _registered(game),"A recusa não registra o evento."):return false
		await driver.tap_key(KEY_E)
		if _page==ReturnFair.ID:
			if not await _market(driver):return false
		else:
			var site:Dictionary=SeasonalFestivals.SITES[_page]
			if not await driver.activate_button(site.start):return false
			if not await _cut(driver,"comeco",1.06):return false
			if _page==SeasonalFestivals.LIGHTS:
				if not await _lights(driver):return false
			else:
				for i in [2,0,1]:
					if not await driver.walk_to(site.stations[i]):return false
					await driver.tap_key(KEY_E)
					if not await _cut(driver,"acao"+str(i+1),2.20 if _page==SeasonalFestivals.VIGIL else .88):return false
		if not _check(_registered(game),"Recibo de "+_page):return false
		if not await driver.walk_to(meeting):return false
		await driver.tap_key(KEY_E)
		if not _check(scene.ui.screen_id=="tradition_board","Reabrir posto."):return false
		if not await _cut(driver,"registro",1.35):return false
		await driver.tap_key(KEY_ESCAPE)
	if _film:
		_film.close()
		FileAccess.open(capture_dir.path_join("filme.json"),FileAccess.WRITE).store_string(JSON.stringify(_movie,"\t"))
	FileAccess.open(capture_dir.path_join("visita.json"),FileAccess.WRITE).store_string(JSON.stringify(_log,"\t"))
	return true

func _registered(game:Node)->bool:
	return ReturnFair.completed(game) if _page==ReturnFair.ID else SeasonalFestivals.complete(game,_page)

func _market(driver:Driver)->bool:
	for i in [2,0,1]:
		if i!=2:
			if not await driver.walk_to(ReturnFair.BOARD):return false
			await driver.tap_key(KEY_E)
		var basket:Dictionary=ReturnFair.GOODS[i]
		if not await driver.activate_button("Levar cesta de "+str(basket.name).to_lower()):return false
		if i==2 and not await _cut(driver,"retirada",.66):return false
		if not await driver.walk_to(basket.at):return false
		await driver.tap_key(KEY_E)
		if not await _cut(driver,"acao"+str(i+1),.88):return false
	return true

func _lights(driver:Driver)->bool:
	var scene:=driver.main
	if not await driver.walk_to(Lakeshore.DECK.end-Vector2(36,22)):return false
	await driver.tap_key(KEY_6)
	_segment("arremesso")
	await driver.mouse_click_world(scene.hero+Vector2(64,0))
	if not _check(scene.fishing!=null,"Lançamento válido."):return false
	for i in range(18*60):
		if scene.fishing==null or scene.fishing.state=="bite":break
		driver.step()
		if _motion and i%4==0:await _append()
		elif i%120==0:await process_frame
	if not await _shot(driver,"boia"):return false
	await driver.tap_key(KEY_SPACE)
	return await _cut(driver,"fisgada",1.15)

func _shot(driver:Driver,label:String)->bool:
	var scene:=driver.main
	var game:=root.get_node("Game")
	_index+=1
	var name:="%02d_%s_%s"%[_index,_page,label]
	_log.append({"name":name,"day":game.day,"minute":game.minutes,"point":[scene.hero.x,scene.hero.y],
		"screen":scene.ui.screen_id,"receipt":_registered(game),"profile":"isolado","elapsed":scene.elapsed})
	return await _capture(name)

func _segment(label:String)->void:
	if _film:_movie.segments.append({"event":_page,"section":label,"start":_movie.frames})

func _append()->void:
	await process_frame
	RenderingServer.force_draw(false)
	var frame:=root.get_texture().get_image()
	frame.convert(Image.FORMAT_RGB8)
	_film.store_buffer(frame.get_data())
	_movie.frames+=1

func _cut(driver:Driver,label:String,seconds:float)->bool:
	var scene:=driver.main
	var card:Control=scene.ui.panel.get_child(0) if scene.ui.screen_id=="tradition_board" else null
	if card:card.set_process(false)
	var count:=ceili(seconds*15)
	_segment(label)
	for i in range(count):
		if card:
			card.advance_time(1.0/15.0)
		for j in range(4):driver.step()
		if _motion:await _append()
		if i==int(count*.49) and not await _shot(driver,label):return false
	if card:card.set_process(true)
	return true
