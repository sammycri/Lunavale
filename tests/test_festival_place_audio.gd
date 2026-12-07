extends "res://tests/test_festival_visit.gd"
## Cross the real scene/score boundary at every new table, verify the
## audio in the older traditions, and check the song saved on the shelf.
## Seeds dates, hours and travel positions. Does not change the player's profile.
const Sound = preload("res://scripts/festivals/sound.gd")
const Calendar = preload("res://scripts/festivals/catalog.gd")
const Trial = preload("res://tests/fixtures/festival_trial.gd")
const Book = preload("res://scripts/festivals/album.gd")
const Goods = preload("res://scripts/e3_return_fair.gd")
const Traditions = preload("res://scripts/e3_seasonal_festivals.gd")
const IDS := ["linen","boats","stones","broth"]
var score:Sound
var recorder:AudioEffectCapture
var report:={"rooms":{},"album":{},"legacy":[]}
var out:=OS.get_environment("LUNAVALE_E8_OUTPUT")


func _run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or AudioServer.get_driver_name()!="Dummy":
		push_error("Use um perfil isolado e som Dummy.")
		quit(1)
		return
	if not Trial.from_args():
		quit(1)
		return
	for id:String in IDS:
		if not check(Calendar.ids().has(id),"Data indisponível "+id):
			push_error("Para a candidata, use -- --try=linen,boats,stones,broth.")
			quit(1)
			return
	game=root.get_node("Game")
	app=load("res://scenes/release.tscn").instantiate()
	root.add_child(app)
	app.new_game()
	app.ui.close()
	app.ui.hud.show()
	app.if_music_volume()
	app.set_process(false)
	app.set_physics_process(false)
	score=app.music
	report["scope"]="release"
	report["trial"]=Calendar.ids()!=Calendar.AVAILABLE
	report["engine"]=Engine.get_version_info().string
	report["rate"]=AudioServer.get_mix_rate()
	var fx:=AudioServer.get_bus_effect_count(0)
	recorder=AudioEffectCapture.new()
	recorder.buffer_length=3.
	AudioServer.add_bus_effect(0,recorder)
	for id:String in IDS:
		_table_in_world(id)
		await _room(id)
		await _equipment(id)
		_cost(id)
	await _home()
	await _recorded_works()
	_legacy()
	AudioServer.remove_bus_effect(0,fx)
	for child in score.get_children():
		if child is AudioStreamPlayer: child.stop()
	await create_timer(.23).timeout
	app.queue_free()
	await create_timer(.25).timeout
	report.checks=checks
	report.failures=failures
	for f in failures: push_error(f)
	if not out.is_empty():
		FileAccess.open(out.path_join("lugares.json"),FileAccess.WRITE).store_string(JSON.stringify(report,"  ")+"\n")
	print("Áudio dos lugares · %d verificações · %d falhas"%[checks,failures.size()])
	quit(0 if failures.is_empty() else 1)


func _table_in_world(id:String)->void:
	var e:=Calendar.get_event(id)
	var day:=Calendar.date_in_year(e)
	game.day=day
	game.minutes=e.opens-18.
	_go(e.region,e.game_pos+Vector2(0,14))
	app._process(.02)
	check(score._wanted.is_empty(),id+" ainda em montagem")
	game.minutes=e.opens+1.
	for i in 15:app._process(.05)
	check(score._performing==id and score._weight==1.,id+" aberto em cena")
	check(score._fair.stream.resource_path==Sound.SCORES[id],id+" arquivo próprio")
	check(score._place_sound.stream.resource_path==Sound.PLACES[id],id+" ambiente próprio")
	check(not score._place_sound.stream_paused,id+" ambiente no espaço da mesa")
	var token=score._fair.get_stream_playback()
	_go(e.region,e.game_pos+Vector2(0,14))
	_ok()
	if _screen("game"):
		check(app._fair_sound_screen()=="festival_game",id+" chamada de boas-vindas")
		_ok()
		if id=="stones":
			check(app._fair_sound_screen()=="stones_phrase","A cena dá espaço às lajes")
		else:
			check(app._fair_sound_screen()=="festival_game","Conservar música em "+id)
		app._process(.1)
		check(token==score._fair.get_stream_playback(),id+" mesma frase ao abrir")
		app.ui.close()
	else:
		app.ui.close()
	game.minutes=e.closes
	for i in 15:app._process(.05)
	check(score._fair.stream==null and score._place_sound.stream==null,id+" encerramento")
	report.rooms[id]={}


