extends RefCounted
## Plays registered work poses only while the resident occupies the right station.

const ART := "res://assets/art/e3_resident_work/"
const IaraShop := preload("res://scripts/e3_iara_shop.gd")
const Shelter := preload("res://scripts/e3_rony_shelter.gd")
const Workshop := preload("res://scripts/e3_clovis_workshop.gd")
const BoatWorkshop := preload("res://scripts/e3_lake_boat_workshop.gd")
const NiloShop := preload("res://scripts/e3_nilo_shop.gd")
const FloraShop := preload("res://scripts/e3_flora_conservatory.gd")
const LiaFieldRoom := preload("res://scripts/e3_lia_field_room.gd")
const Apiary := preload("res://scripts/e3_verdelume_apiary.gd")
const DoraKitchen := preload("res://scripts/e3_dora_kitchen.gd")
const School := preload("res://scripts/e3_community_school.gd")
const AmeliaArchive := preload("res://scripts/e3_amelia_archive.gd")
const JoanaPost := preload("res://scripts/e3_joana_post.gd")
const DaviWorkshop := preload("res://scripts/e3_davi_workshop.gd")
const TidalCottage := preload("res://scripts/e3_tidal_cottage.gd")
const SoraObservatory := preload("res://scripts/e3_sora_observatory.gd")
const OtavioStation := preload("res://scripts/e3_otavio_station.gd")
const MaraWorkshop := preload("res://scripts/e3_mara_workshop.gd")
const RuiDepot := preload("res://scripts/e3_rui_depot.gd")
const SolShelter := preload("res://scripts/e3_sol_shelter.gd")
const PostOffice := preload("res://scripts/e3_lunavale_post.gd")
const STATIONS := {
	"rui": {"area": RuiDepot.AREA, "key": RuiDepot.DISPATCH_SHIFT, "position": RuiDepot.DISPATCH_STATION},
	"sol": {"area": SolShelter.AREA, "key": SolShelter.CARTOGRAPHY_SHIFT, "position": SolShelter.DESK_STATION},
	"baltazar": {"area": PostOffice.AREA, "key": PostOffice.DISPATCH_SHIFT, "position": PostOffice.POST_STATION},
	"otavio": {"area": OtavioStation.AREA, "key": OtavioStation.SURVEY_SHIFT, "position": OtavioStation.WORK_STATION},
	"mara": {"area": MaraWorkshop.AREA, "key": MaraWorkshop.POLISH_SHIFT, "position": MaraWorkshop.WORK_STATION},
	"gaspar": {"area": BoatWorkshop.AREA, "key": BoatWorkshop.NET_SHIFT, "position": BoatWorkshop.NET_STATION},
	"sora": {"area": SoraObservatory.AREA, "key": SoraObservatory.DESK_SHIFT, "position": SoraObservatory.DESK_STATION},
	"sora_scope": {"resident": SoraObservatory.OWNER, "area": SoraObservatory.AREA,
		"key": SoraObservatory.SCOPE_SHIFT, "position": SoraObservatory.SCOPE_STATION},
	"davi": {"area": DaviWorkshop.AREA, "key": DaviWorkshop.BENCH_SHIFT, "position": DaviWorkshop.BENCH_STATION},
	"ema": {"area": TidalCottage.AREA, "key": TidalCottage.LINEN_SHIFT, "position": TidalCottage.FOLDING},
	"amelia": {"area": AmeliaArchive.AREA, "key": AmeliaArchive.READING_SHIFT, "position": AmeliaArchive.READING_STATION},
	"joana": {"area": JoanaPost.AREA, "key": JoanaPost.SORT_SHIFT, "position": JoanaPost.SORTING},
	"rony": {"area": Shelter.AREA, "key": "log", "position": Shelter.LOG_STATION},
	"clovis": {"area": Workshop.AREA, "key": "inspection", "position": Workshop.INSPECTION_STATION},
	"iara": {"area": IaraShop.AREA, "key": "notes", "position": IaraShop.WORK_STATION},
	"iara_fishing": {"resident": "iara", "area": IaraShop.EXTERIOR, "key": "pier", "position": IaraShop.PIER_STATION},
	"nara": {"area": BoatWorkshop.AREA, "key": "hull", "position": BoatWorkshop.BOAT_STATION},
	"nilo": {"area": NiloShop.AREA, "key": NiloShop.COUNTER_SHIFT, "position": NiloShop.COUNTER_STATION},
	"flora": {"area": FloraShop.AREA, "key": FloraShop.POTTING_SHIFT, "position": FloraShop.POTTING_STATION},
	"lia": {"area": LiaFieldRoom.AREA, "key": LiaFieldRoom.NOTES_SHIFT, "position": LiaFieldRoom.DESK_STATION},
	"caio": {"area": Apiary.AREA, "key": Apiary.COMB_SHIFT, "position": Apiary.CAIO_STATION},
	"ines": {"area": Apiary.AREA, "key": Apiary.SEED_SHIFT, "position": Apiary.INES_STATION},
	"dora": {"area": DoraKitchen.AREA, "key": DoraKitchen.PREP_SHIFT, "position": DoraKitchen.COUNTER_STATION},
	"dora_hearth": {"resident": DoraKitchen.OWNER, "area": DoraKitchen.AREA,
		"key": DoraKitchen.HEARTH_SHIFT, "position": DoraKitchen.COOK_STATION},
	"teo": {"area": School.AREA, "key": School.DRAW_SHIFT, "position": School.DRAWING_STATION},
}

