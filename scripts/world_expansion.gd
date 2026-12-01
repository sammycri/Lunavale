extends "res://scripts/vertical_slice_world.gd"
const AbyssVisuals := preload("res://scripts/abyss_visuals.gd")
const AbyssLayout := preload("res://scripts/generation/dungeon_generator_v3.gd")
const FieldContent := preload("res://scripts/content.gd")
const ABYSS_SURFACE := Vector2(1408, 324)
const ABYSS_LAST_FLOOR := AbyssLayout.MAX_FLOOR

const Lakeshore := preload("res://scripts/e3_lake_sereno.gd")
const Waymark := preload("res://scripts/world_waymark.gd")
const Woods := preload("res://scripts/e3_whispering_woods.gd")
const Marsh := preload("res://scripts/e3_marsh.gd")
const Quarry := preload("res://scripts/e3_pedra_clara.gd")
const Farmstead := preload("res://scripts/e3_farmstead.gd")
const FarmMeadow := preload("res://scripts/e7_farm_meadow.gd")
const Woodland := preload("res://scripts/woodland.gd")
const WildAnimals := preload("res://scripts/woodland_wildlife.gd")
const FarmSupplies := preload("res://scripts/farm_supplies.gd")
const HomeDecor := preload("res://scripts/e4_home_decor.gd")
const TownSquare := preload("res://scripts/e3_town_square.gd")
const IaraShop := preload("res://scripts/e3_iara_shop.gd")
const SistersHome := preload("res://scripts/e3_lake_sisters_home.gd")
const NiloShop := preload("res://scripts/e3_nilo_shop.gd")
const FloraShop := preload("res://scripts/e3_flora_conservatory.gd")
const OtavioStation := preload("res://scripts/e3_otavio_station.gd")
const RonyShelter := preload("res://scripts/e3_rony_shelter.gd")
const TidalCottage := preload("res://scripts/e3_tidal_cottage.gd")
const EmaHome := preload("res://scripts/e3_ema_home.gd")
const DoraKitchen := preload("res://scripts/e3_dora_kitchen.gd")
const MaraWorkshop := preload("res://scripts/e3_mara_workshop.gd")
const AmeliaArchive := preload("res://scripts/e3_amelia_archive.gd")
const AmeliaHome := preload("res://scripts/e3_amelia_home.gd")
const LiaFieldRoom := preload("res://scripts/e3_lia_field_room.gd")
const BoatWorkshop := preload("res://scripts/e3_lake_boat_workshop.gd")
const Tavern := preload("res://scripts/e3_lake_tavern.gd")
const SoraObservatory := preload("res://scripts/e3_sora_observatory.gd")
const DaviWorkshop := preload("res://scripts/e3_davi_workshop.gd")
const JoanaPost := preload("res://scripts/e3_joana_post.gd")
const RuiDepot := preload("res://scripts/e3_rui_depot.gd")
const BoardingHouse := preload("res://scripts/e3_quarry_boarding_house.gd")
const InesHome := preload("res://scripts/e3_ines_home.gd")
const Apiary := preload("res://scripts/e3_verdelume_apiary.gd")
const School := preload("res://scripts/e3_community_school.gd")
const SolShelter := preload("res://scripts/e3_sol_shelter.gd")
const PostOffice := preload("res://scripts/e3_lunavale_post.gd")
const ClovisWorkshop := preload("res://scripts/e3_clovis_workshop.gd")
const BlueChamber := preload("res://scripts/aurora_blue_chamber.gd")
const AuroraCore := preload("res://scripts/aurora_core.gd")
const AuroraArena := preload("res://scripts/aurora_guardian_arena.gd")
const FishingPool := preload("res://scripts/aurora_fishing_pool.gd")
const Waters := preload("res://scripts/e4_water_shrine.gd")
const Echoes := preload("res://scripts/e4_echo_shrine.gd")
const Leaves := preload("res://scripts/e4_leaves_shrine.gd")
const Lume := preload("res://scripts/e3_lume.gd")
const AuroraHazard := preload("res://scripts/aurora_hazard.gd")
const ShopInteriors := preload("res://scripts/e3_shop_interiors.gd")
const OutdoorNature := preload("res://scripts/e7_outdoor_nature.gd")
const ForestHabitat := preload("res://scripts/forest_habitat.gd")
const SHRINE_ARCH := Vector2(384, 695)
const GARDEN_BEDS := [Vector2(647, 423), Vector2(647, 466), Vector2(1016, 720)]

var _regional_facades: Dictionary = {}
var _shore_layers: Array[Dictionary] = []
var _canopy_shade: Texture2D
var blue_chamber: Dictionary = {}
var blue_chamber_hoist_start := -INF
var core_layout: Dictionary = {}
var _core_preparation_at := Vector2.INF
var woodland_sites: Dictionary = {}
var woodland_falls: Dictionary = {}
var wild_animals := WildAnimals.new()
var guardian_arena: Dictionary = {}
var aurora_pool: Dictionary = {}
var _pool_ripples: Node2D
var aurora_hazard: Dictionary = {}
var _core_texture: Texture2D
var _leaves_textures: Dictionary = {}
var _water_textures: Dictionary = {}
var _echo_slate: Texture2D

func _init() -> void:
	interior_renderer = ShopInteriors.new()

func build_interior_plan(id: String, house_level: int) -> Dictionary:
	if id == Leaves.AREA:
		return Leaves.build_room(Leaves.mask(Game.flags), Game.flag(Leaves.SIGNAL))
	if id == Echoes.AREA:
		return Echoes.build_room(Echoes.recorded(Game.flags), Echoes.chord(Game.flags), Game.flag(Echoes.SIGNAL))
	if id == Waters.AREA:
		return Waters.build_room(Waters.mask(Game.flags), Game.flag(Waters.SIGNAL))
	if id == TidalCottage.AREA:
		var cottage := TidalCottage.furnish(super.build_interior_plan(id, house_level))
		return HomeDecor.furnish(cottage, Game.home_decor.get(id, {}), house_level)
	if id == "farm_house":
		return HomeDecor.furnish(super.build_interior_plan(id, house_level), Game.home_decor.get(id, {}), house_level)
	if ShopInteriors.PROFILES.has(id):
		var profile: GDScript = ShopInteriors.PROFILES[id]
		var plan: Dictionary = profile.build_room(_room_door(profile).arrival)
		if id == DaviWorkshop.AREA:
			plan["sketch_recorded"] = Game.flag(DaviWorkshop.DRAWING_FLAG)
		elif id == School.AREA:
			plan["notes_recorded"] = Game.flag(School.FINISHED)
		elif id == ClovisWorkshop.AREA:
			plan["awakened"] = Game.clovis
		plan["frame_color"] = plan.void_color
		return plan
	return super.build_interior_plan(id, house_level)

func sync_tidal_cottage_door() -> void:
	for index: int in range(portals.size()):
		if portals[index].target != TidalCottage.AREA:
			continue
		if not Game.pet:
			portals.remove_at(index)
		return
	if Game.pet:
		portals.append(house_entrance(TidalCottage.AREA))
		RegionalBuildings.apply_marsh_door(portals)

