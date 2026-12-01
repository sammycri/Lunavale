extends SceneTree
## Pure geometry regression. Reads the BL010 manifest but never loads its textures,
## instantiates the game, mutates Game, accesses saves, or claims visual acceptance.
const Geometry := preload("res://scripts/visual_prop_geometry.gd")
const MANIFEST := "res://assets/art/pilot_v1/manifest.json"
const PRODUCTION_MANIFEST := "res://assets/art/space_v1/manifest.json"
const SCALES := [47.0 / 56.0, 1.0]
var checks := 0
var failures: Array[String] = []
var entries: Dictionary = {}


func _initialize() -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST))
	_check(data is Dictionary and data.get("entries") is Dictionary, "Pilot manifest available")
	if data is Dictionary and data.get("entries") is Dictionary:
		entries = data.entries
		_test_manifest_geometry()
		_test_ground_and_passage()
		_test_occlusion()
		_test_invalid_metadata()
		_test_invalid_context()
		_test_purity_and_translation()
		_test_production_contacts()
	if failures.is_empty():
		print("PASS: %d visual prop geometry checks; native metadata, two global scales, physical bases, passage and visual occlusion." % checks)
		quit(0)
	else:
		for failure: String in failures: push_error(failure)
		print("FAIL: %d of %d visual prop geometry checks" % [failures.size(), checks])
		quit(1)


func _check(condition: bool, label: String) -> void:
	checks += 1
	if not condition: failures.append(label)


func _test_production_contacts() -> void:
	var manifest: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(PRODUCTION_MANIFEST))
	var production: Dictionary=manifest.entries
	_check(str(manifest.source_manifest_sha256)==FileAccess.get_sha256(MANIFEST),"Production records unchanged historical pilot manifest")
	var at:=Vector2(400,300)
	for id: String in ["house","workshop","tree","arch","well"]:
		var entry: Dictionary=production[id]
		_check(Geometry.validate(entry).valid,"Production prop metadata remains valid: "+id)
		for key: String in ["path","sha256","native_canvas","alpha_bbox","pivot_native","sort_offset_native"]:
			_check(entry[key]==entries[id][key],"New ground volume does not silently alter source/visual transform: "+id+"/"+key)
		if id not in ["house","workshop"]:
			_check(entry.footprints_native==entries[id].footprints_native,"Other accepted physical bases remain unchanged: "+id)
			continue
		_check(entry.door_native==entries[id].door_native,"Ground depth is independent of drawn door size: "+id)
		for scale: float in SCALES:
			var contacts:=Geometry.footprints(entry,at,scale)
			var expected:=Rect2(at+Vector2(-66 if id=="house" else -79,-46)*scale,Vector2(142 if id=="house" else 163,48)*scale)
			_close_rect(contacts[0],expected,"Explicit authored 48px ground depth at both candidate scales: "+id)
			var old_contact: Rect2=Geometry.footprints(entries[id],at,scale)[0]
			_check(is_equal_approx(contacts[0].end.y,old_contact.end.y),"Deepening preserves original front foundation edge")
			_check(_hits(contacts,_ground_body(at-Vector2(0,26))),"Former shallow interior is now solid")
			_check(not _hits(contacts,_ground_body(at-Vector2(0,52))),"Rear corridor remains free above ground footprint")
			_check(not _hits(contacts,_ground_body(at+Vector2(0,12))),"Front door approach remains free")
			_check(Geometry.should_occlude(entry,at,scale,at-Vector2(0,52),56*scale,24*scale),"Free rear corridor still requires visibility fade")


func _close_rect(actual: Rect2, expected: Rect2, label: String) -> void:
	_check(actual.position.distance_to(expected.position) < 0.0002 and actual.size.distance_to(expected.size) < 0.0002, label)


