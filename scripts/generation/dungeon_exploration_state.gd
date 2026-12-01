extends RefCounted
## Pure Save5 dungeon facade. A floorless descriptor selects the generator
## BEFORE any ordinal IDs are interpreted. No Game, files, rewards or art.
const Dispatch = preload("res://scripts/generation/dungeon_generator_dispatch.gd")
const Codec = preload("res://scripts/generation/dungeon_layout_codec.gd")
const Legacy = preload("res://scripts/dungeon_persistence.gd")
const SCHEMA_VERSION := 2
const MAX_INSTANCES := 512
const MAX_EXPLORATIONS := 1026
const MAX_DAY := 10000000
const MAX_WORLD_SEED := 9007199254740991
const MAX_ABYSS_RUN := 1000000
const ABYSS_SEED_STEP := 1000000007
const V1_DESCRIPTOR_KEYS := ["generator_version", "effective_seed", "day", "endless"]
const V2_DESCRIPTOR_KEYS := ["generator_version", "effective_seed", "day", "endless", "placement_policy_id", "terrain_source_sha256", "capability_keys", "requested_sizes"]
const V3_DESCRIPTOR_KEYS := ["generator_version", "effective_seed", "day", "endless", "run_index"]
const V1_RECORD_KEYS := ["seed", "day", "floor", "endless", "layout_digest", "resource_hp", "removed"]
const BINDING_SCHEMA := "lv_private_prepared_dungeon_delta_binding_1"

static func empty(world_seed: int, day: int) -> Dictionary:
	if not _context_valid(world_seed, day):
		return {}
	var result: Dictionary = {"schema_version": SCHEMA_VERSION, "explorations": {}, "instances": {}}
	for endless: bool in [false, true]:
		var descriptor: Dictionary = _make_descriptor(world_seed, day, endless, 1, [], [])
		result.explorations[exploration_key(world_seed, day, endless)] = descriptor.descriptor
	return result

static func exploration_key(world_seed: int, day: int, endless: bool) -> String:
	if not _context_valid(world_seed, day):
		return ""
	return "s%s:d%d:%s" % [str(world_seed + day * 997), day, "endless" if endless else "story"]

static func _abyss_key(world_seed: int) -> String:
	return "s%s:abyss" % world_seed

static func active_exploration_key(value: Variant, world_seed: int, day: int, endless: bool) -> String:
	if not _context_valid(world_seed, day):
		return ""
	if endless and value is Dictionary and value.get("explorations") is Dictionary and value.explorations.has(_abyss_key(world_seed)):
		return _abyss_key(world_seed)
	return exploration_key(world_seed, day, endless)

static func floor_identity(value: Variant, world_seed: int, day: int, floor_index: int, endless: bool) -> String:
	# Cheap descriptor-only identity for the simulation's caches. Full record
	# validation occurs in valid/floor/transactions, never a version fallback.
	if not _structure_valid(value, world_seed, day) or not _floor_valid(floor_index, endless):
		return ""
	var key := active_exploration_key(value, world_seed, day, endless)
	if not value.explorations.has(key):
		return ""
	var descriptor: Dictionary = value.explorations[key]
	if int(descriptor.generator_version) == 3 and floor_index > Dispatch.V3.MAX_FLOOR:
		return ""
	return _namespace(descriptor, floor_index)

static func upgrade_v1(old: Variant, world_seed: int, current_day: int) -> Dictionary:
	if not _context_valid(world_seed, current_day):
		return _error("invalid_world_context")
	if not _keys(old, ["schema_version", "generator_version", "instances"]):
		return _error("invalid_legacy_fields")
	if not Legacy.valid(old, world_seed, current_day) or int(old.generator_version) != 1:
		return _error("invalid_or_unsupported_legacy_state")
	if not Legacy.compatible(old):
		return _error("incompatible_legacy_layout")
	var result: Dictionary = empty(world_seed, current_day)
	result.instances = old.instances.duplicate(true)
	for record: Dictionary in result.instances.values():
		var record_day: int = int(record.day)
		var key: String = exploration_key(world_seed, record_day, record.endless)
		var descriptor: Dictionary = _make_descriptor(world_seed, record_day, record.endless, 1, [], [])
		result.explorations[key] = descriptor.descriptor
	if result.explorations.size() > MAX_EXPLORATIONS:
		return _error("exploration_limit")
	if not valid(result, world_seed, current_day):
		return _error("invalid_upgraded_state")
	return {"valid": true, "reason_code": "", "state": result}