func configure(next_region: String, next_floor: int = 1, is_endless: bool = false) -> void:
	aurora_pool.clear()
	if is_instance_valid(_pool_ripples):
		remove_child(_pool_ripples)
		_pool_ripples.queue_free()
		_pool_ripples = null
	woodland_sites.clear()
	woodland_falls.clear()
	wild_animals.clear()
	blue_chamber.clear()
	core_layout.clear()
	_core_preparation_at = Vector2.INF
	guardian_arena.clear()
	aurora_hazard.clear()
	blue_chamber_hoist_start = -INF
	super.configure(next_region, next_floor, is_endless)
	for exit: Dictionary in exits:
		if exit.target == "forest":
			exit.label = "Bosque"
	if region == "grove":
		portals.append({"id": "enter_" + Leaves.AREA, "target": Leaves.AREA, "arrival": Leaves.ENTRY,
			"trigger": Leaves.ENTRANCE, "label": Leaves.NAME})
	if region == Waters.EXTERIOR:
		portals.append({"id": "enter_" + Waters.AREA, "target": Waters.AREA, "arrival": Waters.ENTRY,
			"trigger": Waters.ENTRANCE, "label": Waters.NAME})
	if region == Echoes.EXTERIOR:
		portals.append({"id": "enter_" + Echoes.AREA, "target": Echoes.AREA, "arrival": Echoes.ENTRY,
			"trigger": Echoes.ENTRANCE, "label": Echoes.NAME})
	if navigation_only:
		return
	wild_animals.configure(self)
	if region == Echoes.AREA:
		_install_echo_shrine()
	if region == Waters.AREA:
		_install_water_shrine()
	if region == Leaves.AREA:
		_install_leaf_shrine()
	if region == "marsh" and not Game.reward_receipts.has(Lume.TRAIL_RECEIPT):
		interactions.append({"id": Lume.TRAIL_ID, "label": "Examinar o musgo revolvido",
			"pos": Lume.TRAIL_SITE, "kind": "interact", "scene_landmark": true})
	if region == "mine" and not endless and configuration_error.is_empty():
		_place_aurora_hazard()
		if not aurora_pool.is_empty():
			var stone_surface := visual_terrain_renderer
			set_visual_terrain(func(canvas: Node2D) -> void:
				stone_surface.call(canvas)
				FishingPool.draw_basin(canvas, aurora_pool), func(point: Vector2) -> bool:
					return Geometry2D.is_point_in_polygon(point, aurora_pool.outline))
			var ripples := FishingPool.new()
			ripples.configure(aurora_pool)
			_pool_ripples = ripples
			add_child(ripples)
	if is_abyss_expedition() and configuration_error.is_empty():
		if not AbyssVisuals.install(self, data.biome):
			push_error("Abismo das Memórias: terreno indisponível para %s." % data.biome)
	if region == "stone":
		interactions.append({"id": "abyss_logbook", "label": "Expedições do Abismo", "pos": RouteLandmarks.ABYSS_LOGBOOK,
			"kind": "interact", "scene_landmark": true})
	if region == "mine" and not guardian_arena.is_empty() and visual_terrain_renderer.is_valid():
		var mine_surface := visual_terrain_renderer
		set_visual_terrain(func(canvas: Node2D) -> void:
			mine_surface.call(canvas)
			AuroraArena.draw_room(canvas, guardian_arena)
			if not blue_chamber.is_empty():
				BlueChamber.draw_trail(canvas, blue_chamber.trail)
			elif not core_layout.is_empty():
				AuroraCore.draw_approach(canvas, core_layout, Game.core_channels()), visual_terrain_water)
	elif not blue_chamber.is_empty() and visual_terrain_renderer.is_valid():
		var mine_surface := visual_terrain_renderer
		set_visual_terrain(func(canvas: Node2D) -> void:
			mine_surface.call(canvas)
			BlueChamber.draw_trail(canvas, blue_chamber.trail), visual_terrain_water)
	elif not core_layout.is_empty() and visual_terrain_renderer.is_valid():
		var mine_surface := visual_terrain_renderer
		set_visual_terrain(func(canvas: Node2D) -> void:
			mine_surface.call(canvas)
			AuroraCore.draw_approach(canvas, core_layout, Game.core_channels()), visual_terrain_water)

	if region == "lake":
		_shore_layers = Lakeshore.water_layers(water_polygon, bounds)
	elif region == "marsh":
		_shore_layers = Lakeshore.water_layers(water_polygon, bounds, Marsh.WATER_COLORS)
	if region in ["farm", "forest", "grove", "town", "lake", "marsh", "stone"] and visual_terrain_renderer.is_valid():
		var terrain := visual_terrain_renderer
		var nature_layout := OutdoorNature.layout(self)
		_canopy_shade = ForestHabitat.floor_shade(self)
		set_visual_terrain(
			func(canvas: Node2D) -> void:
				terrain.call(canvas)
				if _canopy_shade != null:
					canvas.draw_texture_rect(_canopy_shade, Rect2(Vector2.ZERO, bounds), false)
				OutdoorNature.draw(canvas, nature_layout)
				_draw_regional_details(canvas),
			visual_terrain_water
		)

func _install_leaf_shrine() -> void:
	for name: String in Leaves.ASSETS:
		if _leaves_textures.has(name):
			continue
		var path: String = Leaves.ASSET_ROOT + Leaves.ASSETS[name]
		if ResourceLoader.exists(path):
			_leaves_textures[name] = load(path)
	set_visual_terrain(func(canvas: Node2D) -> void:
		Leaves.draw_floor(canvas, int(interior_data.state), bool(interior_data.restored), _leaves_textures),
		func(_point: Vector2) -> bool: return false)

func _install_echo_shrine() -> void:
	if _echo_slate == null and ResourceLoader.exists(Echoes.FLOOR_TEXTURE):
		_echo_slate = load(Echoes.FLOOR_TEXTURE)
	set_visual_terrain(func(canvas: Node2D) -> void:
		Echoes.draw_room(canvas, interior_data, _echo_slate), func(_point: Vector2) -> bool: return false)

func _install_water_shrine() -> void:
	for name: String in Waters.ASSETS:
		if not _water_textures.has(name):
			_water_textures[name] = load(Waters.ASSET_ROOT + Waters.ASSETS[name])
	set_visual_terrain(func(canvas: Node2D) -> void:
		Waters.draw_floor(canvas, int(interior_data.state), bool(interior_data.restored), _water_textures),
		func(_point: Vector2) -> bool: return false)

func surface_current(at: Vector2) -> Vector2:
	if region == Waters.AREA:
		return Waters.current_at(at, int(interior_data.state))
	return super.surface_current(at)

func build_mine() -> void:
	super.build_mine()
	if floor_index == FishingPool.FLOOR and not endless and configuration_error.is_empty():
		var stairs := Grid.INVALID_CELL
		for interaction: Dictionary in interactions:
			if interaction.id == "ascend":
				stairs = Grid.cell_at(interaction.pos)
				break
		aurora_pool = FishingPool.place(data, dungeon_view.roster, stairs)
		return
	if is_abyss_expedition():
		_connect_abyss_stairs()
		return
	if endless or not AuroraArena.PROFILES.has(floor_index) or not configuration_error.is_empty():
		return
	var return_cell := Grid.INVALID_CELL
	for point: Dictionary in interactions:
		if point.id == "ascend":
			return_cell = Grid.cell_at(point.pos)
			break
	match floor_index:
		BlueChamber.FLOOR:
			_build_blue_chamber(return_cell)
		AuroraCore.FLOOR:
			_build_aurora_core(return_cell)
	guardian_arena = AuroraArena.place(data, dungeon_view.roster, floor_index, return_cell,
		AuroraArena.protected_story(blue_chamber, core_layout))
	if guardian_arena.is_empty():
		push_warning("Mina da Aurora: piso %d usou o encontro original porque não coube uma arena livre." % floor_index)
		return
	data = AuroraArena.project_terrain(data, guardian_arena)
	refresh_resource_navigation()
	if floor_index == AuroraCore.FLOOR and not core_layout.is_empty():
		_add_core_preparation(return_cell)

