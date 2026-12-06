extends SceneTree
## Runs through the actual audio server on a silent output device. Optional
## measurement output goes into LUNA_SOM_TEMP. No game state is created.

const Sound := preload("res://scripts/festivals/sound.gd")
const RoundModel := preload("res://scripts/festivals/post_round.gd")
const Materials := preload("res://scripts/festivals/materials.gd")
var score: Sound
var recorder: AudioEffectCapture
var checks := 0
var failures: Array[String] = []
var report := {"timings": {}, "mix": {}, "models": {}, "takes": {}}


func _initialize() -> void:
	run.call_deferred()


func check(ok: bool, why: String) -> void:
	checks += 1
	if not ok:
		failures.append(why)


func run() -> void:
	if AudioServer.get_driver_name() != "Dummy":
		push_error("Use --audio-driver Dummy para testar em silêncio.")
		quit(1)
		return
	report["engine"] = Engine.get_version_info().string
	report["rate"] = AudioServer.get_mix_rate()
	var bus := AudioServer.get_bus_index("Master")
	var index := AudioServer.get_bus_effect_count(bus)
	recorder = AudioEffectCapture.new()
	recorder.buffer_length = 4.0
	AudioServer.add_bus_effect(bus, recorder)
	score = Sound.new()
	root.add_child(score)
	score.start()
	score.set_volume(1.0)
	score.set_channel_volumes(0.5,0.7)
	await _calendar()
	await _reading()
	await _focus()
	await _channels()
	await _materials()
	_models()
	_cost()
	AudioServer.remove_bus_effect(bus,index)
	for player: Node in score.get_children():
		if player is AudioStreamPlayer:
			player.stop()
	await create_timer(0.22).timeout
	score.queue_free()
	await create_timer(0.27).timeout
	report["checks"] = checks
	report["failures"] = failures
	report["status"] = "PASS" if failures.is_empty() else "FAIL"
	for why in failures:
		push_error(why)
	var directory := OS.get_environment("LUNA_SOM_TEMP")
	if not directory.is_empty():
		var file := FileAccess.open(directory.path_join("piloto.json"),FileAccess.WRITE)
		if not file:
			push_error("Não foi possível gravar o registro.")
			quit(1)
			return
		file.store_string(JSON.stringify(report,"  ")+"\n")
	print("%s · %d verificações de som · %d falhas" % [report.status, checks, failures.size()])
	quit(0 if failures.is_empty() else 1)


func sync(step: float = 1.0, screen: String = "", region: String = "town", minute: float = 600, day: int = 4) -> void:
	score.sync_visit(step, day, minute, region, screen)


func want_gain(player: AudioStreamPlayer, value: float, why: String) -> void:
	check(absf(player.volume_linear-value) < .00004, "%s (%.6f / %.6f)" % [why,player.volume_linear,value])


func _calendar() -> void:
	sync(1, "", "town", 599.98)
	check(score._fair.stream == null, "Não começar durante a montagem")
	sync(1, "", "farm", 600)
	check(score._fair.stream == null, "Som local à praça")
	sync(1, "", "town", 600, 5)
	check(score._fair.stream == null, "Som local à data da feira")
	var t := Time.get_ticks_usec()
	sync(.01)
	report.timings["first_entry_us"] = Time.get_ticks_usec()-t
	check(score._fair.stream is AudioStreamOggVorbis and score._fair.stream.loop, "Faixa importada com repetição")
	check(absf(score._fair.stream.get_length()-56.0) < .10, "Duração do compasso final")
	await create_timer(.10).timeout
	# Interrupt a fade half-way, then return and change slider mid-fade.
	sync(.31)
	var before := score._fair.volume_linear
	var token := score._fair.get_stream_playback()
	sync(.04, "", "farm")
	check(score._fair.volume_linear < before, "Inverter a transição")
	score.set_channel_volumes(.22,.8)
	sync(.04)
	want_gain(score._fair,before*.44,"Slider durante a volta")
	check(score._fair.get_stream_playback()==token,"Retomar o compasso na volta rápida")
	score.set_channel_volumes(.5,.7)
	sync(1,"","town",959.99)
	check(score._music.stream_paused, "A faixa do campo descansa")
	check(not score._fair.stream_paused, "O Correio continua até fechar")
	sync(1,"","town",960)
	check(score._fair.stream==null and not score._music.stream_paused, "Encerramento às 16h")
	sync(1,"","town",601,60)
	check(score._performing=="post","A música retorna no ano seguinte")
	sync(.001,"","town",601,0)
	check(score._fair.stream==null,"Tela inicial sem trilha do Correio")
	sync()
	check(score._performing=="post","Carregar visita em andamento")
	sync(1,"","mine",602)
	check(score._fair.stream==null,"Não tocar na mina")
	sync()
	await create_timer(.3).timeout


