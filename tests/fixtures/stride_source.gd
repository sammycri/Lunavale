extends "res://scripts/e3_resident_stride.gd"
## Exercise the authored sheet/records using the same movement controller.
## Loaded dynamically after the test project has initialized its autoloads.
func _load_pack(folder: String) -> bool:
	return _load_original(folder)