static func valid(value: Variant, world_seed: int, current_day: int) -> bool:
	if not _structure_valid(value, world_seed, current_day):
		return false
	for name: Variant in value.instances:
		if not name is String or name.length() > 200:
			return false
		var checked: Dictionary = _record(value.instances[name], name, value.explorations, world_seed, current_day)
		if not checked.valid:
			return false
	return true

static func select_new(value: Variant, world_seed: int, day: int, endless: bool, version: int, capabilities: Array = [], sizes: Array = []) -> Dictionary:
	if not valid(value, world_seed, day):
		return _error("invalid_state")
	if version == 3:
		return _start_abyss(value, world_seed, day, endless, capabilities, sizes)
	if endless and value.explorations.has(_abyss_key(world_seed)):
		return _error("exploration_descriptor_locked")
	var made: Dictionary = _make_descriptor(world_seed, day, endless, version, capabilities, sizes)
	if not made.valid:
		return made
	var key: String = exploration_key(world_seed, day, endless)
	var current: Dictionary = value.explorations[key]
	if _same_json(current, made.descriptor):
		return {"valid": true, "reason_code": "", "state": value.duplicate(true)}
	if int(current.generator_version) != 1:
		return _error("exploration_descriptor_locked")
	for record_name: String in value.instances:
		var item: Dictionary = value.instances[record_name]
		var record_day: int = int(item.day)
		var record_endless: bool = item.endless if item.has("seed") else item.spec.endless
		if record_day == day and record_endless == endless:
			return _error("exploration_already_registered")
	var result: Dictionary = value.duplicate(true)
	result.explorations[key] = made.descriptor
	return {"valid": true, "reason_code": "", "state": result}

static func _start_abyss(value: Dictionary, world_seed: int, day: int, endless: bool, capabilities: Array, sizes: Array) -> Dictionary:
	if not endless or not capabilities.is_empty() or not sizes.is_empty():
		return _error("unsupported_abyss_context")
	var key := _abyss_key(world_seed)
	if value.explorations.has(key):
		return {"valid": true, "reason_code": "", "state": value.duplicate(true)}
	var current_key := exploration_key(world_seed, day, true)
	if int(value.explorations[current_key].generator_version) != 1:
		return _error("exploration_descriptor_locked")
	for record: Dictionary in value.instances.values():
		var record_endless: bool = record.endless if record.has("seed") else record.spec.endless
		if record_endless and int(record.day) == day:
			return _error("exploration_already_registered")
	if value.explorations.size() >= MAX_EXPLORATIONS:
		return _error("exploration_limit")
	var result: Dictionary = value.duplicate(true)
	result.explorations[key] = _abyss_descriptor(world_seed, day, 1)
	return {"valid": true, "reason_code": "", "state": result}

static func advance_abyss_day(value: Variant, world_seed: int, previous_day: int) -> Dictionary:
	if not _context_valid(world_seed, previous_day + 1) or not valid(value, world_seed, previous_day):
		return _error("invalid_day_transition")
	var result := empty(world_seed, previous_day + 1)
	var key := _abyss_key(world_seed)
	if value.explorations.has(key):
		result.explorations[key] = value.explorations[key].duplicate(true)
		for name: String in value.instances:
			if name.begins_with("g3:"):
				result.instances[name] = value.instances[name].duplicate(true)
	return {"valid": true, "reason_code": "", "state": result}

static func restart_abyss(value: Variant, world_seed: int, current_day: int) -> Dictionary:
	if not valid(value, world_seed, current_day):
		return _error("invalid_state")
	var key := _abyss_key(world_seed)
	var previous: Dictionary = value.explorations.get(key, {})
	if previous.is_empty():
		if value.explorations.size() >= MAX_EXPLORATIONS:
			return _error("exploration_limit")
		var selected: Dictionary = value.duplicate(true)
		selected.explorations[key] = _abyss_descriptor(world_seed, current_day, 1)
		# Confirmation retires the old route. Keep the story's floors and the
		# pinned legacy descriptors, but free their abandoned endless instances.
		for name: String in selected.instances.keys():
			var record: Dictionary = selected.instances[name]
			var endless: bool = record.endless if record.has("seed") else record.spec.endless
			if endless:
				selected.instances.erase(name)
		return {"valid": true, "reason_code": "", "state": selected}
	if int(previous.run_index) >= MAX_ABYSS_RUN:
		return _error("abyss_expedition_limit")
	var result: Dictionary = value.duplicate(true)
	result.explorations[key] = _abyss_descriptor(world_seed, int(previous.day), int(previous.run_index) + 1)
	for name: String in result.instances.keys():
		if name.begins_with("g3:"):
			result.instances.erase(name)
	return {"valid": true, "reason_code": "", "state": result}

