extends "res://scripts/soundscape.gd"
## Short original PCM transients and a quiet environmental layer for the slice.
## Each row is duration, body frequency, texture, decay and level.
const CUES := {
	"step_grass":[0.081,145.0,0.66,24.0,0.21],
	"step_earth":[0.078,112.0,0.30,23.0,0.24],
	"step_stone":[0.083,395.0,0.20,34.0,0.21],
	"step_wood":[0.10,212.0,0.12,32.0,0.22],
	"soil":[0.20,108.0,0.66,18.0,0.42],
	"seed":[0.13,305.0,0.36,23.0,0.28],
	"water":[0.28,525.0,0.72,13.0,0.28],
	"fishing_cast":[0.19,330.0,0.70,17.0,0.26],
	"fishing_nibble":[0.085,610.0,0.48,29.0,0.22],
	"fishing_bite":[0.24,490.0,0.22,11.0,0.43],
	"stone_tap":[0.17,645.0,0.22,19.0,0.40],
	"stone_break":[0.25,365.0,0.66,13.0,0.43],
	"wood_chop":[0.14,192.0,0.44,22.0,0.32],
	"tree_land":[0.32,91.0,0.61,10.0,0.32],
	"threat":[0.30,183.0,0.05,6.0,0.33],
	"bat_dive":[0.19,295.0,0.78,18.0,0.32],
	"stone_slam":[0.27,98.0,0.38,15.0,0.43],
	"guard_sweep":[0.28,115.0,0.64,13.0,0.45],
	"guard_charge":[0.33,124.0,0.48,9.0,0.43],
	"guard_pulse":[0.43,174.0,0.13,6.5,0.35],
	"ouch":[0.16,123.0,0.47,17.0,0.34],
	"reject":[0.11,224.0,0.08,22.0,0.23],
	"ui":[0.060,405.0,0.06,35.0,0.19],
}
const SCENE_GAIN := {"rain":0.18,"wind":0.14,"cave":0.15}
const SCENE_PLAYER := {"rain": "Rain", "wind": "Wind", "cave": "CaveAir"}
var _layers: Dictionary = {}
var _room := "outdoor"
var _talking := false
var _mix_tween: Tween

func start() -> void:
	var first := not is_instance_valid(_music)
	super.start()
	if not first:
		return
	for key: String in CUES:
		_sounds[key] = _cue(key)
	for count in range(1, 4):
		_sounds["echo_pulse_%d" % count] = _echo_effect(count)
	for key: String in _environment_layers():
		var layer := AudioStreamPlayer.new()
		layer.name = SCENE_PLAYER[key]
		add_child(layer)
		layer.stream = _texture(key)
		layer.volume_db = -100.0
		layer.play()
		_layers[key] = layer
	_apply_mix(false)

func _environment_layers() -> Array:
	return SCENE_GAIN.keys()

func set_cave(value: bool) -> void:
	if _cave == value:
		return
	_cave = value
	_apply_mix(true)

func set_situation(room: String, talking: bool) -> void:
	if _room == room and _talking == talking:
		return
	_room = room
	_talking = talking
	_apply_mix(true)

func set_volume(value: float) -> void:
	super.set_volume(value)
	_apply_mix(false)

func _apply_mix(fade: bool) -> void:
	if not is_instance_valid(_music):
		return
	if is_instance_valid(_mix_tween):
		_mix_tween.kill()
	if fade:
		_mix_tween = create_tween().set_parallel(true)
	var music_factor := (0.78 if _cave else 1.0) * (0.45 if _talking else 1.0)
	_mix(_music,"volume_db",_gain_db(MUSIC_GAIN * _music_volume * music_factor),fade)
	_mix(_music,"pitch_scale",0.82 if _cave else 1.0,fade)
	for key: String in _layers:
		var env: float = SCENE_GAIN.get(_room,0.0) if _room == key else 0.0
		_mix(_layers[key],"volume_db",_gain_db(env * _sfx_volume * (0.6 if _talking else 1.0)),fade)

func _mix(player: AudioStreamPlayer, property: String, target: float, fade: bool) -> void:
	if fade:
		_mix_tween.tween_property(player,property,target,0.32)
	else:
		player.set(property,target)

func _cue(kind: String) -> AudioStreamWAV:
	var shape: Array = CUES[kind]
	var seconds: float = shape[0]
	var params: Vector4 = Vector4(shape[1],shape[2],shape[3],shape[4])
	var frames := roundi(seconds * SAMPLE_RATE)
	var data := PackedByteArray()
	data.resize(frames * 2)
	var noise_state := int(kind.hash()) & 0x7fffffff
	var texture := 0.0
	for i: int in frames:
		var time := float(i) / SAMPLE_RATE
		noise_state = (noise_state * 1664525 + 1013904223) & 0x7fffffff
		var noise := float(noise_state & 65535) / 32767.5 - 1.0
		texture = lerpf(texture,noise,0.28)
		var sweep := time * (1.0 + time * 1.5) if kind == "threat" else time * (1.0 - time * 0.9)
		var phase := TAU * params.x * sweep
		var body := sin(phase) * 0.84 + sin(phase * 2.31) * 0.16
		var sample := lerpf(body,texture,params.y) * params.w * exp(-time * params.z)
		sample *= _envelope(time,seconds,0.004)
		data.encode_s16(i * 2,roundi(sample * 32767.0))
	return _wav(data,false)

func _echo_effect(count: int) -> AudioStreamWAV:
	const INTERVAL := 0.20
	const RELEASE := 0.18
	var frames := roundi((INTERVAL * (count - 1) + RELEASE) * SAMPLE_RATE)
	var data := PackedByteArray()
	data.resize(frames * 2)
	for index in frames:
		var time := float(index) / SAMPLE_RATE
		var offset := fmod(time, INTERVAL)
		if offset >= RELEASE:
			continue
		var decay := exp(-time * 2.1) * exp(-offset * 12.0)
		var phase := TAU * 430.0 * offset
		var sample := (sin(phase) + sin(phase * 2.12) * 0.18) * decay * _envelope(offset, RELEASE, 0.008)
		data.encode_s16(index * 2, roundi(sample * 0.20 * 32767.0))
	return _wav(data, false)

func _texture(kind: String) -> AudioStreamWAV:
	const SECONDS := 4.0
	var frames := int(SECONDS * SAMPLE_RATE)
	var data := PackedByteArray()
	data.resize(frames * 2)
	var noise_state := 37 if kind == "rain" else 293
	var filtered := 0.0
	for i: int in frames:
		var time := float(i) / SAMPLE_RATE
		noise_state = (noise_state * 1664525 + 1013904223) & 0x7fffffff
		var noise := float(noise_state & 65535) / 32767.5 - 1.0
		filtered = lerpf(filtered,noise,0.09 if kind == "rain" else 0.015)
		var value := (filtered * 0.40 + noise * 0.11) if kind == "rain" else filtered * 0.31 + sin(TAU * 46.0 * time) * 0.085
		if kind == "wind":
			value = filtered * (0.42 + 0.30 * sin(TAU * time / SECONDS)) + noise * 0.023
		var seam := minf(1.0,minf(time,SECONDS-time) * 40.0)
		data.encode_s16(i * 2,roundi(value * seam * 32767.0))
	return _wav(data,true)
