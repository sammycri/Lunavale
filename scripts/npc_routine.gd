class_name NPCRoutine
extends RefCounted
## Deterministic outdoor routines. Destinations describe where a resident wants
## to go; this helper never moves actors, advances time or changes regions.
const Clearance := preload("res://scripts/route_clearance.gd")
const STEP := 16
const MARGIN := 40.0
const EPSILON := 0.05
const RESIDENT_REGIONS := ["town","forest","lake","stone","marsh","grove"]
const PHASES := ["work_morning", "break", "work_afternoon", "evening", "shelter"]
## Each entry is [morning, lunch, afternoon, evening, rain]. Coordinates are
## authored against the actual porches, work clearings and shared tables.
## Shelter means an outdoor canopy/porch, never an inaccessible indoor room.
const PLANS := {
	"celia": [[736,480],[880,568],[758,566],[738,646],[1240,396]],
	"bento": [[448,448],[904,596],[424,448],[608,592],[408,386]],
	"nilo": [[864,384],[944,590],[848,418],[864,648],[776,322]],
	"dora": [[1152,448],[968,556],[1178,452],[972,624],[1200,396]],
	"amelia": [[544,672],[666,604],[624,568],[620,646],[368,386]],
	"teo": [[928,672],[990,590],[848,562],[904,684],[824,322]],
	"baltazar": [[1088,672],[1030,576],[676,548],[1032,656],[448,386]],
	"lia": [[576,480],[710,538],[618,490],[624,554],[786,310]],
	"sol": [[1056,704],[770,574],[970,684],[858,576],[814,310]],
	"iara": [[736,640],[704,604],[1072,636],[864,698],[500,392]],
	"nara": [[544,448],[748,598],[1072,676],[798,678],[542,392]],
	"gaspar": [[1056,448],[818,598],[1026,462],[900,660],[1076,394]],
	"sora": [[1120,736],[860,610],[1094,716],[1108,762],[1120,394]],
	"otavio": [[544,448],[746,488],[1138,316],[744,618],[482,392]],
	"mara": [[1088,448],[802,472],[1060,426],[838,600],[1070,392]],
	"rui": [[672,704],[706,506],[662,478],[708,648],[524,392]],
	"clovis": [[928,448],[928,448],[928,448],[928,448],[928,448]],
	"ema": [[448,448],[678,502],[1174,444],[976,746],[426,396]],
	"davi": [[1088,480],[748,508],[1110,686],[1008,716],[1190,404]],
	"rony": [[736,448],[714,536],[848,516],[888,738],[466,396]],
	"joana": [[928,704],[792,530],[964,736],[932,760],[1250,404]],
	"flora": [[736,448],[702,524],[516,576],[738,552],[770,378]],
	"caio": [[480,640],[614,592],[552,622],[666,584],[456,550]],
	"ines": [[1088,672],[1002,640],[1122,710],[1040,702],[1150,596]],
}
const LABELS := {
	"celia": ["Cuidando da praça", "Pausa na mesa comunitária", "Organizando a praça", "Conversando na praça", "Na varanda da cozinha"],
	"bento": ["Trabalhando na ferraria", "Pausa para o almoço", "Revisando ferramentas", "Descansando na praça", "Na varanda da ferraria"],
	"nilo": ["Cuidando das sementes", "Pausa para o almoço", "Separando sementes", "Conversando na praça", "Na varanda da loja"],
	"dora": ["Preparando a cozinha", "Na mesa comunitária", "Cuidando das refeições", "Partilhando a noite", "Na varanda da cozinha"],
	"amelia": ["Organizando anotações", "Lendo na praça", "Conferindo os avisos", "Descansando na praça", "Lendo sob a varanda"],
	"teo": ["Observando a praça", "Pausa para o almoço", "Observando o poço", "Conversando na praça", "Abrigado na varanda"],
	"baltazar": ["Separando a correspondência", "Pausa na praça", "Conferindo os avisos", "Descansando da entrega", "Abrigado na varanda"],
	"lia": ["Observando a clareira", "Pausa na trilha", "Catalogando insetos", "Descansando na clareira", "Sob o arco do bosque"],
	"sol": ["Mapeando a clareira", "Pausa na trilha", "Conferindo o caminho", "Revisando o mapa", "Sob o arco do bosque"],
	"iara": ["Observando a pesca", "Pausa à margem", "Pescando junto ao cais", "Descansando à margem", "Na varanda do lago"],
	"nara": ["Preparando a travessia", "Pausa à margem", "Conferindo o cais", "Conversando à margem", "Na varanda do lago"],
	"gaspar": ["Consertando redes", "Pausa à margem", "Separando as redes", "Contando histórias", "Na varanda das redes"],
	"sora": ["Observando as águas", "Pausa à margem", "Anotando os reflexos", "Observando as luzes", "Na varanda das redes"],
	"otavio": ["Preparando a mineração", "Pausa junto à oficina", "Inspecionando o acesso à mina", "Descansando na vila", "Na varanda dos mineiros"],
	"mara": ["Lapidando pedras", "Pausa junto à oficina", "Separando os cristais", "Descansando na vila", "Na varanda da oficina"],
	"rui": ["Conferindo a rota de carga", "Pausa junto à oficina", "Organizando as entregas", "Descansando na vila", "Na varanda dos mineiros"],
	"clovis": ["Na oficina", "Na oficina", "Na oficina", "Na oficina", "Na oficina"],
	"ema": ["Cuidando da casa do brejo", "Pausa junto à trilha", "Visitando a Casa das Marés", "Descansando na clareira", "Na varanda do brejo"],
	"davi": ["Inspecionando o caminho", "Pausa junto à trilha", "Cuidando da margem", "Conversando na clareira", "Na varanda da Casa das Marés"],
	"rony": ["Guardando os caminhos", "Pausa junto à trilha", "Observando a passagem", "Descansando na clareira", "Abrigado na varanda do brejo"],
	"joana": ["Cuidando da clareira", "Pausa junto à trilha", "Organizando o convívio", "Conversando na clareira", "Na varanda da Casa das Marés"],
	"flora": ["Cuidando do viveiro", "Pausa junto à trilha", "Conferindo a estufa", "Descansando junto ao viveiro", "Sob a copa do viveiro"],
	"caio": ["Observando os polinizadores", "Pausa junto às flores", "Cuidando da floração", "Conversando na trilha", "Na entrada da estufa"],
	"ines": ["Coletando na clareira", "Pausa junto à trilha", "Observando as plantas", "Descansando na clareira", "Sob a casa da árvore"],
}