static func _abyss_descriptor(world_seed: int, anchor_day: int, run_index: int) -> Dictionary:
	# Calendar time enters only when the expedition is first selected. The serial
	# changes only during a deliberate restart and is part of the effective seed.
	return {"generator_version": 3, "effective_seed": str(world_seed + anchor_day * 997 + run_index * ABYSS_SEED_STEP),
		"day": anchor_day, "endless": true, "run_index": run_index}

static func resolve_floor(value: Variant, world_seed: int, day: int, floor_index: int, endless: bool) -> Dictionary:
	if not valid(value, world_seed, day):
		return _error("invalid_state")
	return _floor(value, world_seed, day, floor_index, endless)

static func register_floor(value: Variant, world_seed: int, day: int, floor_index: int, endless: bool, data: Dictionary) -> Dictionary:
	var prepared: Dictionary = resolve_floor(value, world_seed, day, floor_index, endless)
	if not prepared.valid:
		return prepared
	# Match both native representation and every serialized value. The caller's
	# data never becomes the authority for ordinal or layout reconstruction.
	if data != prepared.data or JSON.stringify(data, "", true, true) != JSON.stringify(prepared.data, "", true, true):
		return _error("noncanonical_floor_data")
	var result: Dictionary = value.duplicate(true)
	if not result.instances.has(prepared.namespace):
		if result.instances.size() >= MAX_INSTANCES:
			return _error("instance_limit")
		result.instances[prepared.namespace] = prepared.record.duplicate(true)
	prepared["state"] = result
	return prepared

static func replace_deltas(value: Variant, world_seed: int, day: int, floor_index: int, endless: bool, expected_context: Dictionary, resource_hp: Dictionary, removed: Dictionary) -> Dictionary:
	var prepared: Dictionary = resolve_floor(value, world_seed, day, floor_index, endless)
	if not prepared.valid:
		return prepared
	if not value.instances.has(prepared.namespace):
		return _error("floor_not_registered")
	if not _same_json(expected_context, prepared.context):
		return _error("delta_context_mismatch")
	var encoded: Dictionary = Codec.encode(prepared.spec, int(prepared.context.day), resource_hp, removed)
	if not encoded.valid:
		return _error("deltas:" + str(encoded.reason_code))
	var result: Dictionary = value.duplicate(true)
	if int(prepared.spec.generator_version) == 1:
		var record: Dictionary = prepared.record.duplicate(true)
		record.resource_hp = encoded.envelope.resource_hp.duplicate(true)
		record.removed = encoded.envelope.removed.duplicate(true)
		result.instances[prepared.namespace] = record
	else:
		result.instances[prepared.namespace] = encoded.envelope.duplicate(true)
	return {"valid": true, "reason_code": "", "state": result}

