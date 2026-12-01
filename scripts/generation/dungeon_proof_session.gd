extends RefCounted
## Isolated V2 floor proof. This is not Game's save format or a migration.
## The caller supplies the complete expected generation context on load.
## This module does not deal damage, create items, grant XP, or choose art.
const Codec = preload("res://scripts/generation/dungeon_layout_codec.gd")
const SCHEMA := "lv_dungeon_v2_proof_session_1"
const HASH_PREFIX := "lunavale:dungeon:proof-session:1:"
const OWNED_PREFIX := "user://tests/dungeon_v2_proof/"
const MAX_FILE_BYTES := 4194304
const DOCUMENT_KEYS := ["proof_schema", "context", "layout_envelope", "payload_sha256"]

var _state: Dictionary = {}
var _owned_path := ""
var _owned_sha256 := ""

static func make_context(spec: Dictionary, day: int) -> Dictionary:
	if spec.get("generator_version") != 2:
		return _error("proof_requires_generator_v2")
	var encoded: Dictionary = Codec.encode(spec, day)
	if not encoded.valid:
		return _error("context:" + str(encoded.reason_code))
	return {"valid": true, "reason_code": "", "context": _context(encoded.envelope)}

func create(spec: Dictionary, day: int) -> Dictionary:
	var prepared: Dictionary = make_context(spec, day)
	if not prepared.valid:
		return prepared
	var encoded: Dictionary = Codec.encode(spec, day)
	var decoded: Dictionary = Codec.decode(encoded.envelope)
	if not decoded.valid:
		return _error("create:" + str(decoded.reason_code))
	_state = _snapshot_from(decoded, day, prepared.context)
	_owned_path = ""
	_owned_sha256 = ""
	return _ok()

func snapshot() -> Dictionary:
	return _state.duplicate(true)

func replace_deltas(expected_context: Dictionary, resource_hp: Dictionary, removed: Dictionary) -> Dictionary:
	if _state.is_empty():
		return _error("session_not_initialized")
	# Ordinal IDs do not contain seed/capabilities. They must never establish
	# belonging without the full generation context held by the caller.
	if not _same_json(expected_context, _state.context):
		return _error("delta_context_mismatch")
	var encoded: Dictionary = Codec.encode(_state.spec, int(_state.day), resource_hp, removed)
	if not encoded.valid:
		return _error("deltas:" + str(encoded.reason_code))
	var decoded: Dictionary = Codec.decode(encoded.envelope)
	if not decoded.valid:
		return _error("deltas:" + str(decoded.reason_code))
	# No mutation occurs until the entire delta set passes, including conflicts,
	# bounds, namespace membership, and association with the canonical layout.
	_state = _snapshot_from(decoded, int(_state.day), _state.context)
	return _ok()

func load_file(path: String, expected_spec: Dictionary, expected_day: int) -> Dictionary:
	if not _owned_file(path):
		return _error("path_outside_proof_namespace")
	var expected: Dictionary = make_context(expected_spec, expected_day)
	if not expected.valid:
		return expected
	var read: Dictionary = _read_document(path, expected.context)
	if not read.valid:
		return read
	# Loading is read-only and transactional, including failure in an existing
	# live proof session. It never rewrites or repairs the source file.
	_state = read.state
	_owned_path = path
	_owned_sha256 = read.sha256
	return _ok()

func save_file(path: String) -> Dictionary:
	if _state.is_empty():
		return _error("session_not_initialized")
	if not _owned_file(path):
		return _error("path_outside_proof_namespace")
	var encoded: Dictionary = Codec.encode(_state.spec, int(_state.day), _state.resource_hp, _state.removed)
	if not encoded.valid:
		return _error("save_validation:" + str(encoded.reason_code))
	var document: Dictionary = _document(encoded.envelope)
	var serialized: String = JSON.stringify(document, "", true, true) + "\n"
	if serialized.to_utf8_buffer().size() > MAX_FILE_BYTES:
		return _error("proof_file_too_large")
	var target_exists: bool = FileAccess.file_exists(path)
	if target_exists:
		# A fresh instance cannot overwrite even a valid existing proof file.
		# Load it with the external context first to acquire exact-byte ownership.
		if path != _owned_path or _owned_sha256.is_empty():
			return _error("existing_file_not_owned")
		if FileAccess.get_sha256(path) != _owned_sha256:
			return _error("existing_file_changed")
		var old: Dictionary = _read_document(path, _state.context)
		if not old.valid:
			return _error("existing_file_invalid")
	elif path == _owned_path and not _owned_sha256.is_empty():
		return _error("owned_file_disappeared")
	var temporary: String = path + ".pending"
	var previous: String = path + ".previous"
	if FileAccess.file_exists(temporary) or FileAccess.file_exists(previous) or DirAccess.dir_exists_absolute(temporary) or DirAccess.dir_exists_absolute(previous):
		return _error("transaction_sidecar_exists")
	if DirAccess.dir_exists_absolute(path):
		return _error("target_is_directory")
	var directory_error: Error = DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	if directory_error != OK:
		return _error("proof_directory_unavailable")
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return _error("temporary_open_failed")
	file.store_string(serialized)
	file.flush()
	var write_error: Error = file.get_error()
	file.close()
	if write_error != OK:
		_remove_owned_sidecar(temporary)
		return _error("temporary_write_failed")
	var checked: Dictionary = _read_document(temporary, _state.context)
	var expected_sha: String = serialized.sha256_text()
	if not checked.valid or checked.sha256 != expected_sha:
		_remove_owned_sidecar(temporary)
		return _error("temporary_readback_failed")
	# Compare once more immediately before the rename transaction. Filesystem
	# errors preserve or restore the original; stale sidecars are not deleted.
	if target_exists:
		if FileAccess.get_sha256(path) != _owned_sha256:
			_remove_owned_sidecar(temporary)
			return _error("existing_file_changed_before_commit")
		if DirAccess.rename_absolute(path, previous) != OK:
			_remove_owned_sidecar(temporary)
			return _error("previous_rename_failed")
	elif FileAccess.file_exists(path) or DirAccess.dir_exists_absolute(path):
		_remove_owned_sidecar(temporary)
		return _error("target_created_before_commit")
	if DirAccess.rename_absolute(temporary, path) != OK:
		var restored: bool = not target_exists or DirAccess.rename_absolute(previous, path) == OK
		_remove_owned_sidecar(temporary)
		return _error("commit_rename_failed" if restored else "commit_failed_original_retained_in_previous")
	var committed: Dictionary = _read_document(path, _state.context)
	if not committed.valid or committed.sha256 != expected_sha:
		# Only the exact just-written file belongs to this transaction.
		if FileAccess.get_sha256(path) == expected_sha:
			_remove_owned_sidecar(path)
		if target_exists and not FileAccess.file_exists(path):
			if DirAccess.rename_absolute(previous, path) != OK:
				return _error("readback_failed_original_retained_in_previous")
		return _error("committed_readback_failed")
	_owned_path = path
	_owned_sha256 = expected_sha
	if target_exists:
		# A failure to clean the verified backup leaves the successful save and
		# backup intact, and prevents a later save from replacing that sidecar.
		if DirAccess.remove_absolute(previous) != OK:
			return {"valid": true, "reason_code": "", "warning_code": "verified_previous_retained", "sha256": expected_sha}
	return {"valid": true, "reason_code": "", "warning_code": "", "sha256": expected_sha}

