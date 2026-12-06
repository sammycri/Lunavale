extends "res://tests/test_festival_route.gd"
## Two years from the title. The player controls every journey, trade and activity.
## The application is never teleported, dated or provisioned by this program.
const Guide = preload("res://tools/festival_tour/guide.gd")
const Goods = preload("res://scripts/e3_return_fair.gd")
const Seasons = preload("res://scripts/e3_seasonal_festivals.gd")
const Lake = preload("res://scripts/e3_lake_sereno.gd")
const Story = preload("res://scripts/vertical_slice_story.gd")
var pieces:Dictionary
var receipts:PackedStringArray
var logbook:Array[Dictionary]
var sleeps:Array[Dictionary]
var earnings:=0
var spending:=0
var fish_sales:=0
var side_pay:=0


func _initialize() -> void:
	flags=OS.get_cmdline_user_args()
	if not Trial.from_args() or Guide.cards().size()!=9:
		push_error("The complete calendar requires nine available dates.")
		quit(2)
		return
	photos="--photos" in flags and not output.is_empty() and DisplayServer.get_name()!="headless"
	_run.call_deferred()


func _run() -> void:
	game=root.get_node("Game")
	directory="user://calendar-run-%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	_boot()
	check(await _journey(),"112-day journey reached the end")
	if app.ui.modal:print(_labels())
	_halt()
	var data:={"published":Catalog.AVAILABLE, "flags":Array(flags),"checks":checks,"failures":failures,
		"actions":arms,"seconds":snappedf(seconds,.01),"nights":nights,"dates":logbook,"earnings":earnings,"spending":spending,
		"fish_sales":fish_sales,"side_pay":side_pay,"initial_purse":economy,"final_purse":game.money,
		"works":pieces,"traditional":receipts,"day":game.day,"locations":report,"bed":sleeps,
		"engine":Engine.get_version_info().string,"driver":DisplayServer.get_name(),
		"test_script":FileAccess.get_sha256("res://tests/test_festival_calendar_run.gd")}
	if not output.is_empty():
		var f:=FileAccess.open(output.path_join("dois_anos.json"),FileAccess.WRITE)
		if f:
			f.store_string(JSON.stringify(data,"  ")+"\n")
			f.close()
	for file in DirAccess.get_files_at(directory):
		DirAccess.remove_absolute(directory.path_join(file))
	DirAccess.remove_absolute(directory)
	for msg in failures:push_error(msg)
	print("Calendar · %d nights · %d events · %d checks · %d failures · %d inputs · %.1f simulated s"%[nights,logbook.size(),checks,failures.size(),arms,seconds])
	quit(0 if failures.is_empty() else 1)


func _mark(tag_name:String) -> void:
	var row:={"step":tag_name,"event":id,"year":edition_year,"day":game.day,"minute":snappedf(game.minutes,.1),
		"region":app.world.region,"position":[roundi(app.hero.x),roundi(app.hero.y)],"wallet":game.money,
		"view":app.ui.screen_id,"inputs":arms+driver.event_count}
	if photos and tag_name in ["mapa-aberto","agenda","largada","ato","recibo-0","recibo-3","obras","eco","fechado","saldo","jantar"]:
		await driver.settle(2)
		await RenderingServer.frame_post_draw
		var fn:="%02d-%s-%s.png"%[game.day,id,tag_name]
		check(root.get_texture().get_image().save_png(output.path_join(fn))==OK,"Image "+fn)
		row["image"]=fn
	report.append(row)
	print(game.day, " ",id, " ",tag_name, " ",app.world.region, " ",floori(game.minutes), " ",game.money)
	if tag_name=="partida":await _map("Em preparo")
	if tag_name=="largada":await _map("Em festa")
	if tag_name=="fechado":await _map("")


func _map(phase:String) -> void:
	await driver.tap_key(KEY_M)
	if not _screen("vale_map"):return
	var marker:Button=app.ui.panel.find_child("Place_"+str(def.region),true,false)
	if not check(marker!=null,"Region on map"):return
	if not await _click(marker):return
	var card:Control=app.ui.panel.find_child("MapFestival",true,false)
	if phase.is_empty():
		check(marker.icon==null and card==null,"Closed fête absent from map")
	else:
		check(marker.icon!=null and str(def.name) in marker.accessibility_name,"Festival pin has illustration and accessible name")
		if check(card!=null and card.visible,"Festival card visible"):
			var text:=""
			for n:Label in card.find_children("*","Label",true,false):text+=" "+n.text
			for detail:String in [phase,Guide.hours(def),def.name,def.location]:
				check(detail in text,"Map detail missing "+detail)
	if phase=="Em festa":await _mark("mapa-aberto")
	await _back()
	check(not app.ui.modal,"Map closed")