static func prepare_delta_binding(prepared: Dictionary) -> Dictionary:
	# Call once for a resolved/registered floor owned by the simulation. The
	# returned binding is private ephemeral cache data, never a save schema or
	# an authorization token accepted from an external caller/file.
	if not prepared.get("valid") is bool or not prepared.valid or not prepared.get("spec") is Dictionary or not prepared.get("record") is Dictionary or not prepared.get("context") is Dictionary or not prepared.get("ids") is Dictionary:
		return _error("invalid_prepared_floor")
	if not _integer(prepared.spec.get("generator_version"), 1, 3) or not prepared.spec.get("effective_seed") is String or not _integer(prepared.context.get("day"), 1, MAX_DAY):
		return _error("invalid_prepared_context")
	var version: int = int(prepared.spec.generator_version)
	if version == 2 and (not prepared.spec.get("placement_policy_id") is String or not _sha256(prepared.spec.get("terrain_source_sha256"))):
		return _error("invalid_prepared_policy")
	var record: Dictionary = prepared.record
	if not record.get("resource_hp") is Dictionary or not record.get("removed") is Dictionary:
		return _error("invalid_prepared_deltas")
	var day: int = int(prepared.context.day)
	# One canonical encode when preparing the binding normalizes JSON numbers,
	# validates every delta and regenerates the pinned layout before caching.
	var encoded: Dictionary = Codec.encode(prepared.spec, day, record.resource_hp, record.removed)
	if not encoded.valid:
		return _error("binding:" + str(encoded.reason_code))
	var envelope: Dictionary = encoded.envelope
	var context: Dictionary = {"spec": envelope.spec.duplicate(true), "day": day, "identity": envelope.identity, "native_layout_digest": envelope.native_layout_digest}
	if not _same_json(prepared.context, context) or not _same_json(prepared.get("namespace"), envelope.identity):
		return _error("prepared_context_mismatch")
	var ids: Dictionary = {}
	for group: String in ["ores", "chests", "enemies"]:
		var family: String = "ore" if group == "ores" else "chest" if group == "chests" else "enemy"
		for index: int in range(envelope.layout[group].size()):
			var id: String = "%s:%d:%d:%s:%d" % [family, day, int(envelope.spec.floor), str(envelope.spec.endless), index]
			ids[id] = 1 if group == "chests" else int(envelope.layout[group][index].hp)
	if not _same_json(prepared.ids, ids):
		return _error("prepared_roster_mismatch")
	var canonical_record: Dictionary
	if version == 1:
		var expected: Dictionary = {"seed": envelope.spec.effective_seed, "day": day, "floor": int(envelope.spec.floor), "endless": envelope.spec.endless, "layout_digest": envelope.native_layout_digest, "resource_hp": envelope.resource_hp, "removed": envelope.removed}
		if not _same_json(record, expected):
			return _error("prepared_v1_record_mismatch")
		canonical_record = record.duplicate(true)
		canonical_record.resource_hp = envelope.resource_hp.duplicate(true)
		canonical_record.removed = envelope.removed.duplicate(true)
	else:
		if not _same_json(record, envelope):
			return _error("prepared_v2_record_mismatch")
		canonical_record = envelope.duplicate(true)
	return {"valid": true, "reason_code": "", "binding": {"binding_schema": BINDING_SCHEMA, "context": context, "ids": ids, "record": canonical_record}}

static func apply_verified_floor_deltas(binding: Dictionary, resource_hp: Dictionary, removed: Dictionary) -> Dictionary:
	# TRUST BOUNDARY: binding must come from prepare_delta_binding and stay in
	# the simulation's private cache. The caller must attest its current state
	# still equals its last fully validated snapshot before using this path.
	# This function does NOT establish provenance for an arbitrary Dictionary.
	# Public valid/replace_deltas remain strict, regenerating entry points.
	if not _keys(binding, ["binding_schema", "context", "ids", "record"]) or not binding.binding_schema is String or binding.binding_schema != BINDING_SCHEMA or not binding.context is Dictionary or not binding.ids is Dictionary or not binding.record is Dictionary:
		return _error("invalid_private_binding")
	var context: Dictionary = binding.context
	if not _keys(context, ["spec", "day", "identity", "native_layout_digest"]) or not context.spec is Dictionary or not _integer(context.day, 1, MAX_DAY) or not context.identity is String or not _sha256(context.native_layout_digest):
		return _error("invalid_binding_context")
	if not _binding_context_types(context):
		return _error("invalid_binding_spec")
	if binding.ids.size() > 2000 or resource_hp.size() > 2000 or removed.size() > 2000:
		return _error("delta_limit")
	var version: int = int(context.spec.generator_version)
	var day: int = int(context.day)
	var index: int = int(context.spec.floor)
	var endless: bool = context.spec.endless
	var record: Dictionary = binding.record
	if version == 1:
		if not _keys(record, V1_RECORD_KEYS) or not record.seed is String or not _sha256(record.layout_digest) or not _same_json(record.day, day) or not _same_json(record.floor, index) or not _same_json(record.endless, endless) or record.seed != context.spec.effective_seed or record.layout_digest != context.native_layout_digest:
			return _error("binding_v1_record_mismatch")
	else:
		if not _keys(record, Codec.ENVELOPE_KEYS) or not record.codec_schema is String or record.codec_schema != Codec.SCHEMA or not record.identity is String or record.identity != context.identity or not _sha256(record.native_layout_digest) or record.native_layout_digest != context.native_layout_digest or not _same_json(record.day, day) or not _same_json(record.spec, context.spec):
			return _error("binding_v2_record_mismatch")
	for id: Variant in binding.ids:
		if not id is String or id.length() > 200 or not _integer(binding.ids[id], 1, 1000000):
			return _error("invalid_binding_roster")
		var parts: PackedStringArray = id.split(":")
		if parts.size() != 5 or parts[0] not in ["ore", "chest", "enemy"] or parts[1] != str(day) or parts[2] != str(index) or parts[3] != str(endless) or not parts[4].is_valid_int() or str(parts[4].to_int()) != parts[4] or parts[4].to_int() < 0:
			return _error("invalid_binding_roster_namespace")
	var hp: Dictionary = {}
	var removed_ids: Dictionary = {}
	for id: Variant in resource_hp:
		if not id is String or id.length() > 200 or not id.begins_with("ore:") or not binding.ids.has(id) or removed.has(id) or not _integer(resource_hp[id], 1, 1000000):
			return _error("invalid_partial_hp")
		if int(resource_hp[id]) >= int(binding.ids[id]):
			return _error("partial_hp_not_below_initial")
		hp[id] = int(resource_hp[id])
	for id: Variant in removed:
		if not id is String or id.length() > 200 or not binding.ids.has(id) or not removed[id] is bool or not removed[id]:
			return _error("invalid_removed_id")
		removed_ids[id] = true
	var updated: Dictionary = record.duplicate(true)
	updated.resource_hp = hp
	updated.removed = removed_ids
	if version != 1:
		updated.erase("payload_sha256")
		updated["payload_sha256"] = (Codec.HASH_PREFIX + JSON.stringify(updated, "", true, true)).sha256_text()
	return {"valid": true, "reason_code": "", "record": updated}

