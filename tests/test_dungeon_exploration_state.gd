extends SceneTree
## Pure versioned-state gate. Does not edit Game, save files or distribution.
const State = preload("res://scripts/generation/dungeon_exploration_state.gd")
const Codec = preload("res://scripts/generation/dungeon_layout_codec.gd")
const Dispatch = preload("res://scripts/generation/dungeon_generator_dispatch.gd")
const Frozen = preload("res://scripts/generation/dungeon_generator_v1.gd")
const REFERENCE := "res://docs/evidence/e1_tile_alignment_20261022/dungeon_v1_reference01.json"
const REFERENCE_SHA := "9b34ff5114bd5a48284c35d6a5cfae3d48942bcb54326d10e5652e1521a8177b"
const CAPS := ["copper/1x1", "copper/2x2"]
const SIZES := [Vector2i.ONE, Vector2i(2, 2)]
var checks := 0
var failures: Array[String] = []
var cases: Array[Dictionary] = []
var output_root := ""
var before: Dictionary = {}
var pure_reference_cases := 0
var bounded_upgrade_cases := 0
var out_of_game_domain_refusals := 0
var variant_type_refusals: Array[Dictionary] = []
var fast_binding_cases: Array[Dictionary] = []

func _initialize() -> void:
	_run.call_deferred()

func _check(condition: bool, label: String) -> bool:
	checks += 1
	if not condition:
		failures.append(label)
	return condition

func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--evidence-root=") and output_root.is_empty():
			output_root = argument.trim_prefix("--evidence-root=")
		else:
			push_error("Only one --evidence-root is supported")
			quit(1)
			return
	if output_root.is_empty():
		output_root = "res://test-results/dungeon_exploration_state_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root):
		push_error("Use a NEW bounded test-results directory")
		quit(1)
		return
	before = _hashes()
	if not _check(FileAccess.get_sha256(REFERENCE) == REFERENCE_SHA, "Pre-existing V1 corpus pinned before testing"):
		_finish()
		return
	var reference: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(REFERENCE))
	for row: Dictionary in reference.cases:
		_reference_case(row)
	_v2_case()
	_variant_type_guards()
	_fast_binding_cases()
	_guards()
	_check(cases.size() == 19, "All eighteen reference cases and V2 state case completed")
	_check(pure_reference_cases == 18 and bounded_upgrade_cases == 14 and out_of_game_domain_refusals == 4, "Separate eighteen pure oracles, fourteen Game-domain upgrades and four world-seed refusals")
	_finish()

