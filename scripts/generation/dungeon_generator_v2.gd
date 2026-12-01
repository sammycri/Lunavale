extends RefCounted
## PURE/OPT-IN prototype. No dispatcher, files, Game, saves or art loading.
## Terrain/mandatory content are V1; only placement/footprints are new V2 data.
## All ores, chests AND enemies are conservative static blockers for this
## generation proof. It does not promise paths under moving runtime actors.
const Terrain=preload("res://scripts/generation/dungeon_generator_v1.gd")
const GENERATOR_VERSION:=2
const PLACEMENT_POLICY_ID:="lv_tiles_v2_access_park_miller_01"
const TERRAIN_SHA256:="b72173c91403a7e8e37dd96eaaf4932c6853c5a03d9be00d4e88d6575a2abe9d"
const WIDTH:=40
const HEIGHT:=26
const MODULUS:=2147483647
const MULTIPLIER:=48271
const STEPS: Array[Vector2i]=[Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]
const SIZES: Array[Vector2i]=[Vector2i.ONE,Vector2i(2,1),Vector2i(1,2),Vector2i(2,2)]
const CAPABILITY_ORDER: Array[String]=["stone/1x1","stone/2x1","stone/1x2","stone/2x2","copper/1x1","copper/2x1","copper/1x2","copper/2x2","iron/1x1","iron/2x1","iron/1x2","iron/2x2","crystal/1x1","crystal/2x1","crystal/1x2","crystal/2x2"]

static func generate(input_seed: int,floor_index: int,endless: bool,capability_keys: Array,requested_sizes: Array) -> Dictionary:
	var config: Dictionary=_configuration(capability_keys,requested_sizes)
	if not config.valid: return _error(config.reason_code)
	var level: int=maxi(1,floor_index) if endless else clampi(floor_index,1,12)
	# Missing required material/size variants fail BEFORE terrain generation.
	var kinds: Array[String]=[]
	kinds.assign(["copper"] if level<5 else ["copper","iron"] if level<8 else ["iron","crystal"])
	for kind: String in kinds:
		for size: Vector2i in config.sizes:
			if _key(kind,size) not in config.capabilities: return _error("missing_capability:"+_key(kind,size))
	var original: Dictionary=Terrain.generate(input_seed,floor_index,endless)
	if not Terrain.validate_floor(original): return _error("invalid_v1_terrain")
	if original.ores.size()<config.sizes.size(): return _error("insufficient_mineral_quota_for_requested_sizes")
	var tiles: Array=original.tiles.duplicate(true)
	var traversal: Dictionary=_flood(tiles,original.spawn,{})
	var route: Array[Vector2i]=_path(traversal.parents,original.exit)
	var reserved_paths: Dictionary={}
	for cell: Vector2i in route: reserved_paths[cell]=true
	var candidates: Array[Vector2i]=[]
	for y: int in range(1,HEIGHT-1):
		for x: int in range(1,WIDTH-1):
			if tiles[y][x]==1: candidates.append(Vector2i(x,y))
	var initial: int=_stream_seed(input_seed,level,endless)
	var rng: Dictionary={"state":initial}
	for index: int in range(candidates.size()-1,0,-1):
		var other: int=_next(rng)%(index+1)
		var temporary: Vector2i=candidates[index];candidates[index]=candidates[other];candidates[other]=temporary
	var tasks: Array[Dictionary]=[]
	var planned_sizes: Array[Vector2i]=_size_plan(config.sizes,original.ores.size())
	for index: int in range(original.ores.size()): tasks.append({"group":"ores","ordinal":index,"kind":original.ores[index].kind,"hp":original.ores[index].hp,"tile_size":planned_sizes[index],"priority":2})
	for index: int in range(original.chests.size()): tasks.append({"group":"chests","ordinal":index,"kind":"chest","hp":1,"tile_size":Vector2i.ONE,"priority":1})
	for index: int in range(original.enemies.size()): tasks.append({"group":"enemies","ordinal":index,"kind":original.enemies[index].kind,"hp":original.enemies[index].hp,"tile_size":Vector2i.ONE,"priority":0 if original.enemies[index].kind=="guardian" else 3})
	# Large reservations precede small ones. Equal-area ties and group ordering
	# are literal policy, never dictionary iteration or a runtime asset list.
	tasks.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
		var aa: int=a.tile_size.x*a.tile_size.y;var ba: int=b.tile_size.x*b.tile_size.y
		return aa>ba if aa!=ba else a.priority<b.priority if a.priority!=b.priority else a.ordinal<b.ordinal)
	var output: Dictionary={"ores":[],"chests":[],"enemies":[]}
	output.ores.resize(original.ores.size());output.chests.resize(original.chests.size());output.enemies.resize(original.enemies.size())
	var occupied: Dictionary={}
	var attempts:=0
	for task: Dictionary in tasks:
		var placed:=false
		for origin: Vector2i in candidates:
			attempts+=1
			var area:=Rect2i(origin,task.tile_size)
			if not _fits(area,tiles,occupied,reserved_paths): continue
			var blocked: Dictionary=occupied.duplicate()
			for cell: Vector2i in _cells(area): blocked[cell]=true
			var reachable: Dictionary=_flood(tiles,original.spawn,blocked)
			var access:=Vector2i(-1,-1)
			for neighbor: Vector2i in _perimeter(area):
				if reachable.parents.has(neighbor): access=neighbor;break
			if access.x<0: continue
			var access_path: Array[Vector2i]=_path(reachable.parents,access)
			for cell: Vector2i in access_path: reserved_paths[cell]=true
			for cell: Vector2i in _cells(area): occupied[cell]=true
			output[task.group][task.ordinal]={"kind":task.kind,"hp":task.hp,"tile_origin":origin,"tile_size":task.tile_size,"pos":Vector2(origin)*32.0+Vector2(task.tile_size)*16.0,"access_cell":access,"access_path":access_path}
			placed=true;break
		if not placed: return _error("required_placement_does_not_fit",{"group":task.group,"ordinal":task.ordinal,"kind":task.kind,"size":task.tile_size,"candidate_count":candidates.size(),"attempts":attempts})
	var data: Dictionary={"generator_version":2,"placement_policy_id":PLACEMENT_POLICY_ID,"navigation_model":"cardinal_all_entities_static_cell_blockers","terrain_generator_version":1,"terrain_source_sha256":TERRAIN_SHA256,"input_seed":str(input_seed),"terrain_seed":original.seed,"placement_seed":initial,"floor_index":level,"endless":endless,"capability_keys":config.capabilities.duplicate(),"requested_sizes":config.sizes.duplicate(),"width":WIDTH,"height":HEIGHT,"tiles":tiles,"spawn":original.spawn,"exit":original.exit,"protected_route":route,"protected_cells":_sorted_cells(reserved_paths.keys()),"ores":output.ores,"chests":output.chests,"enemies":output.enemies}
	if not validate_floor(data): return _error("internal_v2_validation_failed")
	return {"valid":true,"reason_code":"","data":data,"digest":digest(data),"placement_attempts":attempts,"candidate_count":candidates.size()}