func _add_core_preparation(return_cell: Vector2i) -> void:
	var landing := Grid.center(return_cell)
	for offset: Vector2 in [Vector2(32, 32), Vector2(-32, 32), Vector2(0, 48),
			Vector2(48, 16), Vector2(-48, 16), Vector2(0, 28)]:
		var point := landing + offset
		if not walkable(point) or not boundary_transition(point).is_empty():
			continue
		if AuroraArena.contains(guardian_arena, point, BODY_HALF) or not has_line_of_sight(landing, point):
			continue
		if interactions.any(func(marker: Dictionary) -> bool: return point.distance_to(marker.pos) < 23.0):
			continue
		for side: float in [1.0, -1.0]:
			var bench := point + Vector2(26.0 * side, -5.0)
			if not walkable(bench) or not boundary_transition(bench).is_empty():
				continue
			if interactions.any(func(marker: Dictionary) -> bool: return bench.distance_to(marker.pos) < 24.0):
				continue
			furnishing(AuroraCore.PREPARATION, bench, Vector2(32, 19))
			if has_line_of_sight(landing, point):
				_core_preparation_at = point
				interactions.append({"id": AuroraCore.PREPARATION, "pos": point, "label": "Bancada da descida · ler recado",
					"kind": "interact", "scene_landmark": true})
				return
			props.pop_back()
			obstacles.pop_back()

func _place_aurora_hazard() -> void:
	var reserved := AuroraArena.protected_story(blue_chamber, core_layout)
	if not aurora_pool.is_empty():
		reserved.append(Rect2i(Grid.cell_at(aurora_pool.bank) - Vector2i.ONE, Vector2i(3, 3)))
	for point: Vector2i in [data.spawn, data.exit]:
		reserved.append(Rect2i(point - Vector2i.ONE, Vector2i(3, 3)))
	var return_cell := Grid.INVALID_CELL
	for interaction: Dictionary in interactions:
		var point := Grid.cell_at(interaction.pos)
		if interaction.id == "ascend":
			return_cell = point
		reserved.append(Rect2i(point - Vector2i.ONE, Vector2i(3, 3)))
	for cell: Vector2i in guardian_arena.get("cells", {}):
		reserved.append(Rect2i(cell, Vector2i.ONE))
	aurora_hazard = AuroraHazard.place(data, dungeon_view.roster, reserved, floor_index, return_cell)

func fishing_habitat() -> String:
	return "aurora_pool" if not aurora_pool.is_empty() else super.fishing_habitat()

func water_at(point: Vector2) -> bool:
	if not aurora_pool.is_empty():
		return point.is_finite() and Geometry2D.is_point_in_polygon(point, aurora_pool.outline)
	return super.water_at(point)

func underground_cast_target(origin: Vector2, heading: Vector2) -> Vector2:
	return FishingPool.cast_target(self, aurora_pool, origin, heading)

func _build_blue_chamber(return_cell: Vector2i) -> void:
	blue_chamber = BlueChamber.place(data, dungeon_view.roster, return_cell)
	if blue_chamber.is_empty():
		push_error("A Câmara Azul não encontrou uma enseada livre.")
		return
	for id: String in [BlueChamber.CRADLE, BlueChamber.CONTROL]:
		var anchor: Vector2 = blue_chamber.dock if id == BlueChamber.CRADLE else blue_chamber.control
		props.append({"asset": "furnishing_" + id, "furnishing": id, "pos": anchor, "sort_y": anchor.y,
			"size": Vector2(58, 71) if id == BlueChamber.CRADLE else Vector2(22, 23),
			"ground": false, "tint": Color.WHITE})
	interactions.append({"id": BlueChamber.INSPECT, "pos": blue_chamber.inspection,
		"label": "Câmara Azul · examinar cápsula", "kind": "interact"})
	interactions.append({"id": BlueChamber.SEND, "pos": blue_chamber.lever,
		"label": "Guincho de serviço", "kind": "interact"})

func _build_aurora_core(return_cell: Vector2i) -> void:
	core_layout = AuroraCore.place(data, dungeon_view.roster, return_cell)
	if core_layout.is_empty():
		push_error("O Núcleo Azul não encontrou espaço para os três condutos.")
		return
	if not navigation_only and _core_texture == null:
		_core_texture = load(AuroraCore.ART_PATH) as Texture2D
	var at: Vector2 = core_layout.root
	props.append({"asset": "furnishing_" + AuroraCore.ROOT, "furnishing": AuroraCore.ROOT,
		"pos": at, "sort_y": at.y, "size": Vector2(core_layout.width, 65), "ground": false, "tint": Color.WHITE})
	for point: Dictionary in interactions:
		if point.id == "core":
			point.pos = core_layout.approach
			point.label = "Raiz-Mãe · escutar"
			point["scene_landmark"] = true
			break
	for index: int in AuroraCore.CHANNEL_IDS.size():
		var key: String = AuroraCore.CHANNEL_IDS[index]
		var station: Vector2 = core_layout.stations[index].pos
		props.append({"asset": "furnishing_" + key, "furnishing": key,
			"pos": station, "sort_y": station.y - 11.0, "size": Vector2(28, 20), "ground": false, "tint": Color.WHITE})
		interactions.append({"id": key, "pos": station,
			"label": "Conduto %s %s" % ["da" if index == 0 else "do", AuroraCore.CHANNEL_NAMES[index]],
			"kind": "interact", "scene_landmark": true})

func dungeon_enemy_spawn(entry: Dictionary) -> Vector2:
	if entry.id == guardian_arena.get("guardian_id", ""):
		return guardian_arena.spawn
	return super.dungeon_enemy_spawn(entry)

func _connect_abyss_stairs() -> void:
	var stairs := Grid.center(data.return_cell) - Vector2(0, 4)
	for point: Dictionary in interactions:
		if point.id == "ascend":
			point.pos = stairs
			point.label = "Escadaria norte · voltar a Pedra Clara"
			point.north_return = true
		elif point.id == "descend" and floor_index == ABYSS_LAST_FLOOR:
			point.id = "abyss_end"
			point.label = "Marco do fundo · ler a inscrição"
	for portal: Dictionary in portals:
		if portal.id != "mine_ascend":
			continue
		portal.trigger = Rect2(stairs - Vector2(10, 6), Vector2(20, 15))
		portal.arrival = ABYSS_SURFACE
		portal.confirm_surface = true
	if floor_index == ABYSS_LAST_FLOOR:
		portals = portals.filter(func(portal: Dictionary) -> bool: return portal.id != "mine_descend")

func abyss_caption() -> String:
	if not is_abyss_expedition():
		return super.abyss_caption()
	return "%s • %d/%d" % [AbyssVisuals.biome_name(data.biome), floor_index, ABYSS_LAST_FLOOR]

func _abyss_safe_area(at: Vector2) -> bool:
	return is_abyss_expedition() and (at.distance_squared_to(Grid.center(data.return_cell)) < 56.0 * 56.0
		or at.distance_squared_to(Grid.center(data.spawn)) < 54.0 * 54.0)

func core_preparation_safe(target: Vector2) -> bool:
	return _core_preparation_at.is_finite() and _core_preparation_at.distance_squared_to(target) <= 58.0 * 58.0 \
		and not AuroraArena.contains(guardian_arena, target, BODY_HALF)

func enemy_can_engage(enemy: Dictionary, target: Vector2) -> bool:
	if enemy.id == guardian_arena.get("guardian_id", ""):
		return AuroraArena.contains(guardian_arena, target, BODY_HALF)
	return not core_preparation_safe(target) and not _abyss_safe_area(target) and super.enemy_can_engage(enemy, target)

