class_name InteriorCatalog
extends RefCounted
## Local-space room plans. Floor support, furniture feet, interactions and doors
## share the same coordinates; presentation never opens a service by itself.
const BOUNDS := Vector2(1024,704)
const BODY_HALF := Vector2(9,5)
const FURNITURE_ATLAS := "res://assets/art/farm_v5/furniture_atlas.json"
const HOUSEHOLD_ATLAS := "res://assets/art/farm_v5/household_furnishings_v2.json"
const EXISTING := {
	"table":{"source":"res://assets/art/outdoor_v3/community_table.png","rect":[331,244,1008,466]},
	"computer":{"source":"res://assets/art/outdoor_v3/childhood_computer.png","rect":[249,135,775,970]},
	"board":{"source":"res://assets/art/outdoor_v3/notice_board.png","rect":[197,268,797,803]}
}
static var _art: Dictionary={}
static var _household_art: Dictionary={}

static func is_interior(region: String) -> bool:
	return region in ["farm_house","marsh_house"]

static func build(region: String, house_level: int = 0) -> Dictionary:
	if not is_interior(region): return {}
	var level := clampi(house_level,0,2) if region=="farm_house" else 0
	var result := {"region":region,"level":level,"bounds":BOUNDS,"rooms":[],"outline":PackedVector2Array(),"props":[],"obstacles":[],"markers":[],"portals":[],"spawn":Vector2.ZERO,"exterior":{},"wall_height":64.0,"floor_palette":[Color("a78457"),Color("a18155"),Color("ac8a5d"),Color("9b7b52")],"wall_color":Color("c9c7a5"),"wall_shade":Color("969b7d"),"wood_color":Color("71563f"),"void_color":Color("142b29")}
	if region=="farm_house": _farm(result,level)
	else: _marsh(result)
	for prop: Dictionary in result.props: result.obstacles.append_array(prop.footprints)
	return result

static func _farm(data: Dictionary, level: int) -> void:
	data.rooms=[Rect2(192,224,448,352)]
	data.outline=PackedVector2Array([Vector2(192,224),Vector2(640,224),Vector2(640,576),Vector2(192,576)])
	if level>=1:
		data.rooms.append(Rect2(640,224,192,352))
		data.outline=PackedVector2Array([Vector2(192,224),Vector2(832,224),Vector2(832,576),Vector2(192,576)])
	if level>=2:
		data.rooms.append(Rect2(448,128,384,96))
		data.outline=PackedVector2Array([Vector2(192,224),Vector2(448,224),Vector2(448,128),Vector2(832,128),Vector2(832,576),Vector2(192,576)])
	data.spawn=Vector2(416,520)
	data.exterior={"region":"farm","trigger":Rect2(786,416,28,32),"arrival":Vector2(800,480),"requires_pet":false}
	data.portals=[{"id":"exit_farm_house","label":"Sair para a fazenda","trigger":Rect2(384,552,64,24),"target":"farm","arrival":Vector2(800,480)}]
	data.props.append(_prop("bed","bed",Vector2(272,376),Vector2(76,110),Rect2(-32,-56,64,56)))
	data.props.append(_prop("kitchen","kitchen",Vector2(528,306),Vector2(88,70),Rect2(-38,-18,76,18)))
	data.props.append(_prop("storage","chest",Vector2(400,306),Vector2(60,54),Rect2(-25,-18,50,18)))
	data.props.append(_prop("computer","computer",Vector2(262,506),Vector2(52,68),Rect2(-24,-12,48,12)))
	data.props.append(_prop("house_upgrade","board",Vector2(568,512),Vector2(40,46),Rect2(-16,-10,32,10)))
	data.props.append(_prop("living_rug","rug",Vector2(432,478),Vector2(168,96),Rect2(),true))
	data.props.append(_prop("front_window","window",Vector2(406,216),Vector2(62,54),Rect2(),true))
	data.props.append(_prop("farm_plate_cupboard","farm_plate_cupboard",Vector2(588,223),Vector2(56,57),Rect2(),true))
	_add_marker(data,"bed","Cama • descansar",Vector2(272,400))
	_add_marker(data,"kitchen","Cozinha • preparar refeições",Vector2(528,334))
	_add_marker(data,"storage","Baú • guardar e retirar itens",Vector2(400,334))
	_add_marker(data,"computer","Computador da infância",Vector2(262,534))
	_add_marker(data,"house_upgrade","Planejar a reforma da casa",Vector2(568,540))
	if level>=1:
		data.props.append(_prop("dining_table","table",Vector2(722,420),Vector2(90,48),Rect2(-37,-18,74,18)))
		data.props.append(_prop("dining_chair","chair",Vector2(675,449),Vector2(39,46),Rect2(-16,-14,32,14)))
		data.props.append(_prop("reading_chair","chair",Vector2(754,510),Vector2(46,54),Rect2(-18,-16,36,16)))
		data.props.append(_prop("east_bookshelf","bookshelf",Vector2(758,300),Vector2(56,74),Rect2(-24,-16,48,16)))
		if level==1: data.props.append(_prop("east_window","window",Vector2(724,216),Vector2(62,54),Rect2(),true))
	if level>=2:
		data.props.append(_prop("study_bookshelf","bookshelf",Vector2(738,187),Vector2(56,74),Rect2(-24,-16,48,16)))
		data.props.append(_prop("study_table","table",Vector2(542,188),Vector2(82,44),Rect2(-33,-16,66,16)))
		data.props.append(_prop("study_window","window",Vector2(616,120),Vector2(62,54),Rect2(),true))