static func binding_matches_context(binding: Variant, expected_context: Dictionary) -> bool:
	# Association check for an internally prepared binding and the consumer's
	# independently held, fully validated floor context. This is not a proof of
	# provenance for an attacker-supplied binding AND attacker-supplied context.
	if not _keys(binding, ["binding_schema", "context", "ids", "record"]):
		return false
	if not binding.binding_schema is String or binding.binding_schema != BINDING_SCHEMA or not binding.ids is Dictionary or not binding.record is Dictionary:
		return false
	if not _binding_context_types(binding.context) or not _binding_context_types(expected_context) or not _same_json(binding.context, expected_context):
		return false
	if binding.ids.size() > 2000:
		return false
	for id: Variant in binding.ids:
		if not id is String or id.length() > 200 or not _integer(binding.ids[id], 1, 1000000):
			return false
	var context: Dictionary = binding.context
	var record: Dictionary = binding.record
	if not record.get("resource_hp") is Dictionary or not record.get("removed") is Dictionary:
		return false
	if int(context.spec.generator_version) == 1:
		return _keys(record, V1_RECORD_KEYS) and record.seed is String and _sha256(record.layout_digest) and _same_json(record.seed, context.spec.effective_seed) and _same_json(record.layout_digest, context.native_layout_digest) and _same_json(record.day, context.day) and _same_json(record.floor, context.spec.floor) and _same_json(record.endless, context.spec.endless)
	return _keys(record, Codec.ENVELOPE_KEYS) and record.codec_schema is String and record.codec_schema == Codec.SCHEMA and record.layout is Dictionary and _sha256(record.payload_sha256) and _same_json(record.identity, context.identity) and _same_json(record.native_layout_digest, context.native_layout_digest) and _same_json(record.day, context.day) and _same_json(record.spec, context.spec)

static func _binding_context_types(value: Variant) -> bool:
	if not _keys(value, ["spec", "day", "identity", "native_layout_digest"]):
		return false
	if not _integer(value.day, 1, MAX_DAY) or not value.identity is String or not _sha256(value.native_layout_digest) or not value.spec is Dictionary:
		return false
	var spec: Dictionary = value.spec
	if not _integer(spec.get("generator_version"), 1, 3) or not spec.get("effective_seed") is String or not _integer(spec.get("floor"), 1, 1000000) or not spec.get("endless") is bool:
		return false
	var version: int = int(spec.generator_version)
	if not _keys(spec, Codec.V2_SPEC if version == 2 else Codec.BASE_SPEC):
		return false
	if not Dispatch.valid_seed64(spec.effective_seed) or not _floor_valid(int(spec.floor), spec.endless):
		return false
	if version == 3:
		return spec.endless and int(spec.floor) <= Dispatch.V3.MAX_FLOOR
	if version == 2:
		if not spec.placement_policy_id is String or not _sha256(spec.terrain_source_sha256) or not spec.capability_keys is Array or not spec.requested_sizes is Array or spec.capability_keys.size() > 16 or spec.requested_sizes.size() > 4:
			return false
		for capability: Variant in spec.capability_keys:
			if not capability is String:
				return false
		for size: Variant in spec.requested_sizes:
			if not size is Array or size.size() != 2 or not _integer(size[0], 1, 2) or not _integer(size[1], 1, 2):
				return false
	return true