func draw_dungeon_windup(canvas: CanvasItem, enemy: Dictionary, radius: float) -> bool:
	if enemy.id != guardian_arena.get("guardian_id", ""):
		return super.draw_dungeon_windup(canvas, enemy, radius)
	AuroraArena.draw_windup(canvas, guardian_arena, enemy.pos, radius)
	return true

func dungeon_enemy_retreat_point(enemy: Dictionary) -> Vector2:
	if enemy.id == guardian_arena.get("guardian_id", ""):
		return guardian_arena.spawn
	return super.dungeon_enemy_retreat_point(enemy)

func move_dungeon_enemy(enemy: Dictionary, movement: Vector2) -> Vector2:
	var stepped := super.move_dungeon_enemy(enemy, movement)
	if _abyss_safe_area(stepped):
		return enemy.pos
	if enemy.id == guardian_arena.get("guardian_id", "") and not AuroraArena.contains(guardian_arena, stepped, BODY_HALF):
		return enemy.pos
	return stepped

func _uses_expansion_terrain() -> bool:
	return true

func _prepare_surfaces() -> void:
	if region == "lake":
		layout.paths[1] = Layouts.route(BoatWorkshop.APPROACH, 43)
		layout.paths[2] = Layouts.route([Vector2(862, 641), Vector2(917, 565),
			Vector2(994, 494), Lakeshore.SHOP_FOOT], 42)
		layout.paths[3] = Layouts.route([Vector2(994, 494), Vector2(1120, 489),
			Vector2(1230, 495), Vector2(1280, 480)], 40, "stone")
		layout.paths.append(Layouts.route(SoraObservatory.APPROACH, 40, "stone"))
		layout.paths.append(Layouts.route(PostOffice.DROP_TRAIL, 34))
		layout.paths.append(Layouts.route(SistersHome.APPROACH, 40))
		layout.paths.append(Layouts.route(Tavern.APPROACH, 38))
	elif region == "marsh":
		layout.paths[2] = Layouts.route(DaviWorkshop.APPROACH, 44, "boardwalk")
		layout.paths.append(Layouts.route(JoanaPost.APPROACH, 42, "boardwalk"))
		layout.paths.append(Layouts.route(EmaHome.APPROACH, 38, "boardwalk"))
	elif region == "grove":
		layout.paths.append(Layouts.route(Apiary.APPROACH, 52))
		layout.paths.append(Layouts.route(Apiary.HIVE_TRAIL, 35))
		layout.paths.append(Layouts.route(InesHome.APPROACH, 37))
	elif region == "forest":
		layout.paths[1] = Layouts.route([Vector2(800, 0), Vector2(800, 195), Vector2(800, 331),
			Vector2(779, 390), Vector2(748, 451), Woods.FORK], 52)
		layout.paths.append(Layouts.route(LiaFieldRoom.APPROACH, 38))
		layout.paths.append(Layouts.route(SolShelter.APPROACH, 44))
	elif region == "stone":
		layout.paths.append(Layouts.route(Quarry.RAIL_ROUTE, 49, "stone"))
		layout.paths.append(Layouts.route(MaraWorkshop.APPROACH, 43, "stone"))
		layout.paths.append(Layouts.route(RuiDepot.APPROACH, 48, "stone"))
		layout.zones.append(Layouts.zone(RuiDepot.YARD, "stone"))
		layout.paths.append(Layouts.route(BoardingHouse.APPROACH, 50, "stone"))
		layout.paths.append(Layouts.route(ClovisWorkshop.APPROACH, 43, "stone"))
	elif region == "farm":
		layout.paths.append(Layouts.route(Farmstead.ORCHARD_PATH, 38))
		layout.zones.append(Layouts.zone(Farmstead.SHIPPING_YARD, "yard"))
	elif region == "town":
		layout.zones.append(Layouts.zone(TownSquare.WELL_COURT, "plaza"))
		layout.paths.append(Layouts.route(DoraKitchen.APPROACH, 44, "stone"))
		layout.paths.append(Layouts.route(AmeliaArchive.APPROACH, 43, "stone"))
		layout.paths.append(Layouts.route(AmeliaHome.APPROACH, 38, "stone"))
		layout.paths.append(Layouts.route(School.APPROACH, 46, "stone"))
		layout.paths.append(Layouts.route(PostOffice.APPROACH, 46, "stone"))
	super._prepare_surfaces()

func can_cultivate(cell: Vector2i) -> bool:
	if region != "farm":
		return false
	if Game.farm_sprinklers.has(FarmSupplies.key(cell)):
		return false
	var area := Grid.rect(cell)
	if area.size == Vector2.ZERO or not Rect2(Vector2(Grid.SIZE, Grid.SIZE), bounds - Vector2(2, 2) * Grid.SIZE).encloses(area):
		return false
	for obstacle: Rect2 in obstacles:
		if obstacle.intersects(area):
			return false
	for prop_data: Dictionary in props:
		if prop_data.get("asset") == "fence":
			for base: Rect2 in contact_geometry("fence", prop_data.pos, prop_data.size):
				if base.intersects(area):
					return false
	for portal: Dictionary in portals:
		if area.intersects(portal.trigger.grow(8.0)):
			return false
	if not SliceTerrain.FARM_PLOTS.has_point(cell):
		var corners := PackedVector2Array([area.position, Vector2(area.end.x, area.position.y),
			area.end, Vector2(area.position.x, area.end.y)])
		for zone: Dictionary in layout.zones:
			if not Geometry2D.intersect_polygons(corners, zone.points).is_empty():
				return false
		if not water_polygon.is_empty() and not Geometry2D.intersect_polygons(corners, water_polygon).is_empty():
			return false
		if distance_to_path(area.get_center()) < area.size.length() * 0.5:
			return false
	for resource: Dictionary in resources:
		if not Game.removed.has(resource.id) and Grid.footprint(resource).has_point(cell):
			return false
	return true

func _install_woodlands() -> void:
	if region not in Woodland.REGIONS:
		return
	for tree: Dictionary in props:
		if tree.get("visual_id", "") != "forest_tree" or tree.get("footprints", []).is_empty():
			continue
		var cell := Grid.cell_at(tree.pos)
		var id := Woodland.id_for(region, cell)
		if woodland_sites.has(id):
			continue
		woodland_sites[id] = tree
		tree.woodland_id = id
		var state: Dictionary = Game.woodland_trees.get(id, {})
		if int(state.get("hp", Woodland.HIT_POINTS)) == 0 or int(state.get("planted", 0)) > 0:
			_release_woodland_base(tree)
	if region != "farm":
		return
	for id: String in Game.woodland_trees:
		var state: Dictionary = Game.woodland_trees[id]
		if not id.begins_with("farm:") or int(state.planted) == 0:
			continue
		var existing: Dictionary = woodland_sites.get(id, {})
		if not existing.is_empty():
			props.erase(existing)
			woodland_sites.erase(id)
		var cell := FarmSupplies.cell_from_key(id.trim_prefix("farm:"))
		if int(state.hp) > 0:
			resources = resources.filter(func(resource: Dictionary) -> bool:
				return not Grid.footprint(resource).has_point(cell))
		_place_planted_woodland(cell, int(state.hp) > 0)

func _place_planted_woodland(cell: Vector2i, solid: bool) -> void:
	var at := Grid.center(cell)
	if not _place_native("forest_tree", Kit.definition("forest_tree"), at, false):
		return
	var tree: Dictionary = props.back()
	var id := Woodland.id_for(region, cell)
	tree.woodland_id = id
	var foot := Woodland.foot_rect(at)
	tree.footprints = [foot] if solid else []
	if solid:
		obstacles.append(foot)
	woodland_sites[id] = tree

