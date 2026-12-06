class_name ArtLibrary
extends RefCounted
## Shared texture cache. Atlas regions keep sprite identity out of simulation.
var textures: Dictionary = {}
var frames: Dictionary = {}
var manifest: Dictionary = {}
const NpcCatalog = preload("res://scripts/npc_visual_catalog.gd")
const HeroActions = preload("res://scripts/hero_action_catalog.gd")
const HeroTools = preload("res://scripts/hero_tool_catalog.gd")
const SemanticActions = preload("res://scripts/semantic_motion.gd")
var actor_frames: Dictionary = {}
var enemy_catalog: Script
var motion_catalog: Script
var equipment := EquipmentVisuals.new()

func motion_sample(id: String, state: String, direction: String, phase: float) -> Dictionary:
	if motion_catalog == null and ResourceLoader.exists("res://scripts/actor_motion_catalog.gd"):
		motion_catalog = load("res://scripts/actor_motion_catalog.gd")
	if motion_catalog != null:
		return motion_catalog.sample(id,state,direction,phase)
	return {}

func motion_texture(path: String) -> Texture2D:
	if not textures.has(path): textures[path] = load(path)
	return textures[path]

const CHARACTER_RECTS := {"hero_idle":[94,61,129,229],"walk_a":[411,68,131,237],"walk_b":[713,67,130,239],"back":[1033,61,126,230],"left":[81,365,142,240],"right":[406,366,138,239],"rony":[679,366,204,240],"clovis":[955,327,277,288],"elder":[74,670,169,274],"botanist":[384,639,164,309],"smith":[669,637,230,312],"fisher":[1005,645,198,306],"slime":[95,1039,128,150],"bat":[361,1026,226,141],"crystal_crab":[678,999,214,208],"guardian":[1016,991,167,219]}
const HOME_RECTS := {"home_0":[97,68,467,487],"home_1":[699,68,469,484],"home_2":[97,641,520,519],"lume":[861,897,125,206]}
const CHARACTERS := "res://assets/art/characters_atlas_v1.png"
const HOMES := "res://assets/art/homes_lume_atlas_v1.png"

func _init() -> void:
	manifest = JSON.parse_string(FileAccess.get_file_as_string("res://assets/art/manifest.json"))

func get_texture(key: String) -> Texture2D:
	# The manifest also describes scenery exclusive to earlier layouts.
	# Resolve a sprite when a caller needs it, sharing the atlas if cached.
	if frames.has(key): return frames[key]
	if CHARACTER_RECTS.has(key): return _frame(key, CHARACTERS, CHARACTER_RECTS[key])
	if HOME_RECTS.has(key): return _frame(key, HOMES, HOME_RECTS[key])
	if not textures.has(key) and manifest.has(key):
		var path: String = manifest[key].get("path","")
		if path.ends_with(".png"): textures[key] = load(path)
	return textures.get(key)

func _frame(key: String, source: String, coords: Array) -> Texture2D:
	var texture := AtlasTexture.new()
	texture.atlas = load(source)
	texture.region = Rect2(coords[0],coords[1],coords[2],coords[3])
	texture.filter_clip = true
	frames[key] = texture
	return texture

func actor_catalog(id: String) -> Script:
	if id == "hero_attack": return HeroActions
	if not HeroTools.visual(id).is_empty(): return HeroTools
	if not NpcCatalog.visual(id).is_empty(): return NpcCatalog
	if enemy_catalog == null and ResourceLoader.exists("res://scripts/enemy_visual_catalog.gd"):
		enemy_catalog = load("res://scripts/enemy_visual_catalog.gd")
	return enemy_catalog

func actor_texture(id: String, index: int) -> Texture2D:
	var key := "%s:%d" % [id,index]
	if actor_frames.has(key): return actor_frames[key]
	var catalog := actor_catalog(id)
	if catalog == null: return get_texture(id)
	var data: Dictionary = catalog.visual(id)
	if data.is_empty(): return get_texture(id)
	var path: String = data.path
	if not textures.has(path): textures[path] = load(path)
	var texture := AtlasTexture.new()
	texture.atlas = textures[path]
	texture.region = Rect2(catalog.frame_rect(id,index))
	texture.filter_clip = true
	actor_frames[key] = texture
	return texture

func prepare_actors(ids: Array, active_sheets: Dictionary = {}) -> void:
	# Keep current residents and the protagonist. Modern actors preload their
	# native motion sheets; the unused, baked-in weapon sheets are never retained.
	var keep := ids.duplicate()
	if "hero" not in keep: keep.append("hero")
	if motion_catalog == null:
		motion_catalog = load("res://scripts/actor_motion_catalog.gd")
	var keep_paths: Dictionary = active_sheets.duplicate()
	var legacy_ids: Array = []
	# Mineral sources are part of the active physical/draw profile. Preload their
	# small native PNGs on region changes instead of loading them on first impact.
	for kind: String in ResourceGeometry.KINDS:
		var mineral:=ResourceGeometry.render_profile(kind)
		if not mineral.is_empty(): keep_paths[str(mineral.source)]=true
	for id in keep:
		for path: String in SemanticActions.paths(str(id)): keep_paths[path]=true
		var motion: Dictionary = motion_catalog.visual(str(id))
		if not motion.is_empty():
			for state: Dictionary in motion.get("states",{}).values():
				for clip: Dictionary in state.values():
					for frame: Dictionary in clip.get("frames",[]):
						var path: String = frame.get("path",clip.get("path",""))
						if not path.is_empty(): keep_paths[path] = true
			continue
		legacy_ids.append(id)
		var catalog := actor_catalog(str(id))
		if catalog == null: continue
		var data: Dictionary = catalog.visual(str(id))
		if data.is_empty(): continue
		keep_paths[data.path] = true
	for key in actor_frames.keys():
		if str(key).get_slice(":",0) not in legacy_ids: actor_frames.erase(key)
	for path in textures.keys():
		if str(path).begins_with("res://assets/art/") and not keep_paths.has(path):
			textures.erase(path)
	for path: String in keep_paths:
		motion_texture(path)
	for id in legacy_ids:
		var catalog := actor_catalog(str(id))
		if catalog == null: continue
		var data: Dictionary = catalog.visual(str(id))
		if data.is_empty(): continue
		for frame in range(data.frames.size()): actor_texture(str(id),frame)
