extends SceneTree
## Confirm that imported masters repeat without reaching an inactive player.
## Run with a fresh isolated profile and the Dummy audio driver.

const FOLDER := "res://assets/audio/campaign/"
const PIECES := ["fazenda_do_recomeco", "praca_de_lunavale", "mina_da_aurora",
	"margens_serenas", "entre_folhas", "pedra_clara", "sob_a_aurora", "luzes_acesas", "sob_o_mesmo_teto"]
var capture := AudioEffectCapture.new()
var player := AudioStreamPlayer.new()
var records: Array[Dictionary] = []
var failures: Array[String] = []

func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	var isolated := OS.get_environment("LUNAVALE_COMPOSITION_PROFILE").replace("\\", "/").simplify_path()
	var user_path := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	var output := OS.get_environment("LUNAVALE_COMPOSITION_REPORT")
	if isolated.is_empty() or not user_path.begins_with(isolated + "/") or output.is_empty() or AudioServer.get_driver_name() != "Dummy":
		push_error("Use um perfil isolado, o driver Dummy e uma saída de prova.")
		quit(2)
		return
	Engine.max_fps = 60
	var bus := AudioServer.get_bus_index("Master")
	var insert := AudioServer.get_bus_effect_count(bus)
	capture.buffer_length = 2.0
	AudioServer.add_bus_effect(bus, capture)
	root.add_child(player)
	player.volume_db = -9.0
	for slug: String in PIECES:
		await measure(slug)
	var file := FileAccess.open(output, FileAccess.WRITE)
	if not file:
		push_error("Não foi possível escrever a prova.")
		quit(2)
		return
	file.store_string(JSON.stringify({
		"engine": Engine.get_version_info().string,
		"sample_rate": AudioServer.get_mix_rate(),
		"tracks": records, "failures": failures,
	}, "  ") + "\n")
	file.close()
	AudioServer.remove_bus_effect(bus, insert)
	player.free()
	player = null
	capture = null
	await create_timer(.25).timeout
	for failure: String in failures:
		push_error(failure)
	print("%d faixas e %d falhas de importação ou reprodução." % [records.size(), failures.size()])
	quit(0 if failures.is_empty() else 1)


func measure(slug: String) -> void:
	var clip := load(FOLDER + slug + ".ogg") as AudioStreamOggVorbis
	if not clip or not clip.loop:
		failures.append(slug + ": importação sem repetição")
		return
	if clip.get_length() < 55.0 or clip.get_length() > 105.0:
		failures.append(slug + ": duração fora do intervalo previsto")
		return
	player.stream = clip
	capture.clear_buffer()
	player.play(clip.get_length() - 0.42)
	await create_timer(0.84).timeout
	var read_position := player.get_playback_position()
	var frames := capture.get_buffer(capture.get_frames_available())
	var energy := 0.0
	var stereo_delta := 0.0
	var peak := 0.0
	for frame: Vector2 in frames:
		energy += frame.length_squared()
		stereo_delta += pow(frame.x - frame.y, 2.0)
		peak = maxf(peak, maxf(absf(frame.x), absf(frame.y)))
	var count := maxi(1, frames.size())
	var rms := sqrt(energy / (2.0 * count))
	var stereo := sqrt(stereo_delta / count)
	records.append({
		"slug": slug, "duration": clip.get_length(), "position_after_wrap": read_position,
		"activation": player.playing, "captured_samples": frames.size(),
		"rms": rms, "stereo_delta": stereo, "peak": peak,
	})
	if not player.playing or read_position < 0.1 or read_position > 1.12:
		failures.append(slug + ": cursor não atravessou a emenda")
	if frames.size() < 16000 or rms < 0.001 or stereo < 0.0001 or peak >= 0.7:
		failures.append(slug + ": saída estéreo durante a emenda fora do esperado")
	player.stop()
	player.stream = null
