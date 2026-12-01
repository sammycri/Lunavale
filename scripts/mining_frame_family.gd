extends "res://scripts/review/mining_family.gd"
## Loads signed pixel-art draw commands with their actor-relative registration.
## Gameplay clock and captured intent remain the shared mining-family contract.

const East = preload("res://scripts/mining_frame_east.gd")
const EastSmall = preload("res://scripts/mining_frame_recipes/east.gd")
const EastLarge = preload("res://scripts/mining_frame_recipes/east_large.gd")
const SouthwestSmall = preload("res://scripts/mining_frame_recipes/southwest.gd")
const West = preload("res://scripts/mining_frame_west.gd")
const WestReach = preload("res://scripts/mining_frame_west_reach.gd")
const WestSeed = preload("res://scripts/mining_frame_recipes/west_large.gd")
const North = preload("res://scripts/mining_frame_recipes/north.gd")
const NorthLarge = preload("res://scripts/mining_frame_recipes/north_large.gd")
const NorthDeep = preload("res://scripts/mining_frame_recipes/north_deep.gd")
const Northwest = preload("res://scripts/mining_frame_northwest.gd")
const NorthwestSmall = preload("res://scripts/mining_frame_recipes/northwest.gd")
const NorthwestRates = preload("res://scripts/mining_frame_recipes/northwest_rates.gd")
const NorthwestLargeCorridor = preload("res://scripts/mining_frame_recipes/northwest_large.gd")
const NorthwestLargeExtreme = preload("res://scripts/mining_frame_recipes/northwest_extreme.gd")
const NorthwestLargeRight = preload("res://scripts/mining_frame_recipes/northwest_right.gd")
const NorthwestEdge = preload("res://scripts/mining_frame_northwest_edge.gd")
const NorthwestFront = preload("res://scripts/mining_frame_northwest_front.gd")
const NorthwestWindup = preload("res://scripts/mining_frame_northwest_windup.gd")
const Northeast = preload("res://scripts/mining_frame_northeast.gd")
const NortheastWindup = preload("res://scripts/mining_frame_recipes/northeast_windup.gd")
const NortheastSmallImpact = preload("res://scripts/mining_frame_recipes/northeast_small_impact.gd")
const NortheastReach = preload("res://scripts/mining_frame_recipes/northeast_reach.gd")
const NortheastSupplement = preload("res://scripts/mining_frame_northeast_supplement.gd")
const NortheastBackLeft = preload("res://scripts/mining_frame_recipes/northeast_back_left.gd")
const Southeast = preload("res://scripts/mining_frame_recipes/southeast.gd")
const South = preload("res://scripts/mining_frame_south.gd")
const SouthSmall = preload("res://scripts/mining_frame_recipes/south.gd")
const Southwest = preload("res://scripts/mining_frame_southwest.gd")
const Grid = preload("res://scripts/world_grid.gd")
const CellSelector = preload("res://scripts/mining_cell_selector.gd")
const Contact = preload("res://scripts/mining_frame_contact.gd")
const BRANCHES := ["free", "admitted"]
const MAX_FRAMES := 32
const MAX_COMMANDS := 24

var _frame_sets: Dictionary = {}
var _active_frames: Array = []
var _heads: Dictionary = {}
var _active_head: Dictionary = {}
var _cardinal_projection: Dictionary = {}
var _cardinal_solver: GDScript
var _east: Dictionary = {}
var _east_offset := Vector2.ZERO
var _east_small_bounds := Rect2()
var _east_large_bounds := Rect2()
var _east_large_reach := Vector3i.ZERO
var _west: Dictionary = {}
var _west_cell := Vector2i.ZERO
var _west_pose_cell := Vector2i.ZERO
var _west_active := false
var _west_follow_checked := false
var _west_follow := false
var _west_follow_pixels := 0
var _west_follow_y := 0
var _west_last_diagonal := Vector2.ZERO
var _west_follow_limit := 1
var _west_cuff_body := ""
var _west_surface: Dictionary = {}
var _west_registration: Dictionary = {}
var _west_reach: Dictionary = {}
var _west_seed_data: Dictionary = {}
var _west_seed_reach: Dictionary = {}
var _west_recovery: Dictionary = {}
var _gameplay_contact := -1.0
var _north_follow_ready := false
var _north_follow_size := Vector2i.ZERO
var _north_crystal_shift := Vector2.ZERO
var _north_crystal_deep := -1
var _north_short_preparation := 0
var _north_large_plan := -1
var _north_large_prep := 0
var _north_windup: Array = []
var _north_contact_bounds := Rect2()
var _northwest: Dictionary = {}
var _northwest_variants: Dictionary = {}
var _northwest_plan: Dictionary = {}
var _northwest_contact_bounds := Rect2()
var _northwest_small := Vector3i.ZERO
var _northwest_rate: Dictionary = {}
var _northwest_rates_ready := false
var _northwest_large_corridor: Dictionary = {}
var _northwest_large_corridor_ready := false
var _northwest_large_extreme: Dictionary = {}
var _northwest_large_extreme_ready := false
var _northwest_large_right: Dictionary = {}
var _northwest_large_right_ready := false
var _northwest_small_bounds := Rect2()
var _northwest_w03_ready := false
var _northwest_windup_ready := false
var _northwest_w03_reach := 0
var _northwest_front_ready := false
var _northwest_front_angle := 0
var _northwest_grips: Dictionary = {}
var _northeast: Dictionary = {}
var _northeast_variants: Dictionary = {}
var _northeast_plan: Dictionary = {}
var _northeast_windup: Dictionary = {}
var _northeast_windup_options: Array[Dictionary] = []
var _northeast_windup_selected := false
var _northeast_small_impact: Dictionary = {}
var _northeast_small_impact_options: Array[Dictionary] = []
var _northeast_small_impact_bounds := Rect2()
var _northeast_reach_ready := false
var _northeast_supplement_ready := false
var _northeast_reach: Array = []
var _northeast_contact_bounds := Rect2()
var _northeast_back_turn := 0.0
var _northeast_back_left := Vector2.ZERO
var _admitted_follow_checked := false
var _southeast_follow := Vector2.ZERO
var _southeast_small_preparation := Vector2.ZERO
var _southeast_cuffs_ready := false
var _south_cuff_ready := false
var _south_follow := false
var _south_reach := Vector2.ZERO
var _south_small_bounds := Rect2()
var _south_large_bounds := Rect2()
var _south_large_deep := -1
var _southwest_follow := false
var _southwest_copper_extension_ready := false
var _southwest_reach := Vector2.ZERO
var _southwest_contact_bounds := Rect2()

func configure_family(raw: Dictionary, resolver: Callable, require_approved: bool = false) -> Dictionary:
	if _family_ready or _captured:
		return _invalid("already_configured")
	if raw.get("schema_version") != 4 or raw.get("schema") != "mining_frame_family" or not _nonempty(raw.get("family_id")):
		return _invalid("invalid_frame_family_schema")
	if raw.get("body_height") != BODY_HEIGHT or raw.get("duration_ms") != 475:
		return _invalid("invalid_frame_family_clock")
	var approval: Variant = raw.get("review_status")
	if approval not in ["pending", "approved"] or (require_approved and approval != "approved"):
		return _invalid("frame_family_not_approved")
	if not resolver.is_valid() or not raw.get("textures") is Dictionary or not raw.get("directions") is Dictionary:
		return _invalid("invalid_frame_family_sources")
	var directions: Dictionary = raw.directions
	if directions.is_empty() or (require_approved and not _exact_keys(directions, DIRECTIONS)):
		return _invalid("incomplete_frame_family")
	var decoded: Dictionary = {}
	var sources: Dictionary = {}
	for direction: Variant in directions:
		if direction not in DIRECTIONS or not directions[direction] is Dictionary:
			return _invalid("invalid_frame_direction")
		var tiers: Variant = directions[direction].get("tiers")
		if not tiers is Dictionary or not _exact_keys(tiers, TIERS):
			return _invalid("incomplete_frame_tiers:" + direction)
		var contact := roundi(float(timing(direction).contact_seconds) * 1000)
		if directions[direction].get("contact_ms") != contact:
			return _invalid("invalid_frame_contact:" + direction)
		for tier: String in TIERS:
			var branches: Variant = tiers[tier]
			if not branches is Dictionary or not _exact_keys(branches, BRANCHES):
				return _invalid("incomplete_frame_branches:" + direction + "/" + tier)
			var pair: Dictionary = {}
			for branch: String in BRANCHES:
				var frames := _read_frames(branches[branch], contact, raw.textures, sources)
				if frames.is_empty():
					return _invalid("invalid_frame_branch:" + direction + "/" + tier + "/" + branch)
				pair[branch] = frames
			decoded[direction + "/" + tier] = pair
	var loaded := _read_textures(raw.textures, sources, resolver)
	if not loaded.valid:
		return loaded
	_frame_sets = decoded
	_textures = loaded.textures
	_profile = raw.duplicate(true)
	_family_id = str(raw.family_id)
	_family_ready = true
	return {"valid":true, "reason_code":"", "family_id":_family_id, "directions":directions.size(), "tiers":TIERS.size()}

static func _read_textures(authority: Dictionary, sources: Dictionary, resolver: Callable) -> Dictionary:
	if sources.size() != authority.size():
		return _invalid("unused_frame_texture")
	var textures: Dictionary = {}
	for path: String in sources:
		var descriptor: Dictionary = authority[path]
		var texture: Variant = resolver.call(path)
		var checked := source_check(path, str(descriptor.get("sha256", "")),
			str(descriptor.get("pixel_sha256", "")), texture, OS.has_feature("template"))
		if not checked.valid:
			return _invalid("frame_texture:" + str(checked.reason_code) + ":" + path)
		if texture.get_size() != sources[path]:
			return _invalid("frame_texture_size:" + path)
		textures[path] = texture
	return {"valid":true, "textures":textures}

