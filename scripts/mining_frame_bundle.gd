extends RefCounted
## Assemble every direction and its contact data before exposing any part to Main.
const Family = preload("res://scripts/mining_frame_family.gd")
const Base = preload("res://scripts/review/mining_family.gd")
const Contact = preload("res://scripts/mining_frame_contact.gd")
const Witness = preload("res://scripts/review/contact_fx_witness_depth01.gd")
const Geometry = preload("res://scripts/tile_resource_geometry.gd")
const West = preload("res://scripts/mining_frame_west.gd")
const Work = preload("res://scripts/work_intent.gd")
const Grid = preload("res://scripts/world_grid.gd")
const STATIC_DIRECTIONS := ["down", "down_left", "down_right", "up"]
const EXTENSIONS := {"right":"configure_east", "left":"configure_west",
	"up_left":"configure_northwest", "up_right":"configure_northeast"}
const MANDATORY_SURFACES := ["copper/1x1", "copper/2x2"]

static func load_manifest(raw: Dictionary, resolver: Callable) -> Dictionary:
	return _load(raw, resolver, false)

static func load_fixture(raw: Dictionary, resolver: Callable) -> Dictionary:
	return _load(raw, resolver, true)

static func _load(raw: Dictionary, resolver: Callable, fixture: bool) -> Dictionary:
	if not resolver.is_valid() or not Base._exact_keys(raw,
		["schema_version","schema","family_id","review_status","profile","heads","directions","surfaces"]):
		return _invalid("invalid_manifest_shape")
	if not Base._integer(raw.schema_version) or raw.schema_version != 4 or raw.schema != "mining_frame_bundle" \
		or not Base._nonempty(raw.family_id):
		return _invalid("invalid_manifest_schema")
	var status := "pending" if fixture else "approved"
	if raw.review_status != status:
		return _invalid("manifest_review_state")
	if not raw.directions is Dictionary or not Base._exact_keys(raw.directions, EXTENSIONS.keys()):
		return _invalid("incomplete_direction_extensions")
	var refs := {"profile":raw.profile,"heads":raw.heads,"surfaces":raw.surfaces}
	refs.merge(raw.directions)
	var parts := {}
	for key: String in refs:
		var document := _read_pinned(refs[key], fixture)
		if not document.valid:
			return _invalid(key + ":" + document.reason_code)
		parts[key] = document.value
	return _assemble(raw.family_id, str(raw.profile.sha256).to_lower(), parts, resolver, fixture)

static func _assemble(family_id: String, profile_sha: String, parts: Dictionary, resolver: Callable, fixture: bool) -> Dictionary:
	var profile: Dictionary = parts.profile
	if profile.get("family_id") != family_id or not profile.get("directions") is Dictionary \
		or not Base._exact_keys(profile.directions, STATIC_DIRECTIONS):
		return _invalid("base_family_or_directions")
	var status := "pending" if fixture else "approved"
	for key: String in ["profile"] + EXTENSIONS.keys():
		if parts[key].get("review_status") != status:
			return _invalid(key + ":profile_review_state")
	if not _consistent_texture_index(parts):
		return _invalid("conflicting_texture_index")
	var family := Family.new()
	var checked := family.configure_family(profile, resolver)
	if not checked.valid:
		return _invalid("profile:" + checked.reason_code)
	checked = family.configure_heads(parts.heads, profile_sha)
	if not checked.valid:
		return _invalid("heads:" + checked.reason_code)
	for direction: String in EXTENSIONS:
		# The directional decoders use the pending data shape. Admission to this
		# stage already required the exact package's review state and pinned bytes.
		var document: Dictionary = parts[direction].duplicate()
		document.review_status = "pending"
		checked = family.call(EXTENSIONS[direction], document, resolver)
		if not checked.valid:
			return _invalid(direction + ":" + checked.reason_code)
	if not family.configure_northwest_rates(resolver):
		return _invalid("northwest_rates_textures")
	if not family.configure_northwest_large_corridor(resolver):
		return _invalid("northwest_large_corridor_textures")
	if not family.configure_northwest_large_extreme(resolver):
		return _invalid("northwest_large_extreme_textures")
	if not family.configure_northwest_large_right(resolver):
		return _invalid("northwest_large_right_textures")
	if not family.configure_southwest_copper_extension(resolver):
		return _invalid("southwest_copper_extension_textures")
	if not family.configure_west_seed(resolver):
		return _invalid("west_seed_sources")
	if not fixture:
		if not family.configure_south_cuff(resolver).get("valid",false):
			return _invalid("configure_south_cuff_sources")
		if not family.configure_southeast_cuffs(resolver).get("valid",false):
			return _invalid("configure_southeast_cuffs_sources")
		if not family.configure_north_follow(resolver).get("valid",false):
			return _invalid("configure_north_follow_sources")
		if not family.configure_northwest_w03(resolver,true).get("valid",false):
			return _invalid("configure_northwest_w03_sources")
		if not family.configure_northeast_reach(resolver,true).get("valid",false):
			return _invalid("configure_northeast_reach_sources")
		if not family.configure_west_reach(resolver).get("valid",false):
			return _invalid("configure_west_reach_sources")
		if not family.configure_northwest_front(resolver).get("valid",false):
			return _invalid("configure_northwest_front_sources")
		if not family.configure_northeast_windup(resolver).get("valid",false):
			return _invalid("configure_northeast_windup_sources")
		if not family.configure_northeast_small_impact(resolver).get("valid",false):
			return _invalid("configure_northeast_small_impact_sources")
	if not _complete_family(family):
		return _invalid("incomplete_frame_or_head_coverage")
	var surfaces := _surfaces(parts.surfaces,resolver,fixture,West.surface_binding(parts.left.recipe.follow))
	if not surfaces.valid:
		return surfaces
	var contact := Contact.new()
	if not contact.configure_surfaces(surfaces.witnesses):
		return _invalid("surface_witness_registration")
	return {"valid":true,"reason_code":"","family_id":family_id,"family":family,
		"variants":surfaces.variants,"contact":contact}

