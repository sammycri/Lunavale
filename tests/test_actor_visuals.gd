extends SceneTree
## Resource/catalog contracts, not a substitute for artistic animation review.
const Npcs = preload("res://scripts/npc_visual_catalog.gd")
const Enemies = preload("res://scripts/enemy_visual_catalog.gd")
const HeroActions = preload("res://scripts/hero_action_catalog.gd")
const HeroTools = preload("res://scripts/hero_tool_catalog.gd")
const Content = preload("res://scripts/content.gd")
var failures: Array[String] = []
var checks := 0
var images: Dictionary = {}
var npc_identities: Dictionary = {}

func _initialize() -> void:
	_run.call_deferred()

func _check(condition: bool, message: String) -> void:
	checks += 1
	if not condition: failures.append(message)

func _run() -> void:
	_check(Content.NPCS.size() == 24, "Expected 24 original villagers")
	for npc: Dictionary in Content.NPCS:
		_validate(Npcs, str(npc.id), true)
		_check(bool(Npcs.visual(npc.id).get("directions_complete",false)), "Every villager has four original directions: " + str(npc.id))
	_validate(Npcs, "hero", false)
	_validate(HeroActions, "hero_attack", false)
	_validate_directions(HeroActions, "hero_attack", false)
	_check(HeroActions.visual("hero_attack").source_height == 215, "Sword scale references body height; raised sword may exceed it")
	for id: String in HeroTools.VISUALS:
		_validate(HeroTools,id,false)
		_check(HeroTools.visual(id).source_height == 215, "Tool scale references body instead of raised equipment: " + id)
	for id: String in ["slime", "bat", "crystal_crab", "guardian"]:
		_validate(Enemies, id, false)
	for id: String in ["hero", "rony", "clovis"]:
		_validate_directions(Npcs, id)
	for catalog in [Npcs, Enemies, HeroActions, HeroTools]:
		_check(catalog.visual("missing_actor").is_empty(), "Unknown ID does not borrow another actor's appearance")
		_check(catalog.frame_rect("missing_actor").size == Vector2i.ZERO, "Unknown ID has an empty source rectangle")
		_check(catalog.draw_size("missing_actor") == Vector2.ZERO, "Unknown ID has no draw size")
		_check(catalog.frame_indices("missing_actor").is_empty(), "Unknown ID has no animation cycle")
		_check(catalog.animation_frame("missing_actor", "down", 3.0, true) == 0, "Unknown ID animation safe fallback")
	_check(Enemies.animation_frame("bat", "down", 0.0, false) != Enemies.animation_frame("bat", "down", 0.1, false), "Hovering bat still beats its wings")
	_validate_cache_release()
	if failures.is_empty():
		print("PASS: %d actor visual checks; 24 distinct NPC identities, hero, 4 enemies, actual frame pixels, PNG alpha, bounds, scale and direction contracts." % checks)
		quit(0)
	else:
		for failure: String in failures: push_error(failure)
		print("FAIL: %d of %d actor visual checks" % [failures.size(), checks])
		quit(1)