func plant_woodland_at(cell: Vector2i) -> Dictionary:
	if not can_plant_woodland(cell):
		return {"success":false, "message":"Escolha solo sem arar e com espaço para a árvore crescer."}
	var id := Woodland.id_for(region, cell)
	var result: Dictionary = Game.plant_woodland(cell)
	if not result.success:
		return result
	if woodland_sites.has(id):
		props.erase(woodland_sites[id])
	_place_planted_woodland(cell, true)
	refresh_resource_navigation()
	return result

func can_plant_woodland(cell: Vector2i) -> bool:
	if not can_cultivate(cell) or Game.plots.has(FarmSupplies.key(cell)):
		return false
	for tree: Dictionary in woodland_sites.values():
		if tree.footprints.is_empty():
			continue
		var neighbor := Grid.cell_at(tree.pos)
		if absi(neighbor.x - cell.x) < 2 and absi(neighbor.y - cell.y) < 2:
			return false
	return true

func woodland_tree_at(cell: Vector2i, origin: Vector2) -> Dictionary:
	var id := Woodland.id_for(region, cell)
	var tree: Dictionary = woodland_sites.get(id, {})
	if tree.is_empty() or tree.footprints.is_empty():
		return {}
	var foot: Rect2 = expanded_body_obstacle(tree.footprints[0])
	var target: Vector2 = tree.pos
	var before := origin
	for step in range(1, maxi(2, ceili(origin.distance_to(target)) + 1)):
		var point := origin.move_toward(target, float(step))
		if foot.has_point(point):
			return tree if has_line_of_sight(origin, before) else {}
		before = point
	return {}

func animate_woodland_hit(tree: Dictionary, receipt: String, toward: Vector2, now: float) -> void:
	var id: String = tree.woodland_id
	var side := -1.0 if toward.x < -0.05 else 1.0 if toward.x > 0.05 else (-1.0 if id.hash() % 2 != 0 else 1.0)
	woodland_falls[id] = {"start":now, "side":side, "receipt":receipt}
	if not receipt.is_empty():
		_release_woodland_base(tree)
		refresh_resource_navigation()
		if region in ["forest", "grove"]:
			_canopy_shade = ForestHabitat.floor_shade(self)
			queue_redraw()

func _release_woodland_base(tree: Dictionary) -> void:
	for shape: Rect2 in tree.footprints:
		obstacles.erase(shape)
	tree.footprints = []

func _spawn_wildlife() -> void:
	if region == "forest":
		_place_exterior_asset(Woods.TREE, Woods.TREE_SOURCE, Woods.TREE_FOOT)
		furnishing(Woods.TRAILPOST_ID, Woods.TRAILPOST, Vector2(8, 76))
		_place_room_facade(LiaFieldRoom, true)
		furnishing(LiaFieldRoom.SIGN_ID, LiaFieldRoom.SIGN_FOOT, Vector2(8, 36))
		_place_room_facade(SolShelter, true)
		furnishing(SolShelter.SIGN_ID, SolShelter.SIGN_FOOT, Vector2(8, 36))
		for id: String in SolShelter.SURVEY_MARKS:
			var mark: Dictionary = SolShelter.SURVEY_MARKS[id]
			interactions.append({"id": id, "pos": mark.pos, "label": mark.label, "kind": "interact"})
	elif region == "lake":
		_place_room_facade(Tavern, true)
		furnishing(Tavern.SIGN_ID, Tavern.SIGN_FOOT, Vector2(8, 36))
		_place_room_facade(SistersHome, true)
		furnishing(SistersHome.SIGN_ID, SistersHome.SIGN_FOOT, Vector2(8, 36))
		_place_room_facade(SoraObservatory, true)
		furnishing(SoraObservatory.SIGN_ID, SoraObservatory.SIGN_FOOT, Vector2(8, 36))
		interactions.append({"id": SoraObservatory.LOOKOUT_MARKER, "pos": SoraObservatory.LOOKOUT,
			"label": "Observar as águas", "kind": "interact"})
		furnishing(BoatWorkshop.SIGN_ID, BoatWorkshop.SIGN_FOOT, Vector2(8, 36))
		_place_exterior_asset(PostOffice.DROP_ID, PostOffice.DROP_SOURCE, PostOffice.DROP_FOOT)
		interactions.append({"id": PostOffice.DROP_MARKER, "pos": PostOffice.DROP_APPROACH,
			"label": "Caixa postal do lago", "kind": "interact"})
		for at: Vector2 in Lakeshore.LANTERNS:
			furnishing(Lakeshore.LANTERN_ID, at, Vector2(8, 48))
		for id: String in Lakeshore.SIGNPOSTS:
			_place_nonblocking_waymark(id, Lakeshore.SIGNPOSTS[id].foot)
	elif region == "marsh":
		_place_room_facade(DaviWorkshop, true)
		furnishing(DaviWorkshop.SIGN_ID, DaviWorkshop.SIGN_FOOT, Vector2(8, 36))
		_place_room_facade(JoanaPost, true)
		furnishing(JoanaPost.SIGN_ID, JoanaPost.SIGN_FOOT, Vector2(8, 36))
		_place_room_facade(EmaHome, true)
		furnishing(EmaHome.SIGN_ID, EmaHome.SIGN_FOOT, Vector2(8, 36))
		decks.append(Marsh.DECK)
		furnishing(Marsh.LANTERN_ID, Marsh.DECK_LANTERN, Vector2(7, 57))
		furnishing(RonyShelter.SIGN_ID, RonyShelter.SIGN_FOOT, Vector2(8, 36))
		for id: String in Marsh.TRAIL_SIGNS:
			furnishing(id, Marsh.TRAIL_SIGNS[id].foot, Vector2(8, 36))
		_place_nonblocking_waymark(Marsh.WEST_POST_ID, Marsh.WEST_POST.foot)
		for id: String in DaviWorkshop.SURVEY_POINTS:
			var point: Dictionary = DaviWorkshop.SURVEY_POINTS[id]
			furnishing(DaviWorkshop.SURVEY_STAKE, point.foot, Vector2(8, 23))
			interactions.append({"id": id, "pos": point.pos, "label": point.label, "kind": "interact"})
	elif region == "grove":
		_place_room_facade(Apiary, true)
		_place_exterior_asset(Apiary.HIVE_ID, Apiary.HIVE_SOURCE, Apiary.HIVE_FOOT)
		furnishing(Apiary.SIGN_ID, Apiary.SIGN_FOOT, Vector2(8, 36))
		_place_room_facade(InesHome, true)
		furnishing(InesHome.SIGN_ID, InesHome.SIGN_FOOT, Vector2(8, 36))
	elif region == "stone":
		_place_exterior_asset(Quarry.HOIST_ID, Quarry.HOIST_SOURCE, Quarry.HOIST_FOOT)
		furnishing(Quarry.LIFT_ID, Quarry.LIFT_FOOT, Vector2(19, 31))
		interactions.append({"id": Quarry.LIFT_ID, "pos": Quarry.LIFT_APPROACH,
			"label": "Elevador da Aurora", "kind": "interact"})
		furnishing(Quarry.TRAILPOST_ID, Quarry.TRAILPOST, Vector2(8, 76))
		furnishing(MaraWorkshop.SIGN_ID, MaraWorkshop.SIGN_FOOT, Vector2(8, 36))
		_place_room_facade(RuiDepot, true)
		furnishing(RuiDepot.SIGN_ID, RuiDepot.SIGN_FOOT, Vector2(8, 36))
		_place_room_facade(BoardingHouse, true)
		furnishing(BoardingHouse.SIGN_ID, BoardingHouse.SIGN_FOOT, Vector2(8, 36))
		_place_room_facade(ClovisWorkshop, true)
		if not portals.is_empty() and portals.back().target == ClovisWorkshop.AREA:
			portals.back()["requires"] = ClovisWorkshop.GATE_FLAG
			portals.back()["locked_reason"] = "Oficina fechada. O posto dos mineiros acompanha a exploração da Aurora."
		furnishing(ClovisWorkshop.SIGN_ID, ClovisWorkshop.SIGN_FOOT, Vector2(8, 36))
		sync_quarry_handrail()
		_place_native("arch", Kit.definition("arch"), Echoes.ARCH, true)
		for at: Vector2 in Quarry.ECHO_STONES:
			furnishing(Quarry.ECHO_STONE_ID, at, Vector2(26, 45))
	elif region == "farm":
		for point: Dictionary in interactions:
			if point.id == "shipping":
				point.pos = Farmstead.SHIPPING_APPROACH
				break
		furnishing(Farmstead.SIGN_ID, Farmstead.SIGN_FOOT, Vector2(8, 76))
		furnishing(Farmstead.ORCHARD_SIGN_ID, Farmstead.ORCHARD_SIGN_FOOT, Vector2(8, 36))
		interactions.append({"id":FarmSupplies.WELL_ID, "kind":"interact",
			"label":"Bancada do poço", "pos":FarmSupplies.WELL_APPROACH})
	elif region == "town":
		_place_room_facade(DoraKitchen, true)
		furnishing(DoraKitchen.SIGN_ID, DoraKitchen.SIGN_FOOT, Vector2(8, 36))
		_place_room_facade(AmeliaArchive, true)
		furnishing(AmeliaArchive.SIGN_ID, AmeliaArchive.SIGN_FOOT, Vector2(8, 36))
		_place_room_facade(AmeliaHome, true)
		furnishing(AmeliaHome.SIGN_ID, AmeliaHome.SIGN_FOOT, Vector2(8, 36))
		_place_room_facade(PostOffice, true)
		furnishing(PostOffice.SIGN_ID, PostOffice.SIGN_FOOT, Vector2(8, 36))
		_place_room_facade(School, true)
		furnishing(School.SIGN_ID, School.SIGN_FOOT, Vector2(8, 36))
		for id: String in School.MARKS:
			var mark: Dictionary = School.MARKS[id]
			interactions.append({"id": id, "pos": mark.pos, "label": mark.label, "kind": "interact"})
		for point: Dictionary in interactions:
			if point.id == "community":
				point.pos = TownSquare.TABLE_APPROACH
				break
		for id: String in TownSquare.SIGNPOSTS:
			furnishing(id, TownSquare.SIGNPOSTS[id].foot, Vector2(8, 36))
		var seed_mark: Dictionary = TownSquare.SERVICE_SIGNS[TownSquare.SEED_PLAQUE]
		var seeds: Vector2 = seed_mark.foot
		props.append({"asset": "furnishing_" + TownSquare.SEED_PLAQUE, "furnishing": TownSquare.SEED_PLAQUE,
			"pos": seeds, "size": Vector2(36, 22),
			"tint": Color.WHITE, "sort_y": NiloShop.SILL.y + 1, "ground": false})
		_add_community_garden()
		# The bucket rests against the well's existing solid stone base.
		var bucket := TownSquare.WELL_BUCKET_FOOT
		props.append({"asset": "furnishing_" + TownSquare.WELL_BUCKET, "furnishing": TownSquare.WELL_BUCKET,
			"pos": bucket, "size": Vector2(16, 24), "tint": Color.WHITE, "sort_y": bucket.y, "ground": false})
		interactions.append({"id": TownSquare.WELL_BUCKET, "pos": TownSquare.WELL_REPAIR_APPROACH,
			"label": "Balde da praça", "kind": "interact"})
	super._spawn_wildlife()
	if region == "farm" and (not Game.plots.is_empty() or not Game.farm_sprinklers.is_empty()):
		resources = resources.filter(func(resource: Dictionary) -> bool:
			var cell := Grid.cell_at(resource.pos)
			var id := FarmSupplies.key(cell)
			return not (Game.plots.has(id) or Game.farm_sprinklers.has(id)))
	ForestHabitat.install(self)
	_install_woodlands()
	assign_insect_species()

