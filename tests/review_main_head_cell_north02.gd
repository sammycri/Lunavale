extends "res://tests/review_main_head_cell_north01.gd"
## Share already authenticated PNGs with the independent raster observer.
func _load_north_source() -> bool:
	if not super._load_north_source():
		return false
	for path: String in north_images:
		var digest := FileAccess.get_sha256(path)
		if diagnostic8.pins.has(path) and str(diagnostic8.pins[path]) != digest:
			return _north_fail("optical_authority_conflict:" + path)
		diagnostic8.pins[path] = digest
		diagnostic8.images[path] = north_images[path]
	return true