func _labels() -> PackedStringArray:
	var labels:=PackedStringArray()
	if app.ui.modal:
		for b:Button in app.ui.panel.find_children("*","Button",true,false):
			if b.is_visible_in_tree() and not b.disabled: labels.append(b.text)
	return labels


func _night() -> bool:
	var first:int=game.day
	var before:int=arms+driver.event_count
	if not await super():return false
	sleeps.append({"from":first,"to":game.day,"region":app.world.region,"purse":game.money,
		"inputs_before":before,"inputs_after":arms+driver.event_count,"saved":game.last_save_result.success})
	return true


func _calendar() -> bool:
	await driver.tap_key(KEY_J)
	if not await _button("Moradores e aniversários") or not await _button("Calendário do vale"):return false
	var season:int=game.season_index()
	for e in Guide.cards():
		id=e.id
		while e.season!=season:
			if not await _button("Estação ›"):return false
			season=(season+1)%4
		if not await _button("%02d"%e.day):return false
		var lines:=PackedStringArray()
		for n:Label in app.ui.panel.find_children("*","Label",true,false):
			if n.is_visible_in_tree():lines.append(n.text)
		var text:=" ".join(lines)
		for detail:String in [e.name,e.location,Guide.hours(e)]:
			check(text.contains(detail),"Calendar missing "+detail)
		await _mark("agenda")
	for turn in 6:
		if not app.ui.modal:break
		await _back()
	return check(not app.ui.modal,"Calendar closes")


func _closing() -> bool:
	if edition_year==1:return true
	if not await driver.walk_to(def.game_pos+Vector2(0,18)):return false
	await _until_time(float(def.closes)+.1)
	if not check(game.minutes>=def.closes,"Closing hour"):return false
	if id in Catalog.ids():
		if not await _station(def.game_pos+Vector2(0,18),"game"):return false
		if not _screen("festival_schedule") or not await _button("Seguir passeio"):return false
	else:
		check(app._local_festival().is_empty(),"Legacy activity closed")
		app.find_nearest()
		check(app.nearest.get("id")!=id,"Legacy place no longer invites")
	await _mark("fechado")
	return true


func _find(npc:String,origin:String) -> bool:
	if not await driver.travel(origin):return false
	var area:String=app.npc_states.get(npc,{}).get("area",origin)
	if origin!=area:
		for door:Dictionary in app.world.portals:
			if door.target==area:
				if not await driver.cross_portal(door):return false
				break
	if not await driver.approach_npc(npc):return false
	await _press()
	return true


func _outside() -> bool:
	if app.ui.modal:await _back()
	if app.world.region not in Driver.GRAPH:
		for door:Dictionary in app.world.portals:
			if door.target in Driver.GRAPH: return await driver.cross_portal(door)
	return true


func _speak(target:String) -> bool:
	for beat in 10:
		var found:=false
		for prefix in [target,"Continuar","Responder","Conversar"]:
			if prefix in _labels():
				if not await _button(prefix):return false
				if prefix==target:return true
				found=true
				break
		if not found:break
	return driver.fail("No response "+target+" in "+str(_labels()))


func _cast() -> bool:
	var previous:int=game.count("fish")
	await driver.tap_key(KEY_6)
	await driver.mouse_click_world(app.hero+Vector2(64,0))
	if not check(app.fishing!=null,"Line cast"):return false
	for tick in 20*30:
		if app.fishing==null or app.fishing.state=="bite":break
		driver.step()
		if tick%90==0:await process_frame
	if not check(app.fishing!=null and app.fishing.state=="bite","Bobber submerged"):return false
	await driver.tap_key(KEY_SPACE)
	await driver.advance(1.65)
	return check(game.count("fish")>previous,"Caught fish")


func _wallet() -> bool:
	id="lake"
	if not await _find("iara","lake") or not await _speak("Pegar a vara de pesca"):return false
	await _mark("vara")
	if not await _outside():return false
	if not await _find("iara","lake") or not await _speak("Pedidos deste morador"):return false
	if not await _button("Aceitar · Jantar depois da espera"):return false
	check(game.flag(Story.request_flag("s06")),"Iara's dinner volunteered")
	await _mark("pedido")
	if not await _button("Voltar") or not await _outside():return false
	if not await driver.walk_to(Lake.DECK.end-Vector2(36,22)):return false
	for cast in 2:
		if not await _cast():return false
	await _mark("pescaria")
	if not await driver.travel("farm") or not await driver.walk_to(Vector2(928,662)):return false
	await _press()
	var initial:int=game.count("fish")
	for unit in initial:
		if not await _click(app.ui.panel.find_child("Item_fish",true,false)):return false
		if not await _click(app.ui.panel.find_child("SellSelected",true,false)):return false
		if not check(game.count("fish")==initial-unit-1,"Sale decreases inventory"):return false
	fish_sales=game.money-economy
	earnings+=fish_sales
	await _mark("saldo")
	await _back()
	return true