static func digest(data: Dictionary) -> String:
	return ("lunavale:dungeon:v2:"+JSON.stringify(data,"",true,true)).sha256_text()

static func validate_floor(data: Dictionary) -> bool:
	if data.size()!=22: return false
	if typeof(data.get("generator_version"))!=TYPE_INT or data.generator_version!=2 or data.get("placement_policy_id")!=PLACEMENT_POLICY_ID or data.get("navigation_model")!="cardinal_all_entities_static_cell_blockers" or typeof(data.get("terrain_generator_version"))!=TYPE_INT or data.terrain_generator_version!=1 or data.get("terrain_source_sha256")!=TERRAIN_SHA256: return false
	if typeof(data.get("width"))!=TYPE_INT or typeof(data.get("height"))!=TYPE_INT or data.width!=WIDTH or data.height!=HEIGHT or not data.get("input_seed") is String or not String(data.input_seed).is_valid_int() or str(String(data.input_seed).to_int())!=data.input_seed: return false
	if not data.get("floor_index") is int or int(data.floor_index)<1 or not data.get("endless") is bool or (not data.endless and data.floor_index>12): return false
	if not data.get("capability_keys") is Array or not data.get("requested_sizes") is Array: return false
	var config: Dictionary=_configuration(data.capability_keys,data.requested_sizes)
	if not config.valid or config.capabilities!=data.capability_keys or config.sizes!=data.requested_sizes: return false
	var required_kinds: Array[String]=[]
	required_kinds.assign(["copper"] if data.floor_index<5 else ["copper","iron"] if data.floor_index<8 else ["iron","crystal"])
	for kind: String in required_kinds:
		for size: Vector2i in config.sizes:
			if _key(kind,size) not in config.capabilities: return false
	var original: Dictionary=Terrain.generate(String(data.input_seed).to_int(),data.floor_index,data.endless)
	if original.ores.size()<config.sizes.size(): return false
	if not data.get("tiles") is Array or data.tiles.size()!=HEIGHT or not data.get("spawn") is Vector2i or not data.get("exit") is Vector2i or data.spawn!=original.spawn or data.exit!=original.exit or typeof(data.get("terrain_seed"))!=TYPE_INT or data.terrain_seed!=original.seed or typeof(data.get("placement_seed"))!=TYPE_INT or data.placement_seed!=_stream_seed(String(data.input_seed).to_int(),data.floor_index,data.endless): return false
	for y: int in range(HEIGHT):
		if not data.tiles[y] is Array or data.tiles[y].size()!=WIDTH: return false
		for x: int in range(WIDTH):
			if typeof(data.tiles[y][x])!=TYPE_INT or data.tiles[y][x]!=original.tiles[y][x]: return false
	for group: String in ["ores","chests","enemies"]:
		if not data.get(group) is Array or data[group].size()!=original[group].size(): return false
	var occupied: Dictionary={}
	var planned: Array[Vector2i]=_size_plan(config.sizes,data.ores.size())
	var records: Array[Dictionary]=[]
	for group: String in ["ores","chests","enemies"]:
		for index: int in range(data[group].size()):
			if not data[group][index] is Dictionary: return false
			var entry: Dictionary=data[group][index]
			if entry.size()!=7: return false
			if entry.has("id") or entry.has("cell") or not entry.get("tile_origin") is Vector2i or not entry.get("tile_size") is Vector2i or entry.tile_size not in SIZES: return false
			var expected_size: Vector2i=planned[index] if group=="ores" else Vector2i.ONE
			var expected_kind: String=original[group][index].kind if group!="chests" else "chest"
			var expected_hp: Variant=original[group][index].hp if group!="chests" else 1
			if entry.tile_size!=expected_size or entry.get("kind")!=expected_kind or typeof(entry.get("hp"))!=typeof(expected_hp) or entry.hp!=expected_hp: return false
			if group=="ores" and _key(entry.kind,entry.tile_size) not in config.capabilities: return false
			if not entry.get("pos") is Vector2 or entry.pos!=Vector2(entry.tile_origin)*32.0+Vector2(entry.tile_size)*16.0: return false
			var area:=Rect2i(entry.tile_origin,entry.tile_size)
			if not _fits(area,data.tiles,occupied,{data.spawn:true,data.exit:true}): return false
			for cell: Vector2i in _cells(area): occupied[cell]=true
			records.append(entry)
	var reserved_paths: Dictionary={}
	if not _valid_path(data.get("protected_route"),data.spawn,data.exit,data.tiles,occupied): return false
	for cell: Vector2i in data.protected_route: reserved_paths[cell]=true
	var reachable: Dictionary=_flood(data.tiles,data.spawn,occupied)
	if not reachable.parents.has(data.exit): return false
	for entry: Dictionary in records:
		if not entry.get("access_cell") is Vector2i or entry.access_cell not in _perimeter(Rect2i(entry.tile_origin,entry.tile_size)) or not reachable.parents.has(entry.access_cell): return false
		if not _valid_path(entry.get("access_path"),data.spawn,entry.access_cell,data.tiles,occupied): return false
		for cell: Vector2i in entry.access_path: reserved_paths[cell]=true
	if not data.get("protected_cells") is Array: return false
	for cell: Variant in data.protected_cells:
		if not cell is Vector2i: return false
	if data.protected_cells!=_sorted_cells(reserved_paths.keys()): return false
	return true