static func _floor(value: Dictionary, world_seed: int, day: int, floor_index: int, endless: bool) -> Dictionary:
	if not _floor_valid(floor_index, endless):
		return _error("noncanonical_floor")
	var key := active_exploration_key(value, world_seed, day, endless)
	if not value.explorations.has(key):
		return _error("missing_exploration_descriptor")
	var descriptor: Dictionary = value.explorations[key]
	var name: String = _namespace(descriptor, floor_index)
	if value.instances.has(name):
		return _record(value.instances[name], name, value.explorations, world_seed, day)
	var generated: Dictionary = _generate(descriptor, floor_index)
	if not generated.valid:
		return generated
	var anchor_day := int(descriptor.day)
	var encoded: Dictionary = Codec.encode(generated.spec, anchor_day)
	if not encoded.valid:
		return _error("encode:" + str(encoded.reason_code))
	var record: Dictionary = encoded.envelope.duplicate(true)
	if int(descriptor.generator_version) == 1:
		record = {"seed": descriptor.effective_seed, "day": day, "floor": floor_index, "endless": endless, "layout_digest": generated.digest, "resource_hp": {}, "removed": {}}
	return _resolved(generated, record, encoded.envelope, anchor_day)

static func _record(record: Variant, name: String, explorations: Dictionary, world_seed: int, current_day: int) -> Dictionary:
	if not record is Dictionary:
		return _error("invalid_record")
	var day: int
	var floor_index: int
	var endless: bool
	var generated: Dictionary
	var envelope: Dictionary
	if record.has("seed"):
		if not _keys(record, V1_RECORD_KEYS) or not _integer(record.get("day"), 1, current_day) or not _integer(record.get("floor"), 1, 1000000) or not record.get("endless") is bool:
			return _error("invalid_v1_record")
		if not record.seed is String or not _sha256(record.layout_digest):
			return _error("invalid_v1_record_string_types")
		day = int(record.day)
		floor_index = int(record.floor)
		endless = record.endless
		var key: String = exploration_key(world_seed, day, endless)
		if not explorations.has(key) or int(explorations[key].generator_version) != 1 or record.seed != str(world_seed + day * 997):
			return _error("v1_record_context_mismatch")
		if name != _namespace(explorations[key], floor_index):
			return _error("record_namespace_mismatch")
		generated = _generate(explorations[key], floor_index)
		if not generated.valid or record.layout_digest != generated.digest:
			return _error("v1_record_layout_mismatch")
		if not record.resource_hp is Dictionary or not record.removed is Dictionary:
			return _error("invalid_v1_deltas")
		var encoded: Dictionary = Codec.encode(generated.spec, day, record.resource_hp, record.removed)
		if not encoded.valid:
			return _error("v1_deltas:" + str(encoded.reason_code))
		envelope = encoded.envelope
	else:
		# The frozen codec predates these facade boundary guards. In particular,
		# its schema/policy comparisons require strings; reject wrong Variant
		# types before entering it rather than raising a native script error.
		if not _keys(record, Codec.ENVELOPE_KEYS) or not record.codec_schema is String or not record.spec is Dictionary:
			return _error("invalid_v2_envelope_types")
		if not _integer(record.spec.get("generator_version"), 2, 3):
			return _error("invalid_envelope_version")
		var version := int(record.spec.generator_version)
		if version == 2 and (not _keys(record.spec, Codec.V2_SPEC) or not record.spec.effective_seed is String or not record.spec.placement_policy_id is String or not _sha256(record.spec.terrain_source_sha256)):
			return _error("invalid_v2_spec_string_types")
		var decoded: Dictionary = Codec.decode(record)
		if not decoded.valid:
			return _error("invalid_v2_record" if version == 2 else "invalid_v3_record")
		if not _integer(record.day, 1, current_day):
			return _error("invalid_record_day")
		day = int(record.day)
		floor_index = int(decoded.spec.floor)
		endless = decoded.spec.endless
		var key := _abyss_key(world_seed) if version == 3 else exploration_key(world_seed, day, endless)
		if not explorations.has(key) or int(explorations[key].generator_version) != version or int(explorations[key].day) != day:
			return _error("v2_record_exploration_missing" if version == 2 else "v3_record_exploration_missing")
		var expected_spec: Dictionary = _spec(explorations[key], floor_index)
		if decoded.spec != expected_spec or name != decoded.identity or name != _namespace(explorations[key], floor_index):
			return _error("v2_record_context_mismatch" if version == 2 else "v3_record_context_mismatch")
		generated = {"valid": true, "reason_code": "", "spec": decoded.spec, "data": decoded.data, "digest": decoded.digest}
		envelope = record
	return _resolved(generated, record, envelope, day)