func _validate(catalog, id: String, require_unique_identity: bool) -> void:
	var visual: Dictionary = catalog.visual(id)
	_check(not visual.is_empty(), "Actor is registered: " + id)
	if visual.is_empty(): return
	_check(FileAccess.file_exists(visual.path), "Actor PNG exists: " + id)
	if not FileAccess.file_exists(visual.path): return
	if not images.has(visual.path):
		var loaded := Image.load_from_file(ProjectSettings.globalize_path(visual.path))
		_check(loaded != null and not loaded.is_empty(), "Decodable PNG: " + str(visual.path))
		if loaded == null or loaded.is_empty(): return
		images[visual.path] = loaded
		_check(loaded.detect_alpha() != Image.ALPHA_NONE, "Image has real transparency: " + str(visual.path))
	var source: Image = images[visual.path]
	var source_bounds := Rect2i(Vector2i.ZERO, source.get_size())
	_check(visual.frames.size() >= 6, "At least six drawn frames: " + id)
	_check(float(visual.fps) >= 6.0 and float(visual.fps) <= 24.0, "Sensible frame rate: " + id)
	_check(float(visual.source_height) > 0, "Stable reference scale: " + id)
	var frame_hashes: Dictionary = {}
	for index in range(visual.frames.size()):
		var rect: Rect2i = catalog.frame_rect(id, index)
		_check(rect.has_area() and source_bounds.encloses(rect), "Source rectangle in image: %s/%d" % [id, index])
		if not rect.has_area() or not source_bounds.encloses(rect): continue
		var frame := source.get_region(rect)
		_check(frame.get_used_rect().has_area(), "Frame contains drawn pixels: %s/%d" % [id, index])
		var hashing := HashingContext.new()
		hashing.start(HashingContext.HASH_SHA256)
		hashing.update(frame.get_data())
		var fingerprint := hashing.finish().hex_encode()
		frame_hashes[fingerprint] = true
		var size: Vector2 = catalog.draw_size(id, index, 36.0)
		_check(size.x > 0 and size.y > 0, "Nonempty draw size: %s/%d" % [id, index])
		_check(is_equal_approx(size.x / rect.size.x, size.y / rect.size.y), "Undistorted aspect ratio: %s/%d" % [id, index])
		_check(is_equal_approx(size.y / rect.size.y, 36.0 / float(visual.source_height)), "Same source scale across animation: %s/%d" % [id, index])
		if visual.has("pivots"):
			_check(visual.pivots.size() == visual.frames.size(), "Every frame has its actor pivot: " + id)
			var pivot: Array = visual.pivots[index]
			_check(float(pivot[0]) >= 0.0 and float(pivot[0]) <= rect.size.x and float(pivot[1]) >= 0.0 and float(pivot[1]) <= rect.size.y, "Pivot remains inside source bounds: %s/%d" % [id,index])
		if index == 0 and require_unique_identity:
			_check(not npc_identities.has(fingerprint), "NPC has unique source pixels, without reuse: " + id)
			npc_identities[fingerprint] = id
	_check(frame_hashes.size() >= 6, "Cycle has six distinct pixel frames: " + id)
	if id == "hero_attack" or HeroTools.VISUALS.has(id):
		_check(catalog.animation_frame(id,"down",50.0,true) == 5, "Action stops on final pose instead of looping: " + id)
	_check(catalog.frame_rect(id, visual.frames.size()) == catalog.frame_rect(id, 0), "Frame index wraps: " + id)
	for direction: String in ["down", "up", "left", "right"]:
		var indices: Array = catalog.frame_indices(id, direction)
		_check(indices.size() >= 6, "Direction has a renderable cycle: %s/%s" % [id, direction])
		for index in indices:
			_check(int(index) >= 0 and int(index) < visual.frames.size(), "Direction references a valid frame: %s/%s" % [id, direction])
		var seen: Dictionary = {}
		for tick in range(indices.size()):
			var index: int = catalog.animation_frame(id, direction, (float(tick) + 0.25) / float(visual.fps), true)
			seen[index] = true
			_check(index in indices, "Animation stays in direction cycle: %s/%s" % [id, direction])
		_check(seen.size() >= 6, "Animation advances through all poses: %s/%s" % [id, direction])
		_check(catalog.animation_frame(id, direction, 9.0, false) in indices, "Idle stays in direction cycle: %s/%s" % [id, direction])
	if bool(visual.get("directions_complete", false)) and id not in ["hero", "rony", "clovis"]:
		_validate_directions(catalog, id)

func _validate_directions(catalog, id: String, flag_required: bool = true) -> void:
	var visual: Dictionary = catalog.visual(id)
	if flag_required: _check(bool(visual.get("directions_complete", false)), "Four real directions registered: " + id)
	var all_indices: Dictionary = {}
	for direction: String in ["down", "up", "left", "right"]:
		_check(visual.get("direction_frames", {}).has(direction), "Direction has dedicated art: %s/%s" % [id, direction])
		for index in catalog.frame_indices(id, direction):
			_check(not all_indices.has(index), "Direction does not reuse another direction's frames: %s/%s" % [id, direction])
			all_indices[index] = true
	_check(all_indices.size() >= 24, "Four directions have at least 24 distinct frame references: " + id)