func set_place(id:String,dt:=1.,where:=Vector2.INF,screen:="",reduced:=false)->void:
	var e:=Calendar.get_event(id)
	score.sync_visit(dt,Calendar.date_in_year(e),int(e.opens)+1.,e.region,screen,reduced,where)


func home(screen:="",t:=1.)->void:
	score.sync_visit(t,55,639.,"farm_house",screen)


func _room(id:String)->void:
	score.set_situation("outdoor",false)
	score.set_channel_volumes(.5,.7)
	score.set_volume(1.)
	set_place(id)
	var g:=Sound.PLACE_GAIN*.7
	check(absf(score._place_sound.volume_linear-g)<.0001,id+" nível no centro")
	var token=score._fair.get_stream_playback()
	var bed=score._place_sound.get_stream_playback()
	var e:=Calendar.get_event(id)
	set_place(id,1.,e.stall_pos)
	check(absf(score._place_sound.volume_linear-g)<.0001,id+" nível na banca")
	set_place(id,.06,Vector2(-401,-401))
	check(score._place_sound.volume_linear>0 and score._place_sound.volume_linear<g,id+" distância gradual")
	set_place(id,.42,Vector2(-401,-401))
	check(score._place_sound.stream_paused,id+" ambiente adormece fora da banca")
	set_place(id,1.,e.game_pos)
	check(not score._place_sound.stream_paused and bed==score._place_sound.get_stream_playback(),id+" volta à banca")
	score.set_situation("rain",true)
	await create_timer(.36).timeout
	check(absf(score._place_sound.volume_linear-g*.61)<.0001,id+" conversa na chuva")
	score.set_situation("rain",false)
	for screen in ["festival_market","festival_game","festival_bought","festival_compare","festival_receipt"]:
		set_place(id,.36,e.game_pos,screen)
		check(score._fair.get_stream_playback()==token,id+" continuidade em "+screen)
	score.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(score._place_sound.stream_paused and score._fair.stream_paused,id+" pausa dos dois canais")
	score.play_sfx(id+"_receive")
	await silence(id,"foco")
	score.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	check(not score._place_sound.stream_paused and score._fair.get_stream_playback()==token,id+" retoma os dois canais")
	score.set_channel_volumes(0,.7)
	check(score._fair.stream_paused and not score._place_sound.stream_paused,id+" sem música")
	score.set_channel_volumes(.5,0)
	check(not score._fair.stream_paused and score._place_sound.stream_paused,id+" sem efeitos")
	score.set_channel_volumes(0,0)
	await silence(id,"mudo")
	score.set_channel_volumes(.5,.7)


func silence(id:String,label:String)->void:
	await create_timer(.16).timeout
	recorder.clear_buffer()
	await create_timer(.22).timeout
	var n:=recorder.get_frames_available()
	var peak:=0.
	for sample:Vector2 in recorder.get_buffer(n):
		peak=maxf(peak,maxf(absf(sample.x),absf(sample.y)))
	check(n>2000 and peak==0.0,id+" silêncio em "+label)
	report.rooms[id][label]={"peak":peak,"frames":n}