func _reading() -> void:
	score.set_situation("rain",false)
	await create_timer(.4).timeout
	var perf := score._fair.get_stream_playback()
	var start := score._fair.get_playback_position()
	for screen in ["festival_schedule","festival_invite","festival_album","festival_market","festival_game","festival_compare","festival_bought","festival_receipt","festival_letter","festival_mail_diary","festival_letter_echo",""]:
		sync(1,screen)
		var expected := 1.0
		match screen:
			"festival_letter", "festival_mail_diary", "festival_letter_echo": expected = .44
			"festival_game": expected = .78
		want_gain(score._fair,.26*expected, "Música da tela " + screen)
		check(score._fair.get_stream_playback()==perf,"Conservar reprodução em " + screen)
	score.set_situation("rain",true)
	await create_timer(.4).timeout
	want_gain(score._fair,.26*.45, "A conversa baixa a música")
	want_gain(score._layers["rain"],.18*.7*.60*db_to_linear(-3.9),"Chuva suave na conversa")
	check(score._fair.get_playback_position()>start+.19,"Frase avança durante a conversa")
	await window("conversa_chuva",true)
	score.set_situation("rain",false)
	await create_timer(.38).timeout
	want_gain(score._fair,.26,"Fechar conversa")
	await window("chuva",true)
	score.set_situation("interior",false)
	sync(1,"festival_letter_echo","town_house")
	await create_timer(.38).timeout
	check(score._fair.stream==null,"A visita à casa não reabre a feira")
	want_gain(score._music,.26*.44,"Café de Célia no dia seguinte")
	score.set_situation("rain",false)
	sync()


func _focus() -> void:
	var perf := score._fair.get_stream_playback()
	score.play_sfx("post_letter")
	await create_timer(.12).timeout
	score.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	for voice in score._voices:
		check(not voice.playing,"Parar o som de papel ao perder o foco")
	check(score._fair.stream_paused,"Pausar música sem foco")
	score.play_sfx("post_spoon")
	var at := score._fair.get_playback_position()
	await window("sem_foco",false)
	check(absf(at-score._fair.get_playback_position()) < .1, "Sem avanço fora de foco")
	score.notification(NOTIFICATION_APPLICATION_PAUSED)
	score.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	check(score._fair.stream_paused, "Aguardar a retomada do aplicativo")
	score.notification(NOTIFICATION_APPLICATION_RESUMED)
	check(not score._fair.stream_paused and score._fair.get_stream_playback()==perf, "Retomada da mesma frase")
	for voice in score._voices:
		check(not voice.playing,"Não retomar gesto antigo")
	await window("retorno", true)
	check(score._fair.get_playback_position() > at+.16,"Compasso continua na volta")


func _channels() -> void:
	score.set_channel_volumes(.5,0)
	score.play_sfx("post_letter")
	await window("so_musica",true)
	for voice in score._voices:
		check(not voice.playing,"Efeitos em mudo")
	for layer in score._layers.values():
		check(layer.stream_paused,"Ambientes seguem volume dos efeitos")
	score.set_channel_volumes(0,.7)
	check(score._fair.stream_paused, "Música em mudo")
	await window("so_chuva",true)
	await window("papel_chuva", true, "post_paper")
	score.set_channel_volumes(0,0)
	await window("mudo",false)
	score.set_channel_volumes(1,1)
	await window("tudo",true)
	score.set_volume(0)
	await window("geral",false)
	score.set_volume(1)
	await window("geral_retomado",true)
	recorder.clear_buffer()
	for cue in ["post_stamp","post_stamp","post_letter","post_cups"]:
		score.play_sfx(cue)
	await create_timer(.65).timeout
	var full := measure()
	report.mix["sobreposicao_4"] = full
	check(full.max < .94 and full.max > .15, "Margem de pico com quatro vozes, chuva e música")