func assign_insect_species() -> void:
	var butterflies: Array[Dictionary] = []
	var fireflies: Array[Dictionary] = []
	for species: Dictionary in FieldContent.SPECIES:
		if species.category == "fish" or species.region not in [region, "any"]:
			continue
		var pool := fireflies if species.category == "firefly" else butterflies
		for weight in range(maxi(1, 4 - int(species.rarity))):
			pool.append(species)
	for bug: Dictionary in bugs:
		var pool := fireflies if bug.kind == "firefly" and not fireflies.is_empty() else butterflies
		if not pool.is_empty():
			bug["species"] = pool[posmod(str(bug.id).hash(), pool.size())]

func _add_community_garden() -> void:
	for cell: Vector2i in TownSquare.GARDEN_BED_CELLS:
		var bed := Rect2(Vector2(cell) * TILE, Vector2(TownSquare.GARDEN_BED_SIZE) * TILE)
		var feet := Vector2(bed.get_center().x, bed.end.y)
		props.append({"asset": "furnishing_" + TownSquare.GARDEN_BED, "furnishing": TownSquare.GARDEN_BED,
			"pos": feet, "size": bed.size, "tint": Color.WHITE, "sort_y": feet.y, "ground": false, "footprints": [bed]})
		obstacles.append(bed)
	interactions.append({"id": TownSquare.GARDEN_MARKER, "pos": TownSquare.GARDEN_APPROACH,
		"label": "Horta comunitária", "kind": "interact"})

const LAKE_SERVICE_SIGNS := {
	BoatWorkshop.SIGN_ID: {"foot": BoatWorkshop.SIGN_FOOT, "label": "Oficina de barcos e redes",
		"width": 145, "icon": "anchor"},
	Tavern.SIGN_ID: {"foot": Tavern.SIGN_FOOT, "label": "Taverna do Lago", "width": 104, "icon": "bowl"},
	SistersHome.SIGN_ID: {"foot": SistersHome.SIGN_FOOT, "label": "Casa de Iara e Nara", "width": 119, "icon": "home"},
	SoraObservatory.SIGN_ID: {"foot": SoraObservatory.SIGN_FOOT, "label": "Observatório de Sora", "width": 126, "icon": "star"},
}

func _place_nonblocking_waymark(id: String, feet: Vector2) -> void:
	props.append({"asset": "furnishing_" + id, "furnishing": id, "pos": feet,
		"size": Vector2(36, 35), "tint": Color.WHITE, "sort_y": feet.y, "ground": false})

func _regional_waymark(kind: String) -> Dictionary:
	if region == "town":
		return TownSquare.waymark(kind)
	if region == "lake":
		return Lakeshore.SIGNPOSTS.get(kind, LAKE_SERVICE_SIGNS.get(kind, {}))
	if region == "marsh":
		return Marsh.WEST_POST if kind == Marsh.WEST_POST_ID else Marsh.TRAIL_SIGNS.get(kind, {})
	return {}

func has_local_exit_waymarks() -> bool:
	return region in ["town", "lake", "marsh"]

func waymark_text_opacity(canvas: CanvasItem, kind: String) -> float:
	return _caption_opacity(canvas, _regional_waymark(kind))

func _caption_opacity(canvas: CanvasItem, mark: Dictionary) -> float:
	if mark.is_empty() or not canvas.has_method("world_label_visible"):
		return 0.0
	var opacity := Waymark.waymark_opacity(canvas.hero, mark)
	if opacity > 0.0 and canvas.world_label_visible(Waymark.caption_bounds(mark.foot, mark, canvas.hero)):
		return opacity
	return 0.0

