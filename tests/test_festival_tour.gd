extends SceneTree

const Guide = preload("res://tools/festival_tour/guide.gd")
const Archive = preload("res://tools/festival_tour/archive.gd")
const Trial = preload("res://tests/fixtures/festival_trial.gd")
var photos:bool="--photos" in OS.get_cmdline_user_args()
var output:=OS.get_environment("LUNAVALE_E8_OUTPUT")
var game
var app
var checks:=0
var failures:=0
var visits:Array
var base_hashes:Dictionary
var parameters:=OS.get_cmdline_user_args()


func _initialize() -> void:
	_run.call_deferred()


func expect(ok:bool,what:String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error(what)


func _key(key:Key) -> void:
	for down in [true,false]:
		var event:=InputEventKey.new()
		event.keycode=key
		event.physical_keycode=key
		event.pressed=down
		root.push_input(event,true)
		await process_frame


func _run() -> void:
	var private_dir:=OS.get_environment("LUNAVALE_E8_PROFILE")
	OS.set_environment("LUNAVALE_FESTIVAL_HOME",private_dir)
	if not Archive.isolated() or DirAccess.dir_exists_absolute("user://campaign") or DirAccess.dir_exists_absolute(Archive.BASE):
		push_error("A prova precisa de um perfil temporário vazio.")
		quit(2)
		return
	if not Trial.from_args():
		quit(2)
		return
	game=root.get_node("Game")
	expect(DirAccess.make_dir_absolute("user://campaign")==OK,"pasta da campanha")
	game.money=333
	expect(game.save_game("user://campaign/state.json"),"campanha inicial")
	var marker:=ConfigFile.new()
	marker.set_value("visual","teste","sessão normal")
	expect(marker.save("user://campaign/preferences.cfg")==OK,"opções da campanha")
	for f in ["user://campaign/state.json","user://campaign/preferences.cfg"]:
		base_hashes[f]=FileAccess.get_sha256(f)
	expect(Archive.create_slot("../campaign").is_empty(),"id externo")
	expect(Archive.create_slot("post",8).is_empty(),"visita inexistente")
	expect(not Archive.publish("post","user://campaign",4),"pasta externa")
	OS.set_environment("LUNAVALE_FESTIVAL_HOME","")
	expect(not Archive.isolated() and Archive.create_slot("post").is_empty(),"perfil ausente")
	OS.set_environment("LUNAVALE_FESTIVAL_HOME",private_dir)
	app=load("res://tools/festival_tour/visit.tscn").instantiate()
	root.add_child(app)
	await process_frame
	expect(app.ui.screen_id=="festival_tour","seletor pelo título")
	expect(app.preferences_path()==Archive.BASE+"/preferences.cfg","opções separadas")
	if photos:
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(output.path_join("seletor.png"))
	for e: Dictionary in Guide.cards():
		var frame:Control=app.ui.panel.get_child(0)
		expect(frame.cards[frame.index].id==e.id,"ordem cronológica "+str(e.id))
		await _key(KEY_ENTER) # Escolher
		await _key(KEY_ENTER) # Visitar
		if not await _arrived(e,1): break
		app.find_nearest()
		print("[passeio] ",e.id," ",app.nearest," ",app.hero)
		expect(app.nearest.get("id","")==e.id and app.nearest.get("kind","") in ["fair","festival"],"chegada à mesa · "+str(e.id))
		if e.id=="light_night": expect(app.has_tool_slot(5),"vara disponível")
		if photos: await _photo(e)
		await _key(KEY_E)
		expect(app.ui.modal,"interagir na chegada · "+str(e.id))
		app.ui.close()
		if e.id in Guide.Calendar.ids():
			expect(game.festival_buy(e.id,game.day,"piece").success,"peça de visita")
		var money:int=game.money
		var first_path:String=game.save_override
		app.save_and_title()
		var hash:=FileAccess.get_sha256(first_path)
		await _key(KEY_ENTER) # Visitas
		await _key(KEY_RIGHT)
		await _key(KEY_ENTER) # Próxima edição
		if not await _arrived(e,2): break
		expect(hash==FileAccess.get_sha256(first_path),"primeira visita preservada")
		expect(game.money==money,"carteira copiada")
		expect(game.save_override!=first_path,"cópia criada")
		if e.id in Guide.Calendar.ids():
			var state:Dictionary=game.festival_display(e.id)
			expect(state.piece,"peça veio para a cópia")
		var second_path:String=game.save_override
		app.save_and_title()
		var second_hash:=FileAccess.get_sha256(second_path)
		await _key(KEY_ENTER) # Visitas
		await _key(KEY_LEFT)
		await _key(KEY_ENTER) # Outra visita
		await _key(KEY_RIGHT)
		await _key(KEY_ENTER) # Escolher a primeira
		await _key(KEY_ENTER) # Retomar
		if not await _arrived(e,1): break
		expect(first_path==game.save_override and money==game.money,"retomada da primeira visita")
		app.save_and_title()
		expect(FileAccess.get_sha256(second_path)==second_hash,"segunda visita preservada")
		expect(Archive.slots(e.id).size()==2,"duas visitas")
		visits.append(e.id)
		await _key(KEY_ESCAPE) # Voltar ao roteiro
		await _key(KEY_RIGHT)
		await _key(KEY_ENTER) # Próxima
		await _key(KEY_LEFT)
	for path in base_hashes: expect(FileAccess.get_sha256(path)==base_hashes[path],"campanha original intacta")
	expect(visits.size()==Guide.cards().size(),"todas as visitas")
	print("[passeio] ",visits," · ",checks," verificações, ",failures," falhas")
	app.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)


func _arrived(e:Dictionary,year:int) -> bool:
	for _frame in range(90):
		if not app.preparing: break
		await process_frame
	expect(app.started,"jornada começou · "+str(e.id))
	if not app.started:
		print(app.ui.screen_id, " · ",app.ui.panel.get_child(0).get("page"))
		return false
	expect(game.region==e.region,"região")
	expect(game.day==Guide.Calendar.date_in_year(e)+56*(year-1),"data")
	expect(absf(game.minutes-e.opens)<2,"hora")
	expect(app.world.walkable(app.hero),"chão")
	expect(game.save_override.begins_with(Archive.BASE+"/"),"visita separada")
	return true


func _photo(e:Dictionary) -> void:
	app.ui.root.hide()
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	var center:Vector2=app.get_global_transform_with_canvas()*(e.game_pos+Vector2(0,-28))
	var dimensions:=Vector2i(384,160)
	var top_left:=Vector2i(center)-Vector2i(192,80)
	top_left=top_left.clamp(Vector2i.ZERO,img.get_size()-dimensions)
	img.get_region(Rect2i(top_left,dimensions)).save_png(output.path_join(str(e.id)+".png"))
	app.ui.root.show()
