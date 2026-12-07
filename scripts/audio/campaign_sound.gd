extends "res://scripts/festivals/sound.gd"
## Ordinary travel has its own score. The inherited festival cue and material
## logic still owns the festival mix and uses the current travel score as its base.

const WorldAmbience := preload("res://scripts/audio/world_ambience.gd")
const CueBook := preload("res://scripts/audio/gameplay_cues.gd")
const Score := {
	"farm":"fazenda_do_recomeco", "town":"praca_de_lunavale", "mine":"mina_da_aurora",
	"abyss":"sob_a_aurora", "lake":"margens_serenas", "marsh":"margens_serenas",
	"forest":"entre_folhas", "grove":"entre_folhas", "stone":"pedra_clara",
	"water_shrine":"margens_serenas", "leaves_shrine":"entre_folhas", "echo_shrine":"mina_da_aurora",
}
const LastLightMinute := 19 * 60
const FirstLightMinute := 6 * 60
const RegionSettleSeconds := 0.55
const ScoreFadeSeconds := 1.6
const CriticalPriority := 3
const EffectCacheCapacity := 32
const LegacyScore := "sintetizador"

var _outgoing: AudioStreamPlayer
var _world_ambience: Node
var _campaign_open := false
var _score := ""
var _requested := ""
var _request_age := 0.0
var _fade_fraction := 1.0
var _positions: Dictionary[String,float] = {}
var _missing_scores: Dictionary[String,bool] = {}
var _voice_order: Array[AudioStreamPlayer] = []
var _voice_priority: Dictionary[AudioStreamPlayer,int] = {}
var _last_cues: Dictionary[String,int] = {}
var _cue_index: Dictionary[String,int] = {}
var _clips_by_path: Dictionary[String,AudioStream] = {}
var _clip_order: Array[String] = []
var _page := ""

func _ready() -> void:
	_world_ambience = WorldAmbience.new()
	add_child(_world_ambience)

func start() -> void:
	_campaign_open = true
	if not is_instance_valid(_music):
		super.start()
		_outgoing = AudioStreamPlayer.new()
		_outgoing.name = "PreviousTravelMusic"
		_outgoing.volume_db = FLOOR_DB
		add_child(_outgoing)
	_focus_mix()


func uses_gameplay_cues() -> bool:
	return true


func _environment_layers() -> Array:
	return SCENE_GAIN.keys() if _world_ambience == null else []


func sync_world_audio(delta: float, world: Node, listener: Vector2, minute: float,
		weather: String, day: int, screen: String, reduced: bool) -> void:
	if not _campaign_open:
		start()
	if not _in_focus or not _resumed:
		return
	advance_score(delta, score_for(world, minute))
	_sync_page_sound(screen)
	if _world_ambience:
		_world_ambience.update_scene(delta, world, listener, minute, weather, day, screen,
			_volume * _sfx_volume, reduced, _weight)

func score_for(world: Node, minute: float) -> String:
	var place: String = world.region
	if place == "mine":
		return Score["abyss" if world.endless else "mine"]
	if place.ends_with("_home") or place.ends_with("_house"):
		return "sob_o_mesmo_teto"
	if not world.interior_data.is_empty():
		place = str(world.interior_data.get("exterior", {}).get("region",place))
	elif place in ["farm","town","forest","lake","marsh","stone","grove"]:
		if minute >= LastLightMinute or minute < FirstLightMinute:
			return "luzes_acesas"
	return str(Score.get(place, Score["farm"]))

func _sync_page_sound(screen: String) -> void:
	if _page == screen:
		return
	var previous := _page
	_page = screen
	if screen == "inventory" or (previous == "inventory" and screen in ["","pause"]):
		play_sfx("leather_clasp")
	elif screen in ["story_journal","vale_map","dungeon_chart","field_notes"]:
		play_sfx("page_turn")

func advance_score(delta: float, wanted: String) -> void:
	if wanted != _requested:
		_requested = wanted
		_request_age = 0.0
	else:
		_request_age += delta
	if _fade_fraction < 1.0:
		_fade_fraction = minf(1.0, _fade_fraction + delta / ScoreFadeSeconds)
		if _fade_fraction == 1.0:
			_outgoing.stop()
			_outgoing.stream = null
		_levels()
	if _score == _requested or _fade_fraction < 1.0:
		return
	if _missing_scores.has(_requested) and _music.stream:
		return
	if _score.is_empty() or _request_age >= RegionSettleSeconds:
		_enter_score(_requested)


func _enter_score(key: String) -> void:
	var path := "res://assets/audio/campaign/" + key + ".ogg"
	var incoming: AudioStream = null
	if not _missing_scores.has(key) and ResourceLoader.exists(path, "AudioStream"):
		incoming = load(path) as AudioStream
	if incoming is AudioStreamOggVorbis:
		incoming.loop = true
	if not incoming:
		_missing_scores[key] = true
		if _music.stream:
			if _score.is_empty():
				_score = LegacyScore
				_music.pitch_scale = 0.82 if _cave else 1.0
			return
		incoming = _compose_music()
		key = LegacyScore
	if _score != "" and _music.stream:
		var position := _music.get_playback_position()
		_positions[_score] = position
		var previous := _music
		_music = _outgoing
		_outgoing = previous
		_fade_fraction = 0.0
	_score = key
	_music.stop()
	_music.stream = incoming
	_music.pitch_scale = 0.82 if key == LegacyScore and _cave else 1.0
	_music.volume_db = FLOOR_DB
	_music.play(fmod(_positions.get(key, 0.0), maxf(incoming.get_length(), 0.001)))
	_levels()