static func _configuration(keys: Array,sizes: Array) -> Dictionary:
	if keys.is_empty() or sizes.is_empty(): return {"valid":false,"reason_code":"explicit_capabilities_and_sizes_required"}
	var seen_keys: Dictionary={};var seen_sizes: Dictionary={}
	for key: Variant in keys:
		if not key is String or key not in CAPABILITY_ORDER or seen_keys.has(key): return {"valid":false,"reason_code":"unknown_or_duplicate_capability"}
		seen_keys[key]=true
	for size: Variant in sizes:
		if not size is Vector2i or size not in SIZES or seen_sizes.has(size): return {"valid":false,"reason_code":"unknown_or_duplicate_size"}
		seen_sizes[size]=true
	var canonical_keys: Array[String]=[];var canonical_sizes: Array[Vector2i]=[]
	for key: String in CAPABILITY_ORDER:
		if seen_keys.has(key): canonical_keys.append(key)
	for size: Vector2i in SIZES:
		if seen_sizes.has(size): canonical_sizes.append(size)
	return {"valid":true,"capabilities":canonical_keys,"sizes":canonical_sizes}

static func _size_plan(sizes: Array,count: int) -> Array[Vector2i]:
	var result: Array[Vector2i]=[]
	var weighted: Array[Vector2i]=[]
	for size: Vector2i in [Vector2i.ONE,Vector2i.ONE,Vector2i.ONE,Vector2i(2,1),Vector2i.ONE,Vector2i(1,2),Vector2i.ONE,Vector2i(2,2)]:
		if size in sizes: weighted.append(size)
	for index: int in range(count): result.append(sizes[index] if index<sizes.size() else weighted[(index-sizes.size())%weighted.size()])
	return result

