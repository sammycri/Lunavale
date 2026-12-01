extends SceneTree

const Soundscape := preload("res://scripts/vertical_slice_sound.gd")

var score: Node
var recorder: AudioEffectCapture
var checks := 0
var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var sandbox := OS.get_environment("LUNAVALE_E5_RESILIENCE_APPDATA").replace("\\", "/").simplify_path()
	if sandbox.is_empty() or not OS.get_user_data_dir().replace("\\", "/").simplify_path().begins_with(sandbox + "/"):
		push_error("O ensaio sonoro precisa de um perfil isolado.")
		quit(1)
		return
	var bus := AudioServer.get_bus_index("Master")
	var effect_index := AudioServer.get_bus_effect_count(bus)
	recorder = AudioEffectCapture.new()
	recorder.buffer_length = 2.0
	AudioServer.add_bus_effect(bus, recorder)
	score = Soundscape.new()
	root.add_child(score)
	score.start()
	score.set_volume(1.0)
	score.set_channel_volumes(0.75, 0.65)
	await create_timer(0.38).timeout
	await _expect_mix("outdoor", false, false, true)
	await _expect_mix("rain", false, false, true)
	await _expect_mix("wind", false, false, true)
	await _expect_mix("snow", false, false, true)
	await _expect_mix("interior", false, true, true)
	await _expect_mix("cave", true, false, true)
	score.set_channel_volumes(0.0, 0.0)
	await _expect_mix("cave", true, false, false)
	AudioServer.remove_bus_effect(bus, effect_index)
	for player: Node in score.get_children():
		if player is AudioStreamPlayer:
			player.stop()
	await create_timer(0.30).timeout
	score.queue_free()
	await create_timer(0.30).timeout
	for failure: String in failures:
		push_error(failure)
	print("%s: %d verificações da mixagem de campo, clima, interior, diálogo, mina e mudo." % [
		"PASS" if failures.is_empty() else "FAIL", checks])
	quit(0 if failures.is_empty() else 1)

func _expect_mix(area: String, cave: bool, talking: bool, audible: bool) -> void:
	score.set_cave(cave)
	score.set_situation(area, talking)
	await create_timer(0.38).timeout
	var music: AudioStreamPlayer = score.get_node("Ambience")
	var rain: AudioStreamPlayer = score.get_node("Rain")
	var cave_air: AudioStreamPlayer = score.get_node("CaveAir")
	var wind: AudioStreamPlayer = score.get_node("Wind")
	_check(is_equal_approx(music.pitch_scale, 0.82 if cave else 1.0), area + " · andamento")
	_check((rain.volume_db > -45.0) == (audible and area == "rain"), area + " · chuva")
	_check((cave_air.volume_db > -45.0) == (audible and area == "cave"), area + " · ar da gruta")
	_check((wind.volume_db > -45.0) == (audible and area == "wind"), area + " · vento")
	var expected := 0.52 * 0.75 * (0.78 if cave else 1.0) * (0.45 if talking else 1.0) if audible else 0.0
	_check(absf(db_to_linear(music.volume_db) - expected) < 0.002, area + " · música e conversa")
	recorder.clear_buffer()
	if area == "cave":
		for cue: String in ["guard_charge", "guard_pulse", "stone_break", "ouch"]:
			score.play_sfx(cue)
	await create_timer(0.36).timeout
	var available := recorder.get_frames_available()
	var samples := recorder.get_buffer(available)
	var peak := 0.0
	var energy := 0.0
	for sample: Vector2 in samples:
		peak = maxf(peak, maxf(absf(sample.x), absf(sample.y)))
		energy += sample.length_squared()
	var rms := sqrt(energy / maxf(1.0, 2.0 * samples.size()))
	_check(available > 2048, area + " · amostras reais do barramento")
	_check(peak < 0.98 and (rms > 0.001 if audible else rms < 0.0001), area + " · silenciamento e faixa dinâmica")
	print("BL-049 áudio | %s | diálogo %s | ativo %s | %d quadros | pico %.4f | RMS %.5f" % [
		area, talking, audible, available, peak, rms])

func _check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures.append(label)