func _equipment(id:String)->void:
	match id:
		"linen":
			set_place(id,1,Vector2.INF,"festival_game",true)
			for name:String in ["linen_roll","linen_open","linen_pin"]:
				score.play_sfx(name)
				check(score._sounds[name].resource_path.ends_with(name+"_short.wav"),"Gesto curto "+name)
			set_place(id,1,Vector2.INF,"festival_game",false)
			score.play_sfx("linen_roll")
			check(score._sounds.linen_roll.get_length()>.95,"Duas passagens completas do rolo")
		"boats":
			score.play_sfx("boats_trim")
			var first_trim: AudioStream = score._sounds.boats_trim
			score.play_sfx("boats_trim")
			check(score._sounds.boats_trim == first_trim,"Uma puxada para duas mudanças simultâneas")
			score.play_sfx("boats_gate")
			check(score._voices.any(func(p:AudioStreamPlayer)->bool:
				return p.playing and p.stream == score._sounds.boats_gate),"Preservar contato com a boia")
			var take=score._sounds.boats_trim
			await process_frame
			await process_frame
			score.play_sfx("boats_trim")
			check(score._sounds.boats_trim!=take,"Nova puxada em outro quadro")
		"stones":
			var token=score._fair.get_stream_playback()
			set_place(id,.080,Vector2.INF,"stones_phrase")
			check(score._fair.volume_db< -95.,"A melodia silencia antes do primeiro impacto")
			check(score._place_sound.volume_db< -25.,"Ar discreto ao escutar")
			set_place(id,.65)
			check(token==score._fair.get_stream_playback() and score._fair.volume_linear>.15,"Canto volta ao tema")
		"broth":
			var Round=load("res://scripts/festivals/broth_round.gd")
			for year in [1,2]:
				var r=Round.new()
				r.begin(year)
				var marks=[]
				r.cue_requested.connect(func(k):marks.append(k))
				r.client=2
				r.vessel=1
				r.level=2
				r.topping=1
				r.serve()
				r.advance(.8)
				check(marks==["broth_seat" if year==1 else "broth_serve"],"Banco de Joana na edição "+str(year))


func _cost(id:String)->void:
	var stats:Dictionary={}
	var e:=Calendar.get_event(id)
	var place:Vector2=e.game_pos
	var region:String=e.region
	var day:=Calendar.date_in_year(e)
	var opens:float=e.opens
	var in_us:Array[int]=[]
	var turn_us:Array[int]=[]
	var desk_us:Array[int]=[]
	var state_us:Array[int]=[]
	var child_count:=score.get_child_count()
	for hz in [30,60,120]:
		for k in 6:
			home()
			check(score._place_sound.stream==null and score._fair.stream==null,"Soltar os dois recursos em "+id)
			var t:=Time.get_ticks_usec()
			score.sync_visit(1./hz,day,opens,region,"",false,place)
			in_us.append(Time.get_ticks_usec()-t)
			for i in ceili(.68*hz):
				t=Time.get_ticks_usec()
				score.sync_visit(1./hz,day,opens,region,"",false,place)
				turn_us.append(Time.get_ticks_usec()-t)
			check(score._weight==1.,id+" transição completa "+str(hz))
			for i in 180:
				var where:=place+Vector2(0,178.+sin(float(i)*.15)*48)
				t=Time.get_ticks_usec()
				score.sync_visit(1./hz,day,opens,region,"",false,where)
				desk_us.append(Time.get_ticks_usec()-t)
			for i in 2*hz:
				t=Time.get_ticks_usec()
				score.sync_visit(1./hz,day,opens,region,"",false,place)
				state_us.append(Time.get_ticks_usec()-t)
	check(score.get_child_count()==child_count and score._voices.size()==4
		and score.find_children("*","AudioStreamPlayer",true,false).size()<=15,
		"Reaproveita o conjunto de áudio sem adicionar tocadores em "+id)
	home()
	for p in [["entry",in_us],["crossfade",turn_us],["walk",desk_us],["steady",state_us]]:
		p[1].sort()
		var n:int=p[1].size()
		stats[p[0]]={"count":n,"p95_us":p[1][floor(n*.95)],"max_us":p[1].back()}
	report.rooms[id].times=stats


func _home()->void:
	home()
	var view:=Book.new()
	app._fair_mount(view,"festival_album",Book.PREFERRED)
	var ui_data:={"stones":{"award_day":33,"has_keepsake":true,"piece":true,"piece_day":33,
				   "work":{"echo":3,"notes":[3,0,1,2]}}}
	check(view.begin(ui_data,{"reduced_effects":true}),"Álbum com a composição do visitante")
	view.set_process(false)
	var facts:Array[String]=[]
	view.cue_requested.connect(func(k:String):facts.append(k))
	view._command("turn")
	check(app._fair_sound_screen()=="stones_phrase","Prioridade do álbum")
	var old=score._music.get_stream_playback()
	for i in 220:
		home(app._fair_sound_screen(),1./60.)
		view.advance_time(1./60.)
		if i==12:
			check(score._music.volume_db< -95.,"Melodia da casa deixa a composição soar")
	check(facts==["stones_3","stones_1","stones_2","stones_bell"],"Frase guardada, pausa e sino no álbum")
	check(app._fair_sound_screen()=="festival_album","Após a frase, sai do foco musical")
	check(old==score._music.get_stream_playback() and score._music.volume_linear>.18,"Frase da casa continua")
	report.album["calls"]=facts
	app.ui.close()
	await process_frame


