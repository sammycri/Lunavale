extends "res://scripts/audio/prepared_vale.gd"
## Keep the current weather and sound controls. An open fair changes
## the score locally, including during games, shopping and conversations.
## The two scores share one loudness reference. Their crossfade is in power.

const Calendar := preload("res://scripts/festivals/catalog.gd")
const Materials := preload("res://scripts/festivals/materials.gd")
const SCORES := {
	"post": "res://assets/audio/festivals/dois_enderecos.ogg",
	"linen": "res://assets/audio/festivals/avesso_da_folha.ogg",
	"boats": "res://assets/audio/festivals/vento_de_traves.ogg",
	"stones": "res://assets/audio/festivals/a_pedra_rachada.ogg",
	"broth": "res://assets/audio/festivals/a_ultima_concha.ogg",
}
const PLACES := {
	"linen": "res://assets/audio/festivals/vento_no_linho.ogg",
	"boats": "res://assets/audio/festivals/agua_no_pier.ogg",
	"stones": "res://assets/audio/festivals/ar_da_pedreira.ogg",
	"broth": "res://assets/audio/festivals/fogo_e_fervura.ogg",
}
const PLACE_GAIN := 0.235
const SHORTER := {
	"roots_plant": "roots_plant_short",
	"fair_place": "fair_place_short",
	"linen_roll": "linen_roll_short",
	"linen_open": "linen_open_short",
	"linen_pin": "linen_pin_short",
}
const TRANSITION := 0.68
const READING := 0.32
const FLOOR_DB := -100.0
var _fair: AudioStreamPlayer
var _place_sound: AudioStreamPlayer
var _reach := 0.0
var _reduced := false
var _trim_frame := -1
var _opened: Dictionary[String,AudioStreamWAV] = {}
var _day := -1
var _visit: Dictionary
var _wanted := ""
var _performing := ""
var _screen := ""
var _reading := 1.0
var _target_reading := 1.0
var _weight := 0.0
var _base_db := FLOOR_DB
var _weather: Dictionary[AudioStreamPlayer,float]
var _in_focus := true
var _resumed := true
var _takes: Dictionary = {}


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_FOCUS_OUT:
			_in_focus = false
		NOTIFICATION_APPLICATION_FOCUS_IN:
			_in_focus = true
		NOTIFICATION_APPLICATION_PAUSED:
			_resumed = false
		NOTIFICATION_APPLICATION_RESUMED:
			_resumed = true
		_:
			return
	_focus_mix()


func start() -> void:
	var first := not is_instance_valid(_music)
	super.start()
	if first:
		_fair = AudioStreamPlayer.new()
		_fair.name = "FairMusic"
		_fair.volume_db = FLOOR_DB
		add_child(_fair)
	_focus_mix()


func sync_visit(delta: float, day: int, minute: float, region: String, screen: String, reduced := false, listener := Vector2.INF) -> void:
	if not is_instance_valid(_fair):
		return
	_reduced = reduced
	if day != _day:
		for kind: String in _takes:
			_sounds.erase(kind)
		_opened.clear()
		_takes.clear()
		_trim_frame = -1
		_day = day
		_visit = Calendar.event_on(day)
	if day < 1:
		# The title and prologue have their own audio. A new save starts a new visit.
		_wanted = ""
		_screen = ""
		_target_reading = 1.0
		_reading = 1.0
		if not _performing.is_empty():
			_weight = 0.0
			_silence_fair()
			_levels()
		return
	var id := ""
	if not _visit.is_empty() and _visit.region == region and minute >= int(_visit.opens) and minute < int(_visit.closes):
		id = _visit.id
	_wanted = id if SCORES.has(id) else ""
	if _screen != screen:
		_screen = screen
		match screen:
			"festival_letter", "festival_mail_diary", "festival_letter_echo":
				_target_reading = 0.44
			"stones_phrase":
				_target_reading = 0.0
			"festival_game":
				_target_reading = 0.78
			_:
				_target_reading = 1.0
	if not _resumed or not _in_focus:
		return
	var active := not _wanted.is_empty()
	var change := false
	if active and _performing.is_empty():
		_play_fair()
		change = true
	var target := 1.0 if active and _performing == _wanted else 0.0
	if _weight != target:
		_weight = move_toward(_weight, target, delta / TRANSITION)
		change = true
	if active and PLACES.has(_performing) and _performing == _wanted:
		var reach := _table_reach(listener)
		if _reach != reach:
			_reach = move_toward(_reach, reach, delta / .23)
			change = true
	if _reading != _target_reading:
		var speed := 1.0 / .075 if _target_reading == 0.0 else .56 / READING
		_reading = move_toward(_reading, _target_reading, delta * speed)
		change = true
	if _weight == 0.0 and target == 0.0 and not _performing.is_empty():
		_silence_fair()
		change = true
	if change:
		_levels()