static func _stream_seed(input_seed: int,level: int,endless: bool) -> int:
	return posmod(posmod(input_seed,MODULUS-1)+posmod(level,104729)*MULTIPLIER+(104729 if endless else 0)+1877,MODULUS-1)+1

static func _next(rng: Dictionary) -> int:
	rng.state=(int(rng.state)*MULTIPLIER)%MODULUS
	return int(rng.state)

static func _key(kind: String,size: Vector2i) -> String: return "%s/%dx%d"%[kind,size.x,size.y]

static func _cells(area: Rect2i) -> Array[Vector2i]:
	var result: Array[Vector2i]=[]
	for y: int in range(area.position.y,area.end.y):
		for x: int in range(area.position.x,area.end.x): result.append(Vector2i(x,y))
	return result

static func _fits(area: Rect2i,tiles: Array,occupied: Dictionary,reserved_paths: Dictionary) -> bool:
	if area.position.x<1 or area.position.y<1 or int(area.position.x)+int(area.size.x)>=WIDTH or int(area.position.y)+int(area.size.y)>=HEIGHT: return false
	for cell: Vector2i in _cells(area):
		if tiles[cell.y][cell.x]!=1 or occupied.has(cell) or reserved_paths.has(cell): return false
	return true

static func _sorted_cells(cells: Array) -> Array[Vector2i]:
	var result: Array[Vector2i]=[]
	for cell: Vector2i in cells: result.append(cell)
	result.sort_custom(func(a: Vector2i,b: Vector2i) -> bool:return a.y<b.y or (a.y==b.y and a.x<b.x))
	return result

static func _perimeter(area: Rect2i) -> Array[Vector2i]:
	var neighbors: Dictionary={}
	for cell: Vector2i in _cells(area):
		for step: Vector2i in STEPS:
			var candidate: Vector2i=cell+step
			if not area.has_point(candidate): neighbors[candidate]=true
	return _sorted_cells(neighbors.keys())

static func _flood(tiles: Array,start: Vector2i,blocked: Dictionary) -> Dictionary:
	var ordered: Array[Vector2i]=[start];var parents: Dictionary={start:start}
	var index:=0
	while index<ordered.size():
		var cell: Vector2i=ordered[index];index+=1
		for step: Vector2i in STEPS:
			var next: Vector2i=cell+step
			if next.x<0 or next.y<0 or next.x>=WIDTH or next.y>=HEIGHT or tiles[next.y][next.x]!=1 or blocked.has(next) or parents.has(next): continue
			parents[next]=cell;ordered.append(next)
	return {"parents":parents,"ordered":ordered}

static func _path(parents: Dictionary,finish: Vector2i) -> Array[Vector2i]:
	var result: Array[Vector2i]=[]
	if not parents.has(finish): return result
	var cell: Vector2i=finish
	while true:
		result.append(cell)
		if parents[cell]==cell: break
		cell=parents[cell]
	result.reverse();return result

static func _valid_path(value: Variant,start: Vector2i,finish: Vector2i,tiles: Array,blocked: Dictionary) -> bool:
	if not value is Array or value.is_empty() or value[0]!=start or value[-1]!=finish or value.size()>WIDTH*HEIGHT: return false
	var seen: Dictionary={};var previous: Vector2i=start
	for index: int in range(value.size()):
		if not value[index] is Vector2i: return false
		var cell: Vector2i=value[index]
		if cell.x<0 or cell.y<0 or cell.x>=WIDTH or cell.y>=HEIGHT or tiles[cell.y][cell.x]!=1 or blocked.has(cell) or seen.has(cell): return false
		if index>0 and absi(cell.x-previous.x)+absi(cell.y-previous.y)!=1: return false
		seen[cell]=true;previous=cell
	return true

static func _error(code: String,details: Dictionary={}) -> Dictionary:
	return {"valid":false,"reason_code":code,"details":details,"data":{},"digest":""}
