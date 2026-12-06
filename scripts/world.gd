class_name ValeWorld
extends Node2D
const Generator = preload("res://scripts/dungeon_generator.gd")
const Layouts = preload("res://scripts/outdoor_layouts.gd")
const Materials = preload("res://scripts/outdoor_materials.gd")
const Interiors = preload("res://scripts/interior_catalog.gd")
const InteriorRenderer = preload("res://scripts/interior_renderer.gd")
const VisualGeometry = preload("res://scripts/visual_prop_geometry.gd")
const VisualSpace = preload("res://scripts/visual_space.gd")
const ResourceGeometry = preload("res://scripts/resource_geometry.gd")
const Grid = preload("res://scripts/world_grid.gd")
var materials := Materials.new()
var interior_renderer := InteriorRenderer.new()
var interior_data: Dictionary = {}
var portals: Array = []
const TILE := Grid.SIZE
const BODY_HALF := Vector2(9, 5)
const MOVEMENT_STEP := 4.0
const EXIT_HALF_WIDTH := 52.0
const NAMES := {"farm":"Fazenda do Recomeço", "town":"Lunavale", "forest":"Bosque dos Sussurros", "lake":"Lago Sereno", "marsh":"Brejo Manso", "stone":"Pedra Clara", "grove":"Verdelume", "leaves_shrine":"Santuário das Folhas", "water_shrine":"Santuário das Águas", "echo_shrine":"Santuário dos Ecos", "mine":"Mina da Aurora", "farm_house":"Casa do Recomeço", "marsh_house":"Casa das Marés", "ema_home":"Casa de Ema", "celia_house":"Casa de Célia", "bento_workshop":"Ferraria de Bento", "iara_shop":"Banca de Iara", "lake_sisters_home":"Casa de Iara e Nara", "nilo_shop":"Loja de sementes de Nilo", "flora_conservatory":"Viveiro de Verdelume", "otavio_station":"Posto dos Mineiros", "rony_shelter":"Abrigo de Rony", "dora_kitchen":"Cozinha de Dora", "mara_workshop":"Ateliê de Mara", "amelia_archive":"Arquivo de Amélia", "amelia_home":"Casa de Amélia", "lia_field_room":"Sala de Lia", "lake_boat_workshop":"Oficina de barcos e redes", "lake_tavern":"Taverna do Lago", "sora_observatory":"Observatório de Sora", "davi_workshop":"Oficina de Davi", "joana_post":"Posto comunitário de Joana", "rui_depot":"Depósito de Rui", "quarry_boarding_house":"Pensão dos Trabalhadores", "verdelume_apiary":"Apiário de Verdelume", "ines_home":"Casa de Inês", "community_school":"Escola Comunitária", "sol_shelter":"Abrigo cartográfico de Sol", "lunavale_post":"Correio de Lunavale", "clovis_workshop":"Oficina de Reparos"}
var art: ArtLibrary
var region: String = "farm"
var floor_index: int = 1
var endless: bool = false
var data: Dictionary = {}
var props: Array = []
var obstacles: Array[Rect2] = []
var decks: Array[Rect2] = []
var interactions: Array = []
var resources: Array = []
var bugs: Array = []
var exits: Array = []
var bounds := Vector2(1600,1088)
var rng := RandomNumberGenerator.new()
var navigation := AStarGrid2D.new()
var layout: Dictionary = {}
var water_polygon := PackedVector2Array()
var ground_details: Array = []
var surface_meshes: Array = []
var configuration_error: Dictionary = {}
var dungeon_view: Dictionary = {}
var visual_terrain_renderer: Callable
var visual_terrain_water: Callable
var navigation_revision := 0

func configure(next_region: String, next_floor: int = 1, is_endless: bool = false) -> void:
	region = next_region
	configuration_error.clear()
	dungeon_view.clear()
	navigation_revision+=1
	visual_terrain_renderer=Callable()
	visual_terrain_water=Callable()
	floor_index = next_floor
	endless = is_endless
	props.clear()
	obstacles.clear()
	decks.clear()
	interactions.clear()
	resources.clear()
	bugs.clear()
	exits.clear()
	portals.clear()
	interior_data.clear()
	ground_details.clear()
	surface_meshes.clear()
	water_polygon = PackedVector2Array()
	layout.clear()
	rng.seed = Game.world_seed + region.hash()
	interior_data = build_interior_plan(region, Game.house_level)
	if not interior_data.is_empty():
		bounds = interior_data.bounds
		props.assign(interior_data.props)
		obstacles.assign(interior_data.obstacles)
		interactions.assign(interior_data.markers)
		portals.assign(interior_data.portals)
	elif region == "mine":
		build_mine()
	else:
		build_outdoors()
		for interior: String in ["farm_house","marsh_house"]:
			if interior=="marsh_house" and not Game.pet: continue
			var entrance := house_entrance(interior)
			if not entrance.is_empty(): portals.append(entrance)
	queue_redraw()

func house_entrance(interior: String) -> Dictionary:
	var destination := Interiors.build(interior, Game.house_level)
	if str(destination.exterior.region) != region:
		return {}
	return {"id":"enter_" + interior, "target":interior, "trigger":destination.exterior.trigger,
		"arrival":destination.spawn, "label":"Entrar em " + NAMES[interior]}

func build_interior_plan(id: String, house_level: int) -> Dictionary:
	return Interiors.build(id, house_level)

func marker(id: String, label: String, cell: Vector2, kind: String = "interact") -> void:
	interactions.append({"id":id,"label":label,"pos":cell * TILE,"kind":kind})

func prop(asset: String, at: Vector2, size: Vector2, solid: bool = false, tint: Color = Color.WHITE) -> void:
	# The texture's bottom includes transparent margins/shadows. Sorting and contact
	# both use the object's feet, never the top of a roof or the full tree canopy.
	var footprint := contact_geometry(asset, at, size)
	var ground_y := at.y - size.y * 0.10
	var ground := asset == "bridge"
	if ground:
		# Bridge texture has transparent margins; only its actual plank deck can
		# support feet over water. Draw flooring before every standing actor.
		ground_y = -100000.0
		decks.append(Rect2(at + Vector2(-size.x*0.465,-size.y*0.68),Vector2(size.x*0.93,size.y*0.38)))
	props.append({"asset":asset,"pos":at,"size":size,"tint":tint,"sort_y":ground_y,"ground":ground,"footprints":footprint if solid else []})
	if solid: obstacles.append_array(footprint)