func _reference_case(row: Dictionary) -> void:
	var seed: int = String(row.world_seed).to_int()
	var day: int = int(row.day)
	var index: int = int(row.effective_floor)
	var old: Dictionary = {"schema_version": 1, "generator_version": 1, "instances": {row.identity: row.example_record.duplicate(true)}}
	var old_literal: String = JSON.stringify(old, "", true, true)
	# The frozen-generator corpus intentionally exceeds Game's world-seed
	# domain in four cases. They remain valid pure int64 oracles, not valid
	# personal-save migration fixtures. Never widen the Game domain to pass.
	var oracle: Dictionary = Dispatch.generate(1, row.effective_seed, index, row.endless)
	if not _check(oracle.valid and oracle.digest == row.layout_digest and JSON.stringify(oracle.data, "", true, true) == row.canonical_layout_json, "Pure frozen V1 oracle remains valid across full int64 corpus: " + row.case_id):
		return
	pure_reference_cases += 1
	if seed < -State.MAX_WORLD_SEED or seed > State.MAX_WORLD_SEED:
		var refused: Dictionary = State.upgrade_v1(old, seed, day)
		var rejected: bool = not refused.valid and refused.state.is_empty()
		_check(rejected and State.empty(seed, day).is_empty(), "Out-of-Game-domain world seed refuses without fabricated upgraded state: " + row.case_id)
		_check(JSON.stringify(old, "", true, true) == old_literal, "Refusal preserves full pure legacy oracle: " + row.case_id)
		if rejected:
			out_of_game_domain_refusals += 1
		cases.append({"case": row.case_id, "namespace": row.identity, "digest": oracle.digest, "world_seed": row.world_seed, "pure_oracle_passed": true, "game_domain_upgrade_refused": rejected, "reason_code": refused.reason_code})
		return
	var upgraded: Dictionary = State.upgrade_v1(old, seed, day)
	if not _check(upgraded.valid, "Upgrade exact legacy reference: " + row.case_id + ":" + str(upgraded.reason_code)):
		return
	bounded_upgrade_cases += 1
	var value: Dictionary = upgraded.state
	_check(State.valid(value, seed, day), "Upgraded state validates: " + row.case_id)
	_check(JSON.stringify(old, "", true, true) == old_literal, "Upgrade never mutates legacy input: " + row.case_id)
	_check(JSON.stringify(value.instances[row.identity], "", true, true) == JSON.stringify(row.example_record, "", true, true), "Seven-field legacy record retained literally: " + row.case_id)
	_check(value.instances[row.identity].size() == 7 and not value.has("generator_version"), "No extra fields or ambiguous global generator version")
	for endless: bool in [false, true]:
		var key: String = State.exploration_key(seed, day, endless)
		_check(value.explorations.has(key) and value.explorations[key].generator_version == 1 and not value.explorations[key].has("floor"), "Current-day story/endless pinned to floorless V1 descriptor")
	var prepared: Dictionary = State.resolve_floor(value, seed, day, index, row.endless)
	if not _check(prepared.valid, "Resolve migrated reference via pinned version: " + row.case_id):
		return
	_check(prepared.namespace == row.identity and prepared.envelope.native_layout_digest == row.layout_digest, "Exact namespace and digest from preserved corpus")
	_check(JSON.stringify(prepared.data, "", true, true) == row.canonical_layout_json, "Whole native V1 layout equals prior corpus")
	_check(_json_equal(prepared.ids, row.initial_hp_by_id) and _json_equal(prepared.resource_kinds, row.resource_kind_by_id), "Original ordinal roster and kinds retained")
	var decoded: Dictionary = Codec.decode(_json(prepared.envelope))
	_check(decoded.valid and decoded.resource_hp == prepared.envelope.resource_hp and decoded.removed == prepared.envelope.removed, "Ephemeral V1 codec envelope accepts original deltas")
	var registered: Dictionary = State.register_floor(value, seed, day, index, row.endless, prepared.data)
	_check(registered.valid and registered.state == value, "Registering existing floor is idempotent and preserves literal legacy record")
	var future_index: int = index + 1 if row.endless else 7 if index != 7 else 8
	if row.endless and index == 1000000:
		future_index = 999999
		_check(not State.resolve_floor(value, seed, day, 1000001, true).valid, "Endless maximum floor refuses out-of-contract next floor: " + row.case_id)
	var future: Dictionary = State.resolve_floor(value, seed, day, future_index, row.endless)
	var expected: Dictionary = Frozen.generate(String(row.effective_seed).to_int(), future_index, row.endless)
	_check(future.valid and future.spec.generator_version == 1 and future.data == expected, "Unvisited floor of migrated exploration remains frozen V1: " + row.case_id + ":" + str(future_index))
	_check(not State.select_new(value, seed, day, row.endless, 2, CAPS, SIZES).valid, "Visited V1 exploration cannot silently promote to V2")
	var parsed: Variant = _json(value)
	_check(State.valid(parsed, seed, day) and State.resolve_floor(parsed, seed, day, index, row.endless).valid, "Schema2 native state survives actual JSON stringify/parse")
	cases.append({"case": row.case_id, "namespace": prepared.namespace, "digest": prepared.context.native_layout_digest, "unvisited_floor": future_index, "legacy_record_fields": value.instances[row.identity].size(), "roster_size": prepared.ids.size()})