func _validate_cache_release() -> void:
	var art := ArtLibrary.new()
	var motion: Script=load("res://scripts/actor_motion_catalog.gd")
	var hero_paths: Dictionary={}
	for state: Dictionary in motion.visual("hero").get("states",{}).values():
		for clip: Dictionary in state.values():
			for frame: Dictionary in clip.get("frames",[]):
				var path: String=frame.get("path",clip.get("path",""))
				if not path.is_empty(): hero_paths[path]=true
	_check(not hero_paths.is_empty(),"Native hero motion sheets exist before cache validation")
	var required_paths: Array=hero_paths.keys()
	for id: String in ["celia","bento","iara"]: required_paths.append(Npcs.visual(id).path)
	var missing_import:=false
	for path: String in required_paths:
		var imported:=FileAccess.file_exists(path+".import")
		_check(imported,"Run Godot --editor --import before cache tests: "+path)
		if not imported: missing_import=true
	if missing_import: return
	# Simulate a previously warmed legacy cache. A region transfer must release
	# the obsolete baked-equipment sheets rather than retain both generations.
	var obsolete_ids: Array=["hero","hero_attack"]+HeroTools.VISUALS.keys()
	var obsolete_paths: Dictionary={}
	for id: String in obsolete_ids:
		obsolete_paths[art.actor_catalog(id).visual(id).path]=true
		art.actor_texture(id,0)
	art.prepare_actors(["celia","bento"])
	for path: String in obsolete_paths:
		_check(not art.textures.has(path),"Unused baked character/equipment sheet is evicted: "+path)
	for key: String in art.actor_frames:
		_check(key.get_slice(":",0) not in obsolete_ids,"Unused baked character frame is evicted: "+key)
	for id: String in ["celia","bento"]:
		var catalog:=art.actor_catalog(id)
		for index in range(catalog.visual(id).frames.size()):
			_check(art.actor_frames.has("%s:%d" % [id,index]),"Current legacy NPC frames are preloaded: %s/%d" % [id,index])
			var texture: AtlasTexture=art.actor_texture(id,index)
			_check(texture!=null and texture.atlas!=null,"Cached NPC frame owns its decoded sheet: %s/%d" % [id,index])
	var retained_hero_textures: Dictionary={}
	for path: String in hero_paths:
		_check(art.textures.has(path) and art.textures[path]!=null,"Native hero sheet preloaded: "+path)
		retained_hero_textures[path]=art.textures.get(path)
	var celia_frame: WeakRef=weakref(art.actor_texture("celia",0))
	var bento_frame: WeakRef=weakref(art.actor_texture("bento",0))
	var previous_sheets: Dictionary={}
	for path: String in [Npcs.visual("celia").path,Npcs.visual("bento").path]:
		previous_sheets[path]=weakref(art.textures[path])
	art.prepare_actors(["iara"])
	for key: String in art.actor_frames:
		_check(key.get_slice(":",0)=="iara","Map change keeps only destination legacy NPC frames: "+key)
	_check(celia_frame.get_ref()==null and bento_frame.get_ref()==null,"Previous-map NPC frame objects are actually released")
	for path: String in previous_sheets:
		_check(not art.textures.has(path),"Previous-map NPC source leaves cache: "+path)
		_check(previous_sheets[path].get_ref()==null,"Previous-map NPC source has no remaining strong reference: "+path)
	for path: String in retained_hero_textures:
		_check(art.textures.get(path)==retained_hero_textures[path],"Native hero texture identity survives map transfer: "+path)
	for index in range(Npcs.visual("iara").frames.size()):
		_check(art.actor_frames.has("iara:%d" % index),"Destination NPC fully preloaded: iara/%d" % index)
