@tool
extends EditorPlugin

class SignedSourceExport extends EditorExportPlugin:
	const Inventory := preload("res://addons/lunavale_export/release_inventory.gd")
	const LEGACY_ART := "res://assets/art/manifest.json"
	const SOURCE_ROOTS := [
		"res://assets/art/action_v5/",
		"res://assets/art/action_v6/",
		"res://assets/art/kit_v1/",
		"res://assets/art/motion_v3/",
		"res://assets/art/motion_v5/",
		"res://assets/art/net_actions_v1/",
		"res://assets/art/rod_actions_v1/",
		"res://assets/art/tile_resources_v1/",
	]
	var _release := false
	var _assets := {}

	func _get_name() -> String:
		return "LunavaleSignedSources"

	func _export_begin(features: PackedStringArray, _debug: bool, _path: String, _flags: int) -> void:
		_release = features.has("lunavale_release")
		if not _release:
			return
		_assets = Inventory.collect()
		print("Lunavale export: %d runtime assets." % _assets.size())
		for path: String in _assets:
			if path in Inventory.FONT_LICENSES.values():
				add_file(path, FileAccess.get_file_as_bytes(path), false)
			elif path.ends_with(".json"):
				add_file(path, _runtime_json(path), false)
			elif path.ends_with(".png") and SOURCE_ROOTS.any(func(folder: String) -> bool: return path.begins_with(folder)):
				_add_signed_source(path)

	func _export_file(path: String, _type: String, _features: PackedStringArray) -> void:
		if _release and path.begins_with("res://assets/") and (path.ends_with(".json") or path in Inventory.FONT_LICENSES.values() or not _assets.has(path)):
			skip()

	func _export_end() -> void:
		_assets.clear()
		_release = false

	func _add_signed_source(path: String) -> void:
		var import_settings := ConfigFile.new()
		if import_settings.load(path + ".import") == OK and import_settings.get_value("remap", "importer", "") == "keep":
			return
		# Preserve the ordinary Texture2D import and also let FileAccess verify the PNG.
		add_file(path, FileAccess.get_file_as_bytes(path), false)

	func _runtime_json(path: String) -> PackedByteArray:
		if path != LEGACY_ART:
			return FileAccess.get_file_as_bytes(path)
		# The legacy art catalog records workstation paths for its authoring sources.
		var catalog: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
		for row: Dictionary in catalog.values():
			row.erase("source")
		return JSON.stringify(catalog).to_utf8_buffer()

var _exporter := SignedSourceExport.new()

func _enter_tree() -> void:
	add_export_plugin(_exporter)

func _exit_tree() -> void:
	remove_export_plugin(_exporter)