# File existence checks hit the filesystem hundreds of times while configuring
# the same immutable imported art in the visible map and NPC navigation maps.
static var _verified_prop_files:Dictionary

func visual_path_available(path: String) -> bool:
	if _verified_prop_files.has(path):return true
	if not path.begins_with("res://assets/art/") or not path.ends_with(".png") or not ResourceLoader.exists(path):
		return false
	if _verified_prop_files.size()<1024:_verified_prop_files[path]=true
	return true

func add_visual_prop(id: String, entry: Dictionary, at: Vector2, solid: bool = true) -> Dictionary:
	var validation := VisualGeometry.validate(entry)
	if not validation.valid or not at.is_finite(): return {"success":false,"reason_code":"invalid_geometry","errors":validation.errors}
	var path := str(entry.get("path",""))
	if not visual_path_available(path):
		return {"success":false,"reason_code":"missing_texture","errors":[path]}
	var depth: Variant=VisualGeometry.sort_y(entry,at,VisualSpace.WORLD_SCALE)
	var bases := VisualGeometry.footprints(entry,at,VisualSpace.WORLD_SCALE)
	if depth==null or bases.is_empty(): return {"success":false,"reason_code":"invalid_transform","errors":[]}
	props.append({"visual_id":id,"native_visual":entry.duplicate(true),"pos":at,"sort_y":float(depth),"footprints":bases if solid else [],"occlusion_alpha":1.0})
	if solid: obstacles.append_array(bases)
	return {"success":true,"reason_code":"placed","errors":[]}

func set_visual_terrain(renderer: Callable, water_query: Callable) -> bool:
	if not renderer.is_valid() or not water_query.is_valid(): return false
	visual_terrain_renderer=renderer
	visual_terrain_water=water_query
	queue_redraw()
	return true

func contact_geometry(asset: String, at: Vector2, size: Vector2) -> Array[Rect2]:
	var shapes: Array[Rect2] = []
	if asset in ["oak", "apple_tree", "treehouse"]:
		# Even a treehouse rests on its trunk; leaves and raised platforms overhang.
		shapes.append(Rect2(at + Vector2(-size.x * 0.12, -size.y * 0.23), Vector2(size.x * 0.24, size.y * 0.13)))
	elif asset == "ruins_arch":
		# Independent piers leave a continuous, open north/south doorway.
		for x in [-0.29, 0.13]:
			shapes.append(Rect2(at + Vector2(size.x * x, -size.y * 0.24), Vector2(size.x * 0.16, size.y * 0.14)))
	elif asset == "house" or asset.begins_with("home_") or asset in ["greenhouse","coop"]:
		shapes.append(Rect2(at + Vector2(-size.x * 0.36, -size.y * 0.37), Vector2(size.x * 0.72, size.y * 0.27)))
	elif asset == "well":
		shapes.append(Rect2(at + Vector2(-size.x * 0.30, -size.y * 0.34), Vector2(size.x * 0.60, size.y * 0.24)))
	else:
		shapes.append(Rect2(at + Vector2(-size.x * 0.30, -size.y * 0.25), Vector2(size.x * 0.60, size.y * 0.15)))
	return shapes

func furnishing(kind: String, at: Vector2, size: Vector2) -> void:
	var shape := Rect2(at+Vector2(-size.x*0.46,-11),Vector2(size.x*0.92,11))
	props.append({"asset":"furnishing_"+kind,"furnishing":kind,"pos":at,"size":size,"tint":Color.WHITE,"sort_y":at.y,"ground":false,"footprints":[shape]})
	obstacles.append(shape)

func route(label: String, target: String, cell: Vector2, arrival: Vector2) -> void:
	var edge := "west" if cell.x <= 2 else "east" if cell.x >= 48 else "north" if cell.y <= 2 else "south"
	var position := cell * TILE
	var contact := position
	var outward := Vector2.ZERO
	match edge:
		"west":
			contact.x = 24.0
			outward = Vector2.LEFT
		"east":
			contact.x = bounds.x - 24.0
			outward = Vector2.RIGHT
		"north":
			contact.y = 32.0
			outward = Vector2.UP
		"south":
			contact.y = bounds.y - 24.0
			outward = Vector2.DOWN
	exits.append({"label":label,"target":target,"pos":position,"arrival":arrival*TILE,
		"edge":edge,"contact":contact,"outward":outward})

func boundary_transition(p: Vector2) -> Dictionary:
	# Called after actor movement. Entering an edge corridor alone changes map;
	# arrival points stay well outside every trigger so transitions cannot bounce.
	for portal: Dictionary in portals:
		if (portal.trigger as Rect2).has_point(p): return portal
	if region == "mine": return {}
	for exit_route: Dictionary in exits:
		var offset: Vector2 = p - exit_route.contact
		var outward: Vector2 = exit_route.outward
		if absf(offset.cross(outward)) <= EXIT_HALF_WIDTH and offset.dot(outward) >= 0.0:
			return exit_route
	return {}

