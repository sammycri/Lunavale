extends "res://tests/export_mining_pose_north_east01.gd"
## Materialize the West poses and prove the two post-snap presentation rules.
const Selector = preload("res://scripts/mining_cell_selector.gd")
const Work = preload("res://scripts/work_intent.gd")
const Grid = preload("res://scripts/world_grid.gd")
const RangeR2 = preload("res://scripts/review/cell_reach_r2.gd")
const Raster = preload("res://scripts/review/contact_fx_witness_depth01.gd")
const Lattice = preload("res://tests/render_lattice_policy01.gd")
const Review := "res://tests/review_main_mining_joint_west_follow01.gd"
const SignedArt := "res://assets/art/action_v6/mining_west_grounded01/contact01/fixture01.json"
const CommonArt := "res://assets/art/tile_resources_v1/private_east_contact_pilot01/"
const OtherArt := "res://assets/art/tile_resources_v1/private_west_contact_pilot01/large/variant_pending01.json"
const WestPins := {
	"res://tests/export_mining_pose_north_east01.gd":"42dc921ca0873e855f2effb0186e31684116d531650568a50b0f727640419c20",
	Review:"2c5c4f726736b3a66382a59820b5dcd38c51946d2954e536df9f7022c9bc97b5",
	"res://tests/review_main_mining_joint_lateral_west_shared01.gd":"79f8bb73360377facef9d2435c652a94d0b40a7f659f7227fa52d5ccba618818",
	"res://tests/review_main_mining_joint_lateral_west_lattice01.gd":"4cb362fc761ede8c57b3fbc4108d4dbd1ae9b8ff6f5fc06a6bdc01e6e6ac9021",
	"res://tests/review_main_mining_joint_lateral_west_planted01.gd":"fe8c523b9bee33f19a4475d364ac9fb44d709e31244332fa2d3fdcf11b597170",
	"res://tests/review_main_mining_joint_lateral_west_tiers01.gd":"4a2a5edc299cf6237f22f67e727105a26ced558eedd4e3811759a1ec121dd939",
	"res://tests/review_main_mining_joint_lateral_west_grounded01.gd":"faea24b9f2014285bc6ab1cc55847879a91911101aabcd95426de246341d6586",
	"res://tests/render_lattice_policy01.gd":"889a75c085b123e3f6095f66bb7a0e8b6a3a4551b518a6e48334a429d4394e5e",
	"res://docs/evidence/e1_mining_E_lane_20261111/seam_selector01/west_contact_pilot01/continuous01/tier_source_compatibility01.json":"9362bd44fa527dd2403faf4b6de0a18aa767a84881efb31cae3a8e64066f0af3",
	"res://scripts/review/contact_fx_witness_depth01.gd":"7ab8fb9613b4954aa05140a7b5bef0b3e9baa57b5a955184d95affb94b267230",
	"res://scripts/mining_cell_selector.gd":"f27b00805420208771cdb3e133bd2c8a64606b4f56f1d87adfd59e656ae13525",
	"res://scripts/main.gd":"74167b3a6e1e1bda50e7adc909e8562e71796e9ba85a16da20e5f501f8f54d26",
	SourceRoot + "mining_lunavale_family02/full_approved01/profile_approved01.json":Published,
	SignedArt:"c6aea1ef660a3eec5990eedc754db7bf63366325bb7640cd4977a5ce812487ca",
	CommonArt + "large/variant_pending01.json":"faa3b18fe9c186b3ab37cc4e16f3f556e55867db3ca643b9480c31175dead45c",
	CommonArt + "small/variant_pending01.json":"a9e676e6f96746904028e31a83904b2df5a9dfdf49680712efeaa01880ff7355",
	OtherArt:"34e73d648eccf4a81f5b2fbbe0a0946651e7100691844b9e4ee20ba37f01769d",
}
const HitFeet := Vector2(1010.901611328125, 367.106689453125)
var review: Variant
var west_raster := Raster.new()
var cases: Array[Dictionary] = []
var lattice_counts: Dictionary = {}
var lattice_boundary_counts: Dictionary = {}
var base_count := 0