func _dinner() -> bool:
	check(game.flag(Story.request_flag("s06")) and not game.reward_receipts.has("side:s06"),"Dinner pending after festival")
	if not await driver.travel("lake") or not await driver.walk_to(Lake.DECK.end-Vector2(36,22)):return false
	for cast in 2:
		if not await _cast():return false
	var money:int=game.money
	var xp:int=game.skills.fishing
	if not await _find("iara","lake") or not await _speak("Entregar materiais"):return false
	if not await _button("Entregar a Iara"):return false
	side_pay=game.money-money
	earnings+=side_pay
	check(game.count("fish")==1 and side_pay==140 and game.skills.fishing==xp+25,"Three fish given to Iara, dinner paid")
	await _mark("jantar")
	if not await _button("Voltar"):return false
	return await _outside()


func _click(button:Control) -> bool:
	if not button or not button.is_visible_in_tree():return driver.fail("Button not visible "+str(button))
	var pos:=root.get_final_transform()*(button.get_global_transform_with_canvas()*(button.size*.5))
	await driver.mouse_click(pos)
	return true


func _traditional(date:int) -> bool:
	if not await _pass_days(date) or not await _leave():return false
	await _mark("partida")
	if not await driver.travel(def.region):return false
	await _until_time(def.opens+.1)
	var receipt:String=Goods.receipt(date) if id==Goods.ID else Seasons.receipt(id,date)
	var value:int=game.money
	if not check(app._local_festival().id==id and not game.reward_receipts.has(receipt),"Fresh traditional encounter"):return false
	await _mark("largada")
	if id==Goods.ID:
		for goods:Dictionary in Goods.GOODS:
			if not await driver.walk_to(Goods.BOARD+Vector2(0,18)):return false
			await _press()
			if not await _button("Levar cesta de "+str(goods.name).to_lower()):return false
			if not await driver.walk_to(goods.at+Vector2(0,12)):return false
			await _press()
			await driver.advance(.6)
		check(Goods.completed(game),"All three baskets placed")
	else:
		var site:Dictionary=Seasons.SITES[id]
		if not await driver.walk_to(site.board+Vector2(0,18)):return false
		await _press()
		if not await _button(site.start):return false
		if id==Seasons.LIGHTS:
			if not await driver.walk_to(Lake.DECK.end-Vector2(36,22)) or not await _cast():return false
		else:
			for pt:Vector2 in site.stations:
				if not await driver.walk_to(pt):return false
				await _press()
				await driver.advance(3)
		check(Seasons.complete(game,id),"Activity complete")
		check(game.money-value==site.award.money,"Single prize paid")
	earnings+=game.money-value
	receipts.append(receipt)
	await _mark("ato")
	check(game.reward_receipts.has(receipt),"Prize present")
	if not await driver.walk_to(def.game_pos+Vector2(0,18)):return false
	await _press()
	check(_labels().size()==1,"Traditional prize issued once")
	await _back()
	if not await _closing():return false
	return await _night() and await _reload()


func _post() -> bool:
	if not await _station(def.game_pos+Vector2(0,15),"game"):return false
	var panel:=_view()
	panel.activity.set_process(false)
	if not await _button("Ver exemplo") or not await _button("Participar"):return false
	for i in range(7):
		var ix:=edition_year
		if i<6:
			var envelope:Vector3i=panel.snapshot().card
			ix=envelope.x if envelope.z!=0 else envelope.y
		for attempt in 4:
			if panel.snapshot().navigation==ix:break
			await driver.tap_key(KEY_RIGHT)
		await _press()
		for tick in 50:
			if panel.snapshot().phase not in ["sent","refused","press"]:break
			driver.step()
			panel.activity.advance_time(driver.dt)
			if tick%20==0:await driver.settle(1)
	if not await _button("Guardar postal"):return false
	last_piece=game.festival_display(id).work
	if not await _button("Seguir passeio"):return false
	if not await _station(Vector2(141,601),"letter"):return false
	if "Lembrar da viagem" in _labels() and not await _button("Lembrar da viagem"):return false
	for line in ["Pegar papel","Convidar para um café","Enviar para Célia"]:
		if not await _button(line):return false
	check(game.festival_letter(game.day).intent=="coffee","Letter to Célia")
	return await _button("Voltar à praça")