static func _read_document(path: String, expected_context: Dictionary) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return _error("proof_file_unreadable")
	var length: int = file.get_length()
	if length < 2 or length > MAX_FILE_BYTES:
		file.close()
		return _error("proof_file_size_invalid")
	var bytes: PackedByteArray = file.get_buffer(length)
	file.close()
	if bytes.size() != length:
		return _error("proof_file_short_read")
	var parser := JSON.new()
	if parser.parse(bytes.get_string_from_utf8()) != OK:
		return _error("proof_json_invalid")
	var checked: Dictionary = _decode_document(parser.data, expected_context)
	if checked.valid:
		var hashing := HashingContext.new()
		hashing.start(HashingContext.HASH_SHA256)
		hashing.update(bytes)
		checked["sha256"] = hashing.finish().hex_encode()
	return checked

static func _decode_document(value: Variant, expected_context: Dictionary) -> Dictionary:
	if not _keys(value, DOCUMENT_KEYS):
		return _error("invalid_proof_fields")
	if not value.proof_schema is String or value.proof_schema != SCHEMA:
		return _error("unsupported_proof_schema")
	if not _same_json(value.context, expected_context):
		return _error("load_context_mismatch")
	var decoded: Dictionary = Codec.decode(value.layout_envelope)
	if not decoded.valid:
		return _error("layout:" + str(decoded.reason_code))
	if not _same_json(_context(value.layout_envelope), expected_context):
		return _error("inner_context_mismatch")
	if decoded.spec.generator_version != 2:
		return _error("proof_requires_generator_v2")
	var day: int = int(expected_context.day)
	var encoded: Dictionary = Codec.encode(decoded.spec, day, decoded.resource_hp, decoded.removed)
	if not encoded.valid or not _same_json(_context(encoded.envelope), expected_context):
		return _error("inner_context_mismatch")
	var canonical: Dictionary = _document(encoded.envelope)
	if not value.payload_sha256 is String or value.payload_sha256 != canonical.payload_sha256:
		return _error("proof_digest_mismatch")
	return {"valid": true, "reason_code": "", "state": _snapshot_from(decoded, day, expected_context)}

static func _document(layout_envelope: Dictionary) -> Dictionary:
	var result: Dictionary = {"proof_schema": SCHEMA, "context": _context(layout_envelope), "layout_envelope": layout_envelope.duplicate(true)}
	result["payload_sha256"] = (HASH_PREFIX + JSON.stringify(result, "", true, true)).sha256_text()
	return result

static func _context(envelope: Dictionary) -> Dictionary:
	return {"spec": envelope.spec.duplicate(true), "day": int(envelope.day), "identity": envelope.identity, "native_layout_digest": envelope.native_layout_digest}

static func _snapshot_from(decoded: Dictionary, day: int, expected_context: Dictionary) -> Dictionary:
	return {"data": decoded.data.duplicate(true), "spec": decoded.spec.duplicate(true), "day": day, "context": expected_context.duplicate(true), "resource_hp": decoded.resource_hp.duplicate(true), "removed": decoded.removed.duplicate(true)}

static func _owned_file(path: String) -> bool:
	if not path.begins_with(OWNED_PREFIX) or not path.ends_with(".json"):
		return false
	var relative: String = path.substr(OWNED_PREFIX.length())
	if relative.is_empty() or relative.begins_with("/") or ".." in relative or "//" in relative:
		return false
	for index: int in range(relative.length()):
		var code: int = relative.unicode_at(index)
		if not ((code >= 48 and code <= 57) or (code >= 65 and code <= 90) or (code >= 97 and code <= 122) or code in [45, 46, 47, 95]):
			return false
	return true

static func _remove_owned_sidecar(path: String) -> void:
	# Called only for files created by this transaction; never recursive.
	if path.begins_with(OWNED_PREFIX) and FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)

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

static func _ok() -> Dictionary:
	return {"valid": true, "reason_code": ""}

static func _error(code: String) -> Dictionary:
	return {"valid": false, "reason_code": code}