func build_outdoors() -> void:
	bounds = Vector2(1600,1088)
	layout = Layouts.for_region(region)
	water_polygon = layout.water
	_prepare_surfaces()
	# Trees form an orchard, groves and planted civic gardens instead of a picket
	# of identical silhouettes around every map. Scale respects their source ratio.
	for index in range(layout.trees.size()):
		var at: Vector2 = layout.trees[index]
		var extent := 168.0 + float(index % 3) * 10.0
		prop("apple_tree" if region == "farm" else "oak", at, Vector2(extent,extent if region == "farm" else extent*0.91), true, Color("d7dfc5") if region == "stone" else Color.WHITE)
	for at: Vector2 in layout.shrubs:
		prop("shrub",at,Vector2(56,42),false)
	match region:
		"farm":
			prop("home_%d" % Game.house_level,Vector2(800,438),Vector2(246,246) if Game.house_level==2 else Vector2(222,232),true)
			prop("well",Vector2(1190,640),Vector2(82,92),true)
			if art != null: art.textures["coop"]=materials.texture("res://assets/art/outdoor_v3/chicken_coop.png")
			prop("coop",Vector2(1160,400),Vector2(156,152),true)
			furnishing("crate",Vector2(970,640),Vector2(34,25))
			for x in range(15,25,2): prop("fence",Vector2(x*TILE,833),Vector2(64,48))
			for x in [1056,1120,1184,1248]: prop("fence",Vector2(x,503),Vector2(64,48))
			marker("house","Entrar em casa",Vector2(25,14.7))
			marker("shipping","Caixa de vendas",Vector2(29,20))
			marker("chicken","Galinheiro",Vector2(36,14))
			if Game.animal: prop("hen",Vector2(1100,458),Vector2(36,38))
			route("Lunavale", "town", Vector2(48,17),Vector2(3,17))
		"town":
			# Different building volumes establish the workshop, seed shop and inn.
			prop("house",Vector2(384,384),Vector2(214,206),true)
			prop("home_1",Vector2(800,320),Vector2(196,202),true)
			prop("home_2",Vector2(1216,384),Vector2(224,224),true)
			furnishing("crate",Vector2(300,421),Vector2(34,25))
			for x in [1334,1392]: prop("fence",Vector2(x,514),Vector2(60,45),true)
			for x in [928,985]: prop("fence",Vector2(x,408),Vector2(60,45),true)
			prop("well",Vector2(818,615),Vector2(78,85),true)
			furnishing("board",Vector2(640,544),Vector2(48,40))
			furnishing("table",Vector2(928,538),Vector2(64,26))
			for at in [Vector2(551,526),Vector2(1049,525),Vector2(690,715),Vector2(927,715),Vector2(727,381)]: prop("lamp",at,Vector2(36,66))
			route("Sua fazenda", "farm",Vector2(2,17),Vector2(47,17))
			route("Lago Sereno", "lake",Vector2(48,17),Vector2(3,17))
			route("Pedra Clara", "stone",Vector2(25,2),Vector2(25,30))
			route("Bosque dos Sussurros", "forest",Vector2(25,32),Vector2(25,3))
			marker("board","Quadro da comunidade",Vector2(20,17))
			marker("community","Mesa comunitária",Vector2(29,17))
		"forest":
			route("Lunavale", "town",Vector2(25,2),Vector2(25,30))
			route("Verdelume", "grove",Vector2(2,17),Vector2(47,17))
			route("Brejo Manso", "marsh",Vector2(48,17),Vector2(3,17))
			prop("ruins_arch",Vector2(800,320),Vector2(216,150),true)
		"lake":
			prop("home_1",Vector2(520,390),Vector2(190,196),true)
			prop("house",Vector2(1100,390),Vector2(174,166),true,Color("e2eddd"))
			for x in [666,724]: prop("fence",Vector2(x,465),Vector2(60,45),true)
			furnishing("crate",Vector2(1179,425),Vector2(34,25))
			prop("ruins_arch",Vector2(1280,460),Vector2(178,124),true)
			prop("bridge",Vector2(1130,716),Vector2(280,96))
			route("Lunavale", "town",Vector2(2,17),Vector2(47,17))
			marker("fishing","Lago das Luzes • pescar",Vector2(34,20))
			marker("shrine_water","Santuário das Águas",Vector2(40,15))
		"stone":
			prop("house",Vector2(501,389),Vector2(194,184),true,Color("d9d7c4"))
			prop("house",Vector2(1050,387),Vector2(198,188),true,Color("d9d7c4"))
			for index: int in range(2):
				var at:=Vector2(1184+index*224,268)
				var shapes: Array[Rect2]=[Rect2(at+Vector2(-84,-120),Vector2(54,124)),Rect2(at+Vector2(30,-120),Vector2(54,124)),Rect2(at+Vector2(-30,-120),Vector2(60,60))]
				obstacles.append_array(shapes)
				# The rail bed is floor, not a canopy over the approach. Sort at the
				# lintel/back wall so the closed threshold never hides the player.
				props.append({"asset":"dungeon_entry","pos":at,"size":Vector2(174,152),"sort_y":at.y-60,"ground":false,"footprints":shapes,"endless":index==1})
				portals.append({"id":"enter_mine" if index==0 else "enter_endless","kind":"dungeon","target":"mine","floor":1,"endless":index==1,"arrival":Vector2.ZERO,"trigger":Rect2(at+Vector2(-24,-24),Vector2(48,32)),"barrier":Rect2(at+Vector2(-28,-26),Vector2(56,5)),"requires":"talk_rony" if index==0 else "home","locked_reason":"A Mina da Aurora está fechada. Rony, no Brejo Manso, sabe como liberar a entrada." if index==0 else "Conclua o reencontro final com Célia para abrir o Abismo."})
			for at in [Vector2(981,239),Vector2(1073,147),Vector2(1305,160),Vector2(1512,316),Vector2(289,703),Vector2(473,820)]: prop("rock",at,Vector2(70,62),true,Color("c3c1ac"))
			route("Lunavale", "town",Vector2(25,32),Vector2(25,3))
			marker("mine","Mina da Aurora",Vector2(37,8))
			marker("endless","Abismo das Memórias",Vector2(44,8))
			marker("shrine_echoes","Santuário dos Ecos",Vector2(12,24))
		"marsh":
			prop("home_0",Vector2(449,389),Vector2(180,187),true,Color("d5e0cf"))
			prop("home_1",Vector2(1216,400),Vector2(190,197),true,Color("d5e0cf"))
			for at in [Vector2(425,610),Vector2(1008,579),Vector2(871,679)]: prop("lamp",at,Vector2(31,58),false,Color("c3d9cb"))
			route("Bosque dos Sussurros", "forest",Vector2(2,17),Vector2(47,17))
			marker("pet","Casa das Marés • Lume",Vector2(38,14))
			marker("fishing","Remanso • pescar",Vector2(35,22))
		"grove":
			prop("treehouse",Vector2(736,390),Vector2(236,170),true)
			prop("treehouse",Vector2(1110,610),Vector2(220,154),true)
			prop("greenhouse",Vector2(480,550),Vector2(140,136),true,Color("dbedc6"))
			prop("spring",Vector2(400,700),Vector2(110,165),false)
			route("Bosque dos Sussurros", "forest",Vector2(48,17),Vector2(3,17))
			marker("shrine_leaves","Santuário das Folhas",Vector2(12,23))
	_build_ground_details()
	_spawn_wildlife()

