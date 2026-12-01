extends RefCounted
## Northeast presentation from the signed frame export. Cell authority stays in Main.
const Base = preload("res://scripts/review/mining_family.gd")
const Selector = preload("res://scripts/mining_cell_selector.gd")
const Grid = preload("res://scripts/world_grid.gd")
const Contact = preload("res://scripts/mining_frame_contact.gd")
const AssetRoot := "res://assets/art/action_v6/mining_frame_family_candidate01/northeast/"
const STARTS := [0, 100, 140, 180, 400]
const CONTACT_MS := 140
const REACH_CLOCK := [.10, .14, .18, .246]
const CROSS_FRACTIONS := [.08, .14]
const FREE_SHIFT := Vector2(0, 2)
const LARGE_SHIFT := Vector2(4, -3)
const LARGE := Vector2i(2, 2)
const HEAD_DEPTH := -10
const FOREGROUND_DEPTH := 10
const CELL := Vector2(64, 60)
const ATLAS_OFFSET := Vector2(-4, -4)
const BODY_SHIFTS := [
	[],
	["0,-1","0,-2","0,-3","1,-1","1,-2","1,-3","1,0","2,-1","2,-2","2,-3","3,-2","3,-3","4,-3"],
	["0,-3","0,2","1,-3","2,-3","3,-3","4,-3"],
	["0,-1","0,-2","0,-3","0,1","0,2","1,-1","1,-2","1,-3","1,0","2,-1","2,-2","2,-3","3,-2","3,-3","4,-3"],
]

## The family supplies its existing frame decoder and contact-command matcher.
## The returned sources join its existing signed texture loading pass.
static func configure(raw: Dictionary, read_frames: Callable, matches_contact: Callable) -> Dictionary:
	if not _valid_recipe(raw):
		return Base._invalid("invalid_northeast_recipe")
	var textures: Variant = raw.get("textures")
	var tiers: Variant = raw.get("tiers")
	if not read_frames.is_valid() or not matches_contact.is_valid() or not textures is Dictionary \
		or not tiers is Dictionary or not Base._exact_keys(tiers, Base.TIERS):
		return Base._invalid("invalid_northeast_sources")
	var sources := {}
	var variants := _read_variants(raw.get("body_variants_by_key"), textures, sources)
	if variants.is_empty():
		return Base._invalid("invalid_northeast_body_variants")
	var rows := {}
	for tier: String in Base.TIERS:
		var row: Variant = tiers[tier]
		if not row is Dictionary or not row.get("common_frames") is Array or row.common_frames.size() != STARTS.size() \
			or not row.get("free_windup") is Array or row.free_windup.size() != 2:
			return Base._invalid("incomplete_northeast_tier:" + tier)
		var free_rows: Array = row.common_frames.duplicate()
		free_rows[0] = row.free_windup[0]
		free_rows[1] = row.free_windup[1]
		var admitted: Array = read_frames.call(row.common_frames, CONTACT_MS, textures, sources)
		var free: Array = read_frames.call(free_rows, CONTACT_MS, textures, sources)
		var head := Contact.decode_head(row.get("head_at_base_depth"), textures)
		if not _valid_frame_partition(admitted) or not _valid_frame_partition(free) or head.is_empty() \
			or head.expected_depth != HEAD_DEPTH or not matches_contact.call(head, admitted, CONTACT_MS):
			return Base._invalid("northeast_frame_or_head:" + tier)
		rows[tier] = {"free":free, "admitted":admitted, "head":head}
	return {"valid":true, "reason_code":"", "tiers":rows, "variants":variants, "sources":sources}