func _materials() -> void:
	score.set_situation("outdoor", false)
	score.set_channel_volumes(0,1)
	await create_timer(.6).timeout
	for name: String in Materials.TAKES:
		var seen := {}
		for _path: String in Materials.TAKES[name]:
			recorder.clear_buffer()
			score.play_sfx(name)
			var current: AudioStreamWAV = score._sounds[name]
			seen[current.resource_path] = true
			check(current.mix_rate==32000 and not current.stereo,"Formato de "+current.resource_path)
			check(current.format==AudioStreamWAV.FORMAT_16_BITS,"PCM de "+name)
			await create_timer(current.get_length()+.12).timeout
			var m := measure()
			check(m.max > .019 and m.max < .40, "Pico do gesto " + name)
			check(m.rms > .0015, "Gesto audível " + name)
			report.takes[current.resource_path.get_file()] = m
		check(seen.size()==Materials.TAKES[name].size(),"Alternar as tomadas de " + name)
	check(score._voices.size()==4, "Reaproveitar quatro vozes")


func _models() -> void:
	for reduced in [false,true]:
		var model := RoundModel.new()
		var facts: Array[String] = []
		model.cue_requested.connect(func(cue: String) -> void: facts.append(cue))
		var lengths: Dictionary = model.LOW_MOTION if reduced else model.LENGTHS
		for hz in [30,60,120]:
			var worst := 0.
			model.begin(2,reduced)
			for phase: StringName in model.IMPACT:
				model._enter(phase)
				var elapsed := 0.
				facts.clear()
				for j in ceil(lengths[phase]*hz)+1:
					elapsed += 1.0/hz
					model.advance(1.0/hz)
					if not facts.is_empty():
						var ideal: float = lengths[phase]*model.IMPACT[phase]
						var late := elapsed-ideal
						worst = maxf(worst,late)
						check(late>=-.0001 and late<=1.0/hz+.0001,"Momento de contato %s/%s" % [phase,hz])
						break
				model.advance(3)
				var expected := "post_stamp" if phase==&"press" else "post_return" if phase==&"refused" else "post_slide"
				check(facts.size()==1 and facts[0]==expected,"Evento único de "+phase)
			report.models["%s-%d" % ["reduzido" if reduced else "normal",hz]] = 1000*worst


func _cost() -> void:
	var children := score.get_child_count()
	var loads: Array[int]
	var steady: Array[int]
	var blend: Array[int]
	score.set_channel_volumes(.50,.70)
	sync(1,"","farm")
	for hz in [30,60,120]:
		for run_i in 8:
			var t := Time.get_ticks_usec()
			sync(1.0/hz)
			loads.append(Time.get_ticks_usec()-t)
			for j in int(hz*.68):
				t = Time.get_ticks_usec()
				sync(1.0/hz)
				blend.append(Time.get_ticks_usec()-t)
			want_gain(score._fair,.26,"Entrada em "+str(hz))
			for j in int(hz*4):
				t = Time.get_ticks_usec()
				sync(1.0/hz)
				steady.append(Time.get_ticks_usec()-t)
			for j in ceil(hz*.68):
				sync(1.0/hz, "", "farm")
			check(score._fair.stream==null and score._performing.is_empty(), "Soltar faixa ao sair")
			want_gain(score._music,.26,"Saída em "+str(hz))
	check(score.get_child_count() == children and children==9, "Um tocador por visita")
	for group in [["entry",loads],["blend",blend],["steady",steady]]:
		group[1].sort()
		var count:int = group[1].size()
		report.timings[group[0]] = {"count":count,"p50_us":group[1][floor(count*.5)], "p95_us":group[1][floor(count*.95)], "max_us":group[1].back()}


func window(label: String, audible: bool, cue: String = "") -> void:
	await create_timer(.12).timeout
	recorder.clear_buffer()
	if not cue.is_empty():
		score.play_sfx(cue)
	await create_timer(.31).timeout
	var val := measure()
	report.mix[label] = val
	if audible:
		check(val.count > 2000 and val.max > .0002, "Sinal em "+label)
	else:
		check(val.max == 0.0,"Silêncio digital em "+label)


func measure() -> Dictionary:
	var count := recorder.get_frames_available()
	var peak := 0.
	var sum := 0.
	for x: Vector2 in recorder.get_buffer(count):
		peak = maxf(peak,maxf(absf(x.x),absf(x.y)))
		sum += x.length_squared()*.5
	return {"max":peak,"rms":sqrt(sum/maxi(1,count)), "count":count}