func _recorded_works()->void:
	var cases:=[
		["boats",{"course":0,"gates":5,"grounded":2,"wake":[34,50,-33,-42]},
				["boats_launch","boats_gate","boats_gate","boats_dock"],["boats_dock"]],
		["boats",{"course":1,"gates":0,"grounded":0,"wake":[72,72,72,72]},
				["boats_launch","boats_dock"],["boats_dock"]],
		["broth",{"vessel":0,"level":3,"topping":2,"exact":1},
				["broth_pour","broth_pour","broth_pour","broth_topping"],["broth_serve"]],
		["broth",{"vessel":1,"level":1,"topping":1,"exact":3},
				["broth_pour","broth_topping"],["broth_serve"]],
		["linen",{"motifs":[0,1],"cells":[2,7]},["linen_open"],["linen_open"]],
		["stones",{"echo":2,"notes":[2,1,0,1]},
				["stones_2","stones_1","stones_1"],["stones_2","stones_1","stones_1"]]
	]
	for hz in [30,60,120]:
		for reduced in [false,true]:
			for d in cases:
				var id:String=d[0]
				var facts:Array[String]=[]
				var page:=Book.new()
				app._fair_mount(page,"festival_album",Book.PREFERRED)
				var day:=Calendar.date_in_year(Calendar.get_event(id))
				var data:={id:{"award_day":day,"has_keepsake":true,"piece":false,"work":d[1]}}
				check(page.begin(data,{"reduced_effects":reduced}),"Abrir "+id)
				page.set_process(false)
				page.cue_requested.connect(func(k:String):facts.append(k))
				page._command("turn")
				for j in 4*hz:
					page.advance_time(1./hz)
				var wanted:Array=d[3] if reduced else d[2]
				check(facts==wanted,"%s no álbum em %d Hz · %s/%s"%[id,hz,facts,wanted])
				app.ui.close()
				await process_frame


func _legacy()->void:
	game.day=7
	game.minutes=605
	_go("town",Goods.BOARD)
	app._take_fair_basket(0)
	_came("fair_pick")
	_go("town",Goods.GOODS[0].at)
	app._use_fair_station(0)
	_came("fair_place")
	var prior:=score._next_voice
	app._use_fair_station(0)
	check(prior==score._next_voice,"Uma cesta já exposta permanece imóvel")
	score.sync_visit(1,7,700,"town","",true)
	for key in ["fair_place","roots_plant"]:
		score.play_sfx(key)
		check(score._sounds[key].resource_path.ends_with(key+"_short.wav"),"Transporte instantâneo "+key)
	score.sync_visit(1,7,700,"town","",false)
	for r in [[Traditions.LIGHTS,23,1100,"lake","lights_light"],[Traditions.VIGIL,39,1160,"marsh","vigil_book"],
			[Traditions.ROOTS,55,600,"town","roots_receive"]]:
		var id:String=r[0]
		game.day=r[1]
		game.minutes=r[2]
		var s:Dictionary=Traditions.SITES[id]
		_go(r[3],s.board)
		app._join_seasonal_activity(id)
		_came(r[4])
		_go(r[3],s.stations[0])
		if id==Traditions.VIGIL:
			app._use_seasonal_station(id,0)
			check(not score._opened.has("res://assets/audio/festivals/vigil_record.wav"),"Observar em silêncio")
			app._update_festival_observation(2.)
			_came("vigil_record")
		elif id==Traditions.ROOTS:
			app._use_seasonal_station(id,0)
			_came("roots_plant")
	score.sync_visit(1,0,0,"","")
	check(score._opened.is_empty(),"Liberar os materiais ao fechar a partida")


func _came(kind:String)->void:
	if check(score._sounds.has(kind),"Gesto antigo "+kind):
		var file:String=score._sounds[kind].resource_path
		check(file.get_file().begins_with(kind),"Material de "+kind)
		report.legacy.append(file.get_file())

