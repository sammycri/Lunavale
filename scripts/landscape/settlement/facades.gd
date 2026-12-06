extends RefCounted
## Sill is the shared anchor for picture, threshold and occlusion.
## Image measurements are in final screen pixels. Quantize both edges to
## native pixels before calculating widths so adjacent edges stay together.
const Library := preload("res://scripts/landscape/settlement/library.gd")
const Doors := preload("res://scripts/vertical_slice_facades.gd")
const Space := preload("res://scripts/visual_space.gd")
const IDENTITIES := {
	"bento_workshop": "forge",
	"celia_house": "celia",
	"town_east_shop": "seeds",
	"well": "well",
	"dora_kitchen_front": "kitchen",
	"amelia_archive_front": "archive",
	"amelia_cottage_front": "bindery",
	"lunavale_post_front": "post",
	"lunavale_community_school": "school",
	"farm_house": "house",
	"farm_coop": "coop",
	"farm_well": "timberwell",
	"farm_harvest_box": "harvest",
	"lia_field_room_front": "study",
	"sol_cartography_front": "atlas",
	"sora_observatory_front": "dome",
	"ema_cottage_front": "medic",
	"verdelume_conservatory": "glass",
	"verdelume_apiary_front": "apiary",
	"ines_cottage_front": "iris",
	"verdelume_beehives": "hives",
	"lake_tavern_front": "tavern",
	"lake_boat_workshop_front": "shipyard",
	"lake_sisters_cottage": "sisters",
	"lake_fishing_shop": "nets",
	"marsh_warden_shelter": "warden",
	"marsh_tidal_cottage": "tides",
	"davi_marsh_workshop": "gauge",
	"joana_wayside_post": "wayside",
	"quarry_station": "station",
	"mara_workshop_front": "mara",
	"rui_freight_depot": "depot",
	"quarry_boarding_front": "boarding",
	"clovis_repair_front": "repair",
	"quarry_hoist": "hoist",
	"lunavale_community_table": "table",
	"baltazar_lake_postbox": "letterbox"
}

static func _point(values: Array) -> Vector2:
	return Vector2(values[0],values[1])

static func _box(values: Array, factor: Vector2) -> Rect2:
	var origin := _point(values)
	var a := (origin * factor).round()
	var b := ((origin + Vector2(values[2],values[3])) * factor).round()
	return Rect2(a,b-a)

static func _coords(rect: Rect2) -> Array:
	return [rect.position.x,rect.position.y,rect.size.x,rect.size.y]

static func entry(key: String) -> Dictionary:
	var d: Dictionary = Library.ART[key]
	var ratio := _point(d.native_canvas)/_point(d.size)
	var pivot := (_point(d.sill)*ratio).round()
	var e := {"path":d.path, "native_canvas":d.native_canvas, "alpha_bbox":d.alpha_bbox,
		"geometry_units":"native_pixels","sort_offset_native":0,"building_art":key}
	if not d.door.is_empty():
		var aperture := _box(d.door,ratio)
		e["door_native"] = _coords(aperture)
		pivot = Vector2(aperture.get_center().x,aperture.end.y)
	var base := _box(d.contact,ratio)
	base.position -= pivot
	e["footprints_native"] = [_coords(base)]
	e["pivot_native"] = [pivot.x,pivot.y]
	return e

static func resolve(id: String, old: Dictionary) -> Dictionary:
	if not IDENTITIES.has(id):
		return old
	return Doors.with_door(old.id,old.region,entry(IDENTITIES[id]),old.sill)

static func profile(prop: Dictionary) -> Dictionary:
	var def: Dictionary = prop.native_visual
	var detail: Dictionary = Library.ART[def.building_art]
	var start: Vector2 = (prop.pos - _point(def.pivot_native)*Space.WORLD_SCALE).round()
	var windows: Array[Rect2] = []
	var fires: Array[Rect2] = []
	var chimneys: Array[Vector2] = []
	for pane: Array in detail.windows:
		windows.append(Rect2(start+_point(pane),Vector2(pane[2],pane[3])))
	for fire: Array in detail.fires:
		fires.append(Rect2(start+_point(fire),Vector2(fire[2],fire[3])))
	for chimney: Array in detail.chimneys:
		chimneys.append(start+_point(chimney))
	return {"art":def.building_art,"rect":Rect2(start,_point(detail.size)),
		"path":def.path,"windows_path":detail.windows_path,"windows":windows,
		"fires":fires,"chimneys":chimneys}
