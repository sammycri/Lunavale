extends RefCounted
## Translates only the rigid gear and its planted hands at West contact.
const Grid = preload("res://scripts/world_grid.gd")
const BODY := "res://assets/art/action_v6/mining_west_grounded01/contact01/body.png"
const CUFF_ROOT := "res://assets/art/action_v6/mining_frame_family_candidate01/west_cuff03/"
const PALMS := "res://assets/art/action_v6/mining_west_grounded01/contact01/hands.png"
const COPPER_LARGE := "res://assets/art/tile_resources_v1/private_east_contact_pilot01/large/source.png"
const VARIANT := "copper_2x2_east_contact_fixture01"
const NO_CONTACT := "PresentationRefused:no_closed_pixel_contact"

static func valid_recipe(raw: Variant) -> bool:
	if not raw is Dictionary or not raw.get("lattice") is Dictionary or not raw.get("follow") is Dictionary:
		return false
	var lattice: Dictionary = raw.lattice
	var follow: Dictionary = raw.follow
	var limit: Variant = follow.get("max_follow_pixels",1)
	return raw.get("key") == 2 and raw.get("palm_depth") == 20 and raw.get("palm_path") == PALMS \
		and lattice.get("axis") == "x" and lattice.get("max_shift_pixels") == 1 \
		and follow.get("kind") == "copper" and follow.get("footprint") == [2.0,2.0] \
		and _valid_surface_binding(follow) \
		and follow.get("shift") == [-1.0,0.0] and follow.get("base_reason") == NO_CONTACT \
		and (limit is int or limit is float) and (limit == 1 or limit == 2) \
		and _valid_cuff(raw.get("cuff_body",{}),float(limit)) \
		and _valid_diagonal(follow,raw.get("cuff_body",{}),float(limit))

static func _valid_diagonal(follow: Dictionary, cuff: Dictionary, limit: float) -> bool:
	if not follow.has("last_diagonal"):
		return true
	return limit == 2.0 and not cuff.is_empty() and follow.last_diagonal == [-2.0,1.0] \
		and follow.get("variant_id") == "copper_2x2_large01_take02" \
		and follow.get("surface_source") == "res://assets/art/tile_resources_v1/large_family01/copper_2x2/take02/source.png" \
		and follow.get("surface_pixel_sha256") == "df8019cfe29ab7148d9e41ce837b6815413b4f9c2ea45bc2f94c91c5457221c1"

static func _valid_cuff(raw: Variant, limit: float) -> bool:
	if not raw is Dictionary:
		return false
	if raw.is_empty():
		return true
	var path: Variant = raw.get("path")
	return limit == 2.0 and raw.get("net_x") == -3 and path is String \
		and path.begins_with(CUFF_ROOT) and path.get_base_dir() + "/" == CUFF_ROOT \
		and path.ends_with(".png") and raw.get("source") == [0.0,0.0,64.0,64.0]

static func lattice_shift(edge: Vector2, cell: Vector2i) -> Vector2:
	var rendered := Grid.cell_at(edge)
	if rendered == Grid.INVALID_CELL or cell == Grid.INVALID_CELL:
		return Vector2.INF
	var columns := cell.x - rendered.x
	if columns == 0:
		return Vector2.ZERO
	if absi(columns) != 1:
		return Vector2.INF
	var shift := Vector2(columns, 0)
	return shift if Grid.cell_at(edge + shift).x == cell.x else Vector2.INF

static func _valid_surface_binding(follow: Dictionary) -> bool:
	var id: Variant = follow.get("variant_id")
	var source: Variant = follow.get("surface_source")
	if not follow.has("surface_pixel_sha256"):
		return id == VARIANT and source == COPPER_LARGE
	var hash_value: Variant = follow.surface_pixel_sha256
	return id is String and not id.is_empty() and source is String \
		and source.begins_with("res://assets/art/tile_resources_v1/") and source.ends_with(".png") \
		and ".." not in source and "\\" not in source and hash_value is String \
		and hash_value.length() == 64 and hash_value.is_valid_hex_number()

static func surface_binding(follow: Dictionary) -> Dictionary:
	return {"variant_id":follow.get("variant_id",VARIANT),"source":follow.get("surface_source",COPPER_LARGE),
		"pixel_sha256":str(follow.get("surface_pixel_sha256","")).to_lower()}

static func matches_surface(geometry: Dictionary, binding: Dictionary) -> bool:
	return geometry.get("kind") == "copper" and geometry.get("tile_size") == Vector2i(2,2) \
		and geometry.get("variant_id") == binding.variant_id and geometry.get("source") == binding.source \
		and (binding.pixel_sha256.is_empty() or geometry.get("source_pixel_sha256") == binding.pixel_sha256)

static func translated(pose: Dictionary, shift: Vector2, cuff_body: String = "") -> Dictionary:
	var result := pose.duplicate(true)
	for row: Dictionary in result.commands:
		if row.kind == "equipment":
			row.origin += shift
		elif row.kind == "body" and row.depth == 20 and row.path == PALMS:
			var destination: Rect2 = row.destination
			destination.position += shift
			row.destination = destination
		elif not cuff_body.is_empty() and row.kind == "body" and row.depth == 0 and row.path == BODY:
			row.path = cuff_body
	result.working_edge += shift
	return result