func draw_furnishing(canvas: CanvasItem, kind: String, at: Vector2) -> void:
	var mark := _regional_waymark(kind)
	if not mark.is_empty():
		Waymark.draw_waymark(canvas, at, mark, _caption_opacity(canvas, mark), canvas.hero, region in ["lake", "marsh"])
		return
	if kind == AuroraCore.PREPARATION:
		canvas.draw_rect(Rect2(at + Vector2(-16, -12), Vector2(32, 10)), Color("674f3a"))
		canvas.draw_rect(Rect2(at + Vector2(-16, -17), Vector2(32, 7)), Color("a07a52"))
		canvas.draw_rect(Rect2(at + Vector2(-11, -5), Vector2(4, 5)), Color("604532"))
		canvas.draw_rect(Rect2(at + Vector2(8, -5), Vector2(4, 5)), Color("604532"))
		canvas.draw_rect(Rect2(at + Vector2(-7, -20), Vector2(14, 8)), Color("e1cda3"))
		canvas.draw_line(at + Vector2(-3, -16), at + Vector2(5, -16), Color("86735d"))
		canvas.draw_rect(Rect2(at + Vector2(9, -22), Vector2(5, 9)), Color("503f37"))
		canvas.draw_rect(Rect2(at + Vector2(10, -21), Vector2(3, 6)), Color("ffe4a1"))
		return
	if kind == Woods.TRAILPOST_ID:
		Woods.draw_trailpost(canvas, at)
	elif kind == LiaFieldRoom.SIGN_ID:
		Woods.draw_trailpost(canvas, at, ["↑ Sala de Lia"], Color("696d50"), 108.0)
	elif kind == Lakeshore.LANTERN_ID:
		Lakeshore.draw_lantern(canvas, at, Game.minutes >= 1080.0 or Game.minutes < 360.0)
	elif kind == DaviWorkshop.SIGN_ID:
		Woods.draw_trailpost(canvas, at, ["Oficina de Davi ↗"], Color("706c4a"), 125.0)
	elif kind == DaviWorkshop.SURVEY_STAKE:
		DaviWorkshop.draw_survey_stake(canvas, at, Game.reward_receipts.has(DaviWorkshop.SURVEY_RECEIPT))
	elif kind == EmaHome.SIGN_ID:
		Woods.draw_trailpost(canvas, at, ["↖ Casa de Ema"], Color("628375"), 118.0)
	elif kind == JoanaPost.SIGN_ID:
		Woods.draw_trailpost(canvas, at, ["Posto de Joana ↗"], Color("6c826f"), 122.0)
	elif kind == Marsh.LANTERN_ID:
		Marsh.draw_lantern(canvas, at, Game.minutes >= 1080.0 or Game.minutes < 360.0)
	elif kind == RonyShelter.SIGN_ID:
		Woods.draw_trailpost(canvas, at, ["Abrigo de Rony ↗"], Color("6e694c"), 128.0)
	elif kind == ClovisWorkshop.SIGN_ID:
		Woods.draw_trailpost(canvas, at, ["Oficina de reparos ↗"], Color("6f676a"), 147.0)
	elif kind == RuiDepot.SIGN_ID:
		Woods.draw_trailpost(canvas, at, ["Depósito de Rui ↗"], Color("777263"), 127.0)
	elif kind == BoardingHouse.SIGN_ID:
		Woods.draw_trailpost(canvas, at, ["← Pensão"], Color("806954"), 88.0)
	elif kind == SolShelter.SIGN_ID:
		Woods.draw_trailpost(canvas, at, ["↖ Abrigo de Sol"], Color("647567"), 117.0)
	elif kind == Apiary.SIGN_ID:
		Woods.draw_trailpost(canvas, at, ["Apiário ↗"], Color("817451"), 90.0)
	elif kind == InesHome.SIGN_ID:
		Woods.draw_trailpost(canvas, at, ["↖ Casa de Inês"], Color("6e7055"), 105.0)
	elif kind == Quarry.TRAILPOST_ID:
		Woods.draw_trailpost(canvas, at, Quarry.TRAIL_SIGNS, Color("78694c"), 154.0)
	elif kind == Quarry.LIFT_ID:
		var deepest := int(Game.flags.get("deepest", 0)) if Game.flag("talk_rony") else 0
		Quarry.draw_lift_control(canvas, at, deepest)
	elif kind == BlueChamber.CRADLE:
		var stage := BlueChamber.phase(Game.flags)
		var hoist := 0.0
		if stage == BlueChamber.Phase.SENT:
			hoist = clampf((float(canvas.elapsed) - blue_chamber_hoist_start) / BlueChamber.HOIST_SECONDS, 0.0, 1.0)
		BlueChamber.draw_cradle(canvas, at, Game.flag("boss8"), stage, hoist)
	elif kind == BlueChamber.CONTROL:
		BlueChamber.draw_control(canvas, at, Game.flag("boss8"), BlueChamber.phase(Game.flags))
	elif kind == AuroraCore.ROOT:
		if _core_texture != null:
			AuroraCore.draw_root(canvas, _core_texture, at, core_layout.width, Game.flag("restored"),
				Game.flag("boss12"), float(canvas.elapsed))
	elif kind in AuroraCore.CHANNEL_IDS:
		var index := AuroraCore.CHANNEL_IDS.find(kind)
		AuroraCore.draw_socket(canvas, at, index, bool(Game.core_channels() & (1 << index)), Game.core_can_connect())
	elif kind == Quarry.LEDGE_ID:
		Quarry.draw_ledge(canvas, at)
	elif kind == MaraWorkshop.SIGN_ID:
		Woods.draw_trailpost(canvas, at, ["Ateliê de Mara ↑"], Color("6f625e"), 119.0)
	elif kind == OtavioStation.RAIL_ID:
		OtavioStation.draw_handrail(canvas, at)
	elif kind == Quarry.ECHO_STONE_ID:
		Quarry.draw_echo_stone(canvas, at)
	elif kind == Farmstead.SIGN_ID:
		Woods.draw_trailpost(canvas, at, Farmstead.SIGN_LABELS, Color("816648"), 145.0)
	elif kind == Farmstead.ORCHARD_SIGN_ID:
		Woods.draw_trailpost(canvas, at, Farmstead.ORCHARD_SIGN_LABELS, Color("816648"), 98.0)
	elif kind == TownSquare.GARDEN_BED:
		var size := Vector2(TownSquare.GARDEN_BED_SIZE) * TILE
		var planted_day := int(Game.flags.get(TownSquare.GARDEN_PLANTED_DAY, 0))
		var stage := TownSquare.garden_stage(Game.day, planted_day, Game.completed_sides.has(TownSquare.GARDEN_REQUEST))
		TownSquare.draw_garden_bed(canvas, Rect2(at - Vector2(size.x * 0.5, size.y), size), stage)
	elif kind == TownSquare.WELL_BUCKET:
		TownSquare.draw_well_bucket(canvas, at, Game.reward_receipts.has(TownSquare.WELL_REPAIR_RECEIPT))
	else:
		super.draw_furnishing(canvas, kind, at)

func _draw_water() -> void:
	if region == "lake":
		Lakeshore.draw_water(self, _shore_layers)
		Lakeshore.draw_lake_bank(self, water_polygon, Game.season_index())
	elif region == "marsh":
		Marsh.draw_water(self, _shore_layers)
	else:
		super._draw_water()