func within_resource_path(at: Vector2) -> bool:
	return distance_to_path(at) < 10

func distance_to_path(at: Vector2) -> float:
	var closest := INF
	for path: Dictionary in layout.get("paths",[]):
		var points: PackedVector2Array = path.points
		for index in range(1,points.size()):
			closest = minf(closest,at.distance_to(Geometry2D.get_closest_point_to_segment(at,points[index-1],points[index])) - float(path.width)*0.5)
	return closest

func use_legacy_ground() -> bool:
	return true

func _prepare_surfaces() -> void:
	if not use_legacy_ground():return
	# Boolean union removes the visible end caps and outline seams at junctions.
	# Prepare once per map; per-frame drawing never rebuilds polygon geometry.
	var groups: Dictionary = {}
	for area: Dictionary in layout.zones:
		var material: String = area.material
		if material in ["plaza","shrine"]: material="stone"
		if material=="yard": material="earth"
		if region=="town" and material in ["yard","plaza"]: material="stone"
		if region=="town" and material=="earth": material="stone"
		if not groups.has(material): groups[material]=[]
		groups[material].append(area.points)
	for path: Dictionary in layout.paths:
		var material: String = path.material
		if region=="town": material="stone"
		if not groups.has(material): groups[material]=[]
		for shape: PackedVector2Array in Geometry2D.offset_polyline(path.points,float(path.width)*0.5,Geometry2D.JOIN_ROUND,Geometry2D.END_ROUND): groups[material].append(shape)
	for material: String in groups:
		var pending: Array = groups[material]
		var changed := true
		while changed:
			changed=false
			for first in range(pending.size()):
				if changed: break
				for second in range(first+1,pending.size()):
					var merged := Geometry2D.merge_polygons(pending[first],pending[second])
					if merged.size()==1:
						pending[first]=merged[0]
						pending.remove_at(second)
						changed=true
						break
		for points: PackedVector2Array in pending: surface_meshes.append({"points":points,"material":material})

func _build_ground_details() -> void:
	if not use_legacy_ground():
		# Consume the historical x/y samples exactly. Forage IDs and their
		# distribution share this sequence with the old grass decoration.
		for index in 290:
			rng.randf_range(48,1552)
			rng.randf_range(80,1040)
		return
	# Sparse tufts share the terrain palette, arranged in small clusters with
	# untouched negative space. No high-frequency full-screen grass stamping.
	for index in range(290):
		var at := Vector2(rng.randf_range(48,1552),rng.randf_range(80,1040)).snapped(Vector2(2,2))
		if distance_to_path(at) < 20 or not _ground_walkable(at): continue
		if region == "farm" and Rect2(486,550,310,285).has_point(at): continue
		ground_details.append({"pos":at,"variant":index%4})

func _spawn_wildlife() -> void:
	var areas: Array = layout.forage
	# Keep legacy random draws/acceptance independent of new published anchors.
	# Old stable IDs still identify the same resource kind after this migration.
	var sampled_positions: Array[Vector2]=[]
	var occupied_cells: Dictionary={}
	for existing: Dictionary in resources:
		sampled_positions.append(existing.pos)
		occupied_cells[Grid.cell_at(existing.pos)]=true
	for index in range(25):
		var area: Rect2 = areas[index%areas.size()]
		var at := Vector2.ZERO
		var valid := false
		for attempt in range(32):
			at = Vector2(rng.randf_range(area.position.x,area.end.x),rng.randf_range(area.position.y,area.end.y)).snapped(Vector2(8,8))
			if not _ground_walkable(at) or within_resource_path(at): continue
			valid = true
			for sampled: Vector2 in sampled_positions:
				if at.distance_to(sampled)<34: valid = false
			if valid: break
		if valid:
			sampled_positions.append(at)
			var cell:=Grid.cell_at(at)
			var kind: String=["wood","stone","herb","flower","fiber"][index%5]
			if occupied_cells.has(cell): continue
			at=Grid.center(cell)
			if not _ground_walkable(at): continue
			if ResourceGeometry.supports(kind):
				if not _resource_tile_available(cell): continue
			occupied_cells[cell]=true
			resources.append({"id":"%s:%d:%d" % [region,Game.day,index],"kind":kind,"pos":at,"tile_origin":cell,"tile_size":Vector2i.ONE})
	for index in range(6):
		var area: Rect2 = areas[index%areas.size()]
		var at := Vector2.ZERO
		for attempt in range(24):
			at = Vector2(rng.randf_range(area.position.x,area.end.x),rng.randf_range(area.position.y,area.end.y))
			if _ground_walkable(at): break
		if _ground_walkable(at):
			# Consume the old phase draw even if this bounded placement is omitted.
			var phase:=rng.randf()*6.28
			var spawn:=_wildlife_spawn_point(at)
			if spawn.is_finite(): bugs.append({"id":"bug:%s:%d:%d" % [region,Game.day,index],"kind":"firefly" if index%2==0 else "butterfly","pos":spawn,"phase":phase})

func _wildlife_spawn_point(preferred: Vector2) -> Vector2:
	# Initial placement only. Never use live walkable(): removing a mineral must
	# not change a bug's ID/phase/position when the same day is reconstructed.
	if _wildlife_spawn_available(preferred): return preferred
	for radius in range(8,65,8):
		for offset in range(-radius,radius+1,8):
			for step: Vector2 in [Vector2(offset,-radius),Vector2(offset,radius),Vector2(-radius,offset),Vector2(radius,offset)]:
				var point:=preferred+step
				if _wildlife_spawn_available(point): return point
	return Vector2.INF

func _wildlife_spawn_available(point: Vector2) -> bool:
	if not _ground_walkable(point): return false
	var body:=Rect2(point-BODY_HALF,BODY_HALF*2)
	for resource: Dictionary in resources:
		if not ResourceGeometry.supports(str(resource.kind)): continue
		var occupied:=Grid.footprint(resource)
		var ground:=Rect2(Vector2(occupied.position)*TILE,Vector2(occupied.size)*TILE)
		if ground.intersects(body,true): return false
	return true