static func _valid_recipe(raw: Dictionary) -> bool:
	if raw.get("schema") != "mining_northeast_pose_variants01" or raw.get("direction") != "up_right" \
		or raw.get("review_status") != "pending":
		return false
	var recipe: Variant = raw.get("recipe")
	var selection: Variant = raw.get("selection")
	return recipe is Dictionary and selection is Dictionary \
		and recipe.get("contact_ms") == CONTACT_MS and recipe.get("duration_ms") == 475 and recipe.get("tile_size") == Grid.SIZE \
		and Base._same(recipe.get("reach_clock"), REACH_CLOCK) and Base._same(recipe.get("crossed_x_fraction"), CROSS_FRACTIONS) \
		and Base._same(recipe.get("free_shift"), [FREE_SHIFT.x, FREE_SHIFT.y]) \
		and Base._same(recipe.get("admitted_2x2_shift"), [LARGE_SHIFT.x, LARGE_SHIFT.y]) \
		and Base._same(recipe.get("taper_rows"), [42, 50]) and recipe.get("foreground_native_key") == 2 \
		and Base._same(recipe.get("foreground_requires_footprint"), [LARGE.x, LARGE.y]) \
		and recipe.get("head_depth_base") == HEAD_DEPTH and recipe.get("head_depth_foreground") == FOREGROUND_DEPTH \
		and Base._same(selection.get("semantic_offset"), Selector.OFFSETS[7]) \
		and Base._same(selection.get("atlas_anchor"), [107.5, 18.5]) and selection.get("quantize_cell") == "floor_scalar_before_Vector2" \
		and raw.get("freeze") == ["sequence","cell","branch","footprint","target_id","resource_position"] \
		and raw.get("live_depth") == ["target_id_matches","position_matches","not_removed","geometry_valid","sort_y_strictly_greater_than_feet_y"]

static func _valid_frame_partition(frames: Array) -> bool:
	if frames.size() != STARTS.size():
		return false
	for index: int in STARTS.size():
		var row: Dictionary = frames[index]
		var commands: Array = row.commands
		if row.start_ms != STARTS[index] or commands.size() != 3 \
			or commands[0].kind != "equipment" or commands[0].depth != -30 \
			or commands[1].kind != "equipment" or commands[1].depth != HEAD_DEPTH \
			or commands[2].kind != "body" or commands[2].depth != 0:
			return false
	return true

static func _read_variants(raw: Variant, textures: Dictionary, sources: Dictionary) -> Dictionary:
	if not raw is Dictionary or not Base._exact_keys(raw, ["1","2","3"]):
		return {}
	var variants := {}
	for key: int in [1, 2, 3]:
		var atlas: Variant = raw[str(key)]
		var path := AssetRoot + "body_variants_K%d.png" % key
		if not atlas is Dictionary or atlas.get("path") != path or not textures.get(path) is Dictionary \
			or not atlas.get("shifts") is Dictionary or not Base._exact_keys(atlas.shifts, BODY_SHIFTS[key]):
			return {}
		var size: Variant = textures[path].get("size")
		if not Base._same(size, [384, 60 if key == 2 else 180]):
			return {}
		var canvas := Rect2(0, 0, size[0], size[1])
		var shifts := {}
		var used_regions := {}
		for shift: String in BODY_SHIFTS[key]:
			var row: Variant = atlas.shifts[shift]
			if not row is Dictionary or not Base._rect(row.get("source")) \
				or not Base._same(row.get("destination_post_snap"), [ATLAS_OFFSET.x, ATLAS_OFFSET.y]):
				return {}
			var rect: Array = row.source
			var region := Rect2(rect[0], rect[1], rect[2], rect[3])
			if region.size != CELL or not canvas.encloses(region) or used_regions.has(region.position) \
				or fposmod(region.position.x, CELL.x) != 0.0 or fposmod(region.position.y, CELL.y) != 0.0:
				return {}
			used_regions[region.position] = true
			shifts[shift] = {"path":path, "source":region, "post_snap":ATLAS_OFFSET}
		sources[path] = canvas.size
		variants[STARTS[key]] = shifts
	return variants

