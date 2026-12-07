extends Node
## Quiet, additive geography. The score, event sounds and preferences remain
## owned by the campaign soundscape. No layer survives a trip to the title.

const LIBRARY := "res://assets/audio/valley_rooms/"
const OUTDOORS := {
	"farm":"farm", "town":"square", "forest":"wood", "lake":"lake",
	"marsh":"marsh", "stone":"ridge", "grove":"grove"
}
const WORKROOMS := [
	"bento_workshop","dora_kitchen","davi_workshop","clovis_workshop",
	"lake_boat_workshop","iara_shop","mara_workshop","nilo_shop","lake_tavern",
	"otavio_station","quarry_boarding_house","joana_post","rui_depot","lunavale_post"
]
const LISTENING_ROOMS := ["water_shrine","echo_shrine","leaves_shrine","sora_observatory","sol_shelter"]
const BED_GAIN := 0.66
const WEATHER_GAIN := 0.59
const SOURCE_GAIN := 0.87
const FOLLOW := 5.0
const MUTED := -100.0
const FAR := 360.0
const NEAR := 86.0

class Layer:
	var voices: Array[AudioStreamPlayer] = []
	var keys: Array[String] = ["", ""]
	var amplitudes: Array[float] = [0.0, 0.0]
	var follow: float

	func _init(owner: Node, tag: String, seconds: float) -> void:
		follow = 1.0 / seconds
		for i in 2:
			var voice := AudioStreamPlayer.new()
			voice.name = tag + ["A","B"][i]
			voice.volume_db = -100.0
			owner.add_child(voice)
			voices.append(voice)

	func update(delta: float, key: String, level: float) -> void:
		var index := keys.find(key) if not key.is_empty() and level > 0.0001 else -1
		if index == -1 and not key.is_empty() and level > 0.0001:
			index = keys.find("")
			if index != -1:
				var stream: AudioStreamOggVorbis = load(LIBRARY + key + ".ogg") as AudioStreamOggVorbis
				if not stream:
					push_error("Ambiente indisponível: " + key)
					return
				stream.loop = true
				keys[index] = key
				voices[index].stream = stream
				voices[index].play()
		for i in 2:
			if keys[i].is_empty():
				continue
			var wanted: float = level if i == index else 0.0
			amplitudes[i] = move_toward(amplitudes[i], wanted, delta * follow)
			voices[i].volume_db = linear_to_db(maxf(0.00001, amplitudes[i]))
			if amplitudes[i] <= 0.0 and i != index:
				drop(i)

	func drop(index: int) -> void:
		var voice := voices[index]
		voice.stop()
		voice.stream = null
		voice.volume_db = -100.0
		keys[index] = ""
		amplitudes[index] = 0.0

	func clear() -> void:
		for i in 2:
			drop(i)

var _beds: Layer
var _weather: Layer
var _neighborhood: Layer
var _wild_voice: AudioStreamPlayer
var _wild_state := ""
var _wild_take := 0
var _region := ""
var _floor := -1
var _day := -1
var _endless := false
var _bed_key := ""
var _read_gain := 1.0
var _source := {"key":"","at":Vector2.INF}
var _indoors := false
var _supported := true

func _ready() -> void:
	_beds = Layer.new(self,"Place",1.08)
	_weather = Layer.new(self,"Weather",0.88)
	_neighborhood = Layer.new(self,"Near",0.93)
	_wild_voice = AudioStreamPlayer.new()
	_wild_voice.name = "Wildlife"
	_wild_voice.finished.connect(func(): _wild_voice.stream = null)
	add_child(_wild_voice)

func leave_world() -> void:
	if not _beds:
		return
	for layer: Layer in [_beds,_weather,_neighborhood]:
		layer.clear()
	_clear_wild()
	_region = ""
	_floor = -1
	_day = -1
	_endless = false
	_bed_key = ""
	_read_gain = 1.0
	_source = {"key":"","at":Vector2.INF}

func set_active(value: bool) -> void:
	if value == _supported:
		return
	_supported = value
	if not _beds:
		return
	for layer: Layer in [_beds,_weather,_neighborhood]:
		for voice in layer.voices:
			voice.stream_paused = not value
	if not value:
		_clear_wild()