func _resource_tile_available(cell: Vector2i) -> bool:
	var area:=Grid.rect(cell)
	if area.size==Vector2.ZERO: return false
	for obstacle: Rect2 in obstacles:
		if obstacle.intersects(area,true): return false
	for marker_data: Dictionary in interactions:
		if area.grow(16).has_point(marker_data.pos): return false
	for portal: Dictionary in portals:
		if area.intersects(portal.trigger,true): return false
	# Reserve existing paths as full cells, not just a point at the rock's pivot.
	for y: float in [area.position.y+1,area.get_center().y,area.end.y-1]:
		for x: float in [area.position.x+1,area.get_center().x,area.end.x-1]:
			var point:=Vector2(x,y)
			if not _ground_walkable(point) or within_resource_path(point): return false
	return true

func build_mine() -> void:
	var registration: Dictionary=Game.prepare_dungeon_floor(floor_index,endless)
	if not bool(registration.get("valid",false)):
		configuration_error=registration
		return
	data=registration.data
	dungeon_view=registration.view
	bounds = Vector2(int(data.width)*TILE,int(data.height)*TILE)
	navigation.region = Rect2i(0,0,int(data.width),int(data.height))
	navigation.cell_size = Vector2(TILE,TILE)
	navigation.offset = Vector2(16,16)
	navigation.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	navigation.update()
	for y in range(int(data.height)):
		for x in range(int(data.width)):
			navigation.set_point_solid(Vector2i(x,y), int(data.tiles[y][x]) == 0)
	marker("ascend","Elevador • retornar à superfície",Vector2(data.spawn)+Vector2(0.5,0.5))
	marker("descend","Escada • próximo andar",Vector2(data.exit)+Vector2(0.5,0.5))
	var spawn: Vector2=(Vector2(data.spawn)+Vector2(0.5,0.5))*TILE
	var down: Vector2=(Vector2(data.exit)+Vector2(0.5,0.5))*TILE
	portals.append({"id":"mine_ascend","kind":"dungeon","trigger":Rect2(spawn-Vector2(11,10),Vector2(22,20)),"target":"stone","arrival":Vector2(1184,312),"label":"Sair da mina"})
	if endless or floor_index<12: portals.append({"id":"mine_descend","kind":"dungeon","trigger":Rect2(down-Vector2(11,10),Vector2(22,20)),"target":"mine","arrival":Vector2.ZERO,"floor":floor_index+1,"endless":endless,"gate":"descend","label":"Descer um piso"})
	if not endless and floor_index == 12: interactions[-1] = {"id":"core","label":"Raiz-Mãe • restaurar a conexão","pos":(Vector2(data.exit)+Vector2(0.5,0.5))*TILE,"kind":"interact"}
	resources.assign(dungeon_view.resources)
	refresh_resource_navigation()

func dungeon_enemy_spawn(entry: Dictionary) -> Vector2:
	return entry.pos

func is_abyss_expedition() -> bool:
	return region == "mine" and endless and int(data.get("generator_version", 1)) == 3

func abyss_caption() -> String:
	return "Abismo das Memórias • %d" % floor_index

func enemy_can_engage(_enemy: Dictionary, _target: Vector2) -> bool:
	return true

func draw_dungeon_windup(_canvas: CanvasItem, _enemy: Dictionary, _radius: float) -> bool:
	return false

func dungeon_enemy_retreat_point(_enemy: Dictionary) -> Vector2:
	return Vector2.INF

func move_dungeon_enemy(enemy: Dictionary, movement: Vector2) -> Vector2:
	return move_actor(enemy.pos, movement)

func refresh_resource_navigation() -> void:
	navigation_revision+=1
	if region!="mine": return
	for y in range(int(data.height)):
		for x in range(int(data.width)):
			navigation.set_point_solid(Vector2i(x,y),int(data.tiles[y][x])==0)
	for resource: Dictionary in resources:
		if not ResourceGeometry.supports(str(resource.kind)) or Game.removed.has(resource.id): continue
		var occupied:=Grid.footprint(resource)
		for y in range(occupied.position.y,occupied.end.y):
			for x in range(occupied.position.x,occupied.end.x):
				var cell:=Vector2i(x,y)
				if navigation.is_in_boundsv(cell): navigation.set_point_solid(cell,true)

func walkable(p: Vector2, ignore_resource_id: String = "") -> bool:
	if not _ground_walkable(p): return false
	return _clear_of_resources(p, ignore_resource_id)

## Snapshot for an origin-aligned grid of foot positions, for one synchronous
## navigation build. Static bases use half-open Rect2.has_point; collectables
## count even edge contact (Rect2.intersects with include_borders).
func navigation_bases(spacing: int) -> Dictionary:
	assert(spacing > 0)
	var blocked := {}
	if region != "mine":
		for obstacle: Rect2 in obstacles:
			_mark_grid(blocked, obstacle, spacing, false)
	for resource: Dictionary in resources:
		if str(resource.id).is_empty() or Game.removed.has(resource.id): continue
		if not ResourceGeometry.supports(str(resource.kind)): continue
		var occupied := Grid.footprint(resource)
		if occupied.size==Vector2i.ZERO: continue
		_mark_grid(blocked, Rect2(Vector2(occupied.position)*TILE, Vector2(occupied.size)*TILE), spacing, true)
	return blocked

func _mark_grid(blocked: Dictionary, obstacle: Rect2, spacing: int, closed: bool) -> void:
	var base := expanded_body_obstacle(obstacle)
	var first := Vector2i((base.position/spacing).ceil())
	var last := Vector2i((base.end/spacing).floor())+Vector2i.ONE if closed else Vector2i((base.end/spacing).ceil())
	for y: int in range(first.y, last.y):
		for x: int in range(first.x, last.x):
			blocked[Vector2i(x,y)] = true

func navigation_floor(p: Vector2) -> bool:
	return _ground_walkable(p, false)

func npc_grid_walkable(p: Vector2) -> bool:
	# Exact query when only static bases are indexed by the caller.
	return _ground_walkable(p, false) and _clear_of_resources(p, "")

func _clear_of_resources(p: Vector2, ignore_resource_id: String) -> bool:
	for resource: Dictionary in resources:
		if str(resource.id)==ignore_resource_id or Game.removed.has(resource.id): continue
		if not ResourceGeometry.supports(str(resource.kind)): continue
		var occupied:=Grid.footprint(resource)
		if occupied.size==Vector2i.ZERO: continue
		var ground:=Rect2(Vector2(occupied.position)*TILE,Vector2(occupied.size)*TILE)
		if ground.intersects(Rect2(p-BODY_HALF,BODY_HALF*2),true): return false
	return true

