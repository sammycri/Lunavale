extends "res://docs/evidence/e8_festivais/base/paisagem.gd"
## Compare identical viewport, date and entrance before and after introducing
## the seasonal supports and residents. Report the start separately from
## warmed frames. Exclude screenshot read-back from all timed samples.
const Trial = preload("res://tests/fixtures/festival_trial.gd")
const Catalog=preload("res://scripts/festivals/catalog.gd")
const ACTIVE="res://tests/fixtures/festival_campaign.gd"
const CONTROL="res://docs/evidence/e8_festivais/atelier/controle.gd"

func run() -> void:
	var profile := OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty() or DisplayServer.get_name()=="headless":
		quit(2)
		return
	if not Trial.from_args(): quit(2); return
	Engine.max_fps = 0
	var control:bool="controle" in OS.get_cmdline_user_args()
	scene=load("res://scenes/release.tscn").instantiate()
	scene.set_script(load(CONTROL if control else ACTIVE))
	scene.save_directory="user://e8_tempos"
	root.add_child(scene)
	scene.set_process(false)
	game=root.get_node("Game")
	game.new_game()
	scene.started=true
	scene.start_audio()
	scene.ui.close()
	scene.ui.hud.show()
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
	resize_to(PLAYER_VIEW)
	photos=false
	warmup=80
	samples=600
	# Initialize the resident simulation at home on the first day, as when
	# playing normally, before measuring the first map transitions.
	scene.set_region("farm",Vector2(800,468),false)
	await sample("fazenda",645)
	var entries := []
	for id: String in Catalog.ids():
		var e:=Catalog.get_event(id)
		var spot:Vector2=e.game_pos+Vector2(0,21)
		for current in [0,1,2]:
			var suffix:String=["normal","festa","saída"][current]
			game.day=Catalog.date_in_year(e)-(1 if current==0 else 0)
			var at:=int(e.closes) if current==2 else int(e.opens)+12
			game.minutes=at
			var spent:=Time.get_ticks_usec()
			scene.set_region(e.region,spot,false)
			var configure:float=(Time.get_ticks_usec()-spent)*.001
			var first_times:=PackedFloat64Array()
			for tick in 45:
				var t:=Time.get_ticks_usec()
				game.minutes=at
				scene._process(1.0/60)
				await process_frame
				await RenderingServer.frame_post_draw
				first_times.append((Time.get_ticks_usec()-t)*.001)
			entries.append({"id":id,"phase":suffix,"configure_ms":configure,
					"early_45_frames_ms":percentiles(first_times)})
			await sample(id+"-"+suffix,at)
			measurements[-1]["people"]=scene.available_npcs().size()
			measurements[-1]["weather"]=game.weather_kind()
			var track := scene.music.get_node_or_null("FairMusic") as AudioStreamPlayer
			measurements[-1]["theme"] = track.stream.resource_path if track and track.stream and track.playing and not track.stream_paused else ""
			measurements[-1]["static_bytes"] = int(OS.get_static_memory_usage())
	var report := {
		"control":control,"engine":Engine.get_version_info().string,"renderer":RenderingServer.get_video_adapter_name(),
		"resolution":[root.size.x,root.size.y],"display":DisplayServer.get_name(),
		"warmup":warmup,"frames_per_view":samples,"entries":entries,"views":measurements
	}
	var file := FileAccess.open(output.path_join("tempos.json"),FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(report," ")+"\n")
	var result:=await Shutdown.shutdown(self,scene)
	quit(0 if result.released and file else 1)