func update_scene(delta: float, world: Node, listener: Vector2, minute: float,
		weather: String, day: int, screen: String, effects_gain: float,
		quiet: bool, fair_weight: float = 0.0) -> void:
	if not _beds or not _supported:
		return
	var region: String = world.region
	var is_mine := region == "mine"
	var floor_: int = world.floor_index if is_mine else 0
	var endless: bool = world.endless
	if region!=_region or floor_!=_floor or endless!=_endless or day!=_day:
		_region = region
		_floor = floor_
		_endless = endless
		_day = day
		_indoors = not world.interior_data.is_empty()
		_bed_key = bed_for(region,_indoors,world.data.get("biome","") if is_mine else "")
		_source = _local_source(world)
		_clear_wild()
	var climate_key := climate_for(weather,_indoors,is_mine)
	var target_read := _screen_gain(screen)
	_read_gain = move_toward(_read_gain,target_read,delta * FOLLOW)
	var volume := clampf(effects_gain,0.0,1.0) * _read_gain
	var fair := clampf(fair_weight,0.0,1.0)
	var after_dark := minute >= 1140.0 or minute < 390.0
	var open_air := 0.68 if after_dark or weather == "snow" else 1.0
	var place_gain := volume * BED_GAIN * open_air * lerpf(1.0,0.26,fair)
	var climate_gain := volume * WEATHER_GAIN * lerpf(1.0,0.54,fair)
	_beds.update(delta,_bed_key,place_gain)
	_weather.update(delta,climate_key,climate_gain)
	var distance := listener.distance_to(_source.at)
	var reach := 1.0 - smoothstep(NEAR,FAR,distance)
	var local_gain := volume * SOURCE_GAIN * reach * lerpf(1.0,0.19,fair)
	_neighborhood.update(delta,_source.key,local_gain)
	_update_wild(world,listener,volume * lerpf(1.0,0.5,fair),screen,quiet)

static func bed_for(region: String, indoors: bool, biome: String) -> String:
	if region == "mine":
		match biome:
			"rootvault":return "depth_roots"
			"fault":return "depth_copper"
			"cistern":return "depth_cistern"
			_:return "depth_aurora"
	if OUTDOORS.has(region):
		return OUTDOORS[region]
	if not indoors:
		return ""
	if region in LISTENING_ROOMS:
		return "stone_room"
	return "workroom" if region in WORKROOMS else "house"

static func climate_for(weather: String, indoors: bool, mine: bool) -> String:
	if mine:
		return ""
	match weather:
		"rain": return "rain_roof" if indoors else "rain_ground"
		"wind": return "wind_window" if indoors else "wind_trees"
		_: return ""

static func _screen_gain(screen: String) -> float:
	match screen:
		"stones_phrase":return 0.16
		"village_conversation","festival_letter","festival_letter_echo","festival_mail_diary":return 0.48
		"pause","inventory","story_journal","accessibility","options","settings","vale_map","dungeon_chart":return 0.66
		_:return 1.0

static func _find_prop(world: Node, asset: String, source_key: String) -> Dictionary:
	for prop: Dictionary in world.props:
		if prop.get("asset") == asset or prop.get("id") == asset or prop.get("visual_id") == asset:
			return {"key":source_key,"at":prop.pos}
	return {"key":"","at":Vector2.INF}

func _local_source(world: Node) -> Dictionary:
	match str(world.region):
		"lake":
			return {"key":"water_shore","at":Vector2(1277,669)}
		"marsh":
			return {"key":"water_reeds","at":Vector2(1217,692)}
		"town":
			return _find_prop(world,"well","water_well")
		"bento_workshop":
			return _find_prop(world,"forge","hearth")
		"dora_kitchen":
			return _find_prop(world,"dora_stone_hearth","hearth")
		"water_shrine":
			return {"key":"water_chamber","at":Vector2(523,410)}
		"mine":
			if "aurora_pool" in world and not world.aurora_pool.is_empty():
				return {"key":"water_chamber","at":world.aurora_pool.bank}
	return {"key":"","at":Vector2.INF}

func _update_wild(world: Node, listener: Vector2, volume: float, screen: String, quiet: bool) -> void:
	if not "wild_animals" in world or world.wild_animals.animals.is_empty():
		_wild_state = ""
		return
	var animal: Dictionary = world.wild_animals.animals.front()
	var state: String = animal.state
	var prior := _wild_state
	_wild_state = state
	if state == prior or not state in ["alert","climb","land"] or not screen.is_empty():
		return
	var feet: Vector2 = animal.feet
	var reach := 1.0 - smoothstep(56.0,230.0,listener.distance_to(feet))
	var level := volume * reach * (0.55 if quiet else 1.0)
	if level <= 0.002:
		return
	var species := "duck" if animal.species == 2 else "squirrel" if animal.species == 0 else "hare"
	var key := "%s_%d" % [species,1 + _wild_take % 2]
	_wild_take += 1
	var stream := load(LIBRARY + key + ".ogg") as AudioStreamOggVorbis
	if not stream:
		push_error("Gesto de fauna indisponível: " + key)
		return
	_wild_voice.stream = stream
	_wild_voice.volume_db = linear_to_db(level)
	_wild_voice.play()

func _clear_wild() -> void:
	_wild_state = ""
	_wild_voice.stop()
	_wild_voice.stream = null
