class_name ValeSoundscape
extends Node
## Original, quiet pentatonic ambience. Generated once, then played as PCM.
## No audio input, external files, downloads, or streaming-thread synthesis.

const SAMPLE_RATE: int = 22050
const LOOP_SECONDS: float = 16.0
const MAX_VOICES: int = 4
const MUSIC_GAIN: float = 0.52
const SFX_GAIN: float = 0.42

var _music: AudioStreamPlayer
var _voices: Array[AudioStreamPlayer] = []
var _sounds: Dictionary = {}
var _volume: float = 0.65
var _music_volume: float = 1.0
var _sfx_volume: float = 1.0
var _cave: bool = false
var _next_voice: int = 0
var _transition: Tween


func start() -> void:
	if is_instance_valid(_music):
		if not _music.playing:
			_music.play()
		return
	_music = AudioStreamPlayer.new()
	_music.name = "Ambience"
	add_child(_music)
	_music.stream = _compose_music()
	_music.pitch_scale = 0.80 if _cave else 1.0
	_music.volume_db = _gain_db(MUSIC_GAIN * _music_volume * (0.78 if _cave else 1.0))
	for index in range(MAX_VOICES):
		var voice := AudioStreamPlayer.new()
		voice.name = "Effect%d" % index
		voice.volume_db = _gain_db(SFX_GAIN * _sfx_volume)
		add_child(voice)
		_voices.append(voice)
	for kind in ["action", "coin", "harvest", "hit", "fish", "quest", "fishing_cast", "fishing_nibble", "fishing_bite"]:
		_sounds[kind] = _compose_effect(kind)
	_music.play()


func set_cave(value: bool) -> void:
	_cave = value
	if not is_instance_valid(_music):
		return
	if is_instance_valid(_transition):
		_transition.kill()
	_transition = create_tween().set_parallel(true)
	_transition.tween_property(_music, "pitch_scale", 0.80 if _cave else 1.0, 1.2)
	_transition.tween_property(_music, "volume_db", _gain_db(MUSIC_GAIN * _music_volume * (0.78 if _cave else 1.0)), 1.2)


func play_sfx(kind: String) -> void:
	if _volume <= 0.0 or _sfx_volume <= 0.0:
		return
	if not is_instance_valid(_music):
		start()
	if not _sounds.has(kind):
		return
	var voice := _choose_effect_voice(kind)
	if not voice:
		return
	voice.stop()
	voice.stream = _sounds[kind]
	voice.play()

func _choose_effect_voice(_kind: String) -> AudioStreamPlayer:
	# Prefer a free voice. When all four are busy, replace the oldest assignment.
	var voice: AudioStreamPlayer = _voices[_next_voice]
	for candidate in _voices:
		if not candidate.playing:
			voice = candidate
			break
	_next_voice = (_voices.find(voice) + 1) % MAX_VOICES
	return voice


func set_volume(value: float) -> void:
	_volume = clampf(value, 0.0, 1.0)
	if not is_instance_valid(_music):
		return
	if is_instance_valid(_transition):
		_transition.kill()
	_music.pitch_scale = 0.80 if _cave else 1.0
	_music.volume_db = _gain_db(MUSIC_GAIN * _music_volume * (0.78 if _cave else 1.0))
	for voice in _voices:
		voice.volume_db = _gain_db(SFX_GAIN * _sfx_volume)
		if _volume <= 0.0 or _sfx_volume <= 0.0:
			voice.stop()

func set_channel_volumes(music_value: float, effects_value: float) -> void:
	_music_volume = clampf(music_value,0.0,1.0)
	_sfx_volume = clampf(effects_value,0.0,1.0)
	set_volume(_volume)


func _gain_db(gain: float) -> float:
	return linear_to_db(maxf(0.00001, gain * _volume))