func configure_east(raw: Dictionary, resolver: Callable) -> Dictionary:
	if not _family_ready or _captured or not _east.is_empty() or _profile.directions.has("right"):
		return _invalid("east_configuration_conflict")
	if raw.get("schema") != "mining_east_pose_variants01" or raw.get("direction") != "right" \
		or raw.get("contact_ms") != 140 or raw.get("duration_ms") != 475 or raw.get("branch_applies_to") != BRANCHES \
		or raw.get("review_status") != "pending" or not East.valid_recipe(raw.get("recipe")):
		return _invalid("invalid_east_recipe")
	if not resolver.is_valid() or not raw.get("textures") is Dictionary or not raw.get("tiers") is Dictionary \
		or not _exact_keys(raw.tiers, TIERS) or not raw.textures.get(East.BRIDGE) is Dictionary \
		or raw.textures[East.BRIDGE].get("size") != [64.0, 64.0]:
		return _invalid("invalid_east_sources")
	var rows: Dictionary = {}
	var sources: Dictionary = {East.BRIDGE:Vector2(64,64)}
	for tier: String in TIERS:
		var record: Variant = raw.tiers[tier]
		if not record is Dictionary or not record.get("common_frames") is Array or record.common_frames.size() != 4 \
			or not record.get("contact_by_band") is Dictionary or not _exact_keys(record.contact_by_band, East.BANDS):
			return _invalid("incomplete_east_tier:" + tier)
		var bands: Dictionary = {}
		for band: String in East.BANDS:
			var variant: Variant = record.contact_by_band[band]
			if not variant is Dictionary or variant.get("semantic_offset") != CellSelector.EAST_OFFSETS[band]:
				return _invalid("east_semantic_offset:" + tier + "/" + band)
			var frames: Array = record.common_frames.duplicate()
			frames.insert(2, variant.get("frame"))
			var decoded := _read_frames(frames, 140, raw.textures, sources)
			var head := Contact.decode_head(variant.get("head"), raw.textures)
			if decoded.is_empty() or head.is_empty() or not _matches_contact_command(head, decoded, 140):
				return _invalid("east_frame_or_head:" + tier + "/" + band)
			bands[band] = {"frames":decoded, "head":head}
		rows[tier] = bands
	var loaded := _read_textures(raw.textures, sources, resolver)
	if not loaded.valid:
		return loaded
	_textures.merge(loaded.textures)
	_east = rows
	return {"valid":true,"reason_code":"","bands":East.BANDS.size(),"tiers":TIERS.size()}

func configure_west(raw: Dictionary, resolver: Callable) -> Dictionary:
	if not _family_ready or _captured or not _west.is_empty() or _profile.directions.has("left"):
		return _invalid("west_configuration_conflict")
	if raw.get("schema") != "mining_west_pose_variants01" or raw.get("direction") != "left" \
		or raw.get("contact_ms") != 140 or raw.get("duration_ms") != 475 or raw.get("branch_applies_to") != BRANCHES \
		or raw.get("review_status") != "pending" or not West.valid_recipe(raw.get("recipe")):
		return _invalid("invalid_west_recipe")
	if not resolver.is_valid() or not raw.get("textures") is Dictionary or not raw.get("tiers") is Dictionary \
		or not _exact_keys(raw.tiers, TIERS):
		return _invalid("invalid_west_sources")
	var rows: Dictionary = {}
	var sources: Dictionary = {}
	for tier: String in TIERS:
		var record: Variant = raw.tiers[tier]
		if not record is Dictionary:
			return _invalid("incomplete_west_tier:" + tier)
		var frames := _read_frames(record.get("frames"), 140, raw.textures, sources)
		var head := Contact.decode_head(record.get("head"), raw.textures)
		if frames.is_empty() or head.is_empty() or not _matches_contact_command(head, frames, 140):
			return _invalid("west_frame_or_head:" + tier)
		rows[tier] = {"frames":frames, "head":head}
	var cuff: Dictionary = raw.recipe.get("cuff_body",{})
	if not cuff.is_empty():
		var path: String = cuff.path
		sources[path] = Vector2(64,64)
		for variant: Dictionary in rows.values():
			var contact_frame: Dictionary = variant.frames.filter(func(frame: Dictionary) -> bool: return frame.start_ms == 140).front()
			var base_bodies: Array = contact_frame.commands.filter(func(command: Dictionary) -> bool:
				return command.kind == "body" and command.depth == 0 and command.path == West.BODY \
					and command.source == Rect2(0,0,64,64))
			if base_bodies.size() != 1:
				return _invalid("west_cuff_body_base")
	var loaded := _read_textures(raw.textures, sources, resolver)
	if not loaded.valid:
		return loaded
	_textures.merge(loaded.textures)
	_west = rows
	_west_cuff_body = str(cuff.get("path",""))
	_west_follow_limit = int(raw.recipe.follow.get("max_follow_pixels",1))
	_west_surface = West.surface_binding(raw.recipe.follow)
	var diagonal: Array = raw.recipe.follow.get("last_diagonal",[0,0])
	_west_last_diagonal = Vector2(diagonal[0],diagonal[1])
	return {"valid":true,"reason_code":"","tiers":TIERS.size()}

func configure_west_reach(resolver: Callable) -> Dictionary:
	if not _family_ready or _captured or _west.is_empty() or not _west_registration.is_empty():
		return _invalid("west_reach_configuration_conflict")
	var registration := WestReach.registration()
	if registration.is_empty():
		return _invalid("west_reach_registration")
	var sizes := {}
	for path: String in WestReach.TEXTURES:
		sizes[path] = WestReach.TEXTURES[path].size
	var loaded := _read_textures(WestReach.TEXTURES,sizes,resolver)
	if not loaded.valid:
		return loaded
	_textures.merge(loaded.textures)
	_west_registration = registration
	return {"valid":true}

func configure_west_seed(resolver: Callable) -> bool:
	if not _family_ready or _captured or not _west_seed_data.is_empty():
		return false
	var source := WestSeed.load_assets(resolver)
	if source.is_empty():
		return false
	_west_seed_data = source.data
	_textures.merge(source.textures)
	return true


func choose_west_seed(geometry: Dictionary, cell: Vector2i, observer: RefCounted, resolver: Callable) -> void:
	if not _west_active or not _captured or cell!=_west_cell or _west_seed_data.is_empty() \
		or not _west_reach.is_empty() or _west_follow or _active_head.is_empty():
		return
	var feet: Vector2 = _intent.origin
	var resolved := resolve(phase_for_elapsed(contact_seconds()),feet,BODY_HEIGHT,_direction,int(_intent.tier),str(_intent.region))
	if resolved.get("valid",false):
		_west_seed_reach = WestSeed.choose(resolved.prepared,_active_head,geometry,cell,_west_seed_data,observer,resolver)


func choose_west_follow(geometry: Dictionary, observer: RefCounted, resolver: Callable) -> bool:
	if not _west_active or not _captured or _west_follow_checked:
		return false
	_west_follow_checked = true
	if _active_head.is_empty() or not geometry.get("valid",false) or not West.matches_surface(geometry,_west_surface):
		return false
	var feet: Vector2 = _intent.origin
	var contact := resolve(phase_for_elapsed(contact_seconds()), feet, BODY_HEIGHT, _direction, int(_intent.tier), str(_intent.region))
	if not contact.valid:
		return false
	var pose: Dictionary = contact.prepared
	var before: Dictionary = observer.evaluate(pose, _active_head, geometry, feet.y, resolver)
	if before.get("reason_code") != West.NO_CONTACT:
		return false
	for distance: int in range(1,_west_follow_limit+1):
		var net_x: float = float(pose.get("west_lattice_x",0.0)) - distance
		var cuff := _west_cuff_body if net_x == -3.0 else ""
		if net_x < -2.0 and cuff.is_empty():
			break
		var translated := West.translated(pose,Vector2.LEFT*distance,cuff)
		var after: Dictionary = observer.evaluate(translated,_active_head,geometry,feet.y,resolver)
		if after.get("witness",false):
			_west_follow = true
			_west_follow_pixels = distance
			return true
		if after.get("reason_code") != West.NO_CONTACT:
			return false
	var candidate: Vector2 = _west_last_diagonal
	if candidate == Vector2.ZERO:
		return false
	var translated := West.translated(pose,candidate,_west_cuff_body)
	var after: Dictionary = observer.evaluate(translated,_active_head,geometry,feet.y,resolver)
	if not after.get("witness",false):
		return after.get("reason_code") == West.NO_CONTACT and _choose_west_reach(pose,geometry,observer,resolver)
	_west_follow = true
	_west_follow_pixels = int(-candidate.x)
	_west_follow_y = int(candidate.y)
	return true

func _choose_west_reach(pose: Dictionary, geometry: Dictionary, observer: RefCounted, resolver: Callable) -> bool:
	if _west_registration.is_empty():
		return false
	_west_reach = WestReach.choose(pose,_active_head,geometry,_west_cell,_west_registration.options,observer,resolver)
	if _west_reach.is_empty():
		return false
	var handle: Dictionary = pose.commands[0]
	_west_recovery = {"origin":Vector2(handle.origin)+Vector2(_west_reach.shift),
		"rotation":float(handle.rotation)+float(_west_reach.turn)}
	return true

func configure_northwest(raw: Dictionary, resolver: Callable) -> Dictionary:
	if not _family_ready or _captured or not _northwest.is_empty() or _profile.directions.has("up_left"):
		return _invalid("northwest_configuration_conflict")
	if raw.get("schema") != "mining_northwest_pose_variants01" or raw.get("direction") != "up_left" \
		or raw.get("contact_ms") != 140 or raw.get("duration_ms") != 475 or raw.get("review_status") != "pending" \
		or not Northwest.valid_recipe(raw.get("recipe"),raw.get("selection")):
		return _invalid("invalid_northwest_recipe")
	if not resolver.is_valid() or not raw.get("textures") is Dictionary or not raw.get("tiers") is Dictionary \
		or not _exact_keys(raw.tiers,TIERS) or not raw.get("body_variants_by_key") is Dictionary:
		return _invalid("invalid_northwest_sources")
	var rows: Dictionary = {}
	var sources: Dictionary = {}
	for tier: String in TIERS:
		var record: Variant = raw.tiers[tier]
		if not record is Dictionary or not record.get("frames") is Array:
			return _invalid("incomplete_northwest_tier:" + tier)
		var values: Array = []
		var grips: Dictionary = {}
		for raw_frame: Variant in record.frames:
			if not raw_frame is Dictionary or not raw_frame.get("frame") is Dictionary:
				return _invalid("northwest_frame_shape:" + tier)
			var grip := _read_northwest_grip(raw_frame)
			if grip.is_empty():
				return _invalid("northwest_grip:" + tier)
			values.append(raw_frame.frame)
			grips[int(raw_frame.frame.get("start_ms", -1))] = grip
		var frames := _read_frames(values,140,raw.textures,sources)
		var head := Contact.decode_head(record.get("head_at_base_rotation"),raw.textures)
		if frames.size() != 5 or head.is_empty() or not _matches_contact_command(head,frames,140):
			return _invalid("northwest_frame_or_head:" + tier)
		var clocks := [0,100,140,180,400]
		for index: int in range(frames.size()):
			var frame: Dictionary = frames[index]
			if frame.start_ms != clocks[index]:
				return _invalid("northwest_frame_clock:" + tier)
			if frame.commands.filter(func(cmd: Dictionary) -> bool: return cmd.kind == "body").size() != 1:
				return _invalid("northwest_body_partition:" + tier)
		rows[tier] = {"frames":frames,"head":head,"grips":grips}
	var variants := _read_northwest_variants(raw.body_variants_by_key,raw.textures,sources)
	if variants.is_empty():
		return _invalid("northwest_body_variants")
	var loaded := _read_textures(raw.textures,sources,resolver)
	if not loaded.valid:
		return loaded
	_textures.merge(loaded.textures)
	_northwest = rows
	_northwest_variants = variants
	return {"valid":true,"reason_code":"","tiers":TIERS.size()}