func _ground_walkable(p: Vector2, check_static_bases: bool = true) -> bool:
	# Generation samples fixed terrain only. Depleting a resource must not
	# consume a different RNG path and move later resource/insect IDs on reload.
	if not p.is_finite(): return false
	if p.x < 20 or p.y < 28 or p.x > bounds.x-20 or p.y > bounds.y-20: return false
	if region == "mine":
		for offset in [Vector2(-BODY_HALF.x,-BODY_HALF.y),Vector2(BODY_HALF.x,-BODY_HALF.y),Vector2(-BODY_HALF.x,BODY_HALF.y),BODY_HALF]:
			var cell := Vector2i((p+offset)/TILE)
			if cell.x<0 or cell.y<0 or cell.x>=int(data.width) or cell.y>=int(data.height) or int(data.tiles[cell.y][cell.x])==0: return false
	else:
		for portal: Dictionary in portals:
			if portal.has("barrier") and not Game.flag(str(portal.get("requires",""))) and (portal.barrier as Rect2).grow_individual(BODY_HALF.x,BODY_HALF.y,BODY_HALF.x,BODY_HALF.y).has_point(p): return false
		if not interior_data.is_empty():
			for offset: Vector2 in [Vector2(-BODY_HALF.x,-BODY_HALF.y),Vector2(BODY_HALF.x,-BODY_HALF.y),Vector2(-BODY_HALF.x,BODY_HALF.y),BODY_HALF]:
				var supported := false
				for room: Rect2 in interior_data.rooms:
					if room.has_point(p+offset): supported = true; break
				if not supported: return false
		if touches_water(p):
			var supported := false
			for deck: Rect2 in decks:
				if deck.grow_individual(-BODY_HALF.x,-BODY_HALF.y,-BODY_HALF.x,-BODY_HALF.y).has_point(p): supported = true
			if not supported: return false
		if check_static_bases:
			for obstacle in obstacles:
				if expanded_body_obstacle(obstacle).has_point(p): return false
	return true

func expanded_body_obstacle(obstacle: Rect2) -> Rect2:
	return obstacle.grow_individual(BODY_HALF.x,BODY_HALF.y,BODY_HALF.x,BODY_HALF.y)

func touches_water(p: Vector2) -> bool:
	for offset: Vector2 in [Vector2.ZERO,Vector2(-BODY_HALF.x,-BODY_HALF.y),Vector2(BODY_HALF.x,-BODY_HALF.y),Vector2(-BODY_HALF.x,BODY_HALF.y),BODY_HALF]:
		if water_at(p+offset): return true
	return false

func fishing_habitat() -> String:
	return region if region in ["lake", "marsh"] else ""

func underground_cast_target(_origin: Vector2, _heading: Vector2) -> Vector2:
	return Vector2.INF

func water_at(point: Vector2) -> bool:
	if not point.is_finite(): return false
	if visual_terrain_water.is_valid(): return bool(visual_terrain_water.call(point))
	return not water_polygon.is_empty() and Geometry2D.is_point_in_polygon(point,water_polygon)

func surface_current(_at: Vector2) -> Vector2:
	return Vector2.ZERO

func move_actor(p: Vector2, movement: Vector2) -> Vector2:
	return trace_actor(p, movement, self)

## Movement and route validation share identical substeps and axis ordering.
func trace_actor(p: Vector2, movement: Vector2, floor_query: Object) -> Vector2:
	var result := p
	# Substeps prevent a lag spike, dash or knockback from crossing a thin trunk,
	# pier, mine wall or shoreline. Each axis slides independently along contact.
	var steps := maxi(1, ceili(movement.length() / MOVEMENT_STEP))
	var step := movement / float(steps)
	for i in range(steps):
		if floor_query.walkable(result+Vector2(step.x,0)): result.x += step.x
		if floor_query.walkable(result+Vector2(0,step.y)): result.y += step.y
	return result

func nearest_walkable(preferred: Vector2) -> Vector2:
	if not preferred.is_finite(): return Vector2.INF
	var origin := preferred.clamp(Vector2(20,28),bounds-Vector2(20,20))
	if walkable(origin): return origin
	# Recover legacy positions newly overlapped by an authored base locally.
	# This is arrival recovery only; normal movement never jumps over contact.
	for radius in range(4,100,4):
		for offset in range(-radius,radius+1,4):
			for step: Vector2 in [Vector2(offset,-radius),Vector2(offset,radius),Vector2(-radius,offset),Vector2(radius,offset)]:
				var candidate := origin+step
				if walkable(candidate): return candidate
	for y in range(48,int(bounds.y)-20,32):
		for x in range(48,int(bounds.x)-20,32):
			var candidate := Vector2(x,y)
			if walkable(candidate): return candidate
	return Vector2.INF

func has_line_of_sight(from: Vector2, to: Vector2, ignore_resource_id: String = "") -> bool:
	var steps:=maxi(1,ceili(from.distance_to(to)/8.0))
	for i in range(steps+1):
		var point:=from.lerp(to,float(i)/float(steps))
		if not walkable(point,ignore_resource_id): return false
	return true

func _draw_playfield_margin() -> void:
	# Rooms and caves keep a frame. Outdoor terrain continues under the HUD
	# when a passage has to be framed from beyond the playable map.
	var border := Color("111e29") if region == "mine" else Color(str(layout.get("ground", "70874a")))
	border = interior_data.get("frame_color", interior_data.get("void_color", border))
	var margin := get_viewport_rect().size.ceil()
	draw_rect(Rect2(-margin,bounds+margin*2.0),border)

