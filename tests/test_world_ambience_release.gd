extends SceneTree
## Runtime audio route with the distribution scene and its real title action.
## The pilot controls day/time and starts inside documented locations.
const Ambience := preload("res://scripts/audio/world_ambience.gd")
const CampaignSound := preload("res://scripts/audio/campaign_sound.gd")
var app:Node
var game:Node
var rooms:Node
var attempts:=0
var findings:Array[String] = []
var failures:Array[String] = []
var sampler:AudioEffectCapture
var capture_measurements:Dictionary = {}

func _initialize()->void:
	call_deferred("run")

func check(condition:bool,note:String)->void:
	attempts+=1
	if not condition:
		failures.append(note)
		push_error(note)

func tick(weather:String,steps:=90)->void:
	for i in steps:
		app.music.sync_world_audio(1.0/60.0,app.world,app.hero,game.minutes,weather,game.day,
			app.ui.screen_id if app.ui.modal else "",false)

func go(area:String,spawn:Vector2,weather:String,floor_:=1,is_endless:=false)->void:
	app.set_region(area,spawn,false,floor_,is_endless)
	app.ui.close()
	tick(weather)
	findings.append("%s %s %s %s" % [area,rooms._beds.keys,rooms._weather.keys,rooms._neighborhood.keys])

func layer_has(layer,key:String)->bool:
	return layer.keys.has(key) and layer.keys.has("")

func clean()->bool:
	return rooms.get_child_count()==7 and rooms.get_children().all(func(voice):return voice.stream==null)

func sample(phase:String, seconds:=0.45)->Dictionary:
	await process_frame
	sampler.clear_buffer()
	var limit:=Time.get_ticks_msec()+2600
	var wanted:=roundi(AudioServer.get_mix_rate()*seconds)
	while sampler.get_frames_available()<wanted and Time.get_ticks_msec()<limit:
		await process_frame
	var captured:=sampler.get_buffer(sampler.get_frames_available())
	var frames:=captured.size()/2
	var sum:=0.0
	var peak:=0.0
	for index in range(captured.size()-frames,captured.size()):
		var x:=captured[index]
		sum+=x.length_squared()
		peak=maxf(peak,maxf(absf(x.x),absf(x.y)))
	var entry:Dictionary={"frames":frames,"rms":sqrt(sum/maxi(1,frames*2)),"peak":peak}
	capture_measurements[phase]=entry
	return entry

