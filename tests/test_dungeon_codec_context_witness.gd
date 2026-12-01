extends SceneTree
## Independent focused witness: codec isolation and same-identity foreign specs.
## This is not an implementation or approval of a live progress consumer.
const Dispatch = preload("res://scripts/generation/dungeon_generator_dispatch.gd")
const Codec = preload("res://scripts/generation/dungeon_layout_codec.gd")
const PROTECTED := [
	"res://project.godot", "res://scripts/main.gd", "res://scripts/world.gd",
	"res://scripts/game_state.gd", "res://scripts/dungeon_persistence.gd",
	"res://scripts/generation/dungeon_generator_dispatch.gd",
	"res://scripts/generation/dungeon_layout_codec.gd",
	"res://scripts/generation/dungeon_generator_v1.gd",
	"res://scripts/generation/dungeon_generator_v2.gd",
	"res://assets/art/action_v6/mining_publication.json",
]
var checks := 0
var failures: Array[String] = []
var witness: Dictionary = {}
var evidence_root := ""

func _initialize() -> void:
	_run.call_deferred()

func _check(value: bool, label: String) -> bool:
	checks += 1
	if not value:
		failures.append(label)
		push_error(label)
	return value

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--evidence-root=") and evidence_root.is_empty():
			evidence_root = arg.trim_prefix("--evidence-root=")
		else:
			push_error("Only one --evidence-root is supported")
			quit(1)
			return
	if evidence_root.is_empty():
		evidence_root = "res://test-results/dungeon_codec_context_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	if not evidence_root.begins_with("res://test-results/") or ".." in evidence_root or "\\" in evidence_root or DirAccess.dir_exists_absolute(evidence_root):
		push_error("Use a new bounded test-results evidence directory")
		quit(1)
		return
	var before := _hashes()
	_test_context_and_aliases()
	_finish(before)

func _test_context_and_aliases() -> void:
	var sizes: Array = [Vector2i.ONE, Vector2i(2, 2)]
	var a := Dispatch.generate(2, "82424", 1, false, ["copper/1x1", "copper/2x2"], sizes)
	var b := Dispatch.generate(2, "82424", 1, false, ["stone/1x1", "copper/1x1", "copper/2x2"], sizes)
	if not _check(a.valid and b.valid, "Both explicit canonical V2 configurations generate successfully"):
		return
	_check(a.data.ores[0].kind == "copper" and b.data.ores[0].kind == "copper", "Foreign capacity is known but unused by floor-one copper roster")
	var id := "ore:3:1:false:0"
	var source_hp := {id: 1}
	var source_removed := {"ore:3:1:false:1": true}
	var encoded_a := Codec.encode(a.spec, 3, source_hp, source_removed)
	var encoded_b := Codec.encode(b.spec, 3, source_hp, source_removed)
	if not _check(encoded_a.valid and encoded_b.valid, "Both envelopes encode with coherent legacy-shaped ordinal deltas"):
		return
	var native_a := Codec.decode(_parse(encoded_a.envelope))
	var native_b := Codec.decode(_parse(encoded_b.envelope))
	if not _check(native_a.valid and native_b.valid, "Both envelopes independently pass native reconstruction after JSON roundtrip"):
		return
	_check(native_a.identity == native_b.identity, "Namespace text alone does not distinguish capabilities for same seed/day/floor/mode")
	_check(native_a.spec != native_b.spec and native_a.digest != native_b.digest, "Unused capabilities remain part of authoritative spec and native digest")
	_check(native_a.resource_hp == native_b.resource_hp and native_a.removed == native_b.removed, "Legacy-shaped delta IDs alone do not establish owning layout")
	_check(native_a.data != native_b.data, "Different complete canonical layouts remain distinct even when ordinals fit both")
	witness = {
		"identity_a": native_a.identity, "identity_b": native_b.identity,
		"spec_a": encoded_a.envelope.spec, "spec_b": encoded_b.envelope.spec,
		"native_digest_a": native_a.digest, "native_digest_b": native_b.digest,
		"same_identity_foreign_envelopes_decode_valid": true,
		"required_consumer_check": "Compare full pinned spec, day and native digest BEFORE accepting deltas; codec validity or identity text is insufficient.",
	}
	var frozen_envelope := JSON.stringify(encoded_a.envelope, "", true, true)
	var frozen_spec := JSON.stringify(a.spec, "", true, true)
	source_hp[id] = 999
	source_removed.clear()
	_check(JSON.stringify(encoded_a.envelope, "", true, true) == frozen_envelope, "Mutating input delta maps after encode cannot change envelope")
	native_a.resource_hp[id] = 999
	native_a.removed.clear()
	native_a.spec.capability_keys.clear()
	native_a.data.ores[0].tile_origin = Vector2i(-99, -99)
	native_a.data.tiles[0][0] = 999
	_check(JSON.stringify(encoded_a.envelope, "", true, true) == frozen_envelope, "Mutating decoded spec, layout and deltas cannot change serialized envelope")
	_check(JSON.stringify(a.spec, "", true, true) == frozen_spec, "Decoded mutations do not alias generator spec")
	var again := Codec.decode(_parse(encoded_a.envelope))
	_check(again.valid and again.data == a.data and again.resource_hp == {id: 1}, "Fresh decode remains exact after previous decoded result was mutated")
	var corrupted: Dictionary = encoded_a.envelope.duplicate(true)
	corrupted.layout.ores[0].hp = true
	var rejected := Codec.decode(corrupted)
	_check(not rejected.valid and rejected.data.is_empty() and rejected.resource_hp.is_empty() and rejected.removed.is_empty(), "Boolean HP cannot alias numeric integer and refusal returns no partial state")
	_check(JSON.stringify(encoded_a.envelope, "", true, true) == frozen_envelope, "Rejected payload mutation cannot change original envelope")
	for day: int in [0, 10000001]:
		_check(not Codec.encode(a.spec, day).valid, "Out-of-range day refuses: " + str(day))
	var upper := Codec.encode(a.spec, 10000000)
	_check(upper.valid and Codec.decode(_parse(upper.envelope)).valid, "Maximum permitted day roundtrips without changing namespace type")

func _parse(value: Dictionary) -> Variant:
	return JSON.parse_string(JSON.stringify(value, "", true, true))

func _hashes() -> Dictionary:
	var result := {}
	for path: String in PROTECTED:
		result[path] = FileAccess.get_sha256(path)
	return result

func _finish(before: Dictionary) -> void:
	var after := _hashes()
	_check(before == after, "Protected sources and normal publication remain byte-identical")
	DirAccess.make_dir_recursive_absolute(evidence_root)
	var report := {
		"schema": "lv_codec_context_witness_1", "checks": checks,
		"failures": failures, "passed": failures.is_empty(), "witness": witness,
		"hashes_before": before, "hashes_after": after,
		"scope": "Pure focused alias/context witness only. No live consumer, save, migration or art publication is approved.",
	}
	var output := FileAccess.open(evidence_root + "/report.json", FileAccess.WRITE)
	if output == null:
		push_error("Cannot write fresh test evidence")
		quit(1)
		return
	output.store_string(JSON.stringify(report, "\t", true, true) + "\n")
	output.close()
	print("Codec context witness: %d checks, %d failures" % [checks, failures.size()])
	quit(0 if failures.is_empty() else 1)