static func _read_northwest_grip(raw: Dictionary) -> Dictionary:
	var primary := _tuple(raw.get("primary_body_pixels"),2)
	var secondary := _tuple(raw.get("secondary_body_pixels"),2)
	var offset := _tuple(raw.get("secondary_equipment_native"),2)
	var edge := _tuple(raw.get("edge_equipment_native"),2)
	if primary.is_empty() or secondary.is_empty() or offset.is_empty() or edge.is_empty() or not raw.get("secondary_active") is bool:
		return {}
	return {"primary":Vector2(primary[0],primary[1]),"secondary":Vector2(secondary[0],secondary[1]),
		"secondary_native":Vector2(offset[0],offset[1]),"edge_native":Vector2(edge[0],edge[1]),"secondary_active":raw.secondary_active}

static func _read_northwest_variants(raw: Dictionary, textures: Dictionary, sources: Dictionary) -> Dictionary:
	if not _exact_keys(raw,["1","2","3","4"]):
		return {}
	var variants: Dictionary = {}
	var clocks := [0,100,140,180,400]
	var free := ["1,0","2,0","3,0","4,0","5,0"]
	var admitted := ["0,-1","-1,-1","-1,-2","-2,-2","-2,-3","-3,-3","-3,-4","-4,-4","-4,-5","-5,-5"]
	for key: String in raw:
		var tiles: Variant = raw[key]
		if not tiles is Dictionary or not _exact_keys(tiles,free if key == "4" else free+admitted):
			return {}
		var staged: Dictionary = {}
		for shift: Variant in tiles:
			var item: Variant = tiles[shift]
			if not shift is String or not item is Dictionary or not _path(item.get("path")) or not textures.get(item.path) is Dictionary:
				return {}
			var size := _tuple(textures[item.path].get("size"),2,true)
			var rect := _tuple(item.get("source"),4,true)
			var post := _tuple(item.get("destination_post_snap"),2,true)
			if size.is_empty() or rect.is_empty() or post != [-5.0,-5.0]:
				return {}
			var canvas := Vector2(size[0],size[1])
			var source := Rect2(rect[0],rect[1],rect[2],rect[3])
			if source.size != Vector2(64,60) or not Rect2(Vector2.ZERO,canvas).encloses(source):
				return {}
			sources[item.path] = canvas
			staged[shift] = {"path":item.path,"source":source,"post_snap":Vector2(post[0],post[1])}
		variants[clocks[int(key)]] = staged
	return variants

func configure_northeast(raw: Dictionary, resolver: Callable) -> Dictionary:
	if not _family_ready or _captured or not _northeast.is_empty() or _profile.directions.has("up_right"):
		return _invalid("northeast_configuration_conflict")
	var decoded := Northeast.configure(raw,_read_frames,_matches_contact_command)
	if not decoded.valid:
		return decoded
	var loaded := _read_textures(raw.textures,decoded.sources,resolver)
	if not loaded.valid:
		return loaded
	_textures.merge(loaded.textures)
	_northeast = decoded.tiers
	_northeast_variants = decoded.variants
	return {"valid":true,"reason_code":"","tiers":TIERS.size()}

func configure_heads(raw: Dictionary, profile_sha: String) -> Dictionary:
	if not _family_ready or not _heads.is_empty() or raw.get("schema") != "mining_contact_head_sources01":
		return _invalid("head_schema")
	if not _sha(profile_sha) or raw.get("profile_sha256") != profile_sha or not raw.get("directions") is Dictionary:
		return _invalid("head_profile_pin")
	if not _exact_keys(raw.directions, _profile.directions.keys()):
		return _invalid("head_directions")
	var heads: Dictionary = {}
	for direction: String in raw.directions:
		var entry: Variant = raw.directions[direction]
		if not entry is Dictionary or entry.get("contact_ms") != _profile.directions[direction].contact_ms:
			return _invalid("head_clock")
		if not entry.get("tiers") is Dictionary or not _exact_keys(entry.tiers, TIERS):
			return _invalid("head_tiers")
		for tier: String in TIERS:
			var pair := direction + "/" + tier
			var head := Contact.decode_head(entry.tiers[tier], _profile.textures)
			if head.is_empty():
				return _invalid("head_definition:" + pair)
			if not _matches_contact_command(head, _frame_sets[pair].admitted, int(entry.contact_ms)):
				return _invalid("head_command:" + pair)
			heads[pair] = head
	_heads = heads
	return {"valid":true, "reason_code":""}

func contact_head() -> Dictionary:
	return _active_head.duplicate(true)

static func _matches_contact_command(head: Dictionary, frames: Array, contact_ms: int) -> bool:
	var definition: Dictionary = head.definition
	for frame: Dictionary in frames:
		if frame.start_ms != contact_ms:
			continue
		for row: Dictionary in frame.commands:
			if row.kind == "equipment" and row.depth == head.expected_depth and row.path == definition.source \
				and row.source == definition.command_source and row.destination == definition.command_destination \
				and row.rotation == definition.rotation and row.factor == definition.factor:
				return true
	return false

func supports(intent: Dictionary) -> bool:
	if not _family_ready:
		return false
	var pair := _intent_pair(intent)
	return _frame_sets.has(pair) or (pair.begins_with("right/") and not _east.is_empty()) \
		or (pair.begins_with("left/") and not _west.is_empty()) \
		or (pair.begins_with("up_left/") and not _northwest.is_empty()) \
		or (pair.begins_with("up_right/") and not _northeast.is_empty())

func capture(_intent_value: Dictionary) -> Dictionary:
	return _invalid("frame_branch_required")

func capture_branch(intent: Dictionary, admitted: bool, footprint: Vector2i = Vector2i.ZERO, target: Dictionary = {}, cardinal_view: String = "") -> Dictionary:
	if not _family_ready or _captured:
		return _invalid("family_not_configured")
	if not supports(intent):
		return _invalid("unavailable_frame_pair")
	# This selector changes the animation clip only. Revalidation and the
	# observed target still use the original immutable mining intent.
	var visual_intent := intent
	var view := DIRECTIONS[Work.DIRECTIONS.find(intent.heading)] as String
	var gameplay_contact := float(timing(view).contact_seconds)
	if not cardinal_view.is_empty() and cardinal_view != view:
		if cardinal_view not in ["up", "down", "left", "right"]:
			return _invalid("invalid_cardinal_frame_view")
		var heading: Vector2 = Work.DIRECTIONS[DIRECTIONS.find(cardinal_view)]
		visual_intent = Work.capture(intent.origin, heading, intent.region, intent.family, intent.tier, intent.sequence)
		if not supports(visual_intent):
			return _invalid("unavailable_cardinal_frame_pair")
		view = cardinal_view
	var pair := _intent_pair(visual_intent)
	var next: RefCounted = get_script().new()
	next._captured = true
	next._family_id = _family_id
	next._direction = view
	next._gameplay_contact = gameplay_contact
	next._intent = intent.duplicate(true)
	next._textures = _textures
	next._southwest_copper_extension_ready = _southwest_copper_extension_ready
	if next._direction == "right" and not _east.is_empty():
		var band := CellSelector.east_band(intent.origin)
		var variant: Dictionary = _east[TIERS[int(intent.tier)]][band]
		next._active_frames = variant.frames
		next._east_offset = East.capture_offset(intent)
		if admitted:
			next._active_head = variant.head
	elif next._direction == "left" and not _west.is_empty():
		var variant: Dictionary = _west[TIERS[int(intent.tier)]]
		var selection := CellSelector.select_cell(visual_intent)
		if selection.is_empty():
			return _invalid("west_projection_unavailable")
		next._active_frames = variant.frames
		next._west_active = true
		next._west_cell = intent.cell
		next._west_pose_cell = selection.reached
		next._west_follow_limit = _west_follow_limit
		next._west_cuff_body = _west_cuff_body
		next._west_surface = _west_surface
		next._west_last_diagonal = _west_last_diagonal
		next._west_registration = _west_registration
		next._west_seed_data = _west_seed_data
		if admitted:
			next._active_head = variant.head
	elif next._direction == "up_left" and not _northwest.is_empty():
		var variant: Dictionary = _northwest[TIERS[int(intent.tier)]]
		next._active_frames = variant.frames
		next._northwest_plan = Northwest.capture_plan(intent,admitted,footprint)
		next._northwest_grips = variant.grips
		next._northwest_w03_ready = _northwest_w03_ready
		next._northwest_windup_ready = _northwest_windup_ready
		next._northwest_front_ready = _northwest_front_ready
		next._northwest_variants = _northwest_variants
		next._northwest_rates_ready = _northwest_rates_ready
		next._northwest_large_corridor_ready = _northwest_large_corridor_ready
		next._northwest_large_extreme_ready = _northwest_large_extreme_ready
		next._northwest_large_right_ready = _northwest_large_right_ready
		if admitted:
			next._active_head = variant.head
	elif next._direction == "up_right" and not _northeast.is_empty():
		var variant: Dictionary = _northeast[TIERS[int(intent.tier)]]
		next._northeast_plan = Northeast.capture_plan(intent,admitted,target)
		if next._northeast_plan.is_empty():
			return _invalid("northeast_plan_unavailable")
		next._active_frames = variant.admitted if admitted else variant.free
		next._northeast_variants = _northeast_variants
		next._northeast_reach_ready = _northeast_reach_ready
		next._northeast_supplement_ready = _northeast_supplement_ready
		if admitted:
			next._active_head = variant.head
			if footprint==Vector2i.ONE and not _northeast_windup.is_empty():
				next._northeast_windup_options=_northeast_windup[TIERS[int(intent.tier)]]
			if footprint==Vector2i.ONE and not _northeast_small_impact.is_empty():
				next._northeast_small_impact_options=_northeast_small_impact[TIERS[int(intent.tier)]]
	else:
		next._active_frames = _frame_sets[pair]["admitted" if admitted else "free"]
		next._north_follow_ready = _north_follow_ready and admitted and next._direction == "up"
		if next._north_follow_ready:
			next._north_windup = _frame_sets[pair]["free"]
		next._south_cuff_ready = _south_cuff_ready and next._direction == "down"
		next._southeast_cuffs_ready = _southeast_cuffs_ready and next._direction == "down_right"
		if admitted:
			next._active_head = _heads.get(pair, {})
	return {"valid":true, "reason_code":"", "capture":next}