func _export() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not args[0].begins_with("--evidence-root=res://test-results/") or ".." in args[0]:
		_refuse("Provide a fresh --evidence-root under test-results")
		return
	var output := args[0].trim_prefix("--evidence-root=")
	if DirAccess.dir_exists_absolute(output) or DirAccess.make_dir_recursive_absolute(output) != OK:
		_refuse("Fresh output required")
		return
	for path: String in WestPins:
		if FileAccess.get_sha256(path) != str(WestPins[path]).to_lower():
			_refuse("West input pin changed: " + path)
			return
	var scene := load("res://scenes/main.tscn") as PackedScene
	review = scene.instantiate()
	review.set_script(load(Review))
	root.add_child(review)
	review.set_process(false)
	if not review.west_tiers_ready or not review.configure_west_lattice_review():
		_refuse("Signed West sources or copper geometry unavailable")
		return
	view = "left"
	published = _read(SourceRoot + "mining_lunavale_family02/full_approved01/profile_approved01.json")
	var authored := _read(SignedArt)
	texture_pins = published.source_hashes.duplicate()
	texture_pins.merge(authored.source_hashes)
	var large := _read(CommonArt + "large/variant_pending01.json")
	var recipe := {"key":2,"palm_depth":20,"palm_path":authored.hands,
		"lattice":{"axis":"x","max_shift_pixels":1},
		"follow":{"kind":"copper","footprint":[2,2],"variant_id":large.variant_id,"surface_source":large.path,
			"shift":[-1,0],"base_reason":"PresentationRefused:no_closed_pixel_contact"}}
	var rows := _west_rows()
	if rows.is_empty() or not _prove_west(rows, recipe):
		_refuse("West pose or rule roundtrip failed")
		return
	var data := {"schema":"mining_west_pose_variants01","review_status":"pending","direction":"left","contact_ms":140,
		"duration_ms":475,"branch_applies_to":["free","admitted"],"recipe":recipe,"tiers":rows,"textures":textures}
	var data_path := output + "/west_variants01.json"
	if not _write(data_path, data):
		_refuse("Cannot save West variant data")
		return
	var receipt := {"passed":true,"published":false,"west_variants_sha256":FileAccess.get_sha256(data_path),
		"base_frames":20,"base_roundtrips":base_count,"lattice_shifts":lattice_counts,"lattice_boundary_shifts":lattice_boundary_counts,
		"follow_cases":cases,"pinned_sources":WestPins}
	if not _write(output + "/report01.json", receipt):
		_refuse("Cannot save West receipt")
		return
	review.queue_free()
	await process_frame
	quit(0)

func _west_rows() -> Dictionary:
	var rows := {}
	for tier: int in Names.size():
		var frames: Array[Dictionary] = []
		for key: int in Starts.size():
			var model := _base_model("left", key, tier)
			if key == 2:
				var gear: Dictionary = review.west_grounded_gear.duplicate(true)
				gear.path = review.west_tier_paths[tier]
				model = {"sample":review.west_grounded_sample,"gear":gear}
			var frame := _pack_model(model, key)
			if frame.is_empty():
				return {}
			frames.append(frame)
		var head := _head_data(review.west_tier_heads[tier], frames[2])
		if head.is_empty():
			return {}
		rows[Names[tier]] = {"frames":frames,"head":head}
	return rows

func _proof_ore(origin: Vector2i, size: Vector2i, kind: String = "copper") -> Dictionary:
	return {"id":"west_export_proof","kind":kind,"tile_origin":origin,"tile_size":size,"hp":2,
		"pos":Vector2(origin) * Grid.SIZE + Vector2(size) * Grid.SIZE * 0.5}

func _proof_intent(at: Vector2, tier: int) -> Dictionary:
	return Work.capture(at, Vector2.LEFT, review.world.region, "pickaxe", tier)

func _proof_capture(native: Dictionary) -> RefCounted:
	var result: Dictionary = review._mining_family_production.capture(native)
	return result.get("capture")