static func capture_plan(intent: Dictionary, admitted: bool, target: Dictionary = {}) -> Dictionary:
	if intent.get("heading") != Grid.DIRECTIONS[7]:
		return {}
	var cell: Vector2i = intent.get("cell",Grid.INVALID_CELL)
	if cell == Grid.INVALID_CELL:
		return {}
	var plan := {"sequence":intent.sequence, "cell":cell, "branch":"free", "footprint":Vector2i.ZERO,
		"target_id":"", "resource_position":Vector2.INF, "shift":FREE_SHIFT}
	if not admitted:
		return plan
	var footprint: Variant = target.get("footprint")
	var position: Variant = target.get("resource_position")
	if not footprint is Rect2i or footprint.size not in Grid.FOOTPRINT_SIZES or not footprint.has_point(cell) \
		or target.get("cell") != cell or not Base._nonempty(target.get("resource_id")) \
		or not position is Vector2 or not position.is_finite():
		return {}
	var shift := Vector2.ZERO
	if footprint.size == LARGE:
		var feet: Vector2 = intent.origin
		var fraction := (feet.x - float(position.x)) / float(footprint.size.x * Grid.SIZE)
		shift = Vector2(LARGE_SHIFT.x * (1.0 - smoothstep(CROSS_FRACTIONS[0], CROSS_FRACTIONS[1], fraction)), LARGE_SHIFT.y)
	plan.merge({"branch":"admitted", "footprint":footprint.size, "target_id":target.resource_id,
		"resource_position":position, "shift":shift}, true)
	return plan

## The caller only needs to observe a specific resource during the large K2.
static func depth_target_id(plan: Dictionary, age: float) -> String:
	var clock := age + Base.CLOCK_EPSILON_SECONDS
	if not is_finite(clock) or clock < REACH_CLOCK[1] or clock >= REACH_CLOCK[2] \
		or plan.get("branch") != "admitted" or plan.get("footprint") != LARGE:
		return ""
	return str(plan.get("target_id", ""))

static func _shift_at(plan: Dictionary, age: float, start_ms: int) -> Vector2:
	if age <= REACH_CLOCK[0] or age >= REACH_CLOCK[3] or (plan.branch == "free" and start_ms <= STARTS[1]):
		return Vector2.ZERO
	var weight := smoothstep(REACH_CLOCK[0], REACH_CLOCK[1], age) if age < REACH_CLOCK[1] \
		else 1.0 - smoothstep(REACH_CLOCK[2], REACH_CLOCK[3], age)
	return (Vector2(plan.shift) * weight).round()

static func _raise_head(plan: Dictionary, live_target: Dictionary, feet_y: float) -> bool:
	if plan.get("branch") != "admitted" or plan.get("footprint") != LARGE \
		or live_target.get("id") != plan.target_id or live_target.get("pos") != plan.resource_position \
		or live_target.get("removed") != false:
		return false
	var geometry: Variant = live_target.get("geometry")
	if not geometry is Dictionary or geometry.get("valid") != true:
		return false
	var sort_position: Variant = geometry.get("sort_position")
	return sort_position is Vector2 and sort_position.is_finite() and sort_position.y > feet_y

## Applies to a freshly reconstructed pose. Captured plan, data and head stay immutable.
static func apply(pose: Dictionary, variants: Dictionary, plan: Dictionary, age: float, head: Dictionary,
	live_target: Dictionary = {}) -> Dictionary:
	var shift := _shift_at(plan, age, pose.start_ms)
	var moved := shift != Vector2.ZERO
	var variant := {}
	if moved:
		variant = variants.get("%d,%d" % [int(shift.x), int(shift.y)], {})
		if variant.is_empty():
			return Base._invalid("northeast_body_variant_missing")
	var contact_key: bool = pose.start_ms == CONTACT_MS and not head.is_empty()
	var raised := contact_key and _raise_head(plan, live_target, Vector2(pose.feet).y)
	for command: Dictionary in pose.commands:
		if command.kind == "body":
			if moved:
				command.path = variant.path
				command.source = variant.source
				command.destination = Rect2(command.destination.position + Vector2(variant.post_snap), CELL)
			continue
		if moved:
			command.origin += shift
		if raised and command.depth == HEAD_DEPTH and command.path == head.definition.source \
			and command.source == head.definition.command_source:
			command.depth = FOREGROUND_DEPTH
	if moved:
		pose.working_edge += shift
	if raised:
		pose.commands.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.depth < b.depth)
	if contact_key:
		var current := head.duplicate(true)
		current.expected_depth = FOREGROUND_DEPTH if raised else HEAD_DEPTH
		pose["contact_head"] = current
	return pose
