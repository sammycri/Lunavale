extends "res://scripts/world.gd"
## Placements and map connections under review in the E2 campaign.
const Kit := preload("res://scripts/production_kit_catalog.gd")
const SliceTerrain := preload("res://scripts/vertical_slice_terrain.gd")
const MineTerrain := preload("res://scripts/vertical_slice_mine_terrain.gd")
const RouteLandmarks := preload("res://scripts/vertical_slice_landmarks.gd")
const Facades := preload("res://scripts/vertical_slice_facades.gd")
const Support := preload("res://scripts/vertical_slice_support.gd")
const RegionalBuildings := preload("res://scripts/vertical_slice_regional_buildings.gd")
const TownInteriors := preload("res://scripts/vertical_slice_interiors.gd")
const TOWN_ROOMS := ["celia_house", "bento_workshop"]
const PLAZA_WELL_CELL := Vector2i(25, 19)
const QUARRY_SAMPLES := [
	{"id": "sample_copper", "kind": "copper", "origin": Vector2i(29, 18), "size": Vector2i(2, 2), "hp": 2},
	{"id": "sample_stone", "kind": "stone", "origin": Vector2i(32, 18), "size": Vector2i.ONE, "hp": 1},
]

var _facade_doors: Dictionary = {}
var forage_icons: Dictionary = {}
const RouteClearance := preload("res://scripts/route_clearance.gd")
var navigation_only := false

func _init() -> void:
	interior_renderer = TownInteriors.new()

func configure(next_region: String, next_floor: int = 1, is_endless: bool = false) -> void:
	_facade_doors.clear()
	forage_icons.clear()
	super.configure(next_region, next_floor, is_endless)
	if not navigation_only and _has_raster_terrain():
		var expansion := _uses_expansion_terrain()
		if not _install_raster_terrain(expansion, Game.season_index() if expansion else 0):
			push_error("Fatia E2: não foi possível instalar o terreno de %s." % region)
	if region == "mine" and not endless and configuration_error.is_empty() \
			and (floor_index == 1 or _uses_expansion_terrain()):
		if not _install_aurora_terrain():
			push_error("Mina da Aurora: terreno indisponível no piso %d." % floor_index)
	if region in ["farm", "town"]:
		_connect_facade_doors()
	elif region == "marsh":
		RegionalBuildings.apply_marsh_door(portals)
	elif region == "stone" and not RouteLandmarks.install_mine_facades(self):
		push_error("Fatia E2: não foi possível instalar as fachadas das minas.")

func _install_aurora_terrain() -> bool:
	return MineTerrain.install(self)

func _uses_expansion_terrain() -> bool:
	return false

func draw_regional_signs(owner: Node2D) -> void:
	if region == "forest":
		DungeonLandmarks.draw_sign(owner, Vector2(850, 476), "Brejo Manso →")
	elif region == "marsh":
		DungeonLandmarks.draw_sign(owner, Vector2(560, 478), "Patrulha de Rony ↗")

func _install_raster_terrain(expansion: bool, season: int) -> bool:
	return SliceTerrain.install(self, expansion, season)

func _has_raster_terrain() -> bool:
	return region in SliceTerrain.REGIONS or (_uses_expansion_terrain() and region in SliceTerrain.EXPANSION_REGIONS)

func build_interior_plan(id: String, house_level: int) -> Dictionary:
	if id in TOWN_ROOMS:
		var facade := Facades.for_target(id)
		return TownInteriors.plan(id, facade.arrival)
	return super.build_interior_plan(id, house_level)

func build_mine() -> void:
	super.build_mine()
	if not configuration_error.is_empty() or endless or (floor_index > 2 and not _uses_expansion_terrain()):
		return
	var cell := MineTerrain.north_return_cell(data,dungeon_view.roster)
	if cell == Grid.INVALID_CELL:
		push_error("Mina da Aurora: piso %d sem parede norte transitável para a escada de retorno." % floor_index)
		return
	var stair := Grid.center(cell) - Vector2(0,4)
	for marker: Dictionary in interactions:
		if marker.id == "ascend":
			marker.pos = stair
			marker.label = "Escadaria · voltar à superfície"
			marker.north_return = true
			break
	for portal: Dictionary in portals:
		if portal.id == "mine_ascend":
			portal.trigger = Rect2(stair-Vector2(10,6),Vector2(20,15))
			portal.confirm_surface = true
			break