func _draw() -> void:
	if art == null: return
	_draw_playfield_margin()
	if visual_terrain_renderer.is_valid():
		visual_terrain_renderer.call(self)
		return
	if not interior_data.is_empty():
		interior_renderer.draw_floor(self,interior_data)
		return
	if region == "mine":
		for y in range(int(data.get("height",0))):
			for x in range(int(data.width)):
				var rect := Rect2(x*TILE,y*TILE,TILE,TILE)
				if int(data.tiles[y][x])==1:
					draw_texture_rect_region(art.get_texture("dirt"),rect,Rect2((x%7)*60,(y%7)*60,60,60),Color("657b82") if floor_index>=8 else Color("969687"))
					if (x*7+y*3)%17==0: draw_line(rect.position+Vector2(4,20),rect.position+Vector2(17,23),Color(0.23,0.32,0.35),1)
				elif y+1<int(data.height) and int(data.tiles[y+1][x])==1:
					draw_rect(rect,Color("34434e"))
					draw_rect(Rect2(rect.position,Vector2(32,7)),Color("52616a"))
					draw_line(rect.position+Vector2(0,31),rect.position+Vector2(32,31),Color("081821"),3)
		return
	_draw_outdoor_ground()

func _draw_outdoor_ground() -> void:
	var base := Color(str(layout.get("ground","70874a")))
	var margin := (get_viewport_rect().size / 256.0).ceil() * 256.0
	var area := Rect2(-margin, bounds + margin * 2.0)
	var texture: Texture2D = art.get_texture(str(layout.get("texture","grass")))
	draw_rect(area, base)
	var corners := PackedVector2Array([area.position, Vector2(area.end.x, area.position.y),
		area.end, Vector2(area.position.x, area.end.y)])
	var uv := PackedVector2Array()
	for vertex: Vector2 in corners:
		uv.append(vertex / 256.0)
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	draw_polygon(corners, PackedColorArray([Color(1, 1, 1, float(layout.get("texture_alpha", 0.1)))]), uv, texture)
	for index in range(layout.trees.size()):
		var at: Vector2 = layout.trees[index]
		var patch := PackedVector2Array()
		for corner in range(10):
			var angle := TAU*float(corner)/10.0
			patch.append(at+Vector2(cos(angle)*(78+index%3*13),sin(angle)*40-20).snapped(Vector2(4,4)))
		draw_colored_polygon(patch,base.darkened(0.02))
	for surface: Dictionary in surface_meshes: _draw_surface(surface.points,str(surface.material))
	for path: Dictionary in layout.paths: _draw_path_details(path)
	_draw_water()
	for detail: Dictionary in ground_details:
		var p: Vector2 = detail.pos
		var shade := base.darkened(0.10)
		draw_line(p,p+Vector2(-2,-4),shade,2)
		if int(detail.variant)%2 == 0: draw_line(p+Vector2(2,0),p+Vector2(5,-5),base.lightened(0.08),2)
	for center: Vector2 in layout.flowers:
		for index in range(12):
			var p := center + Vector2(cos(index*2.4)*float(8+index*2),sin(index*2.4)*float(5+index))
			p = p.snapped(Vector2(2,2))
			draw_rect(Rect2(p,Vector2(2,5)),base.darkened(0.22))
			draw_rect(Rect2(p-Vector2(2,2),Vector2(6,3)),Color("d6ce8e") if index%3 else Color("b3acd1"))
	if region == "farm":
		_draw_surface(PackedVector2Array([Vector2(500,566),Vector2(775,566),Vector2(788,580),Vector2(788,781),Vector2(775,795),Vector2(500,795),Vector2(492,780),Vector2(492,580)]),"soil")
		for y in range(18,24):
			for x in range(16,24):
				draw_rect(Rect2(x*TILE,y*TILE,30,30),Color("92724d"))
	if region == "grove":
		for at in [Vector2(655,429),Vector2(883,713)]:
			for row in range(3):
				draw_line(at+Vector2(0,row*13),at+Vector2(62,row*13),Color("745f43"),7)
				for col in range(5): draw_circle(at+Vector2(col*14,row*13-2),3,Color("98ac62"))
	for garden: Dictionary in layout.get("gardens",[]):
		_draw_garden(garden.pos,garden.size,int(garden.style))

func _draw_garden(at: Vector2, size: Vector2, _style: int) -> void:
	# Existing authored beds keep their bounds and routes. Their leaves, soil and
	# feathered edges now use the same original farm raster as the production art.
	draw_texture_rect(art.get_texture("crops"),Rect2(at-Vector2(4,8),size+Vector2(8,16)),false)

func _surface_palette(material: String) -> Array[Color]:
	match material:
		"stone", "plaza": return [Color("797d61"),Color("a7a38a"),Color("bbb394")]
		"sand": return [Color("a3a274"),Color("b9b181"),Color("c8c08f")]
		"shrine": return [Color("747d66"),Color("959d83"),Color("b2b7a0")]
		"rock": return [Color("737a6b"),Color("898e7f"),Color("a1a190")]
		"clearing": return [Color("647c49"),Color("768948"),Color("829653")]
		"boardwalk": return [Color("4c5946"),Color("76694d"),Color("ac9463")]
		"soil": return [Color("778047"),Color("b29b69"),Color("74583c")]
		_: return [Color("859152"),Color("ab9966"),Color("b5a173")]

func _pixel_contour(points: PackedVector2Array) -> PackedVector2Array:
	# A four-unit raster edge fits the environmental pixel clusters. No jitter is
	# applied to physical paths or water; this contour is visual surface coverage.
	var stepped := PackedVector2Array()
	for index in range(points.size()):
		var start:=points[index]
		var finish:=points[(index+1)%points.size()]
		var count:=maxi(1,ceili(start.distance_to(finish)/4.0))
		for step in range(count):
			var p:=start.lerp(finish,float(step)/count).snapped(Vector2(4,4))
			if not stepped.is_empty():
				var last:=stepped[-1]
				if last==p: continue
				if last.x!=p.x and last.y!=p.y: stepped.append(Vector2(p.x,last.y))
			stepped.append(p)
	if stepped.size()>2 and stepped[0]==stepped[-1]: stepped.remove_at(stepped.size()-1)
	# The union can contain very tight notches. Retain its valid source contour
	# when pixel quantization would make that particular boundary self-intersect.
	if Geometry2D.triangulate_polygon(stepped).is_empty(): return points
	return stepped

