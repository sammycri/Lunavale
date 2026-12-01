extends SceneTree
func _initialize() -> void:
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/art/kit_v1/mineral_revision_20261021/material_family_pilot03b/geometry_candidate/candidate_geometry.json"))
	var diagnostic := {"raw_pivot":raw.pivot_native,"raw_pivot_types":[typeof(raw.pivot_native[0]),typeof(raw.pivot_native[1])],"literal_types":[typeof(20),typeof(33)],"array_equality":raw.pivot_native==[20,33],"numeric_components_equal":float(raw.pivot_native[0])==20.0 and float(raw.pivot_native[1])==33.0,"height_equal":float(raw.face_height_world)==12.0}
	print(JSON.stringify(diagnostic))
	quit(0)