var _scan: Clearance
var _world: Node2D
var _allow_road_approaches := false
var _graph := AStar2D.new()
var _cells: Dictionary = {}
var _components: Dictionary = {}
var _destinations: Dictionary = {}
var _navigation_cache: Dictionary = {}
var _checked_edges: Dictionary = {}

static func schedule(npc: Dictionary, minutes: float, raining: bool) -> Dictionary:
	var id := str(npc.get("id", ""))
	var base := _base(npc)
	if id == "clovis": return {"key":"workshop", "label":"Na oficina", "target":base}
	var hour := fposmod(minutes, 1440.0)
	var index := 0 if hour < 720 else 1 if hour < 840 else 2 if hour < 1080 else 3
	if raining: index = 4
	if not PLANS.has(id): return {"key":PHASES[index], "label":"Na vizinhança", "target":base}
	var point: Array = PLANS[id][index]
	return {"key":PHASES[index], "label":LABELS[id][index], "target":Vector2(point[0],point[1])}

static func _base(npc: Dictionary) -> Vector2:
	var cell: Array = npc.get("pos", [0,0])
	return Vector2(cell[0],cell[1])*32.0

func configure(world: Node2D, allow_interior: bool = false, allow_road_approaches: bool = false) -> void:
	_world = world
	_allow_road_approaches = allow_road_approaches
	_graph = AStar2D.new()
	_cells = {}
	_components = {}
	_checked_edges = {}
	_destinations.clear()
	if str(world.region) not in RESIDENT_REGIONS and not allow_interior: return
	# Re-entering a region reuses its graph and validated edges. The full signature
	# invalidates it if house doors, obstacle bases or the shoreline have changed.
	var signature := var_to_str([world.region, world.bounds, world.obstacles, world.water_polygon,
		world.decks, world.portals, world.exits, world.interior_data.get("rooms", []), allow_road_approaches])
	if _navigation_cache.has(signature):
		var cached: Dictionary = _navigation_cache[signature]
		_graph = cached.graph
		_cells = cached.cells
		_components = cached.components
		_checked_edges = cached.checked_edges
		return
	# The graph is built once per configured region, shared by all its residents.
	# Candidate edges are cardinal. Validate/prune only the edges a requested
	# route needs, before returning any route; testing every unused edge stalls
	# entry unnecessarily. Validated edges stay cached for the same geometry.
	var solid_cells: Dictionary = _world.navigation_bases(STEP)
	for y: int in range(ceil(MARGIN/STEP), floori((_world.bounds.y-MARGIN)/STEP)+1):
		for x: int in range(ceil(MARGIN/STEP), floori((_world.bounds.x-MARGIN)/STEP)+1):
			var cell := Vector2i(x,y)
			var point := Vector2(cell)*STEP
			if solid_cells.has(cell) or not _world.navigation_floor(point) or not _world.boundary_transition(point).is_empty():
				continue
			var id := _graph.get_point_count()
			_cells[cell] = id
			_graph.add_point(id,point)
			for offset: Vector2i in [Vector2i.LEFT,Vector2i.UP]:
				if not _cells.has(cell+offset): continue
				var neighbor: int = _cells[cell+offset]
				_graph.connect_points(id,neighbor,true)
	_label_components()
	_navigation_cache[signature] = {"graph":_graph,"cells":_cells,"components":_components,"checked_edges":_checked_edges}