func _private_echo() -> bool:
	if not await _find("celia","town") or not await _button("Ficar com Célia"):return false
	for beat in 8:
		if not app.ui.modal:break
		for label in ["Uma só, agora.","Guardar lembrança","Continuar"]:
			if label in _labels():
				if not await _button(label):return false
				break
	check(game.festival_echo_seen("post",game.day-1,"celia_letter"),"Célia received the letter")
	return await _outside()


func _album() -> bool:
	if not await driver.travel("farm_house") or not await _station(SHELF,"shelf") or not _screen("festival_album"):return false
	var view:=_view()
	check(view._leaves.size()==pieces.size(),"Shared shelf has all leaves")
	for leaf:String in pieces:
		if view.snapshot().leaf!=leaf:
			if not await _click(view._objects[view._leaves.find(leaf)]):return false
		check(view.snapshot().leaf==leaf,"Selected leaf "+leaf)
		var works:Array=pieces[leaf]
		var history:Array=game.festival_history(leaf)
		check(works.size()==history.size(),"All editions still here")
		for ix in range(works.size()-1,-1,-1):
			check(view.snapshot().work==works[ix],"Correct work on shared shelf")
			if ix>0 and not await _button("Ano "+str(ix)):return false
	await _mark("obras")
	await _back()
	return true


func _new_date(date:int) -> bool:
	if not await _arrive(date):return false
	if not pieces.has(id):pieces[id]=[]
	first_piece=pieces[id][0] if pieces[id] else {}
	if id=="post":
		if not await _post():return false
	elif not await _play():return false
	pieces[id].append(last_piece.duplicate(true))
	var value:int=game.money
	if not await _market() or not await _consume():return false
	spending+=value-game.money
	if not await _public() or not await _greet() or not await _closing() or not await _album():return false
	if not await _night() or not await _reload():return false
	if id=="post":
		if not await _private_echo():return false
		if not await _afterword("teo"):return false
	elif not await _react():return false
	await _mark("eco")
	if id=="boats" and edition_year==1:return await _dinner()
	return true


func _check_records() -> void:
	if side_pay>0:check(game.reward_receipts.has("side:s06"),"Iara's dinner complete")
	else:check(game.flag(Story.request_flag("s06")) and not game.reward_receipts.has("side:s06"),"Iara's dinner active")
	for key:String in receipts:check(game.reward_receipts.has(key),"Receipt preserved "+key)
	for leaf:String in pieces:
		var history:Array=game.festival_history(leaf)
		var works:Array=pieces[leaf]
		check(game.festival_display(leaf).piece,"Piece preserved "+leaf)
		check(history.size()==works.size(),"Number of works "+leaf)
		for i in range(works.size()):
			var record:Dictionary=history[history.size()-i-1]
			check(record.work==works[i],"Work preserved "+leaf)
			var who:String=REACTION.get(leaf,"teo")
			check(game.festival_echo_seen(leaf,record.day,Residents.arc(who).key),"Public afterword preserved")
			if leaf=="post":check(game.festival_echo_seen(leaf,record.day,"celia_letter"),"Letter remains read")
	check(game.money==economy+earnings-spending,"Purse reconciled")
	check(game.day==nights+1,"No unobserved nights")


func _journey() -> bool:
	if not await _button("Nova história") or not await _button("Abrir a porta"):return false
	economy=game.money
	if not await _wallet():return false
	for year in [1,2]:
		edition_year=year
		if edition_year==2 and not await _pass_days(57):return false
		if not await _calendar():return false
		for card in Guide.cards():
			id=card.id
			def=card
			visited.clear()
			var date:=Catalog.date_in_year(card)+(int(year)-1)*56
			var initial:int=game.money
			if Catalog.ids().has(id):
				if not await _new_date(date):return false
			elif not await _traditional(date):return false
			_check_records()
			logbook.append({"event":id,"day":date,"before":initial,"after":game.money,"guests":visited.duplicate(),
					"saved_works":pieces.size(),"traditional":receipts.size(),"inputs":arms+driver.event_count})
			if not failures.is_empty():return false
	check(game.day==112 and nights==111,"Both complete years")
	check(pieces.size()==5 and receipts.size()==8,"All five exhibits and eight prizes preserved")
	check(spending==480,"Five permanent pieces and ten snacks")
	if not await _album():return false
	return true