func _draw_surface(points: PackedVector2Array, material: String) -> void:
	var colors := _surface_palette(material)
	var grassy:=material=="clearing"
	if grassy:
		var grass:=Color(str(layout.ground))
		colors=[grass.lightened(0.01),grass.lightened(0.025),grass.lightened(0.04)]
	var boundary:=_pixel_contour(points)
	draw_colored_polygon(boundary,colors[0])
	var inner:=Geometry2D.offset_polygon(points,-3,Geometry2D.JOIN_ROUND)
	for raw: PackedVector2Array in inner:
		var polygon:=_pixel_contour(raw)
		draw_colored_polygon(polygon,colors[2])
		var uv:=PackedVector2Array()
		var stone:=material in ["stone","plaza","shrine"]
		var repeat_size:=288.0 if stone else 384.0
		for vertex: Vector2 in polygon: uv.append(vertex/repeat_size)
		texture_repeat=CanvasItem.TEXTURE_REPEAT_ENABLED
		var raster: Texture2D=materials.texture("res://assets/art/outdoor_v3/warm_paving.png") if stone else art.get_texture("dirt")
		var opacity:=0.50 if stone else 0.38
		if grassy: opacity=0.10
		draw_polygon(polygon,PackedColorArray([Color(1,1,1,opacity)]),uv,raster)
	# Eroded shoulders follow the actual contour, not scatter across open ground.
	# Small inset bites remove the manufactured continuous outline on earth.
	if material not in ["stone","plaza","shrine","boardwalk","soil"]:
		var grass:=Color(str(layout.ground))
		for edge in range(points.size()):
			var start:=points[edge]
			var finish:=points[(edge+1)%points.size()]
			var count:=int(start.distance_to(finish)/14.0)
			for step in range(1,count):
				var p:=start.lerp(finish,float(step)/count).snapped(Vector2(4,4))
				var joins_surface:=false
				for other: Dictionary in surface_meshes:
					if str(other.material)!=material and Geometry2D.is_point_in_polygon(p,other.points): joins_surface=true
				if joins_surface: continue
				var width:=4.0 if (edge+step)%3 else 8.0
				draw_rect(Rect2(p-Vector2(width*0.5,2),Vector2(width,4)),grass)

func _draw_path_details(path: Dictionary) -> void:
	var points: PackedVector2Array = path.points
	var width := float(path.width)
	var material := str(path.material)
	var colors := _surface_palette(material)
	for segment in range(1,points.size()):
		var from := points[segment-1]
		var to := points[segment]
		var length := from.distance_to(to)
		var tangent := (to-from).normalized()
		var perpendicular := tangent.orthogonal()
		for step in range(16,int(length),16 if material=="boardwalk" else 34):
			var p := from+tangent*step
			if material == "boardwalk":
				draw_line((p-perpendicular*(width*0.5-5)).round(),(p+perpendicular*(width*0.5-5)).round(),colors[1],2,false)
			elif material == "stone":
				pass
			else:
				var q := p+perpendicular*width*sin(float(step)*0.68)*0.32
				draw_line(q.round(),(q+tangent*4).round(),colors[1],2,false)

func _draw_water() -> void:
	if water_polygon.is_empty(): return
	# One contour owns both the visible shoreline and physical water. The dock
	# retains its separate deck contact; shallow decorative banks are on land.
	for outline: PackedVector2Array in Geometry2D.offset_polygon(water_polygon,18): draw_colored_polygon(outline,Color("889b66") if region=="marsh" else Color("bab381"))
	for outline: PackedVector2Array in Geometry2D.offset_polygon(water_polygon,8): draw_colored_polygon(outline,Color("658d83"))
	draw_colored_polygon(water_polygon,Color("517f88") if region=="marsh" else Color("5793a0"))
	for inner: PackedVector2Array in Geometry2D.offset_polygon(water_polygon,-22): draw_colored_polygon(inner,Color("3b707c") if region=="marsh" else Color("3e7e94"))
	for index in range(60):
		var at := Vector2(1170+posmod(index*83,460),606+posmod(index*57,480))
		if not Geometry2D.is_point_in_polygon(at,water_polygon): continue
		draw_line(at,at+Vector2(8+index%3*4,0),Color("6397a0") if index%3 else Color("8ab3b1"),2,false)
	# Reeds grow on the bank, leaving the fishing approach and dock readable.
	for index in range(16):
		var at := Vector2(1146+index*3,796+index*11)
		if Geometry2D.is_point_in_polygon(at,water_polygon): continue
		draw_line(at,at+Vector2(-3,-13),Color("527653"),2)
		draw_line(at+Vector2(4,0),at+Vector2(5,-18),Color("829866"),2)

func draw_furnishing(canvas: CanvasItem, kind: String, at: Vector2) -> void:
	# Existing feet, sorting and contact remain authoritative for the new artwork.
	materials.draw_furniture(canvas,kind,at)

func has_mining_line_of_sight(from: Vector2, to: Vector2, target_id: String) -> bool:
	if not from.is_finite() or not to.is_finite() or target_id.is_empty():
		return false
	# Keep the terrain samples identical to the shared sight query.
	var steps := maxi(1, ceili(from.distance_to(to) / 8.0))
	for index in range(steps + 1):
		if not _ground_walkable(from.lerp(to, float(index) / float(steps))):
			return false
	for resource: Dictionary in resources:
		if str(resource.id) == target_id or Game.removed.has(resource.id):
			continue
		if not ResourceGeometry.supports(str(resource.kind)):
			continue
		var occupied := Grid.footprint(resource)
		if occupied.size == Vector2i.ZERO:
			continue
		var obstacle := Rect2(Vector2(occupied.position) * TILE, Vector2(occupied.size) * TILE)
		obstacle = obstacle.grow_individual(BODY_HALF.x, BODY_HALF.y, BODY_HALF.x, BODY_HALF.y)
		if _mining_sight_intersects(from, to, obstacle):
			return false
	return true


func _mining_sight_intersects(from: Vector2, to: Vector2, obstacle: Rect2) -> bool:
	# Inclusive edges match the body rectangle used by walkable.
	var movement := to - from
	var enter := 0.0
	var leave := 1.0
	for axis in range(2):
		if movement[axis] == 0.0:
			if from[axis] < obstacle.position[axis] or from[axis] > obstacle.end[axis]:
				return false
			continue
		var near_plane := (obstacle.position[axis] - from[axis]) / movement[axis]
		var far_plane := (obstacle.end[axis] - from[axis]) / movement[axis]
		enter = maxf(enter, minf(near_plane, far_plane))
		leave = minf(leave, maxf(near_plane, far_plane))
		if enter > leave:
			return false
	return true
