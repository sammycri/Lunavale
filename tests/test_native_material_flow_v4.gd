extends "res://tests/test_native_material_flow.gd"
## The injected material kit still supplies the historical V3 reviewed face.
## Keep its feedback assertion intact; normal V4 steel contact has its own gate.
const MiningCatalog = preload("res://scripts/mining_family_catalog.gd")
const HistoricalFamily = preload("res://scripts/review/mining_family_v3.gd")
const HISTORICAL_POINTER: Dictionary = {
	"schema_version": 1,
	"enabled": true,
	"family_id": "Lunavale_family_review03",
	"profile_path": "res://assets/art/action_v6/mining_lunavale_family02/full_approved01/profile_approved01.json",
	"profile_sha256": "fca2d75ca6387a7f968bec3388907cdaf00d1b24a3a83be9cc3dcb16c85682ae",
}

func _scope() -> String:
	return super._scope() + " The private Main uses the exact V3 family in memory for the injected kit's face feedback. The production selector is hashed before and after."

func _hashes() -> Dictionary:
	var result := super._hashes()
	for path: String in [get_script().resource_path, MiningCatalog.PATH, HISTORICAL_POINTER.profile_path]:
		result[path] = FileAccess.get_sha256(path)
	return result

func _eight_way_input() -> void:
	var production: Dictionary = main.mining_family_production_snapshot()
	var selection := MiningCatalog.read_pointer(HISTORICAL_POINTER, Callable(main.art, "motion_texture"))
	var installed: bool = selection.get("family") is HistoricalFamily and main._install_mining_publication(selection)
	var actual: Dictionary = main.mining_family_production_snapshot()
	installed = installed and actual.get("valid", false) and actual.get("enabled", false) and actual.get("profile_sha256") == HISTORICAL_POINTER.profile_sha256
	_check(installed, "Private Main authenticates and selects the exact historical V3 face reader")
	if not installed:
		return
	observations.append({
		"kind": "historical_face_reader",
		"production_profile_sha256": production.get("profile_sha256", ""),
		"active_fixture_profile_sha256": actual.profile_sha256,
	})
	await super._eight_way_input()
