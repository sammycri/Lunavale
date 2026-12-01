extends "res://tests/test_e2_farm_day.gd"
## Dispatch, audio headroom, layer transitions and dialogue attenuation.
const SliceSound := preload("res://scripts/vertical_slice_sound.gd")

func _start() -> void:
	var isolated := OS.get_environment("LUNAVALE_E2_TEST_APPDATA").replace("\\","/").simplify_path()
	var actual := OS.get_user_data_dir().replace("\\","/").simplify_path()
	if isolated.is_empty() or not actual.begins_with(isolated + "/") or FileAccess.file_exists(SAVE_DIR + "/state.json"):
		push_error("Use uma pasta de dados de teste vazia e isolada.")
		quit(1)
		return
	_open_preview()
	var scene := root.get_node("Lunavale")
	scene.set_process(false)
	var driver := InputDriver.new(scene)
	var ok := await driver.activate_button("Nova história") and await driver.activate_button("Abrir a porta")
	if ok:
		_stock_fixture_tools(0b0000111,12)
		ok = _check_headroom(driver) and await _field_cues(driver) and await _mix_context(driver)
	for failure: String in driver.failures:
		push_error(failure)
	driver.release_all()
	var teardown := await Shutdown.shutdown(self,scene)
	if ok and teardown.released:
		print("PASS: E2 actual movement and rural cues, distinct waveforms, mix headroom, rain/interior/cave isolation and dialogue attenuation.")
	quit(0 if ok and teardown.released else 1)

func _check_headroom(driver: RefCounted) -> bool:
	var music: Node = driver.main.music
	var seen := {}
	var max_effect := 0.0
	for kind: String in music._sounds:
		var stream: AudioStreamWAV = music._sounds[kind]
		var peak := _peak(stream)
		var signature := hash(stream.data)
		if peak <= 0.02 or peak >= 0.9 or seen.has(signature):
			return driver.fail("Distinct cue with safe nonzero signal expected: " + kind)
		max_effect = maxf(max_effect,peak)
		seen[signature] = kind
	var mixed := max_effect * SliceSound.SFX_GAIN * SliceSound.MAX_VOICES
	mixed += _peak(music.get_node("Ambience").stream) * SliceSound.MUSIC_GAIN
	for key: String in music._layers:
		var layer: AudioStreamPlayer = music._layers[key]
		mixed += _peak(layer.stream) * float(SliceSound.SCENE_GAIN[key])
	print("E2 audio worst-case linear peak with four voices and both ambience layers: ",snappedf(mixed,0.001))
	return mixed < 0.90 or driver.fail("The conservative full-volume sum must leave headroom")

func _field_cues(driver: RefCounted) -> bool:
	var scene: Node = driver.main
	var music: Node = scene.music
	if not await _face_plot(driver,PLOTS[0]):
		return false
	var footsteps := false
	for voice: AudioStreamPlayer in music._voices:
		footsteps = footsteps or voice.stream in [music._sounds.step_grass,music._sounds.step_earth]
	if not footsteps:
		return driver.fail("Real walking must trigger a cue at the animation's foot contact")
	await _stroke(driver,KEY_3)
	if not _voice_has(music,"reject"):
		return driver.fail("Watering untilled land should have a distinct rejection cue")
	await _stroke(driver,KEY_1)
	if not _voice_has(music,"soil"):
		return driver.fail("The hoe did not dispatch soil audio on contact")
	await _stroke(driver,KEY_2)
	if not _voice_has(music,"seed"):
		return driver.fail("A planted seed should dispatch its cue")
	await _stroke(driver,KEY_3)
	return _voice_has(music,"water") or driver.fail("Water must sound distinct from tilling and seeding")

func _mix_context(driver: RefCounted) -> bool:
	var scene: Node = driver.main
	var game := root.get_node("Game")
	var music: Node = scene.music
	if not await driver.travel("town") or not await driver.approach_npc("celia"):
		return false
	var player: AudioStreamPlayer = music.get_node("Ambience")
	var before := player.volume_db
	await driver.tap_key(KEY_E)
	await driver.advance(0.22)
	await create_timer(0.4).timeout
	if player.volume_db > before - 5.0 or music._room != "outdoor":
		return driver.fail("Speaking should attenuate the score")
	await driver.tap_key(KEY_ESCAPE)
	await driver.advance(0.16)
	await create_timer(0.4).timeout
	if absf(player.volume_db - before) > 0.2:
		return driver.fail("Leaving dialogue should restore normal music")
	while game.day < 4:
		game.sleep_day()
	await driver.advance(0.15)
	await create_timer(0.4).timeout
	var rain: AudioStreamPlayer = music.get_node("Rain")
	if music._room != "rain" or rain.volume_db < -42.0:
		return driver.fail("Rain is an audible exterior layer")
	if not await driver.travel("farm") or not await driver.travel("farm_house"):
		return false
	if not await driver.walk_to(Vector2(432,438)):
		return false
	await create_timer(0.4).timeout
	if music._room != "interior" or rain.volume_db > -80.0 or not _voice_has(music,"step_wood"):
		return driver.fail("Wooden floors and sheltered rainfall should be distinct")
	# The mine layout and crossings are exercised in the dedicated input test.
	scene.set_region("mine",Vector2.ZERO,false)
	await driver.advance(0.15)
	await create_timer(0.4).timeout
	var cave: AudioStreamPlayer = music.get_node("CaveAir")
	if music._room != "cave" or cave.volume_db < -42.0 or rain.volume_db > -80.0:
		return driver.fail("The cave must mix its own layer without the outside rain")
	music.set_channel_volumes(0.0,0.0)
	return player.volume_db < -80.0 and cave.volume_db < -80.0 or driver.fail("Mute must silence every layer")

static func _voice_has(music: Node, kind: String) -> bool:
	for voice: AudioStreamPlayer in music._voices:
		if voice.stream == music._sounds[kind]:
			return true
	return false

static func _peak(stream: AudioStreamWAV) -> float:
	var bytes := stream.data
	var peak := 0
	for i: int in range(0,bytes.size(),2):
		peak = maxi(peak,absi(bytes.decode_s16(i)))
	return float(peak) / 32768.0