func _label_components() -> void:
	# Components prevent a fallback destination from landing across a water bank
	# or wall. Relabel after pruning invalid candidate edges as well.
	_components.clear()
	var component := 0
	for id: int in _graph.get_point_ids():
		if _components.has(id): continue
		var pending: Array[int] = [id]
		_components[id] = component
		var cursor := 0
		while cursor < pending.size():
			for neighbor: int in _graph.get_point_connections(pending[cursor]):
				if _components.has(neighbor): continue
				_components[neighbor] = component
				pending.append(neighbor)
			cursor += 1
		component += 1

func destination(npc: Dictionary, minutes: float, raining: bool) -> Dictionary:
	var result := schedule(npc,minutes,raining)
	if _world == null or str(npc.get("region","")) != str(_world.region):
		result["available"] = false
		return result
	var cache_key := str(npc.get("id",""))+":"+str(result.key)
	if _destinations.has(cache_key): return _destinations[cache_key].duplicate()
	var base := _base(npc)
	var base_anchor := _anchor(base)
	var component: int = _components.get(base_anchor,-1)
	var requested: Vector2 = result.target
	var target_anchor := _anchor(requested,component)
	if target_anchor == -1:
		# Prefer a nearby valid standing point. Never silently choose an arbitrary
		# point on the other side of the region just because it is walkable.
		var nearby := _nearby(requested,component)
		if nearby != -1 and _graph.get_point_position(nearby).distance_to(requested) <= STEP*4:
			result.target = _graph.get_point_position(nearby)
		else: result.target = base
	if not route(base,result.target).is_empty():
		result["available"] = true
	else:
		# A nearby node can still belong to an isolated pocket. Never advertise
		# it as reachable just because its foot position is individually safe.
		result.target = base
		result["available"] = base_anchor != -1 and _safe(base)
	_destinations[cache_key] = result.duplicate()
	return result

func route(from: Vector2, target: Vector2) -> PackedVector2Array:
	if _world and _world.has_method("route_clearance"):
		_scan = _world.route_clearance(from, target)
	var result := _route(from, target)
	_scan = null
	return result

func _route(from: Vector2, target: Vector2) -> PackedVector2Array:
	# A bad origin is an integration error, not permission to teleport to a node.
	if _world == null or not _safe(from) or not _safe(target): return PackedVector2Array()
	if _segment_safe(from,target):
		return PackedVector2Array([from]) if from.is_equal_approx(target) else PackedVector2Array([from,target])
	var start_id := _anchor(from)
	if start_id == -1: return PackedVector2Array()
	var end_id := _anchor(target,int(_components[start_id]))
	if end_id == -1: return PackedVector2Array()
	var middle := _validated_path(start_id,end_id)
	if middle.is_empty(): return PackedVector2Array()
	var path := PackedVector2Array([from])
	for point: Vector2 in middle:
		if point.distance_to(path[-1]) > EPSILON: path.append(point)
	if target.distance_to(path[-1]) > EPSILON: path.append(target)
	var smooth := PackedVector2Array([from])
	var cursor := 0
	while cursor < path.size()-1:
		var next := path.size()-1
		while next > cursor+1 and not _segment_safe(path[cursor],path[next]): next -= 1
		# The loop already checked longer legs. Also validate consecutive points.
		if next == cursor + 1 and not _segment_safe(path[cursor],path[next]): return PackedVector2Array()
		smooth.append(path[next])
		cursor = next
	return smooth

