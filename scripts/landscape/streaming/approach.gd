extends RefCounted
## Prepare at most one destination. The ordinary renderer handles every
## miss on arrival. Load on its thread to avoid a lock inversion between
## the texture cache and the render queue in Godot 4.7.2.
const Homes:=preload("res://scripts/landscape/rooms/library.gd")
const Paths := preload("routes.gd")
const Pigments := preload("../terrain/pigments.gd")
const BUDGET := 10 * 1024 * 1024
const LOOK_AHEAD := 256.0
const KEEP_RADIUS := 320.0
const STEPS := 2
# A cold texture or a single indexed terrain plane can exceed this budget.
# After either one, check before committing any further work.
const TIME_SLICE_US := 1200
const CHECK_EVERY := 0.12
var to := ""
var group := ""
var until_check := 0.0
var queued := PackedInt32Array()
var read := 0
var borrowed := 0
var ready:Dictionary
var staged: Pigments
var staged_index := -1
var enabled := true
var indoors:=true
var level:=0
var last_frame: int = -1
var requests:=0
var found:=0
var failed:=0
var _just_arrived:=false

func anticipate(world:Node,foot:Vector2,season:int,delta:float,house_level:int=0)->void:
	if not enabled:return
	var frame:=Engine.get_process_frames()
	if frame==last_frame:return
	last_frame=frame
	level=house_level
	# Keep a completed destination alive through its first draw, before
	# transferring ownership to the ordinary per-scene texture caches.
	if to==world.region and not _just_arrived:
		_just_arrived=true
		until_check=0.08
	until_check-=minf(delta,0.04)
	if until_check<=0:
		until_check=CHECK_EVERY
		var best:=_nearest(world,foot,season)
		if best!=to or (not best.is_empty() and group!=_label(best,season)):
			_select(best,season)
	if world.region!=to:_start()

func _label(room:String,season:int)->String:
	if level>0 and room=="farm_house":return room+"_"+str(level)+str(season)
	return room+str(season)

func _nearest(world:Node, foot:Vector2, season:int)->String:
	var closest:=INF
	var target:=""
	var suffix:=str(season)
	for gates: Array in [world.exits,world.portals]:
		for gate:Dictionary in gates:
			var neighbor:String=gate.target
			if neighbor==world.region or not Paths.AREAS.has(neighbor+suffix):continue
			var p:Vector2=(gate.trigger as Rect2).get_center() if gate.has("trigger") else gate.contact
			var gap:=foot.distance_to(p)
			if Homes.ROOMS.has(neighbor):
				if not indoors:continue
				var off:=foot-p
				if absf(off.x)>(63. if neighbor==to else 41.) or off.y< -4. or off.y>(155. if neighbor==to else 120.):continue
			if gap>(KEEP_RADIUS if neighbor==to else LOOK_AHEAD):continue
			if gap<closest:closest=gap;target=neighbor
	return target

func _select(target:String,season:int)->void:
	to=target
	group="" if to.is_empty() else _label(to,season)
	read=0
	_just_arrived=false
	queued=PackedInt32Array(Paths.AREAS.get(group,[]))
	borrowed=0
	for idx:int in ready.keys():
		if not queued.has(idx):ready.erase(idx)
		else:borrowed+=int(Paths.BYTES[idx])
	if staged and not queued.has(staged_index):
		staged = null
		staged_index = -1

func _remember(idx:int,asset:Resource)->void:
	if asset==null:failed+=1;return
	var size:=int(Paths.BYTES[idx])
	if ready.has(idx) or borrowed+size>BUDGET:return
	ready[idx]=asset
	borrowed+=size

func _start() -> void:
	if read == queued.size() and not staged:
		return
	var allowance := STEPS
	var deadline := Time.get_ticks_usec() + TIME_SLICE_US
	while allowance > 0 and Time.get_ticks_usec() < deadline:
		if staged:
			allowance -= 1
			if not staged.prepare_plane():
				failed += 1
			elif staged.is_decoded():
				_remember(staged_index, staged)
			else:
				continue
			staged = null
			staged_index = -1
			continue
		if read == queued.size():
			break
		var idx := queued[read]
		read += 1
		if ready.has(idx) or borrowed + int(Paths.BYTES[idx]) > BUDGET:
			continue
		var path: String = Paths.PATHS[idx]
		var asset := ResourceLoader.get_cached_ref(path)
		if asset:
			found += 1
		else:
			requests += 1
			allowance -= 1
			asset = load(path)
		if asset is Pigments and not (asset as Pigments).is_decoded():
			staged_index = idx
			staged = asset
		else:
			_remember(idx, asset)

func clear() -> void:
	_select("", 0)
	until_check = 0.0
	last_frame = -1