func _compose_music() -> AudioStreamWAV:
	# D major pentatonic. Four original eight-step phrases, half-second pulse.
	# Rests keep space for the village; no borrowed melody or recording.
	var melody: Array[int] = [62, 69, 66, -1, 64, 71, 69, -1,
		66, 74, 71, -1, 69, 66, 64, -1,
		62, 66, 69, 71, 74, -1, 69, -1,
		66, 64, 69, -1, 64, 66, 62, -1]
	var bass: Array[int] = [38, 45, 47, 42, 38, 45, 42, 38]
	var frames: int = int(SAMPLE_RATE * LOOP_SECONDS)
	var data := PackedByteArray()
	data.resize(frames * 2)
	var note_frequencies: Array[float] = []
	var bass_frequencies: Array[float] = []
	for midi in melody:
		note_frequencies.append(_frequency(midi) if midi >= 0 else 0.0)
	for midi in bass:
		bass_frequencies.append(_frequency(midi))
	for index in range(frames):
		var time: float = float(index) / SAMPLE_RATE
		var step: int = mini(int(time / 0.5), 31)
		var local_time: float = fmod(time, 0.5)
		var frequency: float = note_frequencies[step]
		var value: float = 0.0
		if frequency > 0.0:
			var envelope: float = _envelope(local_time, 0.5, 0.018) * exp(-local_time * 5.0)
			value += (sin(TAU * frequency * local_time) + 0.16 * sin(TAU * frequency * 2.0 * local_time)) * envelope * 0.16
		var bass_time: float = fmod(time, 2.0)
		var bass_frequency: float = bass_frequencies[mini(int(time / 2.0), 7)]
		value += sin(TAU * bass_frequency * bass_time) * _envelope(bass_time, 2.0, 0.10) * 0.08
		data.encode_s16(index * 2, int(value * 32767.0))
	return _wav(data, true)


func _compose_effect(kind: String) -> AudioStreamWAV:
	var notes: Array[int] = [62]
	var duration: float = 0.13
	match kind:
		"coin":
			notes = [69, 74]
			duration = 0.22
		"harvest":
			notes = [62, 66, 69]
			duration = 0.30
		"hit":
			notes = [38]
			duration = 0.15
		"fish":
			notes = [64, 69, 71]
			duration = 0.36
		"fishing_cast":
			notes = [67, 62]
			duration = 0.17
		"fishing_nibble":
			notes = [74]
			duration = 0.08
		"fishing_bite":
			notes = [77, 84]
			duration = 0.23
		"quest":
			notes = [62, 66, 69, 74]
			duration = 0.64
	var frames: int = int(duration * SAMPLE_RATE)
	var data := PackedByteArray()
	data.resize(frames * 2)
	var note_length: float = duration / notes.size()
	for index in range(frames):
		var time: float = float(index) / SAMPLE_RATE
		var step: int = mini(int(time / note_length), notes.size() - 1)
		var local_time: float = fmod(time, note_length)
		var frequency: float = _frequency(notes[step])
		var phase: float = TAU * frequency * local_time
		if kind == "hit":
			# Soft descending membrane rather than a loud/noisy impact.
			phase = TAU * frequency * (local_time - local_time * local_time * 1.6)
		var value: float = (sin(phase) + 0.12 * sin(phase * 2.0)) * _envelope(local_time, note_length, 0.008) * 0.23
		data.encode_s16(index * 2, int(value * 32767.0))
	return _wav(data, false)


func _envelope(time: float, duration: float, attack: float) -> float:
	var fade_in: float = clampf(time / attack, 0.0, 1.0)
	var fade_out: float = clampf((duration - time) / minf(0.08, duration * 0.45), 0.0, 1.0)
	return fade_in * fade_out


func _frequency(midi: int) -> float:
	return 440.0 * pow(2.0, (float(midi) - 69.0) / 12.0)


func _wav(data: PackedByteArray, loop: bool) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	if loop and data.size() >= 2:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = data.size() / 2
		# Godot 4.7.2 may decode loop_end before wrapping. Use the first sample there.
		data = data.duplicate()
		data.append_array(data.slice(0, 2))
	stream.data = data
	return stream