func gameplay_contact_seconds() -> float:
	return _gameplay_contact if _gameplay_contact > 0.0 else contact_seconds()

func snap_gameplay_elapsed(elapsed: float) -> float:
	if is_equal_approx(gameplay_contact_seconds(), contact_seconds()):
		return snap_elapsed(elapsed)
	if absf(elapsed - _gameplay_contact) <= CLOCK_EPSILON_SECONDS:
		return _gameplay_contact
	return elapsed

func visual_phase_for_elapsed(elapsed: float) -> float:
	var impact := gameplay_contact_seconds()
	var visual_impact := contact_seconds()
	if is_equal_approx(impact, visual_impact):
		return phase_for_elapsed(elapsed)
	# Align the authored pickaxe tip at the original gameplay contact time.
	if elapsed <= impact:
		return phase_for_elapsed(lerpf(0.0, visual_impact, elapsed / impact))
	return phase_for_elapsed(lerpf(visual_impact, DURATION_SECONDS, (elapsed - impact) / (DURATION_SECONDS - impact)))

func plan_cardinal_contact(solver: GDScript, geometry: Dictionary, bounds: Rect2,
		region: String, live_target: Dictionary, resolver: Callable, observer: RefCounted) -> void:
	var feet: Vector2 = _intent.origin
	var phase := phase_for_elapsed(contact_seconds())
	var frame := resolve_with_target(phase, feet, BODY_HEIGHT, _direction, int(_intent.tier), region, live_target)
	if not frame.get("valid", false):
		return
	var pose: Dictionary = frame.prepared
	var head: Dictionary = pose.get("contact_head", _active_head)
	if head.is_empty():
		return
	var projected: Dictionary = solver.solve(pose, head, geometry, bounds, feet, resolver, observer)
	if not projected.is_empty():
		_cardinal_solver = solver
		_cardinal_projection = projected

func configure_south_cuff(resolver: Callable) -> Dictionary:
	if not _family_ready or _captured or _south_cuff_ready:
		return _invalid("south_cuff_configuration_conflict")
	for tier: String in TIERS:
		var pair: Dictionary = _frame_sets.get("down/" + tier,{})
		var contact_frames: Array = pair.get("admitted",[]).filter(func(frame: Dictionary) -> bool: return frame.start_ms == 190)
		if contact_frames.size() != 1 or contact_frames[0].commands.filter(South.body_matches).size() != 1:
			return _invalid("south_cuff_base_mismatch:" + tier)
	var authority := {South.CUFF:South.CUFF_SOURCE, South.EXTENDED_CUFF:South.EXTENDED_CUFF_SOURCE}
	var sizes := {South.CUFF:South.CUFF_SIZE, South.EXTENDED_CUFF:South.CUFF_SIZE}
	var textures := _read_textures(authority,sizes,resolver)
	if not textures.valid:
		return textures
	_textures.merge(textures.textures)
	var deep_atlas := SouthSmall.load_deep_atlas(resolver)
	if deep_atlas == null:
		return _invalid("south_large_deep_sources")
	_textures[SouthSmall.DEEP_PATH] = deep_atlas
	_south_cuff_ready = true
	return {"valid":true}

func configure_southeast_cuffs(resolver: Callable) -> Dictionary:
	if not _family_ready or _captured or _southeast_cuffs_ready:
		return _invalid("southeast_cuff_configuration_conflict")
	for tier: String in TIERS:
		var pair: Dictionary = _frame_sets.get("down_right/" + tier,{})
		var contact_frames: Array = pair.get("admitted",[]).filter(func(frame: Dictionary) -> bool: return frame.start_ms == 190)
		if contact_frames.size() != 1 or contact_frames[0].commands.filter(Southeast.body_matches).size() != 1:
			return _invalid("southeast_cuff_base_mismatch:" + tier)
	var sizes := {Southeast.RIGHT_MARGIN_CUFF:Southeast.RIGHT_MARGIN_SIZE, Southeast.RIGHT_DEEP_CUFF:Southeast.RIGHT_DEEP_SIZE, Southeast.LEFT_CUFF:Southeast.CUFF_SIZE, Southeast.RIGHT_CUFF:Southeast.CUFF_SIZE, Southeast.SHORT_CUFF:Southeast.SHORT_CUFF_SIZE, Southeast.LONG_CUFF:Southeast.LONG_CUFF_SIZE}
	var textures := _read_textures(Southeast.CUFFS,sizes,resolver)
	if not textures.valid:
		return textures
	_textures.merge(textures.textures)
	_southeast_cuffs_ready = true
	return {"valid":true}

func configure_north_follow(resolver: Callable) -> Dictionary:
	if not _family_ready or _captured or _north_follow_ready:
		return _invalid("north_follow_configuration_conflict")
	for tier: String in TIERS:
		var pair: Dictionary = _frame_sets.get("up/" + tier,{})
		for key: int in North.BODY_SOURCES:
			var branch: String = "admitted" if key == 140 else "free"
			var rows: Array = pair.get(branch,[]).filter(func(row: Dictionary) -> bool: return row.start_ms == key)
			if rows.size() != 1 or rows[0].commands.filter(North.body_matches.bind(key)).size() != 1:
				return _invalid("north_follow_base_mismatch:" + tier + "/" + str(key))
	var sizes := {}
	for path: String in North.BODY_AUTHORITY:
		sizes[path] = North.BODY_SIZE
	var textures := _read_textures(North.BODY_AUTHORITY,sizes,resolver)
	if not textures.valid:
		return textures
	_textures.merge(textures.textures)
	var deep_textures := NorthDeep.load_textures(resolver)
	if deep_textures.size() != NorthDeep.PLAN.size() + NorthDeep.PREP_BODY.size():
		return _invalid("north_crystal_deep_sources")
	_textures.merge(deep_textures)
	var holdout_textures := NorthLarge.load_textures(resolver)
	if holdout_textures.size() != NorthLarge.ASSETS.size():
		return _invalid("north_large_holdout_sources")
	_textures.merge(holdout_textures)
	_north_follow_ready = true
	return {"valid":true}

func choose_north_follow(geometry: Dictionary, cell: Vector2i, observer: RefCounted, resolver: Callable) -> bool:
	if not _north_follow_ready:
		return false
	if North.signed_crystal(geometry) or (geometry.get("kind") != "copper" and North.signed_small_material(geometry)):
		return _choose_north_crystal(geometry,cell,observer,resolver)
	if not North.signed_surface(geometry):
		return false
	var size: Vector2i = geometry.tile_size
	if size not in [Vector2i.ONE,Vector2i(2,2)]:
		return false
	var original := _follow_pose("up",cell)
	if original.is_empty() or observer.evaluate(original,_active_head,geometry,_intent.origin.y,resolver).get("reason_code") != "PresentationRefused:no_closed_pixel_contact":
		return false
	var trial := original.duplicate(true)
	North.apply(trial,size)
	if size == Vector2i(2,2) and Grid.cell_at(trial.working_edge) != cell:
		return _choose_north_large_holdout(geometry,cell,observer,resolver,original)
	var bounds := Grid.rect(cell)
	trial["contact_bounds"] = bounds
	var witness: Dictionary = observer.evaluate(trial,_active_head,geometry,_intent.origin.y,resolver)
	if not witness.get("witness",false):
		if size==Vector2i(2,2):
			return _choose_north_large_holdout(geometry,cell,observer,resolver,original)
		return North.signed_small_material(geometry) and _choose_north_crystal(geometry,cell,observer,resolver,original)
	_north_follow_size = size
	for elapsed: float in [0.0,.10]:
		var resolved := resolve(phase_for_elapsed(elapsed),_intent.origin,BODY_HEIGHT,_direction,int(_intent.tier),str(_intent.region))
		if not observer.clear_preparation(resolved.get("prepared",{}),geometry,resolver):
			_north_follow_size = Vector2i.ZERO
			if size==Vector2i(2,2):
				return _choose_north_large_holdout(geometry,cell,observer,resolver,original)
			return North.signed_small_material(geometry) and _choose_north_crystal(geometry,cell,observer,resolver,original)
	_north_contact_bounds = bounds
	return true

func _choose_north_large_holdout(geometry: Dictionary, cell: Vector2i, observer: RefCounted, resolver: Callable,
		original: Dictionary) -> bool:
	var selected := NorthLarge.choose(original,_active_head,geometry,cell,observer,resolver)
	if selected < 0:
		return false
	for mode: int in [NorthLarge.PREP_SHORT,NorthLarge.PREP_NUDGE,NorthLarge.PREP_RETREAT]:
		_north_large_prep = mode
		if _north_large_preparation_clear(geometry,observer,resolver):
			_north_large_plan = selected
			_north_contact_bounds = Grid.rect(cell)
			return true
	_north_large_prep = 0
	return false

func _north_large_preparation_clear(geometry: Dictionary, observer: RefCounted, resolver: Callable) -> bool:
	for elapsed: float in [0.0,.10]:
		var frame := resolve(phase_for_elapsed(elapsed),_intent.origin,BODY_HEIGHT,_direction,int(_intent.tier),str(_intent.region))
		if not observer.clear_preparation(frame.get("prepared",{}),geometry,resolver):
			return false
	return true

func _north_preparation_clear(geometry: Dictionary, observer: RefCounted, resolver: Callable) -> bool:
	for elapsed: float in [0.0,.10]:
		var resolved := resolve(phase_for_elapsed(elapsed),_intent.origin,BODY_HEIGHT,_direction,int(_intent.tier),str(_intent.region))
		if observer.visible_preparation_overlap(resolved.get("prepared",{}),geometry,resolver) != 0:
			return false
	return true