var _textures: Dictionary = {}
var native_height := 56.0
var clips: Dictionary = {}
var frames: Dictionary = {}
var _time: Dictionary = {}
var _stage_progress: Dictionary = {}
var _activity: Dictionary = {}

func load_art() -> void:
	_load_pack(ART + "work.json", ART + "poses.png")
	_load_pack("res://assets/art/e3_iara/journal.json", "res://assets/art/e3_iara/journal.png")
	_load_pack("res://assets/art/e3_iara/fishing.json", "res://assets/art/e3_iara/fishing.png")
	_load_pack("res://assets/art/e3_nara/hull.json", "res://assets/art/e3_nara/hull.png")
	_load_pack("res://assets/art/e3_nilo/seeds.json", "res://assets/art/e3_nilo/seeds.png")
	_load_pack("res://assets/art/e3_flora/potting.json", "res://assets/art/e3_flora/potting.png")
	_load_pack("res://assets/art/e3_lia/notebook.json", "res://assets/art/e3_lia/notebook.png")
	_load_pack("res://assets/art/e3_apiary/work.json", "res://assets/art/e3_apiary/work.png")
	_load_pack("res://assets/art/e3_dora_teo/work.json", "res://assets/art/e3_dora_teo/work.png")
	_load_pack("res://assets/art/e3_joana_amelia/work.json", "res://assets/art/e3_joana_amelia/work.png")
	_load_pack("res://assets/art/e3_davi_ema/work.json", "res://assets/art/e3_davi_ema/work.png")
	_load_pack("res://assets/art/e3_gaspar_sora/work.json", "res://assets/art/e3_gaspar_sora/work.png")
	_load_pack("res://assets/art/e3_otavio_mara/work.json", "res://assets/art/e3_otavio_mara/work.png")
	_load_pack("res://assets/art/e3_rui_sol_baltazar/work.json", "res://assets/art/e3_rui_sol_baltazar/work.png")

func _load_pack(manifest: String, image_path: String) -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(manifest))
	var atlas_texture := load(image_path) as Texture2D
	if not data is Dictionary or not data.has("clips") or float(data.get("native_height", 0.0)) != native_height \
			or atlas_texture == null:
		push_error("As poses de trabalho não puderam ser carregadas de " + manifest)
		return
	for id: String in data.clips:
		clips[id] = data.clips[id]
		_textures[id] = atlas_texture
		frames[id] = -1
		_time[id] = 0.0

func texture_for(id: String) -> Texture2D:
	return _textures.get(_activity.get(id, id))

func progress(id: String) -> float:
	return _stage_progress.get(_activity.get(id, ""), 0.0)

func update(delta: float, states: Dictionary, region: String, active: bool, awakened: bool, settling: Dictionary) -> void:
	_activity.clear()
	for id: String in clips:
		var station: Dictionary = STATIONS[id]
		var resident: String = station.get("resident", id)
		var state: Dictionary = states.get(resident, {})
		var working: bool = active and region == station.area and _at_station(station, state) \
			and not settling.has(resident) and (resident != "clovis" or awakened)
		if not working:
			frames[id] = -1
			_time[id] = 0.0
			continue
		var clip: Dictionary = clips[id]
		var cursor := fposmod(float(_time[id]) + delta, float(clip.duration))
		_time[id] = cursor
		for index: int in clip.frames.size():
			var duration: float = clip.frames[index].seconds
			if cursor < duration:
				frames[id] = index
				_activity[resident] = id
				_stage_progress[id] = cursor / duration
				break
			cursor -= duration

func claims_station(id: String, state: Dictionary) -> bool:
	for key: String in clips:
		var station: Dictionary = STATIONS[key]
		if station.get("resident", key) == id and _at_station(station, state):
			return true
	return false

func _at_station(station: Dictionary, state: Dictionary) -> bool:
	return state.get("area", "") == station.area and state.get("routine_key", "") == station.key \
		and not state.get("moving", true) and Vector2(state.pos).distance_to(station.position) < 0.1

func pose(id: String) -> Dictionary:
	var activity: String = _activity.get(id, "")
	return {} if activity.is_empty() else clips[activity].frames[frames[activity]]