func _v2_case() -> void:
	var value: Dictionary = State.empty(81427, 1)
	var initial: Dictionary = value.duplicate(true)
	_check(State.valid(value, 81427, 1), "Fresh schema2 defaults to V1 in both modes")
	var selected: Dictionary = State.select_new(value, 81427, 1, false, 2, CAPS, SIZES)
	if not _check(selected.valid, "Explicit opt-in selects V2 before any floor exists"):
		return
	value = selected.state
	_check(initial == State.empty(81427, 1), "Selection does not mutate caller state")
	var key: String = State.exploration_key(81427, 1, false)
	_check(value.explorations[key].requested_sizes == [[1, 1], [2, 2]] and not value.explorations[key].has("floor"), "Persisted descriptor has JSON pairs and no floor")
	_check(State.floor_identity(value, 81427, 1, 1, false) == "g2:s82424:d1:story:f1", "Namespace follows selected descriptor")
	_check(State.floor_identity(value, 81427, 1, 1, true) == "g1:s82424:d1:endless:f1", "Other mode remains independently pinned V1")
	_check(State.select_new(value, 81427, 1, false, 2, ["copper/2x2", "copper/1x1"], [Vector2i(2, 2), Vector2i.ONE]).state == value, "Identical canonical V2 selection is a no-op under input permutation")
	_check(not State.select_new(value, 81427, 1, false, 1).valid, "Selected V2 descriptor cannot downgrade even before registration")
	_check(not State.select_new(value, 81427, 1, false, 2, ["stone/1x1", "copper/1x1", "copper/2x2"], SIZES).valid, "Unused capacity difference is still a locked descriptor change")
	var floor_one: Dictionary = State.resolve_floor(value, 81427, 1, 1, false)
	if not _check(floor_one.valid, "Resolve canonical V2 floor before register"):
		return
	_check(not State.replace_deltas(value, 81427, 1, 1, false, floor_one.context, {}, {}).valid, "No delta association before floor registration")
	var wrong_data: Dictionary = floor_one.data.duplicate(true)
	wrong_data.ores.reverse()
	_check(not State.register_floor(value, 81427, 1, 1, false, wrong_data).valid and value.instances.is_empty(), "Structurally similar ordinal permutation is not accepted as canonical floor")
	var registration: Dictionary = State.register_floor(value, 81427, 1, 1, false, floor_one.data)
	if not _check(registration.valid, "Register complete canonical floor and envelope"):
		return
	value = registration.state
	_check(State.valid(value, 81427, 1), "Registered V2 schema2 validates")
	var name: String = registration.namespace
	_check(value.instances[name].has("codec_schema") and not value.instances[name].has("seed") and not value.instances[name].has("day_hp"), "V2 keeps exactly codec envelope, without a second HP authority")
	var id := "ore:1:1:false:1"
	var changed: Dictionary = State.replace_deltas(value, 81427, 1, 1, false, floor_one.context, {id: 1}, {})
	if not _check(changed.valid, "Valid shared entity partial HP updates V2 envelope hash"):
		return
	_check(value.instances[name].resource_hp.is_empty(), "Delta update leaves original caller value untouched")
	value = changed.state
	var decoded: Dictionary = Codec.decode(_json(value.instances[name]))
	_check(decoded.valid and decoded.resource_hp == {id: 1} and decoded.digest == floor_one.context.native_layout_digest, "V2 checksum updated while immutable layout digest preserved")
	var parsed: Variant = _json(value)
	_check(State.valid(parsed, 81427, 1), "JSON-parsed V2 descriptors and envelopes validate with native type reconstruction")
	var reloaded: Dictionary = State.resolve_floor(parsed, 81427, 1, 1, false)
	_check(reloaded.valid and reloaded.data == floor_one.data and reloaded.envelope.resource_hp[id] == 1, "Same complete floor and partial HP resolve after JSON roundtrip")
	var removed: Dictionary = State.replace_deltas(parsed, 81427, 1, 1, false, reloaded.context, {}, {id: true})
	_check(removed.valid and State.valid(removed.state, 81427, 1) and removed.state.instances[name].resource_hp.is_empty(), "Shared removal replaces partial HP without duplicate authority")
	_check(State.select_new(removed.state, 81427, 1, false, 2, CAPS, SIZES).state == removed.state, "Identical selection remains no-op after records exist")
	var future: Dictionary = State.resolve_floor(removed.state, 81427, 1, 2, false)
	_check(future.valid and future.spec.generator_version == 2 and future.spec.capability_keys == floor_one.spec.capability_keys, "Unvisited V2 floor inherits exact descriptor, not current catalog")
	var foreign_generation: Dictionary = Dispatch.generate(2, "82424", 1, false, ["stone/1x1", "copper/1x1", "copper/2x2"], SIZES)
	var foreign_envelope: Dictionary = Codec.encode(foreign_generation.spec, 1)
	_check(foreign_envelope.valid and foreign_envelope.envelope.identity == name and foreign_envelope.envelope.native_layout_digest != floor_one.context.native_layout_digest, "Foreign coherent same-namespace envelope has different full context")
	var foreign: Dictionary = value.duplicate(true)
	foreign.instances[name] = foreign_envelope.envelope
	_check(not State.valid(foreign, 81427, 1), "Descriptor/record foreign-capacity mismatch refuses before deltas")
	var wrong_context: Dictionary = floor_one.context.duplicate(true)
	wrong_context.spec.capability_keys.append("stone/1x1")
	_check(not State.replace_deltas(value, 81427, 1, 1, false, wrong_context, {id: 1}, {}).valid, "Full expected context mandatory for caller delta update")
	for hp: Variant in [0, 2, 1.5, true, "1"]:
		_check(not State.replace_deltas(value, 81427, 1, 1, false, floor_one.context, {id: hp}, {}).valid, "Invalid HP update refuses atomically: " + str(hp))
	_check(not State.replace_deltas(value, 81427, 1, 1, false, floor_one.context, {id: 1}, {id: true}).valid, "Conflicting HP/removal refuses atomically")
	_check(not State.replace_deltas(value, 81427, 1, 1, false, floor_one.context, {"ore:2:1:false:1": 1}, {}).valid, "Foreign ordinal namespace refuses")
	cases.append({"case": "v2_state", "namespace": name, "digest": floor_one.context.native_layout_digest, "ore_id": id, "descriptor": value.explorations[key], "codec_schema": value.instances[name].codec_schema})