static func _consistent_texture_index(parts: Dictionary) -> bool:
	var seen := {}
	for key: String in ["profile"] + EXTENSIONS.keys():
		var index: Variant = parts[key].get("textures")
		if not index is Dictionary or index.is_empty():
			return false
		for path: Variant in index:
			var item: Variant = index[path]
			if not Base._path(path) or not item is Dictionary or not Base._sha(item.get("sha256")) \
				or not Base._sha(item.get("pixel_sha256")) or not Base._pair(item.get("size")):
				return false
			var signature := [str(item.sha256).to_lower(),str(item.pixel_sha256).to_lower(),item.size]
			if seen.has(path) and seen[path] != signature:
				return false
			seen[path] = signature
	return true

static func _complete_family(family: RefCounted) -> bool:
	var images := {}
	for index: int in Base.DIRECTIONS.size():
		var direction: String = Base.DIRECTIONS[index]
		var rows := [40.0, 48.0, 56.0] if direction == "right" else [48.0]
		for y: float in rows:
			var feet := Vector2(80.0, y)
			for tier: int in Base.TIERS.size():
				var intent := Work.capture(feet, Work.DIRECTIONS[index], "mine", "pickaxe", tier)
				if intent.is_empty():
					return false
				var cell: Vector2i = intent.cell
				var target := {"resource_id":"bundle-probe", "resource_position":Grid.center(cell),
					"footprint":Rect2i(cell,Vector2i.ONE), "cell":cell}
				for admitted: bool in [false, true]:
					if not _complete_branch(family,intent,direction,admitted,target,images):
						return false
	return true

static func _complete_branch(family: RefCounted, intent: Dictionary, direction: String,
	admitted: bool, target: Dictionary, images: Dictionary) -> bool:
	var result: Dictionary = family.capture_branch(intent,admitted,Vector2i.ONE if admitted else Vector2i.ZERO,target if admitted else {})
	if not result.valid:
		return false
	var action: RefCounted = result.capture
	var at_contact: float = action.contact_seconds()
	var phase: float = action.phase_for_elapsed(at_contact)
	var rendered: Dictionary = action.resolve(phase,intent.origin,47.0,direction,intent.tier,intent.region)
	if not rendered.valid or rendered.prepared.start_ms != roundi(at_contact * 1000.0):
		return false
	var head: Dictionary = rendered.prepared.get("contact_head",action.contact_head())
	if not admitted:
		return head.is_empty()
	return not head.is_empty() and Family._matches_contact_command(head,[rendered.prepared],rendered.prepared.start_ms) \
		and _nonempty_head(head.definition,action,images)

static func _nonempty_head(head: Dictionary, family: RefCounted, images: Dictionary) -> bool:
	if not images.has(head.source):
		var texture: Texture2D = family.texture(head.source)
		var image := _rgba_image(texture)
		if image == null:
			return false
		images[head.source] = image
	var image: Image = images[head.source]
	var region: Rect2i = Rect2i(head.head_region)
	if not Rect2i(Vector2i.ZERO,image.get_size()).encloses(region):
		return false
	for y: int in range(region.position.y, region.end.y):
		for x: int in range(region.position.x, region.end.x):
			var pixel := image.get_pixel(x,y)
			if pixel.a > 0.0 and int(pixel.to_rgba32()) in head.metal_rgba32:
				return true
	return false