func _test_manifest_geometry() -> void:
	var at := Vector2(400, 300)
	# Explicit independent world measurements at 1:1; not computed by helper functions.
	var bounds := {"house": Rect2(319, 115, 175, 188), "workshop": Rect2(310, 128, 187, 174), "tree": Rect2(339, 183, 123, 120), "arch": Rect2(344, 193, 112, 109), "well": Rect2(371, 248, 58, 56)}
	var contacts := {"house": [Rect2(334, 286, 142, 16)], "workshop": [Rect2(321, 286, 163, 16)], "tree": [Rect2(389, 290, 22, 12)], "arch": [Rect2(345, 287, 27, 15), Rect2(429, 287, 27, 15)], "well": [Rect2(379, 291, 42, 11)]}
	for id: String in bounds:
		_check(entries.has(id), "Required actual pilot prop: " + id)
		if not entries.has(id): continue
		var entry: Dictionary = entries[id]
		var validation := Geometry.validate(entry)
		_check(validation.valid and validation.errors.is_empty(), "Valid native geometry: " + id + " " + str(validation.errors))
		for scale: float in SCALES:
			var expected: Rect2 = bounds[id]
			expected = Rect2(at + (expected.position - at) * scale, expected.size * scale)
			_close_rect(Geometry.alpha_bounds(entry, at, scale), expected, "Visual extent independent of contact: " + id + "/" + str(scale))
			var result := Geometry.footprints(entry, at, scale)
			_check(result.size() == contacts[id].size(), "Authored shape count: " + id)
			for index in mini(result.size(), contacts[id].size()):
				var expected_contact: Rect2 = contacts[id][index]
				expected_contact = Rect2(at + (expected_contact.position - at) * scale, expected_contact.size * scale)
				_close_rect(result[index], expected_contact, "Exact ground base: " + id + "/" + str(index))
			_check(is_equal_approx(Geometry.sort_y(entry, at, scale), 300.0), "Depth is rooted at feet: " + id)
	for id: String in ["path_tiles", "water_tiles"]:
		_check(not Geometry.validate(entries[id]).valid, "Tiles are not silently treated as props: " + id)


func _ground_body(feet: Vector2) -> Rect2:
	return Rect2(feet - Vector2(9, 5), Vector2(18, 10))


func _hits(contacts: Array[Rect2], body: Rect2) -> bool:
	for contact: Rect2 in contacts:
		if contact.intersects(body): return true
	return false


func _test_ground_and_passage() -> void:
	var at := Vector2(400, 300)
	for scale: float in SCALES:
		var arch := Geometry.footprints(entries.arch, at, scale)
		# Sweep the full human foot collider through the opening in both directions.
		# Keep collider dimensions fixed while comparing source-scale profiles.
		for direction: int in [-1, 1]:
			for step in range(-100, 26, 5):
				var y := step if direction == 1 else -75 - step
				_check(not _hits(arch, _ground_body(at + Vector2(0, y))), "Arch passage fits feet / scale%s direction%d y%d" % [scale, direction, y])
		for pillar: Rect2 in arch:
			_check(_hits(arch, _ground_body(pillar.get_center())), "Each arch pillar blocks feet")
		var roots := Geometry.footprints(entries.tree, at, scale)
		_check(_hits(roots, _ground_body(at - Vector2(0, 4))), "Tree roots remain solid")
		_check(not _hits(roots, _ground_body(at - Vector2(0, 35))), "Can stand behind tree canopy")
		_check(not _hits(roots, _ground_body(at + Vector2(30, -8))), "Can stand beside trunk beneath canopy")
		var house := Geometry.footprints(entries.house, at, scale)
		_check(not _hits(house, _ground_body(at - Vector2(0, 60))), "Roof does not become a full sprite collider")
		_check(_hits(house, _ground_body(at - Vector2(0, 4))), "Building base stays solid")
		_check(not _hits(house, _ground_body(at + Vector2(0, 12))), "Front approach clear")