func _guards() -> void:
	var base: Dictionary = State.empty(81427, 1)
	for invalid: Dictionary in [{}, {"schema_version": 9, "explorations": {}, "instances": {}}, {"schema_version": 2, "explorations": {}, "instances": {}}, {"schema_version": 2, "explorations": [], "instances": {}}]:
		_check(not State.valid(invalid, 81427, 1), "Invalid top-level state refuses")
	_check(State.empty(9007199254740992, 1).is_empty() and State.empty(81427, 0).is_empty(), "World seed bounds and day bounds preserved")
	_check(State.floor_identity({}, 81427, 1, 1, false).is_empty(), "Missing descriptor never means fallback V1")
	for version: int in [0, 3, 9]:
		_check(not State.select_new(base, 81427, 1, false, version).valid, "Unknown generator refuses: " + str(version))
	for index: int in [0, 13, 1000001]:
		_check(not State.resolve_floor(base, 81427, 1, index, false).valid, "Noncanonical story floor refuses: " + str(index))
	_check(not State.select_new(base, 81427, 1, false, 2, ["copper/1x1", "copper/1x1"], [Vector2i.ONE]).valid, "Duplicate capability refuses")
	_check(not State.select_new(base, 81427, 1, false, 2, CAPS, [Vector2i.ONE, Vector2i.ONE]).valid, "Duplicate requested size refuses")
	var bad: Dictionary = base.duplicate(true)
	bad.extra = true
	_check(not State.valid(bad, 81427, 1), "Unknown top-level field refuses")
	bad = base.duplicate(true)
	var key: String = State.exploration_key(81427, 1, false)
	bad.explorations[key].floor = 1
	_check(not State.valid(bad, 81427, 1), "Floor in exploration descriptor refuses")
	bad = base.duplicate(true)
	bad.explorations[key].effective_seed = "082424"
	_check(not State.valid(bad, 81427, 1), "Noncanonical effective seed refuses")
	bad = base.duplicate(true)
	bad.explorations[key].day = 2
	_check(not State.valid(bad, 81427, 1), "Future-day descriptor refuses")
	bad = base.duplicate(true)
	bad.explorations.erase(key)
	_check(not State.valid(bad, 81427, 1), "Current-day mode descriptor mandatory even with no visited floor")
	var old: Dictionary = {"schema_version": 1, "generator_version": 3, "instances": {}}
	_check(not State.upgrade_v1(old, 81427, 1).valid, "Unsupported old generator is not migrated by fallback")
	var canonical: Dictionary = Dispatch.generate(1, "82424", 1, false)
	old = {"schema_version": 1, "generator_version": 1, "instances": {"g1:s82424:d1:story:f1": {"seed": "82424", "day": 1, "floor": 1, "endless": false, "layout_digest": "0".repeat(64), "resource_hp": {}, "removed": {}}}}
	_check(not State.upgrade_v1(old, 81427, 1).valid, "Incompatible old digest refuses without cleaning deltas")
	old.instances["g1:s82424:d1:story:f1"].layout_digest = canonical.digest
	old.instances["g1:s82424:d1:story:f1"].resource_hp = {"ore:1:1:false:999": 1}
	_check(not State.upgrade_v1(old, 81427, 1).valid, "Unknown legacy delta refuses rather than carrying opaque ordinal")
	var limit: Dictionary = base.duplicate(true)
	for index: int in range(State.MAX_INSTANCES + 1):
		limit.instances[str(index)] = {}
	_check(not State.valid(limit, 81427, 1), "Instance limit refuses before generating records")
	limit = base.duplicate(true)
	for index: int in range(State.MAX_EXPLORATIONS + 1):
		limit.explorations[str(index)] = {}
	_check(not State.valid(limit, 81427, 1), "Exploration limit refuses before inspecting unbounded descriptors")
	_check(State.MAX_EXPLORATIONS >= State.MAX_INSTANCES + 2, "Descriptor cap allows every legacy record plus both current-day defaults")
	# Older-day records may coexist with the current-day descriptor; no floor
	# or date is clamped merely to make the upgraded state validate.
	var historic: Dictionary = {"schema_version": 1, "generator_version": 1, "instances": {"g1:s82424:d1:story:f1": {"seed": "82424", "day": 1, "floor": 1, "endless": false, "layout_digest": canonical.digest, "resource_hp": {"ore:1:1:false:0": 1}, "removed": {}}}}
	var upgraded: Dictionary = State.upgrade_v1(historic, 81427, 3)
	_check(upgraded.valid and State.valid(upgraded.state, 81427, 3) and upgraded.state.instances["g1:s82424:d1:story:f1"].day == 1, "Historical record remains original day while current defaults use day3")

