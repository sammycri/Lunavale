class_name CropCatalog
extends RefCounted
## Days count successful watered growth nights, never elapsed wall-clock time.
const SEASON_NAMES: Array[String] = ["Primavera","Verão","Outono","Inverno"]
const CROPS := {
	"turnip":{"name":"Nabo","seed_item":"seed","harvest_item":"turnip","seasons":[0,1,2,3],"growth_days":2,"regrow_days":0,"harvest_xp":12,"seed_buy_price":12},
	"carrot":{"name":"Cenoura","seed_item":"seed_carrot","harvest_item":"carrot","seasons":[0,2],"growth_days":3,"regrow_days":0,"harvest_xp":16,"seed_buy_price":18},
	"tomato":{"name":"Tomate","seed_item":"seed_tomato","harvest_item":"tomato","seasons":[1],"growth_days":4,"regrow_days":2,"harvest_xp":18,"seed_buy_price":27},
	"corn":{"name":"Milho","seed_item":"seed_corn","harvest_item":"corn","seasons":[1,2],"growth_days":5,"regrow_days":3,"harvest_xp":20,"seed_buy_price":30},
	"pumpkin":{"name":"Abóbora","seed_item":"seed_pumpkin","harvest_item":"pumpkin","seasons":[2],"growth_days":5,"regrow_days":0,"harvest_xp":24,"seed_buy_price":33},
	"moonberry":{"name":"Baga lunar","seed_item":"seed_moonberry","harvest_item":"moonberry","seasons":[3],"growth_days":4,"regrow_days":3,"harvest_xp":22,"seed_buy_price":39}
}

static func ids() -> Array[String]:
	var result: Array[String]=[]
	for id: String in CROPS: result.append(id)
	return result

static func definition(crop_id: String) -> Dictionary:
	if not CROPS.has(crop_id): return {}
	var data: Dictionary=CROPS[crop_id].duplicate(true)
	data.id=crop_id
	return data

static func from_seed(seed_id: String) -> Dictionary:
	for crop_id: String in CROPS:
		if CROPS[crop_id].seed_item==seed_id: return definition(crop_id)
	return {}

static func in_season(crop_id: String, season_index: int) -> bool:
	return CROPS.has(crop_id) and season_index in CROPS[crop_id].seasons

static func growth_target(plot: Dictionary) -> int:
	var crop_id: String=str(plot.get("crop_id","turnip" if plot.get("planted",false) else ""))
	if not CROPS.has(crop_id): return 0
	return int(CROPS[crop_id].regrow_days) if bool(plot.get("regrowing",false)) else int(CROPS[crop_id].growth_days)

static func season_text(crop_id: String) -> String:
	if not CROPS.has(crop_id): return ""
	if CROPS[crop_id].seasons.size()==4: return "Todas as estações"
	var names: PackedStringArray=[]
	for index: int in CROPS[crop_id].seasons: names.append(SEASON_NAMES[index])
	return " e ".join(names)