static func _surfaces(raw: Dictionary, resolver: Callable, fixture: bool, west_binding: Dictionary = {}) -> Dictionary:
	if not Base._exact_keys(raw,["schema_version","schema","review_status","entries"]) \
		or not Base._integer(raw.schema_version) or raw.schema_version != 1 or raw.schema != "mining_frame_surfaces":
		return _invalid("invalid_surface_manifest")
	var status := "pending" if fixture else "approved"
	if raw.review_status != status:
		return _invalid("surface_manifest_review_state")
	if not raw.entries is Dictionary or raw.entries.is_empty():
		return _invalid("invalid_surface_entries")
	for required: String in MANDATORY_SURFACES:
		if not raw.entries.has(required):
			return _invalid("missing_surface:" + required)
	var definitions := []
	var pngs := {}
	var descriptors := {}
	var textures := {}
	var required_keys: Array[String] = []
	for key: Variant in raw.entries:
		var entry: Variant = raw.entries[key]
		if not key is String or not entry is Dictionary or not Base._exact_keys(entry,
			["definition","pixel_sha256","shadow_policy","excluded_native_rects"]) or not Base._sha(entry.pixel_sha256):
			return _invalid("invalid_surface_entry")
		var document := _read_pinned(entry.definition, fixture)
		if not document.valid:
			return _invalid(key + ":" + document.reason_code)
		var definition: Dictionary = document.value
		if definition.get("review_status") != status or definition.get("fixture") != fixture:
			return _invalid(key + ":surface_review_state")
		var path: Variant = definition.get("path")
		if not Base._path(path):
			return _invalid(key + ":invalid_surface_image")
		var png := FileAccess.get_file_as_bytes(path)
		var texture: Variant = resolver.call(path)
		var verified := Base.source_check(path,str(definition.get("source_sha256","")),str(entry.pixel_sha256),texture,false)
		if not verified.valid:
			return _invalid(key + ":" + verified.reason_code)
		var shadows := _read_shadow_rects(entry.excluded_native_rects)
		if not shadows.valid:
			return _invalid(key + ":invalid_surface_shadow")
		pngs[path] = png
		definitions.append(definition)
		required_keys.append(key)
		textures[key] = texture
		descriptors[key] = {"source":path,"source_sha256":str(definition.source_sha256).to_lower(),"variant_id":definition.get("variant_id",""),
			"native_canvas":Vector2(texture.get_size()),"shadow_policy":entry.shadow_policy,"excluded_native_rects":shadows.rects}
	var compiled := Geometry.compile_variants(definitions, pngs)
	if not compiled.valid:
		return _invalid("surface_geometry")
	var variants: Dictionary = compiled.variants
	var raster := Witness.new()
	var witnesses: Array[Dictionary] = []
	for key: String in required_keys:
		if not variants.has(key) or variants[key].source_pixel_sha256 != str(raw.entries[key].pixel_sha256).to_lower():
			return _invalid("surface_identity:" + key)
		var geometry: Dictionary = variants[key]
		var descriptor: Dictionary = descriptors[key]
		if geometry.source != descriptor.source or Vector2(geometry.native_canvas) != descriptor.native_canvas \
			or not Witness._surface_valid(descriptor):
			return _invalid("surface_witness_shape:" + key)
		var image := _rgba_image(textures[key])
		if image == null or raster._surface_mask(Rect2(Vector2.ZERO,geometry.draw_size),descriptor,image).is_empty():
			return _invalid("surface_witness_empty:" + key)
		witnesses.append(descriptor)
	if not fixture and not Geometry.publication_gate(variants,required_keys).valid:
		return _invalid("surface_publication_gate")
	var binding := West.surface_binding({}) if west_binding.is_empty() else west_binding
	if not West.matches_surface(variants["copper/2x2"],binding):
		return _invalid("west_follow_surface_identity")
	return {"valid":true,"variants":variants,"witnesses":witnesses}

static func _rgba_image(texture: Texture2D) -> Image:
	if texture == null:
		return null
	var image := texture.get_image()
	if image == null or image.is_empty() or (image.is_compressed() and image.decompress() != OK):
		return null
	image.convert(Image.FORMAT_RGBA8)
	return image

static func _read_shadow_rects(raw: Variant) -> Dictionary:
	if not raw is Array:
		return {"valid":false}
	var rects: Array[Rect2] = []
	for row: Variant in raw:
		if not Base._rect(row):
			return {"valid":false}
		rects.append(Rect2(row[0],row[1],row[2],row[3]))
	return {"valid":true,"rects":rects}

static func _read_pinned(reference: Variant, fixture: bool) -> Dictionary:
	if not reference is Dictionary or not Base._exact_keys(reference,["path","sha256"]) \
		or not reference.path is String or not Base._sha(reference.sha256):
		return _invalid("invalid_reference")
	var path: String = reference.path
	var allowed := path.begins_with("res://assets/art/") or (fixture and path.begins_with("res://docs/evidence/"))
	if not allowed or not path.ends_with(".json") or ".." in path or "\\" in path:
		return _invalid("invalid_reference_path")
	var bytes := FileAccess.get_file_as_bytes(path)
	if bytes.is_empty():
		return _invalid("missing_document")
	var hash := HashingContext.new()
	if hash.start(HashingContext.HASH_SHA256) != OK or hash.update(bytes) != OK \
		or hash.finish().hex_encode() != str(reference.sha256).to_lower():
		return _invalid("document_hash_mismatch")
	var parsed: Variant = JSON.parse_string(bytes.get_string_from_utf8())
	if not parsed is Dictionary:
		return _invalid("invalid_document")
	return {"valid":true,"value":parsed}

static func _invalid(reason: String) -> Dictionary:
	return {"valid":false,"reason_code":reason,"family_id":"","family":null,"variants":{},"contact":null}