func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E10_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or AudioServer.get_driver_name()!="Dummy":
		push_error("Use perfil isolado e áudio Dummy.")
		quit(2)
		return
	app=load("res://scenes/release.tscn").instantiate()
	root.add_child(app)
	app.set_process(false)
	app.set_physics_process(false)
	game=root.get_node("Game")
	rooms=app.music._world_ambience
	sampler=AudioEffectCapture.new()
	sampler.buffer_length=2.0
	var bus_effect:=AudioServer.get_bus_effect_count(0)
	AudioServer.add_bus_effect(0,sampler)
	check(app.music is CampaignSound,"A distribuição instala o ambiente")
	check(app.ui.screen_id=="title" and clean(),"Capa a frio sem fontes de campanha")
	app.new_game()
	app.ui.close()
	app.if_music_volume()
	app.music._in_focus=true
	app.music._resumed=true
	tick("clear")
	check(layer_has(rooms._beds,"farm"),"Nova história toca o fundo da fazenda")
	go("farm",Vector2(800,510),"rain")
	check(layer_has(rooms._weather,"rain_ground"),"Chuva no campo")
	go("town",Vector2(811,641),"rain")
	check(layer_has(rooms._beds,"square") and layer_has(rooms._neighborhood,"water_well"),"Poço na praça, sob chuva")
	go("farm_house",Vector2.ZERO,"rain")
	check(layer_has(rooms._weather,"rain_roof") and layer_has(rooms._beds,"house"),"Abrigo da chuva com som da casa")
	go("bento_workshop",Vector2(384,374),"rain")
	check(layer_has(rooms._neighborhood,"hearth"),"A forja segue a posição do objeto no mapa")
	go("dora_kitchen",Vector2(382,343),"rain")
	check(layer_has(rooms._neighborhood,"hearth"),"Forno junto à bancada da cozinha")
	go("lake",Vector2(1261,669),"wind")
	check(layer_has(rooms._neighborhood,"water_shore") and layer_has(rooms._weather,"wind_trees"),"Vento e água perto do cais")
	# Use the same gain path as settings. Retain water and wind with music muted.
	app.music.set_channel_volumes(0.0,1.0)
	var lake_mix:Dictionary=await sample("lake_without_music")
	check(lake_mix.frames>1000 and lake_mix.rms>0.001 and lake_mix.peak<0.89,"Som local real sem música")
	app.music.set_channel_volumes(0.8,0.0)
	var silent_rooms:Dictionary=await sample("lake_without_effects")
	check(silent_rooms.frames>1000 and silent_rooms.rms>0.001 and silent_rooms.peak<0.89 and not rooms._supported,
		"Música continua com efeitos e ambiente suspensos")
	app.music.set_channel_volumes(0.0,0.0)
	var mute:Dictionary=await sample("all_muted")
	check(mute.frames>1000 and mute.peak<0.00001,"Volume zero nos dois controles silencia a saída")
	app.if_music_volume()
	go("mine",Vector2.ZERO,"rain",3)
	check(layer_has(rooms._beds,"depth_aurora") and rooms._weather.keys==["",""],"Aurora suspende a chuva exterior")
	check(app.world.aurora_pool.has("bank"),"Poço real foi construído no piso 3")
	if app.world.aurora_pool.has("bank"):
		app.hero=app.world.aurora_pool.bank
		tick("rain")
		check(layer_has(rooms._neighborhood,"water_chamber"),"Poço usa a margem gerada")
	go("forest",Vector2(640,550),"snow")
	check(layer_has(rooms._beds,"wood") and rooms._weather.keys==["",""],"Neve amortece a copa")
	# Save at the original arrival in a valid chapter. Controlled rain supplies
	# the active weather strip before leaving, as in the original incident.
	go("farm",Vector2(800,510),"rain")
	for i in 9:
		app.hero=Vector2(800+5*i,510)
		tick("rain",4)
	check(layer_has(rooms._beds,"farm") and layer_has(rooms._weather,"rain_ground") and rooms.get_child_count()==7,
		"Mover e repetir situação não duplica jogadores de áudio")
	app.save_and_title()
	check(game.last_save_result.success,"Retorno pelo botão Salvar e voltar ao título")
	check(app.ui.screen_id=="title" and clean(),"Retorno ao título libera chuva, fundo, fonte e fauna")
	var cover:Dictionary=await sample("title")
	check(cover.frames>1000 and cover.peak<0.00001,"Capa sem cauda da campanha na saída de áudio")
	app.continue_game()
	tick("clear")
	check(app.started and layer_has(rooms._beds,"farm") and rooms._weather.keys==["",""],
		"Retomada do progresso recupera só o ambiente atual")
	go("stone",Vector2(1400,360),"clear")
	game.quest_index=game.Content.QUESTS.size()
	game.set_flag("home")
	var expedition:Dictionary=game.prepare_abyss_expedition()
	check(expedition.valid,"Expedição disponível")
	go("mine",Vector2.ZERO,"clear",1,true)
	var key:=Ambience.bed_for("mine",false,app.world.data.get("biome",""))
	check(key!="depth_aurora" and layer_has(rooms._beds,key),"Abismo escolhe o bioma gerado")
	app.music.leave_world()
	app.queue_free()
	await process_frame
	AudioServer.remove_bus_effect(0,bus_effect)
	print("Áudio medido ",JSON.stringify(capture_measurements))
	for note:String in findings:
		print(note)
	print("Campanha da ambiência · %d verificações · %d falhas" % [attempts,failures.size()])
	quit(1 if failures.size() else 0)