func _test_occlusion() -> void:
	var at := Vector2(400, 300)
	_close_rect(Geometry.actor_rect(at, 56, 24), Rect2(388, 244, 24, 56), "Actor visual extent reaches head and feet")
	for scale: float in SCALES:
		var height := 56.0 * scale
		var width := 24.0 * scale
		for id: String in ["house", "workshop", "tree"]:
			_check(Geometry.should_occlude(entries[id], at, scale, at - Vector2(0, 40 * scale), height, width), "Actor behind overlapping silhouette: " + id)
			_check(not Geometry.should_occlude(entries[id], at, scale, at + Vector2(0, 8), height, width), "Actor in front not faded: " + id)
			_check(not Geometry.should_occlude(entries[id], at, scale, at, height, width), "Equal feet depth leaves actor in front: " + id)
			_check(not Geometry.should_occlude(entries[id], at, scale, at + Vector2(220, -40), height, width), "Remote same depth not faded: " + id)
		var arch: Dictionary = entries.arch
		_check(not Geometry.should_occlude(arch, at, scale, at - Vector2(0, 2 * scale), height, width), "Whole body inside transparent arch stays clear")
		_check(Geometry.should_occlude(arch, at, scale, at - Vector2(0, 30 * scale), height, width), "Head crossing lintel still occluded")
		_check(Geometry.should_occlude(arch, at, scale, at + Vector2(20 * scale, -2 * scale), height, width), "Partial pillar overlap not exempted as passage")
		var edge: Rect2 = Geometry.alpha_bounds(entries.tree, at, scale)
		var tangent := Vector2(edge.end.x + width * 0.5, at.y - 30 * scale)
		_check(not Geometry.should_occlude(entries.tree, at, scale, tangent, height, width), "Touching alpha bounding edge alone does not occlude")
		# A door is a measured target, not a declaration of transparent pixels.
		_check(Geometry.should_occlude(entries.house, at, scale, at - Vector2(0, 18 * scale), height, width), "Closed door does not become a passage exemption")
	var lifted: Dictionary = entries.tree.duplicate(true)
	lifted.sort_offset_native = -12
	_check(is_equal_approx(Geometry.sort_y(lifted, at, 0.5), 294.0), "Native depth offset follows global scale")
	_check(not Geometry.should_occlude(lifted, at, 1.0, at - Vector2(0, 6), 56, 24), "Offset depth participates in occlusion order")


func _reject(entry: Dictionary, label: String) -> void:
	var before := entry.duplicate(true)
	var validation := Geometry.validate(entry)
	_check(not validation.valid and not validation.errors.is_empty(), "Invalid metadata has diagnostics: " + label)
	_check(Geometry.footprints(entry, Vector2(400, 300), 1.0).is_empty(), "No contact fallback: " + label)
	_check(not Geometry.alpha_bounds(entry, Vector2(400, 300), 1.0).has_area(), "No bounds fallback: " + label)
	_check(Geometry.sort_y(entry, Vector2(400, 300), 1.0) == null, "No depth fallback: " + label)
	_check(not Geometry.should_occlude(entry, Vector2(400, 300), 1.0, Vector2(400, 260), 56, 24), "No visibility fallback: " + label)
	# NaN cannot compare equal; serializing provides a deterministic mutation witness.
	_check(var_to_str(entry) == var_to_str(before), "Invalid input not mutated: " + label)


func _test_invalid_metadata() -> void:
	for key: String in ["native_canvas", "alpha_bbox", "pivot_native", "footprints_native", "sort_offset_native"]:
		var missing: Dictionary = entries.house.duplicate(true)
		missing.erase(key)
		_reject(missing, "missing " + key)
	var mutations := [
		["native_canvas", [192, 0]], ["native_canvas", [192.5, 192]], ["native_canvas", [true, 192]],
		["native_canvas", [192, INF]], ["alpha_bbox", [5, 3, 0, 188]], ["alpha_bbox", [5, 3, -1, 188]],
		["alpha_bbox", [5, 3, 188, 188]], ["alpha_bbox", [5, 3, 175.5, 188]], ["alpha_bbox", "5,3,175,188"],
		["pivot_native", [193, 188]], ["pivot_native", [-1, 188]], ["pivot_native", [86, NAN]], ["pivot_native", [86]],
		["sort_offset_native", "0"], ["sort_offset_native", NAN], ["sort_offset_native", true],
		["footprints_native", []], ["footprints_native", [[0, 0, 0, 1]]], ["footprints_native", [[0, 0, 3]]],
		["footprints_native", [[0, 0, 3, INF]]], ["footprints_native", [[-100, -14, 142, 16]]],
		["footprints_native", [[-82, -14, 3, 3]]], ["door_native", [70, 104, 33, 0]],
		["door_native", [70, 104, 130, 70]], ["door_native", [0, 104, 3, 30]],
		["geometry_units", "world_units"], ["scale", 1.0], ["world_units_per_source_pixel", 0.8]]
	for mutation: Array in mutations:
		var bad: Dictionary = entries.house.duplicate(true)
		bad[mutation[0]] = mutation[1]
		_reject(bad, str(mutation[0]) + "=" + str(mutation[1]))
	var blocked: Dictionary = entries.arch.duplicate(true)
	blocked.footprints_native.append([-10, -10, 20, 12])
	_reject(blocked, "authored solid blocks declared arch passage")
	_reject({}, "empty prop")