func _mix(player: AudioStreamPlayer, property: String, target: float, fade: bool) -> void:
	if player == _music and property == "pitch_scale" and _score != LegacyScore:
		target = 1.0
	super._mix(player, property, target, fade)


func _place(player: AudioStreamPlayer, gain: float, paused: bool) -> void:
	if player != _music:
		super._place(player, gain, paused)
		return
	if not _campaign_open:
		super._place(player, 0.0, true)
		return
	var angle := _fade_fraction * PI * 0.5
	if is_instance_valid(_outgoing) and _outgoing.stream:
		super._place(_outgoing, gain * cos(angle), paused)
	super._place(player, gain * sin(angle), paused)


func _focus_mix() -> void:
	super._focus_mix()
	if _world_ambience:
		_world_ambience.set_active(_campaign_open and _in_focus and _resumed and _sfx_volume > 0.0 and _volume > 0.0)


func leave_world() -> void:
	if not _campaign_open:
		return
	_campaign_open = false
	if _world_ambience:
		_world_ambience.leave_world()
	if is_instance_valid(_mix_tween):
		_mix_tween.kill()
	_room = "outdoor"
	_talking = false
	_weight = 0.0
	_wanted = ""
	_screen = ""
	_reading = 1.0
	_target_reading = 1.0
	_silence_fair()
	for player: AudioStreamPlayer in [_music, _outgoing]:
		player.stop()
		player.stream = null
	for player: AudioStreamPlayer in _layers.values():
		player.stream_paused = true
		player.volume_db = FLOOR_DB
	for player: AudioStreamPlayer in _voices:
		player.stop()
		player.stream = null
	for kind: String in _takes:
		_sounds.erase(kind)
	_opened.clear()
	_takes.clear()
	_voice_order.clear()
	_voice_priority.clear()
	_positions.clear()
	_last_cues.clear()
	_cue_index.clear()
	_clips_by_path.clear()
	_clip_order.clear()
	_score = ""
	_requested = ""
	_request_age = 0.0
	_fade_fraction = 1.0
	_page = ""


func play_sfx(kind: String) -> void:
	if not _campaign_open or not _in_focus or not _resumed or _volume <= 0.0 or _sfx_volume <= 0.0:
		return
	if _play_material_cue(kind):
		return
	super.play_sfx(kind)


func _play_material_cue(kind: String) -> bool:
	var takes := CueBook.cue(kind)
	if takes.is_empty():
		return false
	var now := Time.get_ticks_msec()
	if _last_cues.has(kind) and now - _last_cues[kind] < roundi(1000.0 * CueBook.cooldown(kind)):
		return true
	var index := int(_cue_index.get(kind, 0)) % takes.size()
	var clip := _material_clip(takes[index])
	if not clip:
		return false
	var fallback: AudioStream = _sounds.get(kind)
	_sounds[kind] = clip
	super.play_sfx(kind)
	if fallback:
		_sounds[kind] = fallback
	else:
		_sounds.erase(kind)
	_last_cues[kind] = now
	_cue_index[kind] = index + 1
	return true


func _material_clip(path: String) -> AudioStream:
	var clip: AudioStream = _clips_by_path.get(path)
	if clip:
		_clip_order.erase(path)
	else:
		clip = load(path) as AudioStream
		if not clip:
			return null
		if _clip_order.size() == EffectCacheCapacity:
			_clips_by_path.erase(_clip_order.pop_front())
		_clips_by_path[path] = clip
	_clip_order.append(path)
	return clip


func _priority(kind: String) -> int:
	if kind in ["fishing_bite","threat","ouch","stone_slam","bat_dive","guard_sweep","guard_charge","guard_pulse"]:
		return CriticalPriority
	if kind == "boats_gate":
		return CriticalPriority
	if CueBook.TAKES.has(kind):
		return CueBook.priority(kind)
	if kind.begins_with("step_") or kind == "ui":
		return 0
	if Materials.TAKES.has(kind):
		return 2
	return 1


func _choose_effect_voice(kind: String) -> AudioStreamPlayer:
	var rank := _priority(kind)
	for player: AudioStreamPlayer in _voices:
		if not player.playing:
			return _mark_voice(player, rank)
	var victim: AudioStreamPlayer
	var lowest := rank + 1
	for player: AudioStreamPlayer in _voice_order:
		var current := _voice_priority[player]
		if current < lowest:
			victim = player
			lowest = current
	return _mark_voice(victim, rank) if victim else null


func _mark_voice(player: AudioStreamPlayer, rank: int) -> AudioStreamPlayer:
	_voice_priority[player] = rank
	_voice_order.erase(player)
	_voice_order.append(player)
	return player