func _choose_north_crystal(geometry: Dictionary, cell: Vector2i, observer: RefCounted, resolver: Callable,
	original: Dictionary = {}) -> bool:
	if original.is_empty():
		original = _follow_pose("up",cell)
	if original.is_empty():
		return false
	var bounds := Grid.rect(cell)
	var base := original.duplicate(true)
	base["contact_bounds"] = bounds
	var before: Dictionary = observer.evaluate(base,_active_head,geometry,_intent.origin.y,resolver)
	var kind: String = geometry.get("kind","")
	if kind != "crystal" and observer.evaluate(original,_active_head,geometry,_intent.origin.y,resolver).get("witness",false):
		return false
	if before.get("reason_code") != "PresentationRefused:no_closed_pixel_contact":
		return false
	var preparation_clear := _north_preparation_clear(geometry,observer,resolver)
	if preparation_clear:
		for shift: Vector2 in North.CRYSTAL_SHIFTS:
			if not North.crystal_grip_covered(original,shift):
				continue
			var trial := original.duplicate(true)
			North.apply_crystal(trial,shift,bounds)
			var witness: Dictionary = observer.evaluate(trial,_active_head,geometry,_intent.origin.y,resolver)
			if witness.get("kind") in ["edge","overlap"] and Grid.cell_at(witness.point) == cell:
				_north_crystal_shift = shift
				_north_contact_bounds = bounds
				return true
	if not NorthDeep.applicable(original):
		return false
	for key: int in NorthDeep.PLAN.size():
		var distant := key == NorthDeep.FAR_INDEX
		if distant and kind not in ["copper","iron"]:
			continue
		if not preparation_clear and not distant:
			continue
		if not NorthDeep.registered(original,key):
			continue
		var trial := original.duplicate(true)
		NorthDeep.apply(trial,key,bounds,_active_head)
		var witness: Dictionary = observer.evaluate(trial,trial.contact_head,geometry,_intent.origin.y,resolver)
		if witness.get("kind") not in ["edge","overlap"] or Grid.cell_at(witness.point) != cell 			or witness.get("visible_head_pixels",0) < 30:
			continue
		if not preparation_clear:
			_north_short_preparation = 1
			if not _north_preparation_clear(geometry,observer,resolver):
				_north_short_preparation = 2
				if not _north_preparation_clear(geometry,observer,resolver):
					_north_short_preparation = 0
					return false
		_north_crystal_deep = key
		_north_contact_bounds = bounds
		return true
	return false


func _follow_pose(direction: String, cell: Vector2i, target: Dictionary = {}) -> Dictionary:
	if not _captured or _direction != direction or _active_head.is_empty() or _admitted_follow_checked:
		return {}
	if _intent.get("cell") != cell:
		return {}
	_admitted_follow_checked = true
	var resolved := resolve_with_target(phase_for_elapsed(contact_seconds()),_intent.origin,BODY_HEIGHT,_direction,int(_intent.tier),str(_intent.region),target)
	return resolved.get("prepared",{})

func choose_east_large(geometry: Dictionary, cell: Vector2i, observer: RefCounted, resolver: Callable) -> void:
	var pose := _follow_pose("right",cell)
	if pose.is_empty():
		return
	_east_large_reach = EastLarge.choose(pose,_active_head,geometry,cell,observer,resolver)
	if _east_large_reach!=Vector3i.ZERO:
		_east_large_bounds = Grid.rect(cell)


func choose_east_small(geometry: Dictionary, cell: Vector2i) -> void:
	if _follow_pose("right",cell).is_empty():
		return
	_east_small_bounds = EastSmall.bounds_for(_intent.origin,geometry,cell)


func choose_south_follow(geometry: Dictionary, cell: Vector2i, observer: RefCounted, resolver: Callable) -> bool:
	if not _south_cuff_ready:
		return false
	var pose := _follow_pose("down",cell)
	if pose.is_empty():
		return false
	if geometry.get("tile_size") == Vector2i.ONE:
		_south_reach = South.choose_small(pose,_active_head,geometry,cell,observer,resolver)
		if _south_reach==Vector2.ZERO:
			_south_reach = SouthSmall.choose(pose,_active_head,geometry,cell,observer,resolver)
		if _south_reach != Vector2.ZERO:
			_south_small_bounds = Grid.rect(cell)
	else:
		_south_reach = South.choose(pose,_active_head,geometry,cell,observer,resolver)
		if _south_reach==Vector2.ZERO and SouthSmall.choose_large(pose,_active_head,geometry,cell,observer,resolver):
			_south_large_bounds = Grid.rect(cell)
			return true
		if _south_reach==Vector2.ZERO:
			_south_large_deep = SouthSmall.choose_deep_large(pose,_active_head,geometry,cell,observer,resolver)
			if _south_large_deep >= 0:
				_south_large_bounds = Grid.rect(cell)
				return true
	_south_follow = _south_reach != Vector2.ZERO
	return _south_follow

func choose_southeast_follow(geometry: Dictionary, cell: Vector2i, observer: RefCounted, resolver: Callable) -> bool:
	if geometry.get("tile_size") not in [Vector2i.ONE,Vector2i(2,2)]:
		return false
	var pose := _follow_pose("down_right",cell)
	if pose.is_empty():
		return false
	_southeast_follow = Southeast.choose(pose,_active_head,geometry,cell,observer,resolver,_southeast_cuffs_ready)
	_southeast_small_preparation = Southeast.small_preparation(geometry,_southeast_follow)
	return _southeast_follow != Vector2.ZERO

func configure_southwest_copper_extension(resolver: Callable) -> bool:
	if not _family_ready or _captured or _southwest_copper_extension_ready:
		return false
	var atlas := SouthwestSmall.load_copper_extension(resolver)
	if atlas==null:
		return false
	_textures[SouthwestSmall.COPPER_EXTENSION_ATLAS] = atlas
	_southwest_copper_extension_ready = true
	return true


func choose_southwest_follow(geometry: Dictionary, cell: Vector2i, observer: RefCounted, resolver: Callable) -> bool:
	if geometry.get("tile_size") not in [Vector2i.ONE,Vector2i(2,2)]:
		return false
	var pose := _follow_pose("down_left",cell)
	if pose.is_empty():
		return false
	_southwest_reach = Southwest.choose(pose,_active_head,geometry,cell,observer,resolver)
	if _southwest_reach==Vector2.ZERO:
		_southwest_reach = SouthwestSmall.choose_large(pose,_active_head,geometry,cell,observer,resolver) 			if geometry.get("tile_size")==Vector2i(2,2) else SouthwestSmall.choose(pose,_active_head,geometry,cell,observer,resolver)
	if _southwest_reach==Vector2.ZERO and _southwest_copper_extension_ready:
		if SouthwestSmall.choose_copper_extension(pose,_active_head,geometry,cell,observer,resolver):
			_southwest_reach = SouthwestSmall.SIGNED_COPPER_IMPACT
	_southwest_follow = _southwest_reach != Vector2.ZERO
	if _southwest_follow:
		_southwest_contact_bounds = Grid.rect(cell)
	return _southwest_follow

func configure_northwest_w03(resolver: Callable, windup: bool = false) -> Dictionary:
	if not _family_ready or _captured or _northwest_w03_ready or _northwest.is_empty():
		return _invalid("northwest_edge_configuration_conflict")
	var authority := NorthwestEdge.AUTHORITY.duplicate()
	if windup:
		authority.merge(NorthwestWindup.TEXTURES)
	var sizes := {}
	for path: String in authority:
		var size: Variant = authority[path].size
		sizes[path] = Vector2(size[0],size[1])
	var textures := _read_textures(authority,sizes,resolver)
	if not textures.valid:
		return textures
	_textures.merge(textures.textures)
	_northwest_w03_ready = true
	_northwest_windup_ready = windup
	return {"valid":true}

func configure_northwest_rates(resolver: Callable) -> bool:
	if not _family_ready or _captured or _northwest_rates_ready:
		return false
	var textures := NorthwestRates.load_textures(resolver)
	if textures.is_empty():
		return false
	_textures.merge(textures)
	_northwest_rates_ready = true
	return true


func configure_northwest_large_corridor(resolver: Callable) -> bool:
	if not _family_ready or _captured or _northwest_large_corridor_ready:
		return false
	var textures := NorthwestLargeCorridor.load_textures(resolver)
	if textures.is_empty():
		return false
	_textures.merge(textures)
	_northwest_large_corridor_ready = true
	return true


func choose_northwest_large_corridor(geometry: Dictionary, cell: Vector2i, observer: RefCounted, resolver: Callable) -> void:
	if not _captured or not _northwest_large_corridor_ready or _direction!="up_left" or _northwest_plan.get("free",true):
		return
	if not NorthwestLargeCorridor.supports(geometry,cell,_intent.origin):
		return
	if _intent.get("cell") != cell:
		return
	var resolved := resolve(phase_for_elapsed(contact_seconds()),_intent.origin,BODY_HEIGHT,_direction,int(_intent.tier),str(_intent.region))
	var pose: Dictionary = resolved.get("prepared",{})
	if pose.is_empty():
		return
	_northwest_large_corridor = NorthwestLargeCorridor.choose(pose,geometry,cell,_northwest_grips[140],_northwest_plan,
		_northwest_variants.get(140,{}),observer,resolver,true)
	if not _northwest_large_corridor.is_empty():
		_northwest_contact_bounds = Grid.rect(cell)


func configure_northwest_large_extreme(resolver: Callable) -> bool:
	if not _family_ready or _captured or _northwest_large_extreme_ready:
		return false
	var textures := NorthwestLargeExtreme.load_textures(resolver)
	if textures.is_empty():
		return false
	_textures.merge(textures)
	_northwest_large_extreme_ready = true
	return true


func choose_northwest_large_extreme(geometry: Dictionary, cell: Vector2i, observer: RefCounted, resolver: Callable) -> void:
	if not _captured or not _northwest_large_extreme_ready or _direction!="up_left" or _northwest_plan.get("free",true) or not _northwest_large_corridor.is_empty():
		return
	if not NorthwestLargeExtreme.supports(geometry,cell,_intent.origin):
		return
	if _intent.get("cell") != cell:
		return
	var resolved := resolve(phase_for_elapsed(contact_seconds()),_intent.origin,BODY_HEIGHT,_direction,int(_intent.tier),str(_intent.region))
	var pose: Dictionary = resolved.get("prepared",{})
	if pose.is_empty():
		return
	_northwest_large_extreme = NorthwestLargeExtreme.choose(pose,geometry,cell,_northwest_grips[140],_northwest_plan,
		_northwest_variants.get(140,{}),observer,resolver,true)
	if not _northwest_large_extreme.is_empty():
		_northwest_contact_bounds = Grid.rect(cell)


func configure_northwest_large_right(resolver: Callable) -> bool:
	if not _family_ready or _captured or _northwest_large_right_ready:
		return false
	var textures := NorthwestLargeRight.load_textures(resolver)
	if textures.is_empty():
		return false
	_textures.merge(textures)
	_northwest_large_right_ready = true
	return true