static func _resolved(generated: Dictionary, record: Dictionary, envelope: Dictionary, day: int) -> Dictionary:
	var ids: Dictionary = {}
	var kinds: Dictionary = {}
	for group: String in ["ores", "chests", "enemies"]:
		var family: String = "ore" if group == "ores" else "chest" if group == "chests" else "enemy"
		for index: int in range(generated.data[group].size()):
			var id: String = "%s:%d:%d:%s:%d" % [family, day, generated.spec.floor, str(generated.spec.endless), index]
			ids[id] = 1 if group == "chests" else int(generated.data[group][index].hp)
			if group != "enemies":
				kinds[id] = "chest" if group == "chests" else str(generated.data[group][index].kind)
	return {"valid": true, "reason_code": "", "namespace": envelope.identity, "data": generated.data.duplicate(true), "spec": generated.spec.duplicate(true), "record": record.duplicate(true), "envelope": envelope.duplicate(true), "context": {"spec": envelope.spec.duplicate(true), "day": day, "identity": envelope.identity, "native_layout_digest": envelope.native_layout_digest}, "ids": ids, "resource_kinds": kinds}

static func _structure_valid(value: Variant, world_seed: int, current_day: int) -> bool:
	if not _context_valid(world_seed, current_day) or not _keys(value, ["schema_version", "explorations", "instances"]):
		return false
	if not _integer(value.schema_version, SCHEMA_VERSION, SCHEMA_VERSION) or not value.explorations is Dictionary or not value.instances is Dictionary:
		return false
	if value.explorations.size() > MAX_EXPLORATIONS or value.instances.size() > MAX_INSTANCES:
		return false
	for key: Variant in value.explorations:
		if not key is String or key.length() > 200 or not _valid_descriptor(value.explorations[key], key, world_seed, current_day):
			return false
	for endless: bool in [false, true]:
		if not value.explorations.has(exploration_key(world_seed, current_day, endless)):
			return false
	return true

static func _valid_descriptor(value: Variant, key: String, world_seed: int, current_day: int) -> bool:
	if not value is Dictionary or not _integer(value.get("generator_version"), 1, 3) or not _integer(value.get("day"), 1, current_day) or not value.get("endless") is bool:
		return false
	var version: int = int(value.generator_version)
	if version == 3:
		return _keys(value, V3_DESCRIPTOR_KEYS) and key == _abyss_key(world_seed) and _integer(value.get("run_index"), 1, MAX_ABYSS_RUN) and _same_json(value, _abyss_descriptor(world_seed, int(value.day), int(value.run_index)))
	if not _keys(value, V1_DESCRIPTOR_KEYS if version == 1 else V2_DESCRIPTOR_KEYS):
		return false
	var day: int = int(value.day)
	if not value.effective_seed is String:
		return false
	if value.effective_seed != str(world_seed + day * 997) or key != exploration_key(world_seed, day, value.endless):
		return false
	if version == 1:
		return true
	if not value.placement_policy_id is String or not _sha256(value.terrain_source_sha256):
		return false
	if value.placement_policy_id != Dispatch.V2.PLACEMENT_POLICY_ID or value.terrain_source_sha256 != Dispatch.V1_SOURCE_SHA256 or not value.capability_keys is Array or not value.requested_sizes is Array:
		return false
	var sizes: Array = []
	for size: Variant in value.requested_sizes:
		if not size is Array or size.size() != 2 or not _integer(size[0], 1, 2) or not _integer(size[1], 1, 2):
			return false
		sizes.append(Vector2i(int(size[0]), int(size[1])))
	var canonical: Dictionary = _make_descriptor(world_seed, day, value.endless, version, value.capability_keys, sizes)
	return canonical.valid and _same_json(value, canonical.descriptor)