func _variant_type_guards() -> void:
	var base: Dictionary = State.empty(81427, 1)
	var prepared: Dictionary = State.resolve_floor(base, 81427, 1, 1, false)
	if not _check(prepared.valid, "Prepare legitimate V1 base for malformed Variant controls"):
		return
	var registered: Dictionary = State.register_floor(base, 81427, 1, 1, false, prepared.data)
	if not _check(registered.valid, "Register legitimate V1 Variant-control fixture"):
		return
	var value: Dictionary = registered.state
	var key: String = State.exploration_key(81427, 1, false)
	for field: String in ["seed", "layout_digest"]:
		for malformed: Variant in [82424, true, [], {}]:
			var bad: Dictionary = value.duplicate(true)
			bad.instances[prepared.namespace][field] = malformed
			_type_refusal(bad, "v1_record_" + field + "_type_" + str(typeof(malformed)))
	for malformed: Variant in [82424, true, [], {}]:
		var bad: Dictionary = value.duplicate(true)
		bad.explorations[key].effective_seed = malformed
		_type_refusal(bad, "v1_descriptor_effective_seed_type_" + str(typeof(malformed)))
	var selected: Dictionary = State.select_new(base, 81427, 1, false, 2, CAPS, SIZES)
	if not _check(selected.valid, "Prepare legitimate V2 descriptor for Variant controls"):
		return
	var generated: Dictionary = State.resolve_floor(selected.state, 81427, 1, 1, false)
	if not _check(generated.valid, "Prepare legitimate V2 floor for Variant controls"):
		return
	var added: Dictionary = State.register_floor(selected.state, 81427, 1, 1, false, generated.data)
	if not _check(added.valid, "Register legitimate V2 Variant-control fixture"):
		return
	value = added.state
	for field: String in ["effective_seed", "placement_policy_id", "terrain_source_sha256"]:
		for malformed: Variant in [82424, true, [], {}]:
			var bad: Dictionary = value.duplicate(true)
			bad.explorations[key][field] = malformed
			_type_refusal(bad, "v2_descriptor_" + field + "_type_" + str(typeof(malformed)))
	for field: String in ["codec_schema", "effective_seed", "placement_policy_id", "terrain_source_sha256"]:
		for malformed: Variant in [82424, true, [], {}]:
			var bad: Dictionary = value.duplicate(true)
			if field == "codec_schema":
				bad.instances[generated.namespace][field] = malformed
			else:
				bad.instances[generated.namespace].spec[field] = malformed
			_type_refusal(bad, "v2_record_" + field + "_type_" + str(typeof(malformed)))
	_check(variant_type_refusals.size() == 40, "Forty malformed Variant boundaries exercised")