func choose_northwest_large_right(geometry: Dictionary, cell: Vector2i, observer: RefCounted, resolver: Callable) -> void:
	if not _captured or not _northwest_large_right_ready or _direction!="up_left" or _northwest_plan.get("free",true) or not _northwest_large_corridor.is_empty() or not _northwest_large_extreme.is_empty():
		return
	if not NorthwestLargeRight.supports(geometry,cell,_intent.origin):
		return
	if _intent.get("cell") != cell:
		return
	var resolved := resolve(phase_for_elapsed(contact_seconds()),_intent.origin,BODY_HEIGHT,_direction,int(_intent.tier),str(_intent.region))
	var pose: Dictionary = resolved.get("prepared",{})
	if pose.is_empty():
		return
	_northwest_large_right = NorthwestLargeRight.choose(pose,geometry,cell,_northwest_grips[140],_northwest_plan,
		_northwest_variants.get(140,{}),observer,resolver,true)
	if not _northwest_large_right.is_empty():
		_northwest_contact_bounds = Grid.rect(cell)


func choose_northwest_small(geometry: Dictionary, cell: Vector2i, observer: RefCounted, resolver: Callable) -> bool:
	var surface: Dictionary = SouthwestSmall.SW_1X1_SURFACES.get(geometry.get("variant_id",""),{})
	if surface.is_empty() or geometry.source!=surface.source or geometry.source_pixel_sha256!=surface.pixels:
		return false
	var pose := _follow_pose("up_left",cell)
	if pose.is_empty():
		return false
	_northwest_small = NorthwestSmall.choose(pose,geometry,cell,_northwest_grips[140],_northwest_plan,observer,resolver)
	if _northwest_small==Vector3i.ZERO and _northwest_rates_ready:
		_northwest_rate = NorthwestRates.choose(pose,geometry,cell,_northwest_grips[140],_northwest_plan,
			_northwest_variants.get(140,{}),observer,resolver,true)
	if _northwest_small==Vector3i.ZERO and _northwest_rate.is_empty():
		return false
	_northwest_small_bounds = Grid.rect(cell)
	return true


func choose_northwest_w03(geometry: Dictionary, footprint: Rect2i, cell: Vector2i,
	observer: RefCounted, resolver: Callable) -> bool:
	if not _northwest_w03_ready or _northwest_plan.get("free",true):
		return false
	if _northwest_plan.get("shift") != Vector2.ZERO or _northwest_plan.get("angle") != 0:
		return false
	var feet: Vector2 = _intent.origin
	var reach := NorthwestEdge.reach_for(geometry,footprint,cell,feet)
	if reach == 0:
		return false
	var pose := _follow_pose("up_left",cell)
	if pose.is_empty():
		return false
	var bounds := Grid.rect(cell)
	pose["contact_bounds"] = bounds
	var before: Dictionary = observer.evaluate(pose,pose.get("contact_head",_active_head),geometry,feet.y,resolver)
	if before.get("reason_code") != "PresentationRefused:no_closed_pixel_contact":
		return true
	NorthwestEdge.apply(pose,contact_seconds(),reach,_northwest_grips[140])
	var contact: Dictionary = observer.evaluate(pose,pose.get("contact_head",_active_head),geometry,feet.y,resolver)
	if contact.get("witness",false):
		_northwest_w03_reach = reach
		_northwest_contact_bounds = bounds
	return true

func configure_northwest_front(resolver: Callable) -> Dictionary:
	if not _family_ready or _captured or _northwest_front_ready or _northwest.is_empty():
		return _invalid("northwest_front_configuration_conflict")
	var loaded := _read_textures(NorthwestFront.AUTHORITY,{NorthwestFront.ATLAS:Vector2(216,54)},resolver)
	if not loaded.valid:
		return loaded
	_textures.merge(loaded.textures)
	_northwest_front_ready = true
	return {"valid":true}

func choose_northwest_front(geometry: Dictionary, footprint: Rect2i, cell: Vector2i,
	observer: RefCounted, resolver: Callable) -> bool:
	if not _captured or not _northwest_front_ready:
		return false
	var feet: Vector2 = _intent.origin
	if not NorthwestFront.applicable(geometry,footprint,cell,feet):
		return false
	if _northwest_plan.get("free",true) or _northwest_plan.get("shift") != Vector2.ZERO or _northwest_plan.get("angle") != 0:
		return false
	var resolved := resolve(phase_for_elapsed(contact_seconds()),feet,BODY_HEIGHT,_direction,int(_intent.tier),str(_intent.region))
	var angle := NorthwestFront.angle_for(resolved.get("prepared",{}),geometry)
	if angle == 0:
		return false
	var pose := _follow_pose("up_left",cell)
	if pose.is_empty():
		return false
	var bounds := Grid.rect(cell)
	pose["contact_bounds"] = bounds
	var before: Dictionary = observer.evaluate(pose,pose.get("contact_head",_active_head),geometry,feet.y,resolver)
	if before.get("witness",false):
		_northwest_contact_bounds = bounds
		return true
	if before.get("reason_code") != "PresentationRefused:no_closed_pixel_contact":
		return true
	if NorthwestFront.apply(pose,contact_seconds(),angle,_northwest_grips[140]):
		var after: Dictionary = observer.evaluate(pose,pose.get("contact_head",_active_head),geometry,feet.y,resolver)
		if after.get("kind") == "edge" and int(after.contact_counts.edge) >= 2 and Grid.cell_at(after.point) == cell:
			_northwest_front_angle = angle
			_northwest_contact_bounds = bounds
	return true

func choose_northwest_authored_follow(geometry: Dictionary, cell: Vector2i, observer: RefCounted, resolver: Callable) -> bool:
	if not geometry.get("valid", false) or geometry.get("kind") != "copper" or geometry.get("tile_size") != Vector2i(2, 2):
		return false
	if geometry.get("variant_id") != "copper_2x2_large01_take02" \
		or geometry.get("source") != "res://assets/art/tile_resources_v1/large_family01/copper_2x2/take02/source.png" \
		or geometry.get("source_sha256") != "23d03a8ba3aa15884fa96380487502bec368d1243af687cadfee5c56d7a8b93f":
		return false
	if _northwest_plan.get("free", true) or _northwest_plan.get("shift") != Vector2.ZERO or _northwest_plan.get("angle") != 0:
		return false
	var pose := _follow_pose("up_left", cell)
	if pose.is_empty():
		return false
	var bounds := Grid.rect(cell)
	pose["contact_bounds"] = bounds
	var feet: Vector2 = _intent.origin
	var before: Dictionary = observer.evaluate(pose, pose.get("contact_head", _active_head), geometry, feet.y, resolver)
	if before.get("witness", false):
		_northwest_contact_bounds = bounds
		return false
	if before.get("reason_code") != "PresentationRefused:no_closed_pixel_contact":
		return false
	_northwest_plan.shift = Vector2(-1, -1)
	var resolved := resolve(phase_for_elapsed(contact_seconds()), feet, BODY_HEIGHT, _direction, int(_intent.tier), str(_intent.region))
	var trial: Dictionary = resolved.get("prepared", {})
	if not trial.is_empty() and Grid.cell_at(trial.working_edge) == cell:
		trial["contact_bounds"] = bounds
		var after: Dictionary = observer.evaluate(trial, trial.get("contact_head", _active_head), geometry, feet.y, resolver)
		if after.get("witness", false) and Grid.cell_at(after.point) == cell:
			_northwest_contact_bounds = bounds
			return true
	_northwest_plan.shift = Vector2.ZERO
	return false

func configure_northeast_reach(resolver: Callable, supplements: bool = false) -> Dictionary:
	if not _family_ready or _captured or _northeast_reach_ready or _northeast.is_empty():
		return _invalid("northeast_reach_configuration_conflict")
	var authority := NortheastReach.TEXTURES.duplicate()
	if supplements:
		authority.merge(NortheastSupplement.TEXTURES)
	var sizes := {}
	for path: String in authority:
		var size: Variant = authority[path].size
		sizes[path] = Vector2(size[0],size[1])
	var textures := _read_textures(authority,sizes,resolver)
	if not textures.valid:
		return textures
	_textures.merge(textures.textures)
	_northeast_reach_ready = true
	_northeast_supplement_ready = supplements
	var back_left := NortheastBackLeft.load_atlas(resolver)
	if back_left!=null:
		_textures[NortheastBackLeft.ATLAS] = back_left
		var neighbor := NortheastBackLeft.load_atlas(resolver,true)
		if neighbor!=null:
			_textures[NortheastBackLeft.NEIGHBOR_ATLAS] = neighbor
	return {"valid":true}

func configure_northeast_small_impact(resolver: Callable) -> Dictionary:
	if not _family_ready or _captured or _northeast.is_empty() or not _northeast_small_impact.is_empty():
		return _invalid("northeast_impact_configuration_conflict")
	var revised := {}
	for tier: String in TIERS:
		var options := NortheastSmallImpact.prepare_options(_northeast[tier].admitted)
		if options.is_empty():
			return _invalid("northeast_impact_base_mismatch:"+tier)
		revised[tier]=options
	var checked := _read_textures(NortheastSmallImpact.TEXTURES,NortheastSmallImpact.TEXTURE_SIZES,resolver)
	if not checked.valid:
		return checked
	_textures.merge(checked.textures)
	_northeast_small_impact=revised
	return {"valid":true}

func choose_northeast_small_impact(geometry: Dictionary, cell: Vector2i, observer: Contact, resolver: Callable) -> bool:
	if _northeast_small_impact_options.is_empty() or _northeast_small_impact_bounds.has_area() \
		or _northeast_plan.get("branch")!="admitted" or _northeast_plan.get("footprint")!=Vector2i.ONE \
		or _northeast_plan.get("cell")!=cell or not NortheastWindup.supports(geometry):
		return false
	var impact := _northeast_preparation(contact_seconds())
	var before := _northeast_preparation(.139)
	if impact.is_empty() or before.is_empty():
		return false
	var baseline := observer.evaluate(impact,impact.get("contact_head",{}),geometry,_intent.origin.y,resolver)
	if baseline.get("reason_code")!="PresentationRefused:no_closed_pixel_contact":
		return false
	var original_frames := _active_frames
	var original_head := _active_head
	var windup: Array[Dictionary]=original_frames.filter(func(frame: Dictionary) -> bool: return frame.start_ms<140)
	_northeast_small_impact_bounds=Grid.rect(cell)
	for option: Dictionary in _northeast_small_impact_options:
		if option.get("surface","") not in ["",geometry.variant_id]:
			continue
		_active_frames=windup.duplicate()
		_active_frames.append_array(option.tail)
		_active_head=original_head.duplicate(true)
		_active_head.definition.rotation+=option.turn
		var poses: Array[Dictionary]=[]
		for age: float in [.140,.180,.213,.246,.279]:
			poses.append(_northeast_preparation(age))
		if poses.any(func(pose: Dictionary) -> bool: return pose.is_empty()):
			continue
		if not NortheastSmallImpact.registered_release(poses,option.grips,before.working_edge,impact.working_edge):
			continue
		var candidate := observer.evaluate(poses[0],poses[0].get("contact_head",{}),geometry,_intent.origin.y,resolver)
		if candidate.get("kind") in ["edge","overlap"] and Grid.cell_at(candidate.point)==cell:
			return true
	_active_frames=original_frames
	_active_head=original_head
	_northeast_small_impact_bounds=Rect2()
	return false