static func _make_descriptor(world_seed: int, day: int, endless: bool, version: int, capabilities: Array, sizes: Array) -> Dictionary:
	if not _context_valid(world_seed, day) or version not in [1, 2]:
		return _error("unsupported_descriptor_context")
	var descriptor: Dictionary = {"generator_version": version, "effective_seed": str(world_seed + day * 997), "day": day, "endless": endless}
	if version == 1:
		if not capabilities.is_empty() or not sizes.is_empty():
			return _error("v1_has_no_configuration")
	else:
		if capabilities.is_empty() or capabilities.size() > 16 or sizes.is_empty() or sizes.size() > 4:
			return _error("explicit_v2_configuration_required")
		var seen_keys: Dictionary = {}
		for capability: Variant in capabilities:
			if not capability is String or capability not in Dispatch.V2.CAPABILITY_ORDER or seen_keys.has(capability):
				return _error("unknown_or_duplicate_capability")
			seen_keys[capability] = true
		var seen_sizes: Dictionary = {}
		for size: Variant in sizes:
			if not size is Vector2i or size not in Dispatch.V2.SIZES or seen_sizes.has(size):
				return _error("unknown_or_duplicate_size")
			seen_sizes[size] = true
		var canonical_keys: Array = []
		var canonical_sizes: Array = []
		for capability: String in Dispatch.V2.CAPABILITY_ORDER:
			if seen_keys.has(capability):
				canonical_keys.append(capability)
		for size: Vector2i in Dispatch.V2.SIZES:
			if seen_sizes.has(size):
				canonical_sizes.append([size.x, size.y])
		descriptor["placement_policy_id"] = Dispatch.V2.PLACEMENT_POLICY_ID
		descriptor["terrain_source_sha256"] = Dispatch.V1_SOURCE_SHA256
		descriptor["capability_keys"] = canonical_keys
		descriptor["requested_sizes"] = canonical_sizes
	return {"valid": true, "reason_code": "", "descriptor": descriptor}

static func _spec(descriptor: Dictionary, floor_index: int) -> Dictionary:
	var result: Dictionary = descriptor.duplicate(true)
	result.erase("day")
	result.erase("run_index")
	result.generator_version = int(descriptor.generator_version)
	result["floor"] = floor_index
	if int(descriptor.generator_version) == 2:
		var sizes: Array = []
		for size: Array in descriptor.requested_sizes:
			sizes.append(Vector2i(int(size[0]), int(size[1])))
		result.requested_sizes = sizes
	return result

static func _generate(descriptor: Dictionary, floor_index: int) -> Dictionary:
	var spec: Dictionary = _spec(descriptor, floor_index)
	var generated: Dictionary = Dispatch.generate(int(spec.generator_version), spec.effective_seed, floor_index, spec.endless, spec.get("capability_keys", []), spec.get("requested_sizes", []))
	if not generated.valid:
		return _error("generation:" + str(generated.reason_code))
	return generated

static func _namespace(descriptor: Dictionary, floor_index: int) -> String:
	return "g%d:s%s:d%d:%s:f%d" % [int(descriptor.generator_version), descriptor.effective_seed, int(descriptor.day), "endless" if descriptor.endless else "story", floor_index]

static func _context_valid(world_seed: int, day: int) -> bool:
	return world_seed >= -MAX_WORLD_SEED and world_seed <= MAX_WORLD_SEED and day >= 1 and day <= MAX_DAY

static func _floor_valid(floor_index: int, endless: bool) -> bool:
	return floor_index >= 1 and floor_index <= 1000000 and (endless or floor_index <= 12)

static func _integer(value: Variant, low: int, high: int) -> bool:
	return typeof(value) in [TYPE_INT, TYPE_FLOAT] and is_finite(float(value)) and float(value) == floorf(float(value)) and float(value) >= low and float(value) <= high

static func _sha256(value: Variant) -> bool:
	return value is String and value.length() == 64 and value.is_valid_hex_number(false)

static func _keys(value: Variant, expected: Array) -> bool:
	if not value is Dictionary or value.size() != expected.size():
		return false
	for key: Variant in value:
		if not key is String or key not in expected:
			return false
	return true

static func _same_json(value: Variant, expected: Variant) -> bool:
	match typeof(expected):
		TYPE_INT:
			return typeof(value) in [TYPE_INT, TYPE_FLOAT] and is_finite(float(value)) and float(value) == float(expected)
		TYPE_FLOAT:
			return typeof(value) in [TYPE_INT, TYPE_FLOAT] and is_finite(float(value)) and float(value) == expected
		TYPE_BOOL:
			return value is bool and value == expected
		TYPE_STRING:
			return value is String and value == expected
		TYPE_ARRAY:
			if not value is Array or value.size() != expected.size():
				return false
			for index: int in range(expected.size()):
				if not _same_json(value[index], expected[index]):
					return false
			return true
		TYPE_DICTIONARY:
			if not _keys(value, expected.keys()):
				return false
			for key: String in expected:
				if not _same_json(value[key], expected[key]):
					return false
			return true
	return false

static func _error(code: String) -> Dictionary:
	return {"valid": false, "reason_code": code, "state": {}, "namespace": "", "data": {}, "spec": {}, "record": {}, "envelope": {}, "context": {}, "ids": {}, "resource_kinds": {}}