func _prove_west(rows: Dictionary, recipe: Dictionary) -> bool:
	var ore := _proof_ore(Vector2i(29, 11), Vector2i(2, 2))
	for tier: int in Names.size():
		var frames: Array = rows[Names[tier]].frames
		for at: Vector2 in Feet:
			var native := _proof_intent(at, tier)
			var capture := _proof_capture(native)
			for key: int in Starts.size():
				var base := _rebuild(frames[key], at, key, recipe)
				var reference: Dictionary = review.west_tier_unshifted_pose(at, tier) if key == 2 else capture.resolve(
					capture.phase_for_elapsed(Starts[key] / 1000.0), at, 47.0, "left", tier, native.region).get("prepared", {})
				if not _same_pose(base, reference):
					push_error("Base West mismatch " + str([at,tier,key,base,reference]))
					return false
				base_count += 1
		# Exercise each material against the same admitted, free and different-size conditions.
		for control: Dictionary in [
			{"feet":HitFeet,"ore":ore,"label":"archived_gap","admitted":true},
			{"feet":HitFeet,"ore":ore,"label":"free_same_stance","admitted":false},
			{"feet":HitFeet,"ore":_proof_ore(Vector2i(30, 11), Vector2i.ONE),"label":"single","admitted":true},
			{"feet":HitFeet,"ore":_proof_ore(Vector2i(29, 11), Vector2i(2, 2), "iron"),"label":"other_kind","admitted":true},
			{"feet":Vector2(1006.125,371.125),"ore":ore,"label":"closer_control","admitted":true},
		]:
			if not _check_stance(frames[2], control.feet, tier, control.ore, control.admitted, control.label, recipe):
				return false
		if not _prove_lattice_boundaries(frames[2], tier, recipe):
			return false
	# Scan around the exact native contact; include both tile-selection and raster seams.
	for y: float in [357.125, 359.125, 361.125, 363.125, 365.125, 366.125, 367.125, 368.125, 369.125, 371.125, 373.125, 375.125, 377.125, 381.125, 383.875]:
		for x: float in [1006.125, 1008.125, 1009.625, 1010.125, 1010.625, 1010.901611328125, 1011.125, 1011.625, 1011.99, 1012.0, 1012.125]:
			if not _check_stance(rows.starter.frames[2], Vector2(x,y), 0, ore, true, "boundary", recipe):
				return false
	# Exercise a second signed contour at the very same position.
	review.tool_action_timer = 0.0
	var alternative := _read(OtherArt)
	if not review.configure_tile_resource_review([alternative]).get("valid", false):
		return false
	if not _check_stance(rows.starter.frames[2], HitFeet, 0, ore, true, "other_variant", recipe):
		return false
	return lattice_boundary_counts.has("(-1.0, 0.0)") and lattice_boundary_counts.has("(0.0, 0.0)")

func _prove_lattice_boundaries(frame: Dictionary, tier: int, recipe: Dictionary) -> bool:
	for base: float in [-128.0, -32.0, 0.0, 992.0]:
		for phase: float in [0.0, .125, 10.0, 19.857, 19.85715, 19.9, 19.99, 19.99559, 19.99561, 20.0, 31.999]:
			for y: float in [-40.125, .375, 367.106689453125]:
				var at := Vector2(base + phase, y)
				var selection := Selector.select_cell(_proof_intent(at,tier))
				var from_data := _rebuild(frame, at, recipe.key, recipe)
				var shift := _lattice_delta(from_data.working_edge, selection.reached, recipe)
				var reference: Dictionary = review.west_tier_unshifted_pose(at, tier)
				var expected := Lattice.prepare_west_k2(reference, selection.reached, 2)
				if not expected.get("valid", false) or shift != expected.visual_shift:
					push_error("West lattice boundary mismatch " + str([at,tier,shift,expected]))
					return false
				lattice_boundary_counts[str(shift)] = int(lattice_boundary_counts.get(str(shift),0)) + 1
	return true

func _rebuild(frame: Dictionary, at: Vector2, key: int, recipe: Dictionary) -> Dictionary:
	var out := _east_rebuild(frame, at, key, Vector2.ZERO, recipe)
	out.valid = true
	return out

func _same_pose(a: Dictionary, b: Dictionary) -> bool:
	return a.get("valid", false) and b.get("valid", false) and a.commands == b.commands \
		and Vector2(a.working_edge).is_equal_approx(b.working_edge)