func _type_refusal(value: Dictionary, label: String) -> void:
	var literal: String = JSON.stringify(value, "", true, true)
	var accepted: bool = State.valid(value, 81427, 1)
	var resolved: Dictionary = State.resolve_floor(value, 81427, 1, 1, false)
	var refused: bool = not accepted and not resolved.valid and resolved.state.is_empty()
	_check(refused, "Malformed Variant returns structured refusal without script exception: " + label)
	_check(JSON.stringify(value, "", true, true) == literal, "Malformed Variant refusal never mutates caller: " + label)
	variant_type_refusals.append({"case": label, "refused": refused, "reason_code": resolved.reason_code})

func _fast_binding_cases() -> void:
	for version: int in [1, 2]:
		var value: Dictionary = State.empty(81427, 1)
		if version == 2:
			var selected: Dictionary = State.select_new(value, 81427, 1, false, version, CAPS, SIZES)
			if not _check(selected.valid, "Select V2 for private binding case"):
				continue
			value = selected.state
		var initial: Dictionary = State.resolve_floor(value, 81427, 1, 1, false)
		if not _check(initial.valid, "Resolve floor for private binding: " + str(version)):
			continue
		var registered: Dictionary = State.register_floor(value, 81427, 1, 1, false, initial.data)
		if not _check(registered.valid, "Register floor for private binding: " + str(version)):
			continue
		# Exercise raw JSON numeric normalization before caching V2. This is a
		# private prepared binding, never a deserialized token from a save file.
		value = _json(registered.state)
		var prepared: Dictionary = State.resolve_floor(value, 81427, 1, 1, false)
		var made: Dictionary = State.prepare_delta_binding(prepared)
		if not _check(made.valid, "Canonical binding prepared from JSON-domain floor: " + str(version)):
			continue
		var binding: Dictionary = made.binding
		var literal: String = JSON.stringify(binding, "", true, true)
		var prepared_literal: String = JSON.stringify(prepared, "", true, true)
		_check(State.binding_matches_context(binding, prepared.context), "Private binding matches independently held registered context: " + str(version))
		_check(State.binding_matches_context(binding, _json(prepared.context)), "Context association normalizes JSON integer/float representation")
		_check(not State.binding_matches_context(null, prepared.context) and not State.binding_matches_context(binding, {}), "Context checker rejects missing/invalid structures")
		var wrong_context: Dictionary = prepared.context.duplicate(true)
		wrong_context.day = 2
		_check(not State.binding_matches_context(binding, wrong_context), "Same binding cannot attach to another expected day")
		wrong_context = prepared.context.duplicate(true)
		wrong_context.native_layout_digest = "0".repeat(64)
		_check(not State.binding_matches_context(binding, wrong_context), "Same namespace is insufficient when expected native digest differs")
		if version == 2:
			wrong_context = prepared.context.duplicate(true)
			wrong_context.spec.capability_keys.append("stone/1x1")
			_check(not State.binding_matches_context(binding, wrong_context), "Context association includes unused capacities, not identity alone")
			var foreign_selected: Dictionary = State.select_new(State.empty(81427, 1), 81427, 1, false, 2, ["stone/1x1", "copper/1x1", "copper/2x2"], SIZES)
			if not _check(foreign_selected.valid, "Select foreign canonical binding configuration"):
				continue
			var foreign_prepared: Dictionary = State.resolve_floor(foreign_selected.state, 81427, 1, 1, false)
			if not _check(foreign_prepared.valid, "Resolve foreign canonical binding configuration"):
				continue
			var foreign_bound: Dictionary = State.prepare_delta_binding(foreign_prepared)
			_check(foreign_bound.valid and foreign_prepared.namespace == prepared.namespace and foreign_prepared.context.native_layout_digest != prepared.context.native_layout_digest, "Foreign comparison uses an actually canonical factory binding with same identity")
			_check(foreign_bound.valid and not State.binding_matches_context(foreign_bound.binding, prepared.context), "Legitimate foreign factory binding cannot attach to expected floor context")
		var id := "ore:1:1:false:0"
		var hp: Dictionary = {id: 1.0}
		var removed: Dictionary = {"ore:1:1:false:1": true, "chest:1:1:false:0": true, "enemy:1:1:false:0": true}
		var applied: Dictionary = State.apply_verified_floor_deltas(binding, hp, removed)
		if not _check(applied.valid, "Apply private verified floor deltas without regeneration: " + str(version)):
			continue
		_check(typeof(applied.record.resource_hp[id]) == TYPE_INT, "Fast HP normalized to native integer")
		_check(applied.record.resource_hp == {id: 1} and applied.record.removed == removed, "Fast delta record contains exact full HP/removal maps")
		_check(JSON.stringify(binding, "", true, true) == literal and JSON.stringify(prepared, "", true, true) == prepared_literal, "Fast path cannot mutate binding or prepared caller input")
		_check(hp[id] == 1.0 and typeof(hp[id]) == TYPE_FLOAT, "Fast path does not normalize caller dictionary in place")
		var strict: Dictionary = State.replace_deltas(value, 81427, 1, 1, false, prepared.context, hp, removed)
		_check(strict.valid and _json_equal(strict.state.instances[prepared.namespace], applied.record), "Private fast record equals original strict regenerating transaction: " + str(version))
		var replaced: Dictionary = value.duplicate(true)
		replaced.instances[prepared.namespace] = applied.record
		_check(State.valid(replaced, 81427, 1), "Full strict state validator accepts fast record: " + str(version))
		if version == 2:
			var decoded: Dictionary = Codec.decode(_json(applied.record))
			_check(decoded.valid and decoded.resource_hp == {id: 1} and decoded.removed == removed and decoded.digest == prepared.context.native_layout_digest, "Independent codec decode accepts canonical V2 fast rehash after JSON roundtrip")
			_check(typeof(binding.record.spec.floor) == TYPE_INT and typeof(binding.record.day) == TYPE_INT, "Factory canonicalizes raw parsed V2 numeric fields before cached hashing")
		else:
			_check(applied.record.size() == 7 and applied.record.seed == prepared.record.seed and applied.record.layout_digest == prepared.record.layout_digest, "Fast V1 preserves original seven fields and immutable legacy metadata")
		var removed_only: Dictionary = State.apply_verified_floor_deltas(binding, {}, {id: true})
		_check(removed_only.valid and removed_only.record.resource_hp.is_empty() and removed_only.record.removed == {id: true}, "Fast removal clears partial HP without duplicate authority")
		var reject_count := 0
		for malformed: Variant in [0, 2, -1, 1.5, true, "1", INF, NAN]:
			var refusal: Dictionary = State.apply_verified_floor_deltas(binding, {id: malformed}, {})
			_check(not refusal.valid and refusal.record.is_empty(), "Fast invalid HP refuses structured: " + str(version) + ":" + str(malformed))
			reject_count += 1
		for malformed_removed: Variant in [false, 1, "true", {}, []]:
			var refusal: Dictionary = State.apply_verified_floor_deltas(binding, {}, {id: malformed_removed})
			_check(not refusal.valid and refusal.record.is_empty(), "Fast invalid removal refuses structured: " + str(version) + ":" + str(malformed_removed))
			reject_count += 1
		for foreign_id: String in ["ore:2:1:false:0", "ore:1:2:false:0", "ore:1:1:true:0", "ore:1:1:false:999", "enemy:1:1:false:0", "chest:1:1:false:0", "ore:1:1:false:" + "x".repeat(201)]:
			_check(not State.apply_verified_floor_deltas(binding, {foreign_id: 1}, {}).valid, "Fast HP requires known ore ordinal from exact floor: " + foreign_id)
			reject_count += 1
		_check(not State.apply_verified_floor_deltas(binding, {id: 1}, {id: true}).valid, "Fast conflicting HP and removal refuse")
		_check(not State.apply_verified_floor_deltas(binding, {}, {"enemy:2:1:false:0": true}).valid, "Fast foreign removed ID refuses")
		var oversized: Dictionary = {}
		for index: int in range(2001):
			oversized["ore:1:1:false:" + str(index)] = 1
		_check(not State.apply_verified_floor_deltas(binding, oversized, {}).valid and not State.apply_verified_floor_deltas(binding, {}, oversized).valid, "Fast delta maps enforce cap before iterating unbounded input")
		var malformed_binding: Dictionary = binding.duplicate(true)
		malformed_binding.binding_schema = 1
		_check(not State.apply_verified_floor_deltas(malformed_binding, {}, {}).valid, "Malformed private binding header refuses without Variant comparison error")
		_check(not State.binding_matches_context(malformed_binding, prepared.context), "Context checker validates binding schema type before comparison")
		malformed_binding = binding.duplicate(true)
		malformed_binding.record.resource_hp = []
		_check(not State.binding_matches_context(malformed_binding, prepared.context), "Context checker validates record field types before association")
		malformed_binding = binding.duplicate(true)
		malformed_binding.ids[id] = "2"
		_check(not State.apply_verified_floor_deltas(malformed_binding, {}, {}).valid, "Malformed known-HP type refuses before numeric comparison")
		malformed_binding = binding.duplicate(true)
		malformed_binding.ids["ore:2:1:false:0"] = 2
		_check(not State.apply_verified_floor_deltas(malformed_binding, {}, {}).valid, "Binding roster with foreign namespace refuses")
		var malformed_prepared: Dictionary = prepared.duplicate(true)
		malformed_prepared.ids[id] = 99
		_check(not State.prepare_delta_binding(malformed_prepared).valid, "Factory rebuilds canonical roster instead of trusting supplied initial HP")
		malformed_prepared = prepared.duplicate(true)
		malformed_prepared.context.native_layout_digest = "0".repeat(64)
		_check(not State.prepare_delta_binding(malformed_prepared).valid, "Factory compares complete prepared context against regenerated canonical data")
		_check(JSON.stringify(binding, "", true, true) == literal and JSON.stringify(prepared, "", true, true) == prepared_literal, "All fast-path refusals preserve source binding and prepared floor")
		fast_binding_cases.append({"version": version, "namespace": prepared.namespace, "digest": prepared.context.native_layout_digest, "negative_controls": reject_count + 8, "strict_equivalence": strict.valid and _json_equal(strict.state.instances[prepared.namespace], applied.record), "scope": "Private cache binding only; provenance of arbitrary binding dictionaries is not established by the fast API. Game attestation/cache invalidation and actual timing require separate root integration gates."})
	_check(fast_binding_cases.size() == 2, "Both V1 and V2 private delta binding cases completed")