func configure_northeast_windup(resolver: Callable) -> Dictionary:
	if not _family_ready or _captured or _northeast.is_empty() or not _northeast_windup.is_empty():
		return _invalid("northeast_windup_configuration_conflict")
	var revised := {}
	for tier: String in TIERS:
		var options := NortheastWindup.prepare_options(_northeast[tier].admitted)
		if options.is_empty():
			return _invalid("northeast_windup_base_mismatch:" + tier)
		revised[tier]=options
	var checked := _read_textures(NortheastWindup.TEXTURES,NortheastWindup.TEXTURE_SIZES,resolver)
	if not checked.valid:
		return checked
	_textures.merge(checked.textures)
	_northeast_windup=revised
	return {"valid":true}

func choose_northeast_windup(geometry: Dictionary, observer: Contact, resolver: Callable) -> bool:
	if _northeast_windup_options.is_empty() or _northeast_windup_selected \
		or _northeast_plan.get("branch")!="admitted" or _northeast_plan.get("footprint")!=Vector2i.ONE \
		or not NortheastWindup.supports(geometry):
		return false
	var reference: Array[Dictionary] = []
	var overlaps := false
	for age: float in NortheastWindup.BASE_AGES:
		var pose := _northeast_preparation(age)
		var status := observer.visible_preparation_overlap(pose,geometry,resolver)
		if status<0:
			return false
		overlaps=overlaps or status>0
		reference.append(pose)
	if not overlaps:
		return false
	var impact := _northeast_preparation(contact_seconds())
	if impact.is_empty():
		return false
	var original := _active_frames
	for option: Dictionary in _northeast_windup_options:
		if not option.surface.is_empty() and option.surface!=geometry.variant_id:
			continue
		_active_frames=option.frames
		var prepared: Array[Dictionary] = []
		for age: float in NortheastWindup.REVISED_AGES:
			prepared.append(_northeast_preparation(age))
		if not NortheastWindup.registered_motion(prepared,reference,impact,option.registration):
			continue
		if prepared.any(func(pose: Dictionary) -> bool: return observer.visible_preparation_overlap(pose,geometry,resolver)!=0):
			continue
		_northeast_windup_selected=true
		return true
	_active_frames=original
	return false

func _northeast_preparation(age: float) -> Dictionary:
	return resolve(phase_for_elapsed(age),_intent.origin,BODY_HEIGHT,"up_right",_intent.tier,_intent.region).get("prepared",{})



func choose_northeast_reach(geometry: Dictionary, cell: Vector2i, target: Dictionary,
	observer: RefCounted, resolver: Callable) -> void:
	if not _northeast_reach_ready or _northeast_plan.get("branch") != "admitted" or _northeast_plan.get("footprint") != Vector2i(2,2):
		return
	if Vector2(_northeast_plan.get("shift",Vector2.ZERO)).round() != Vector2(4,-3) or _northeast_plan.get("cell") != cell:
		return
	var pose := _follow_pose("up_right",cell,target)
	if pose.is_empty():
		return
	_northeast_reach = NortheastReach.choose(pose,geometry,cell,observer,resolver)
	if _northeast_reach.is_empty() and _northeast_supplement_ready:
		_northeast_reach = NortheastSupplement.choose(pose,geometry,cell,observer,resolver)
	if _northeast_reach.is_empty():
		_northeast_back_turn = NortheastReach.choose_back_turn(pose,geometry,cell,observer,resolver)
		if _northeast_back_turn==0.0 and _textures.has(NortheastBackLeft.ATLAS):
			_northeast_back_left = NortheastBackLeft.choose(pose,geometry,cell,observer,resolver,
				_textures.has(NortheastBackLeft.NEIGHBOR_ATLAS))
	if not _northeast_reach.is_empty() or _northeast_back_turn != 0.0 or _northeast_back_left != Vector2.ZERO:
		_northeast_contact_bounds = Grid.rect(cell)

func depth_target_id(phase: float) -> String:
	return Northeast.depth_target_id(_northeast_plan,phase * DURATION_SECONDS) if not _northeast_plan.is_empty() else ""

func resolve(phase: float, feet: Vector2, height: float, direction: String, tier: int, region: String) -> Dictionary:
	return resolve_with_target(phase,feet,height,direction,tier,region,{})

func resolve_with_target(phase: float, feet: Vector2, height: float, direction: String, tier: int, region: String, live_target: Dictionary) -> Dictionary:
	if not _captured:
		return _invalid("unconfigured_capture")
	if not is_finite(phase) or phase < 0.0 or phase > 1.0:
		return _invalid("invalid_visual_phase")
	if height != BODY_HEIGHT or direction != _direction or tier != int(_intent.tier):
		return _invalid("capture_presentation_mismatch")
	var context := Work.revalidate(_intent, feet, region)
	if not context.allowed:
		return _invalid(str(context.reason_code))
	var age := phase * DURATION_SECONDS
	var frame: Dictionary = _active_frames.front()
	for index: int in range(1, _active_frames.size()):
		if age + CLOCK_EPSILON_SECONDS < float(_active_frames[index].start_ms) / 1000.0:
			break
		frame = _active_frames[index]
	if (_north_follow_size == Vector2i(2,2) or _north_short_preparation > 0 or _north_large_prep > 0) and frame.start_ms in [0,100]:
		frame = _north_windup[0 if frame.start_ms == 0 else 1]
	var commands: Array[Dictionary] = []
	var edge := Vector2.INF
	var east_shift := East.shift_at(_east_offset, age, frame.start_ms) if _east_offset != Vector2.ZERO else Vector2.ZERO
	for spec: Dictionary in frame.commands:
		var command := {"kind":spec.kind, "path":spec.path, "source":spec.source, "depth":spec.depth}
		var destination: Rect2 = spec.destination
		if spec.kind == "body":
			destination.position = (feet + destination.position).round() + spec.post_snap
			if spec.depth == 20 and east_shift != Vector2.ZERO:
				destination.position += east_shift
				if frame.start_ms == 0 and east_shift.y < 0.0:
					command.path = East.BRIDGE
					command.source = Rect2(0,0,64,64)
		else:
			var origin: Vector2 = (feet + Vector2(spec.origin)).round() + spec.post_snap + east_shift
			command.merge({"origin":origin, "rotation":spec.rotation, "factor":spec.factor})
			if edge == Vector2.INF:
				edge = origin + Vector2(frame.working_edge)
		command["destination"] = destination
		commands.append(command)
	var prepared := {"valid":true, "commands":commands, "feet":feet, "working_edge":edge, "start_ms":frame.start_ms}
	if _east_large_bounds.has_area():
		EastLarge.apply(prepared,_active_head,_east_large_bounds,age,_east_large_reach)
	if _east_small_bounds.has_area() and frame.start_ms == EastSmall.CONTACT_MS:
		EastSmall.apply(prepared,_active_head,_east_small_bounds)
	if _west_active and frame.start_ms == 140:
		var lattice := West.lattice_shift(edge, _west_pose_cell)
		if not lattice.is_finite():
			return _invalid("west_raster_projection")
		var shift := lattice + Vector2(-_west_follow_pixels,_west_follow_y)
		if shift != Vector2.ZERO:
			var cuff := _west_cuff_body if shift.x == -3.0 or _west_follow_y != 0 else ""
			prepared = West.translated(prepared,shift,cuff)
		if _west_follow_limit == 2:
			prepared["west_lattice_x"] = lattice.x
		if not _west_reach.is_empty():
			prepared = WestReach.apply_impact(prepared,_active_head,_west_reach,Grid.rect(_west_cell))
	if not _west_seed_reach.is_empty():
		if frame.start_ms==140:
			WestSeed.apply_impact(prepared,_active_head,_west_seed_reach,Grid.rect(_west_cell))
		if frame.start_ms==180 and not WestSeed.apply_recovery(prepared,_west_seed_reach,_west_seed_data,age):
			return _invalid("west_seed_missing_recovery_slot")
	if frame.start_ms == 180 and not _west_recovery.is_empty():
		WestReach.apply_recovery(prepared,_west_recovery,_west_registration.slots,age)
	if _north_crystal_deep >= 0:
		NorthDeep.apply(prepared,_north_crystal_deep,_north_contact_bounds,_active_head)
	if _north_crystal_shift != Vector2.ZERO:
		North.apply_crystal(prepared,_north_crystal_shift,_north_contact_bounds)
	if _north_short_preparation > 0 and frame.start_ms in [0,100]:
		North.apply(prepared,Vector2i(2,2))
		if _north_short_preparation == 2:
			NorthDeep.apply_preparation_nudge(prepared)
	if _north_large_prep > 0 and frame.start_ms in [0,100]:
		if _north_large_prep == NorthLarge.PREP_RETREAT:
			NorthLarge.apply_retreat(prepared)
		else:
			North.apply(prepared,Vector2i(2,2))
			if _north_large_prep == NorthLarge.PREP_NUDGE:
				NorthDeep.apply_preparation_nudge(prepared)
	if _north_large_plan >= 0:
		NorthLarge.apply(prepared,age,_north_contact_bounds,_north_large_plan,_active_head)
	if _north_follow_size != Vector2i.ZERO:
		North.apply(prepared,_north_follow_size)
		prepared["contact_bounds"] = _north_contact_bounds
	if _southwest_follow and _southwest_reach==SouthwestSmall.SIGNED_COPPER_IMPACT:
		SouthwestSmall.apply_copper_extension(prepared,age,_southwest_contact_bounds)
	elif _southwest_follow:
		prepared["contact_bounds"] = _southwest_contact_bounds
		var shift := Southwest.shift_at(_southwest_reach,age,frame.start_ms)
		if shift != Vector2.ZERO:
			Southwest.apply(prepared,shift)
	if _south_small_bounds.has_area():
		if frame.start_ms == 190:
			prepared["contact_bounds"] = _south_small_bounds
		var shift := SouthSmall.small_shift_at(age,frame.start_ms,_south_reach)
		if shift != Vector2.ZERO:
			South.apply_small(prepared,shift)
	elif _south_large_bounds.has_area():
		if _south_large_deep >= 0:
			SouthSmall.apply_deep_large(prepared,age,_south_large_bounds,_south_large_deep)
		else:
			SouthSmall.apply_large(prepared,age,_south_large_bounds)
	elif _south_follow:
		var shift := South.shift_at(age,frame.start_ms,_south_reach)
		if shift != Vector2.ZERO:
			South.apply(prepared,shift,_south_reach)
	if _southeast_follow != Vector2.ZERO:
		var shift := Southeast.shift_at(_southeast_follow,age,frame.start_ms,_southeast_small_preparation)
		if shift != Vector2.ZERO:
			prepared = Southeast.translated(prepared,shift,_southeast_follow)
	if not _northwest_plan.is_empty():
		prepared = Northwest.apply(prepared,_northwest_grips[frame.start_ms],_northwest_variants.get(frame.start_ms,{}),_northwest_plan,age,_active_head)
		if not prepared.valid:
			return _invalid(str(prepared.reason_code))
		if _northwest_small != Vector3i.ZERO:
			NorthwestSmall.apply(prepared,_northwest_grips[frame.start_ms],age,_northwest_small,_northwest_small_bounds)
		if not _northwest_rate.is_empty():
			if not NorthwestRates.apply(prepared,_northwest_grips[frame.start_ms],_northwest_plan,age,
				_northwest_rate,_northwest_small_bounds,_northwest_variants.get(frame.start_ms,{})):
				return _invalid("northwest_rates_slot_missing")
		if not _northwest_large_corridor.is_empty():
			if not NorthwestLargeCorridor.apply(prepared,_northwest_grips[frame.start_ms],_northwest_plan,age,
				_northwest_large_corridor,_northwest_contact_bounds,_northwest_variants.get(frame.start_ms,{})):
				return _invalid("northwest_large_corridor_missing_slot")
		if not _northwest_large_extreme.is_empty():
			if not NorthwestLargeExtreme.apply(prepared,_northwest_grips[frame.start_ms],_northwest_plan,age,
				_northwest_large_extreme,_northwest_contact_bounds,_northwest_variants.get(frame.start_ms,{})):
				return _invalid("northwest_large_extreme_missing_slot")
		if not _northwest_large_right.is_empty():
			if not NorthwestLargeRight.apply(prepared,_northwest_grips[frame.start_ms],_northwest_plan,age,
				_northwest_large_right,_northwest_contact_bounds,_northwest_variants.get(frame.start_ms,{})):
				return _invalid("northwest_large_right_missing_slot")
		if _northwest_front_angle != 0:
			NorthwestFront.apply(prepared,age,_northwest_front_angle,_northwest_grips[frame.start_ms])
		if _northwest_w03_reach > 0:
			if _northwest_windup_ready and NorthwestWindup.ATLAS.has(frame.start_ms):
				NorthwestWindup.apply(prepared,age,_northwest_w03_reach,_northwest_grips[frame.start_ms])
			else:
				NorthwestEdge.apply(prepared,age,_northwest_w03_reach,_northwest_grips[frame.start_ms])
		if _northwest_contact_bounds.has_area():
			prepared["contact_bounds"] = _northwest_contact_bounds
	if not _northeast_plan.is_empty():
		prepared = Northeast.apply(prepared,_northeast_variants.get(frame.start_ms,{}),_northeast_plan,age,_active_head,live_target)
		if not prepared.valid:
			return _invalid(str(prepared.reason_code))
		if frame.start_ms==Northeast.CONTACT_MS and _northeast_small_impact_bounds.has_area():
			prepared["contact_bounds"]=_northeast_small_impact_bounds
		if not _northeast_reach.is_empty():
			if frame.start_ms == Northeast.CONTACT_MS:
				prepared = NortheastReach.apply_impact(prepared,_northeast_reach,_northeast_contact_bounds)
			elif frame.start_ms == 180:
				if _northeast_reach.size() > 4:
					NortheastReach.apply_recovery(prepared,_northeast_reach,_northeast_plan,age,
						NortheastSupplement.RECOVERY_SLOTS,NortheastSupplement.RECOVERY)
				else:
					NortheastReach.apply_recovery(prepared,_northeast_reach,_northeast_plan,age)
		elif _northeast_back_turn != 0.0:
			NortheastReach.apply_back_turn(prepared,_northeast_back_turn,age,_northeast_contact_bounds)
		elif _northeast_back_left != Vector2.ZERO:
			NortheastBackLeft.apply(prepared,age,_northeast_contact_bounds,_northeast_back_left)
	if _cardinal_solver != null:
		prepared = _cardinal_solver.prepare(prepared, _cardinal_projection, feet, age, contact_seconds())
	return {"valid":true, "reason_code":"", "prepared":prepared, "source_mode":"mining_frame_family", "family_id":_family_id}