static func _marsh(data: Dictionary) -> void:
	data.rooms=[Rect2(272,224,480,320)]
	data.outline=PackedVector2Array([Vector2(272,224),Vector2(752,224),Vector2(752,544),Vector2(272,544)])
	data.spawn=Vector2(528,496)
	data.exterior={"region":"marsh","trigger":Rect2(1202,382,28,30),"arrival":Vector2(1216,460),"requires_pet":true}
	data.portals=[{"id":"exit_marsh_house","label":"Sair para o Brejo Manso","trigger":Rect2(496,520,64,24),"target":"marsh","arrival":Vector2(1216,460)}]
	data.wall_color=Color("b7c5ad")
	data.wall_shade=Color("7e9b8b")
	data.wood_color=Color("635e49")
	data.floor_palette=[Color("968362"),Color("9d8b6c"),Color("a39170"),Color("8f7d5f")]
	data.props.append(_prop("bed","bed",Vector2(352,366),Vector2(76,110),Rect2(-32,-56,64,56)))
	data.props.append(_prop("kitchen","kitchen",Vector2(654,294),Vector2(88,70),Rect2(-38,-18,76,18)))
	data.props.append(_prop("storage","chest",Vector2(508,294),Vector2(60,54),Rect2(-25,-18,50,18)))
	data.props.append(_prop("living_rug","rug",Vector2(508,468),Vector2(164,92),Rect2(),true))
	data.props.append(_prop("tea_table","table",Vector2(614,414),Vector2(80,42),Rect2(-32,-17,64,17)))
	data.props.append(_prop("reading_chair","chair",Vector2(342,494),Vector2(46,54),Rect2(-18,-16,36,16)))
	data.props.append(_prop("pet_bed","pet_bed",Vector2(670,494),Vector2(66,46),Rect2(),true))
	data.props.append(_prop("front_window","window",Vector2(490,216),Vector2(62,54),Rect2(),true))
	_add_marker(data,"bed","Cama • descansar no brejo",Vector2(352,392))
	_add_marker(data,"kitchen","Cozinha • preparar refeições",Vector2(654,322))
	_add_marker(data,"storage","Baú • guardar e retirar itens",Vector2(508,322))
	_add_marker(data,"pet_bed","Cantinho de Lume",Vector2(670,520))

static func _add_marker(data: Dictionary, id: String, label: String, position: Vector2) -> void:
	data.markers.append({"id":id,"label":label,"pos":position,"kind":"interact"})

static func _prop(id: String, asset: String, feet: Vector2, fit: Vector2, contact: Rect2, ground: bool = false) -> Dictionary:
	var footprint: Array[Rect2]=[]
	if contact.has_area(): footprint.append(Rect2(feet+contact.position,contact.size))
	var extent := asset_extent(asset,fit)
	return {"id":id,"asset":asset,"interior_prop":true,"pos":feet,"size":extent,"sort_y":-100000.0 if ground else feet.y,"ground":ground,"footprints":footprint,"tint":Color.WHITE}

static func asset_definition(asset: String) -> Dictionary:
	if EXISTING.has(asset): return EXISTING[asset].duplicate(true)
	if _art.is_empty():
		_art = _read_atlas(FURNITURE_ATLAS)
	if _household_art.is_empty():
		_household_art = _read_atlas(HOUSEHOLD_ATLAS)
	for atlas: Dictionary in [_art, _household_art]:
		var entries: Dictionary = atlas.get("entries", {})
		if entries.has(asset):
			var entry: Dictionary = entries[asset].duplicate(true)
			entry.source = entry.get("source", atlas.get("source", ""))
			return entry
	return {}

static func _read_atlas(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}

static func asset_extent(asset: String, fit: Vector2) -> Vector2:
	var definition := asset_definition(asset)
	if definition.is_empty(): return fit # Used only while required art is pending.
	var rect: Array=definition.rect
	var native := Vector2(float(rect[2]),float(rect[3]))
	return (native*minf(fit.x/native.x,fit.y/native.y)).round()

static func walkable(data: Dictionary, feet: Vector2, half: Vector2 = BODY_HALF) -> bool:
	for offset: Vector2 in [Vector2(-half.x,-half.y),Vector2(half.x,-half.y),Vector2(-half.x,half.y),half]:
		var supported := false
		for room: Rect2 in data.rooms:
			if room.has_point(feet+offset): supported=true; break
		if not supported: return false
	for obstacle: Rect2 in data.obstacles:
		if obstacle.grow_individual(half.x,half.y,half.x,half.y).has_point(feet): return false
	return true

static func portal_at(data: Dictionary, feet: Vector2) -> Dictionary:
	for portal: Dictionary in data.portals:
		if portal.trigger.has_point(feet): return portal
	return {}