func _draw_regional_details(canvas: Node2D) -> void:
	match region:
		"farm":
			Farmstead.draw_soil_details(canvas, Game.season_index())
		"forest":
			Woods.draw_ferns(canvas, Game.season_index())
			SolShelter.draw_stakes(canvas)
		"grove":
			for bed: Vector2 in GARDEN_BEDS:
				canvas._draw_garden(bed, Vector2(72, 27), 0)
			if Game.flag(Leaves.SIGNAL):
				Leaves.draw_restored_entrance(canvas)
		"town":
			TownSquare.draw_paving(canvas)
			Waymark.draw_direction_inlays(canvas, TownSquare.SIGNPOSTS)
			School.draw_marks(canvas)
		"lake":
			Lakeshore.draw(canvas)
			if Game.flag(Waters.SIGNAL):
				Waters.draw_restored_shore(canvas)
			if Game.completed_sides.get(BoatWorkshop.REQUEST_ID, false):
				BoatWorkshop.draw_mooring(canvas)
		"marsh":
			Marsh.draw_pier(canvas)
			Marsh.draw_inlays(canvas)
		"stone":
			Quarry.draw_ground(canvas)
			if Game.flag(Echoes.SIGNAL):
				for at: Vector2 in Quarry.ECHO_STONES:
					canvas.draw_circle(at + Vector2(0, 5), 5.0, Color("99768f"))
			OtavioStation.draw_yard(canvas)

func draw_regional_signs(canvas: Node2D) -> void:
	match region:
		"grove":
			Waymark.draw_route_post(canvas, Vector2(1328, 591), ["Bosque →"], 89.0, Color("647357"))
			Waymark.draw_route_post(canvas, Vector2(800, 603), ["← Santuário das Folhas"], 131.0, Color("647357"))
			Waymark.draw_route_post(canvas, Vector2(590, 590), ["Viveiro de Verdelume"], 132.0, Color("70604b"))
		"stone":
			Waymark.draw_route_post(canvas, Vector2(307, 805), ["Santuário dos Ecos ↗"], 138.0, Color("686656"))
			Waymark.draw_route_post(canvas, Vector2(556, 496), ["↖ Posto dos mineiros"], 134.0, Color("686656"))

func furnishing(kind: String, at: Vector2, size: Vector2) -> void:
	if region == "farm" and kind == "crate" and at == Farmstead.LEGACY_CRATE:
		_place_exterior_asset(Farmstead.SHIPPING_ID, Farmstead.SHIPPING_SOURCE, Farmstead.SHIPPING_FOOT)
		return
	if region == "town" and kind == "table" and at == TownSquare.LEGACY_TABLE:
		_place_exterior_asset(TownSquare.TABLE_ID, TownSquare.TABLE_SOURCE, TownSquare.TABLE_FOOT)
		return
	super.furnishing(kind, at, size)

func prop(asset: String, at: Vector2, size: Vector2, solid: bool = false, tint: Color = Color.WHITE) -> void:
	if region == "farm" and asset == "fence" and FarmMeadow.place_fence(self, at):
		return
	if region == "farm" and asset == "hen":
		return
	if region == "town" and asset == "home_2":
		_place_room_facade(NiloShop, solid)
		return
	if region == "stone" and asset == "house" and at == Vector2(501, 389):
		_place_room_facade(OtavioStation, solid)
		return
	if region == "stone" and asset == "house" and at == Vector2(1050, 387):
		_place_room_facade(MaraWorkshop, solid)
		return
	if region in ["town", "stone"] and asset == "oak":
		var tree := "ornamental_tree" if region == "town" and at.y < 550.0 else "forest_tree"
		_place_native(tree, Kit.definition(tree), at - Vector2(0, size.y * 0.10), solid)
		return
	if region == "farm" and asset == "apple_tree":
		var foot := at - Vector2(0, size.y * 0.10)
		if at in Farmstead.ORCHARD_SITES:
			_place_exterior_asset(Farmstead.APPLE_ID, Farmstead.APPLE_SOURCE, foot)
			var tree := Farmstead.ORCHARD_SITES.find(at)
			interactions.append({"id":"orchard_tree_%d" % tree, "kind":"orchard", "tree":tree,
				"label":"Macieira", "pos":foot + Vector2(0, 22)})
		else:
			_place_native("forest_tree", Kit.definition("forest_tree"), foot, solid)
			var tree := Farmstead.WOODLAND_SITES.find(at)
			if tree >= 0:
				interactions.append({"id":"woodland_tree_%d" % tree, "kind":"woodland", "tree":tree,
					"label":"Árvore da fazenda", "pos":foot + Vector2(0, 22)})
		return
	if region == "lake" and _place_lake_prop(asset, at, size, solid):
		return
	if region == "marsh" and asset == "home_0":
		_place_room_facade(RonyShelter, solid)
		return
	if region == "marsh" and asset == "lamp":
		furnishing(Marsh.LANTERN_ID, at, Vector2(7, 57))
		return
	if region == "stone" and asset == "rock":
		furnishing(Quarry.LEDGE_ID, at - Vector2(0, 12), Vector2(69, 23))
		return
	if region != "grove":
		super.prop(asset, at, size, solid, tint)
		return
	match asset:
		"oak", "treehouse":
			var tree := "ornamental_tree" if asset == "treehouse" or size.x < 170.0 else "forest_tree"
			var pivot := at if asset == "treehouse" else at - Vector2(0, size.y * 0.10)
			_place_native(tree, Kit.definition(tree), pivot, solid)
		"greenhouse":
			_place_room_facade(FloraShop, solid)
		"spring":
			_place_native("arch", Kit.definition("arch"), SHRINE_ARCH, true)
		_:
			super.prop(asset, at, size, solid, tint)

func _place_lake_prop(asset: String, at: Vector2, size: Vector2, solid: bool) -> bool:
	match asset:
		"oak":
			var tree := "ornamental_tree" if size.x < 170.0 else "forest_tree"
			_place_native(tree, Kit.definition(tree), at - Vector2(0, size.y * 0.10), solid)
		"home_1":
			_place_room_facade(BoatWorkshop, solid)
			furnishing("crate", Vector2(607, 408), Vector2(34, 25))
		"house":
			_place_room_facade(IaraShop, solid)
		"bridge":
			decks.append(Lakeshore.DECK)
		"ruins_arch":
			_place_native("arch", Kit.definition("arch"), Vector2(1280, 452), solid)
		_:
			return false
	return true

func _place_exterior_asset(id: String, path: String, foot: Vector2) -> void:
	_place_native(id, _exterior_source(id, path), foot, true)

func sync_quarry_handrail() -> bool:
	if region != "stone" or not Game.completed_sides.get(OtavioStation.REQUEST_ID, false):
		return false
	for prop: Dictionary in props:
		if prop.get("furnishing") == OtavioStation.RAIL_ID:
			return false
	furnishing(OtavioStation.RAIL_ID, OtavioStation.RAIL_FOOT, Vector2(97, 26))
	navigation_revision += 1
	queue_redraw()
	return true

func _place_room_facade(profile: GDScript, solid: bool) -> void:
	var door := _room_door(profile)
	if not _place_native(profile.FACADE_ID, door.entry, door.pivot, solid):
		return
	props.back()["tile_reservation"] = door.reservation
	props.back()["door_sill"] = door.sill
	var area: String = profile.AREA
	portals.append({"id": "enter_" + area, "target": area, "trigger": door.threshold,
		"arrival": profile.ENTRY, "label": NAMES[area]})

func _room_door(profile: GDScript) -> Dictionary:
	var source := _exterior_source(profile.FACADE_ID, profile.FACADE_SOURCE)
	return Facades.with_door(profile.AREA, profile.EXTERIOR, source, profile.SILL)

func _exterior_source(id: String, path: String) -> Dictionary:
	if not _regional_facades.has(id):
		var source: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if source is Dictionary:
			_regional_facades[id] = source
	return _regional_facades.get(id, {}).duplicate(true)