func prop(asset: String, at: Vector2, size: Vector2, solid: bool = false, tint: Color = Color.WHITE) -> void:
	var facade := Facades.for_legacy_prop(region, asset, at)
	if not facade.is_empty():
		if _place_native(facade.id, facade.entry, facade.pivot, solid):
			_facade_doors[facade.id] = facade
			props.back()["tile_reservation"] = facade.reservation
			props.back()["door_sill"] = facade.sill
		return

	var building := Support.placement_for(region, asset)
	if building.is_empty():
		building = RegionalBuildings.for_legacy_prop(region, asset, at)
	if not building.is_empty():
		if _place_native(building.id, building.entry, building.pivot, solid):
			props.back()["tile_reservation"] = building.reservation
		return

	var id := ""
	var pivot := at
	if region == "forest" and asset == "ruins_arch":
		id = "arch"
	elif region in ["forest", "marsh"] and asset == "oak":
		var tree := "ornamental_tree" if size.x < 170.0 else "forest_tree"
		_place_native(tree, Kit.definition(tree), at - Vector2(0, size.y * 0.10), solid)
		return
	elif region == "stone" and asset == "house" and at.x > 1000.0:
		var shed := RouteLandmarks.SHED_ID
		_place_native(shed, RouteLandmarks.entry_for(shed), Vector2(1008, 368), solid)
		return
	elif region == "town" and asset == "well":
		id = "well"
		var well_tiles := Grid.rect(PLAZA_WELL_CELL).merge(Grid.rect(PLAZA_WELL_CELL + Vector2i.RIGHT))
		pivot = well_tiles.get_center()
	if id.is_empty():
		super.prop(asset, at, size, solid, tint)
		return
	_place_native(id, Kit.definition(id), pivot, solid)

func _spawn_wildlife() -> void:
	if region == "stone":
		for sample: Dictionary in QUARRY_SAMPLES:
			_place_quarry_sample(sample)
	super._spawn_wildlife()
	if _has_raster_terrain():
		for resource: Dictionary in resources:
			if resource.kind in ["herb", "flower", "fiber"]:
				forage_icons[resource.pos] = resource.kind

func _place_quarry_sample(sample: Dictionary) -> void:
	var origin: Vector2i = sample.origin
	var size: Vector2i = sample.size
	for y: int in size.y:
		for x: int in size.x:
			if not _resource_tile_available(origin + Vector2i(x, y)):
				push_error("Fatia E2: amostra de pedreira sem reserva disponível: " + sample.id)
				return
	var id := "stone:%d:%s" % [Game.day, sample.id]
	var center := (Vector2(origin) + Vector2(size) * 0.5) * float(Grid.SIZE)
	resources.append({"id": id, "kind": sample.kind, "pos": center,
		"tile_origin": origin, "tile_size": size, "initial_hp": sample.hp, "hp": Game.get_resource_hp(id, sample.hp)})

func _place_native(id: String, entry: Dictionary, pivot: Vector2, solid: bool) -> bool:
	var placement := add_visual_prop(id, entry, pivot, solid)
	if not placement.success:
		push_error("Fatia E2: falha ao colocar %s em %s (%s)." % [id, region, placement.reason_code])
	return placement.success

func _connect_facade_doors() -> void:
	if region == "farm":
		if not _facade_doors.has("farm_house"):
			return
		var facade: Dictionary = _facade_doors.farm_house
		for portal: Dictionary in portals:
			if portal.target == "farm_house":
				portal.trigger = facade.threshold
				break
		for interaction: Dictionary in interactions:
			if interaction.id == "house":
				interaction.pos = facade.sill + Vector2(0, 20)
				break
		return
	for id: String in TOWN_ROOMS:
		if not _facade_doors.has(id):
			continue
		var facade: Dictionary = _facade_doors[id]
		var interior := TownInteriors.plan(id, facade.arrival)
		portals.append({"id": "enter_" + id, "target": id, "trigger": facade.threshold,
			"arrival": interior.spawn, "label": "Entrar em " + NAMES[id]})

## Only the independent worlds used by resident routines opt into the scan.
## Custom floors or movement implementations must opt out here.
func route_clearance(from: Vector2, target: Vector2) -> RouteClearance:
	if not navigation_only or not from.is_finite() or not target.is_finite():
		return null
	if from.distance_squared_to(target) < 48.0 * 48.0:
		return null
	var scan := RouteClearance.new()
	return scan if scan.capture(self, Game, from, target) else null