static func _intent_pair(intent: Dictionary) -> String:
	if not Work.validate(intent) or intent.family != "pickaxe" or int(intent.tier) >= TIERS.size():
		return ""
	var index: int = Work.DIRECTIONS.find(intent.heading)
	return DIRECTIONS[index] + "/" + TIERS[int(intent.tier)] if index >= 0 else ""

static func _read_frames(raw: Variant, contact_ms: int, textures: Dictionary, sources: Dictionary) -> Array:
	if not raw is Array or raw.size() < 5 or raw.size() > MAX_FRAMES:
		return []
	var frames: Array[Dictionary] = []
	var previous := -1
	var found_contact := false
	for row: Variant in raw:
		if not row is Dictionary or not _integer(row.get("start_ms")) or not row.get("commands") is Array:
			return []
		var start: int = int(row.start_ms)
		if start <= previous or start >= 475 or (previous == -1 and start != 0):
			return []
		if row.commands.is_empty() or row.commands.size() > MAX_COMMANDS:
			return []
		var commands: Array[Dictionary] = []
		var body := false
		var equipment := false
		for value: Variant in row.commands:
			var command := _read_command(value, textures, sources)
			if command.is_empty() or (not commands.is_empty() and int(command.depth) < int(commands.back().depth)):
				return []
			body = body or command.kind == "body"
			equipment = equipment or command.kind == "equipment"
			commands.append(command)
		var edge := _tuple(row.get("working_edge"), 2)
		if not body or (edge.is_empty() if equipment else row.get("working_edge") != null):
			return []
		if start == contact_ms:
			if not equipment:
				return []
			found_contact = true
		frames.append({"start_ms":start, "commands":commands, "working_edge":Vector2(edge[0],edge[1]) if equipment else Vector2.INF})
		previous = start
	return frames if found_contact else []

static func _read_command(raw: Variant, textures: Dictionary, sources: Dictionary) -> Dictionary:
	if not raw is Dictionary or raw.get("kind") not in ["body", "equipment"] or not _path(raw.get("path")) or not _integer(raw.get("depth")):
		return {}
	var path: String = raw.path
	if not textures.get(path) is Dictionary:
		return {}
	var texture := _tuple(textures[path].get("size"), 2, true)
	var source := _tuple(raw.get("source"), 4, true)
	var dest := _tuple(raw.get("destination"), 4)
	if texture.is_empty() or source.is_empty() or dest.is_empty():
		return {}
	var size := Vector2(texture[0], texture[1])
	var region := Rect2(source[0], source[1], source[2], source[3])
	var destination := Rect2(dest[0], dest[1], dest[2], dest[3])
	if not region.has_area() or not destination.has_area() or not Rect2(Vector2.ZERO, size).encloses(region):
		return {}
	var body: bool = raw.kind == "body"
	var offset := _tuple(raw.get("destination_post_snap" if body else "origin_post_snap", [0,0]), 2, true)
	if offset.is_empty():
		return {}
	var result := {"kind":raw.kind, "path":path, "source":region, "destination":destination,
		"depth":int(raw.depth), "post_snap":Vector2(offset[0], offset[1])}
	if not body:
		var origin := _tuple(raw.get("origin"), 2)
		if origin.is_empty() or not _number(raw.get("rotation")) or not _number(raw.get("factor")) or raw.factor <= 0.0:
			return {}
		result.merge({"origin":Vector2(origin[0], origin[1]), "rotation":float(raw.rotation), "factor":float(raw.factor)})
	sources[path] = size
	return result

static func _tuple(raw: Variant, size: int, integral: bool = false) -> Array:
	if not raw is Array or raw.size() != size:
		return []
	for value: Variant in raw:
		if (not _integer(value) if integral else not _number(value)) or absf(float(value)) > 16384.0:
			return []
	return raw

func choose_west_small(geometry: Dictionary, cell: Vector2i, observer: RefCounted, resolver: Callable) -> bool:
	var surface: Dictionary = SouthwestSmall.SW_1X1_SURFACES.get(geometry.get("variant_id",""),{})
	if (not _west_active or not _captured or cell!=_west_cell or _west_registration.is_empty()
		or not geometry.get("valid",false) or geometry.get("footprint")!=Rect2i(cell,Vector2i.ONE)
		or surface.is_empty() or geometry.source!=surface.source or geometry.source_pixel_sha256!=surface.pixels):
		return false
	var pose := _follow_pose("left",cell)
	if pose.is_empty() or pose.commands.size()!=4:
		return false
	var feet: Vector2 = pose.feet
	var before: Dictionary = observer.evaluate(pose,_active_head,geometry,feet.y,resolver)
	if before.get("reason_code") != West.NO_CONTACT:
		return false
	var bounds := Grid.rect(cell)
	var handle: Dictionary = pose.commands[0]
	var pivot: Vector2 = handle.origin - Vector2(pose.commands[1].destination.position) + WestReach.PADDING
	var options: Array[Dictionary] = []
	for recipe: Dictionary in _west_registration.options:
		if not recipe.crown and recipe.pivot==pivot:
			options.append(recipe)
	if geometry.get("kind")=="crystal":
		for recipe: Dictionary in _west_registration.options:
			if (recipe.crown and recipe.pivot==pivot and recipe.shift==Vector2(-4,2)
				and is_equal_approx(float(recipe.turn),deg_to_rad(8.0))):
				options.append(recipe)
				break
	for recipe: Dictionary in options:
		var trial: Dictionary = WestReach.apply_impact(pose,_active_head,recipe,bounds)
		if Grid.cell_at(trial.working_edge)!=cell:
			continue
		var hit: Dictionary = observer.evaluate(trial,trial.contact_head,geometry,feet.y,resolver)
		if hit.get("kind") in ["edge","overlap"] and Grid.cell_at(hit.point)==cell:
			_west_reach = recipe
			_west_recovery = {"origin":Vector2(handle.origin)+Vector2(recipe.shift),"rotation":float(handle.rotation)+float(recipe.turn)}
			return true
	return false