func _test_invalid_context() -> void:
	for scale: float in [0.0, -1.0, NAN, INF, 1.0e300, 1.0e-300]:
		_check(Geometry.footprints(entries.house, Vector2(400, 300), scale).is_empty(), "Invalid global scale gives no contacts")
		_check(not Geometry.alpha_bounds(entries.house, Vector2(400, 300), scale).has_area(), "Invalid global scale gives no bounds")
		_check(Geometry.sort_y(entries.house, Vector2(400, 300), scale) == null, "Invalid global scale gives no depth")
		_check(not Geometry.should_occlude(entries.house, Vector2(400, 300), scale, Vector2(400, 260), 56, 24), "Invalid global scale cannot occlude")
	for feet: Vector2 in [Vector2(INF, 300), Vector2(400, NAN)]:
		_check(Geometry.footprints(entries.house, feet, 1.0).is_empty(), "Invalid anchor gives no contacts")
		_check(not Geometry.alpha_bounds(entries.house, feet, 1.0).has_area(), "Invalid anchor gives no bounds")
		_check(Geometry.sort_y(entries.house, feet, 1.0) == null, "Invalid anchor gives no depth")
		_check(not Geometry.should_occlude(entries.house, feet, 1.0, Vector2(400, 260), 56, 24), "Invalid prop anchor cannot occlude")
		_check(not Geometry.should_occlude(entries.house, Vector2(400, 300), 1.0, feet, 56, 24), "Invalid actor anchor cannot occlude")
		_check(not Geometry.actor_rect(feet, 56, 24).has_area(), "Invalid actor anchor gives no body")
	for size: Vector2 in [Vector2(0, 24), Vector2(-1, 24), Vector2(56, 0), Vector2(56, -1), Vector2(INF, 24), Vector2(56, NAN)]:
		_check(not Geometry.actor_rect(Vector2(400, 260), size.x, size.y).has_area(), "Invalid actor dimensions give no body")
		_check(not Geometry.should_occlude(entries.house, Vector2(400, 300), 1.0, Vector2(400, 260), size.x, size.y), "Invalid actor dimensions cannot occlude")


func _test_purity_and_translation() -> void:
	var entry: Dictionary = entries.tree.duplicate(true)
	entry.geometry_units = "native_pixels"
	var before := entry.duplicate(true)
	var delta := Vector2(-120.5, 73.25)
	var at := Vector2(400.5, 300.25)
	for scale: float in SCALES:
		var original := Geometry.alpha_bounds(entry, at, scale)
		var translated := Geometry.alpha_bounds(entry, at + delta, scale)
		_close_rect(translated, Rect2(original.position + delta, original.size), "Translation does not change source scale or pivot")
		var local := Geometry.footprints(entry, at, scale)
		var moved := Geometry.footprints(entry, at + delta, scale)
		_close_rect(moved[0], Rect2(local[0].position + delta, local[0].size), "Ground and visual transforms share anchor")
		_check(is_equal_approx(Geometry.sort_y(entry, at + delta, scale) - Geometry.sort_y(entry, at, scale), delta.y), "Depth shifts with feet")
		_check(Geometry.should_occlude(entry, at, scale, at - Vector2(0, 35), 47, 20) == Geometry.should_occlude(entry, at + delta, scale, at - Vector2(0, 35) + delta, 47, 20), "Occlusion invariant under whole scene translation")
	_check(entry == before, "Queries do not mutate manifest")
	var editable := Geometry.footprints(entry, at, 1.0)
	editable[0] = Rect2(0, 0, 999, 999)
	_check(entry == before and Geometry.footprints(entry, at, 1.0)[0] != editable[0], "Returned shapes never alias metadata")