func _validated_path(start_id: int, end_id: int) -> PackedVector2Array:
	var pruned := false
	while true:
		var ids := _graph.get_id_path(start_id,end_id)
		if ids.is_empty():
			if pruned: _label_components()
			return PackedVector2Array()
		var valid := true
		for index: int in range(1,ids.size()):
			var a := int(ids[index-1])
			var b := int(ids[index])
			var edge := Vector2i(mini(a,b),maxi(a,b))
			if _checked_edges.has(edge): continue
			if _grid_edge_safe(_graph.get_point_position(a),_graph.get_point_position(b)):
				_checked_edges[edge] = true
			else:
				_graph.disconnect_points(a,b,true)
				valid = false
				pruned = true
		if valid:
			if pruned: _label_components()
			var path := PackedVector2Array()
			for id: int in ids: path.append(_graph.get_point_position(id))
			return path
	return PackedVector2Array()

func _move(at: Vector2, movement: Vector2) -> Vector2:
	return _world.trace_actor(at, movement, _scan) if _scan else _world.move_actor(at, movement)

func _safe(point: Vector2) -> bool:
	if not _allow_road_approaches and (point.x < MARGIN or point.y < MARGIN
			or point.x > _world.bounds.x - MARGIN or point.y > _world.bounds.y - MARGIN):
		return false
	if _scan:
		match _scan.classify(point):
			Clearance.FREE: return true
			Clearance.SOLID: return false
	return _world.walkable(point) and _world.boundary_transition(point).is_empty()

func _segment_safe(from: Vector2, to: Vector2) -> bool:
	var count := maxi(1,ceili(from.distance_to(to)/4.0))
	if _scan and count >= 10:
		# Check a sparse set of actual samples before visiting every point.
		# This rejects long legs crossing a trunk or wall during smoothing.
		for index in range(3, count, 4):
			var point := from.lerp(to, float(index) / count)
			if _scan.classify(point) == Clearance.SOLID:
				return false
	for step: int in range(count+1):
		if not _safe(from.lerp(to,float(step)/count)): return false
	# The same axis-separated movement that production uses must reach both ends.
	return _move(from,to-from).distance_to(to) <= EPSILON and _move(to,from-to).distance_to(from) <= EPSILON

func _grid_edge_safe(from: Vector2, to: Vector2) -> bool:
	# Edges are exactly 16px and axis aligned. move_actor already samples them
	# every 4px; unlike a diagonal it cannot slide around a failed step and still
	# reach the endpoint. Only door membership needs its own intermediate check.
	for step: int in range(1,4):
		if not _world.boundary_transition(from.lerp(to,float(step)/4.0)).is_empty(): return false
	return _move(from,to-from).distance_to(to) <= EPSILON

func _nearby(point: Vector2, component: int = -1) -> int:
	var candidates := _candidates(point,component)
	return int(candidates[0].id) if not candidates.is_empty() else -1

func _anchor(point: Vector2, component: int = -1) -> int:
	if not _safe(point): return -1
	for candidate: Dictionary in _candidates(point,component):
		if _segment_safe(point,_graph.get_point_position(candidate.id)): return candidate.id
	return -1

func _candidates(point: Vector2, component: int) -> Array[Dictionary]:
	var center := Vector2i(roundi(point.x/STEP),roundi(point.y/STEP))
	var result: Array[Dictionary] = []
	for y: int in range(-4,5):
		for x: int in range(-4,5):
			var cell := center+Vector2i(x,y)
			if not _cells.has(cell): continue
			var id: int = _cells[cell]
			if component >= 0 and int(_components.get(id,-1)) != component: continue
			result.append({"id":id,"distance":point.distance_squared_to(_graph.get_point_position(id))})
	result.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
		return a.distance < b.distance if not is_equal_approx(a.distance,b.distance) else a.id < b.id)
	return result