func _shift_pose(pose: Dictionary, delta: Vector2, recipe: Dictionary) -> Dictionary:
	if delta == Vector2.ZERO:
		return pose
	var out := pose.duplicate(true)
	for command: Dictionary in out.commands:
		if command.kind == "equipment":
			command.origin += delta
		elif command.depth == recipe.palm_depth and command.path == recipe.palm_path:
			var destination: Rect2 = command.destination
			destination.position += delta
			command.destination = destination
	out.working_edge += delta
	return out

func _lattice_delta(edge: Vector2, reached: Vector2i, recipe: Dictionary) -> Vector2:
	var column := Grid.cell_at(edge).x
	var difference := reached.x - column
	var delta := Vector2(difference, 0)
	if absi(difference) > int(recipe.lattice.max_shift_pixels) or Grid.cell_at(edge + delta).x != reached.x:
		return Vector2.INF
	return delta

func _check_stance(frame: Dictionary, at: Vector2, tier: int, ore: Dictionary, allowed: bool, label: String, recipe: Dictionary) -> bool:
	var native := _proof_intent(at,tier)
	var selected := Selector.select_cell(native)
	var footprint := Grid.footprint(ore)
	var admitted := allowed and footprint.has_point(selected.reached)
	review.world.resources = [ore]
	review.hero = at
	review.active_work_intent = native
	review._r2_binding = RangeR2.capture(native)
	review.active_mining_family = _proof_capture(native)
	review.active_mining_contact = {"allowed":admitted,"resource_id":ore.id,"resource_position":ore.pos,"footprint":footprint}
	review.tool_action_timer = .335
	var base := _rebuild(frame, at, recipe.key, recipe)
	var lattice := _lattice_delta(base.working_edge, selected.reached, recipe)
	if not lattice.is_finite():
		return false
	var planted := _shift_pose(base, lattice, recipe)
	var final := planted
	var geometry: Dictionary = review.tile_resource_pose(ore)
	var follow: Dictionary = recipe.follow
	var before: Dictionary = {}
	var after: Dictionary = {}
	if admitted and ore.kind == follow.kind and footprint.size == Vector2i(follow.footprint[0],follow.footprint[1]) \
		and geometry.get("valid", false) and geometry.variant_id == follow.variant_id and geometry.source == follow.surface_source:
		var head: Dictionary = review.diagnostic8.heads.left if tier == 0 else review.west_tier_heads[tier]
		var surface: Dictionary = review._sw_surface(geometry)
		var target_after: bool = geometry.sort_position.y > at.y and not Renderer.world_partition(planted.commands,at.y,geometry.sort_position.y).split
		var observe := Callable(review, "_observe_image")
		before = west_raster.evaluate(planted.commands,geometry,observe,head,surface,planted.working_edge,10,target_after)
		if before.get("reason_code") == follow.base_reason:
			var next := _shift_pose(planted, _point(follow.shift), recipe)
			after = west_raster.evaluate(next.commands,geometry,observe,head,surface,next.working_edge,10,target_after)
			if after.get("witness", false):
				final = next
	var used: bool = not final.working_edge.is_equal_approx(planted.working_edge)
	if (label == "archived_gap" and not used) or (label not in ["archived_gap","boundary"] and used):
		push_error("West follow control refused " + str([label,at,tier,used]))
		return false
	var reference: Dictionary = review._west_grounded_pose(at)
	if not _same_pose(final, reference) or used != reference.has("joint_west_follow"):
		push_error("West data/native mismatch " + str([label,at,tier,admitted,lattice,final,reference]))
		return false
	lattice_counts[str(lattice)] = int(lattice_counts.get(str(lattice),0)) + 1
	cases.append({"case":label,"feet":_vector(at),"tier":tier,"admitted":admitted,"cell":[selected.reached.x,selected.reached.y],
		"lattice":_vector(lattice),"follow":used,"base_contact":before.get("witness",false),"base_reason":before.get("reason_code",""),
		"new_contact":after.get("witness",false),"new_reason":after.get("reason_code","")})
	return true