func _table_reach(listener: Vector2) -> float:
	if not listener.is_finite():
		return 1.0
	var distance_sq := minf(listener.distance_squared_to(_visit.game_pos),
			listener.distance_squared_to(_visit.stall_pos))
	return 1.0 - smoothstep(100.0 * 100.0, 380.0 * 380.0, distance_sq)


func _play_fair() -> void:
	_performing = _wanted
	_fair.stream = load(SCORES[_performing])
	if not _fair.stream:
		push_error("Música indisponível em " + _performing)
		return
	_fair.volume_db = FLOOR_DB
	_fair.play()
	if PLACES.has(_performing):
		if not is_instance_valid(_place_sound):
			_place_sound = AudioStreamPlayer.new()
			_place_sound.name = "TableSound"
			add_child(_place_sound)
		_place_sound.stream = load(PLACES[_performing])
		_place_sound.volume_db = FLOOR_DB
		_place_sound.play()


func _silence_fair() -> void:
	_fair.stop()
	_fair.stream = null
	_reach = 0.0
	if is_instance_valid(_place_sound):
		_place_sound.stop()
		_place_sound.stream = null
	_performing = ""


func _mix(player: AudioStreamPlayer, property: String, target: float, fade: bool) -> void:
	# Track the source level separately from the fade. Changing weather,
	# sliders or the conversation duck cannot overwrite an active crossfade.
	if player == _music and property == "volume_db":
		if fade:
			_mix_tween.tween_method(_set_base_db, _base_db, target, READING)
		else:
			_set_base_db(target)
	elif property == "volume_db":
		if fade:
			_mix_tween.tween_method(_set_texture_db.bind(player), _weather.get(player,FLOOR_DB), target, READING)
		else:
			_set_texture_db(target, player)
	else:
		super._mix(player, property, target, fade)


func _set_texture_db(value: float, player: AudioStreamPlayer) -> void:
	_weather[player] = value
	player.volume_db = value + _weather_db()


func _weather_db() -> float:
	# Give the tables acoustic shelter while keeping the rain audible.
	# With the music disabled the material sounds still need that shelter.
	var quiet := maxf(0.0,0.44 - _reading) / 0.44
	return -3.9 * _weight - 3.0 * (1.0 - _reading) - 13.5 * quiet


func _set_base_db(value: float) -> void:
	_base_db = value
	_levels()


func set_volume(value: float) -> void:
	super.set_volume(value)
	_focus_mix()


func _focus_mix() -> void:
	var paused := not _in_focus or not _resumed or _volume <= 0.0 or _sfx_volume <= 0.0
	for layer: AudioStreamPlayer in _layers.values():
		if layer.stream_paused != paused:
			layer.stream_paused = paused
	if paused:
		for voice: AudioStreamPlayer in _voices:
			voice.stop()
	_levels()


func _levels() -> void:
	if not is_instance_valid(_music):
		return
	var muted := _volume <= 0.0 or _music_volume <= 0.0 or not _in_focus or not _resumed
	for texture: AudioStreamPlayer in _weather:
		texture.volume_db = _weather[texture] + _weather_db()
	var gain := db_to_linear(_base_db) * _reading
	var angle := _weight * PI * 0.5 if is_instance_valid(_fair) and _fair.stream else 0.0
	_place(_music, gain * cos(angle), muted or angle >= PI * 0.5)
	if is_instance_valid(_fair) and _fair.stream:
		_place(_fair, gain * sin(angle), muted)
	if is_instance_valid(_place_sound) and _place_sound.stream:
		var shelter := lerpf(.21, 1.0, _reading) * (.61 if _talking else 1.0)
		var place_gain := PLACE_GAIN * _volume * _sfx_volume * _reach * _weight * shelter
		_place(_place_sound, place_gain, place_gain == 0.0 or not _in_focus or not _resumed)


func _place(player: AudioStreamPlayer, gain: float, paused: bool) -> void:
	player.volume_db = FLOOR_DB if paused else maxf(FLOOR_DB, linear_to_db(gain))
	if player.stream_paused != paused:
		player.stream_paused = paused


func play_sfx(kind: String) -> void:
	if not _in_focus or not _resumed or _sfx_volume <= 0.0 or _volume <= 0.0:
		return
	if kind == "boats_trim":
		# Multiple changes to the sail in one rendered frame form one pull.
		# A buoy hit in the same frame still has its own sound.
		var frame := Engine.get_process_frames()
		if _trim_frame == frame:
			return
		_trim_frame = frame
	if Materials.TAKES.has(kind):
		var key: String = SHORTER.get(kind,kind) if _reduced else kind
		var takes: Array = Materials.TAKES[key]
		var index := int(_takes.get(kind, 0)) % takes.size()
		var path: String = takes[index]
		if not _opened.has(path):
			_opened[path] = load(path) as AudioStreamWAV
		_sounds[kind] = _opened[path]
		_takes[kind] = (index + 1) % takes.size()
	super.play_sfx(kind)