func _json(value: Variant) -> Variant:
	return JSON.parse_string(JSON.stringify(value, "", true, true))

func _json_equal(left: Variant, right: Variant) -> bool:
	return _json(left) == _json(right)

func _hashes() -> Dictionary:
	var result: Dictionary = {}
	for path: String in ["res://scripts/generation/dungeon_exploration_state.gd", "res://tests/test_dungeon_exploration_state.gd", "res://scripts/generation/dungeon_generator_dispatch.gd", "res://scripts/generation/dungeon_layout_codec.gd", "res://scripts/generation/dungeon_generator_v1.gd", "res://scripts/generation/dungeon_generator_v2.gd", "res://scripts/dungeon_persistence.gd", "res://scripts/dungeon_generator.gd", REFERENCE]:
		result[path] = FileAccess.get_sha256(path)
	return result

func _finish() -> void:
	var after: Dictionary = _hashes()
	_check(after == before, "Pure facade, test and pinned dependencies unchanged during run")
	var report: Dictionary = {"checks": checks, "failures": failures, "passed": failures.is_empty(), "cases": cases, "case_count": cases.size(), "pure_reference_cases": pure_reference_cases, "bounded_upgrade_cases": bounded_upgrade_cases, "out_of_game_domain_refusals": out_of_game_domain_refusals, "variant_type_refusals": variant_type_refusals, "fast_binding_cases": fast_binding_cases, "sources_before": before, "sources_after": after, "sources_stable": after == before, "scope": "Pure schema2 exploration/instance facade with 18 preserved pure V1 int64 oracles, 14 Game-domain legacy record upgrades and four correct refusals outside Game world-seed int53 domain. Forty malformed Variant boundaries must return structured refusals without native script errors; report booleans alone never certify a clean console. Private prepared delta bindings V1/V2 match the original strict transaction and V2 codec; arbitrary binding dictionaries are NOT externally verified authorization. Game-owned state attestation/invalidation and actual performance are separate root gates. Future unvisited V1 floors, explicit V2 selection, canonical data registration, JSON domain, full-context delta updates and refusal controls. No Game/World/Main consumer, actual Save5/V4 file migration, input, art, distribution, reward, benchmark of 512 floors, export or E1 completion is claimed."}
	DirAccess.make_dir_recursive_absolute(output_root)
	var file := FileAccess.open(output_root + "/report.json", FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(report, "\t"))
		file.close()
	else:
		_check(false, "Write pure exploration report")
	print("%s: %d checks; %d cases; %d failures" % ["PASS_DUNGEON_EXPLORATION_STATE" if failures.is_empty() else "FAIL_DUNGEON_EXPLORATION_STATE", checks, cases.size(), failures.size()])
	quit(0 if failures.is_empty() else 1)
