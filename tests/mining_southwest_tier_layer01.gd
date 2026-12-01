extends RefCounted
## Binds only the signed atlas path of the equipped material.
const SOURCE := "res://docs/evidence/e1_mining_joint_scene_20261112/southwest_tiers01/sw_tier_geometry01.json"
const SOURCE_SHA := "a91f4633dacc4923620e4da2e4f3a9ba5e0386d1368bba5ab0188c3f070a1749"
const NAMES := ["starter","copper","iron","lunar"]
var valid := false
var paths: Dictionary = {}
var heads: Dictionary = {}

func _init(contact: RefCounted,cycle: RefCounted,profile_sha: String) -> void:
	if contact == null or cycle == null or not contact.valid or not cycle.valid or FileAccess.get_sha256(SOURCE) != SOURCE_SHA:
		return
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(SOURCE))
	if not raw is Dictionary or raw.schema != "lv_private_sw_joint_tier_geometry01" or raw.normal_publication \
		or raw.visual_keys != 8 or raw.head_native_px != 50 or raw.rows.size() != 4:
		return
	if profile_sha not in raw.source_pins.values():
		return
	for path: String in raw.source_pins:
		if FileAccess.get_sha256(path) != raw.source_pins[path]:
			return
	for tier: int in range(4):
		var material: Dictionary = raw.rows[tier]
		var path: String = material.source
		if material.tier != tier or material.material != NAMES[tier] or not material.same_alpha or not material.same_geometry \
			or not material.same_K2_mask or FileAccess.get_sha256(path) != material.sha256:
			return
		var art := Image.new()
		if art.load_png_from_buffer(FileAccess.get_file_as_bytes(path)) != OK \
			or art.get_size() != Vector2i(material.atlas_size[0],material.atlas_size[1]):
			return
		art.convert(Image.FORMAT_RGBA8)
		var texture := ImageTexture.create_from_image(art)
		contact.images[path] = art
		contact.textures[path] = texture
		cycle.images[path] = art
		cycle.textures[path] = texture
		var head: Dictionary = contact.head()
		var palette: Array[int] = []
		for color: Variant in material.metal_rgba32:
			palette.append(int(color))
		if int(art.get_pixel(106,14).to_rgba32()) not in palette:
			return
		head.source = path
		head.source_sha256 = material.sha256
		head.metal_rgba32 = palette
		paths[tier] = path
		heads[tier] = head
	valid = true

func rebind(pose: Dictionary,tier: int) -> Dictionary:
	if tier == 0 or not pose.get("valid",false):
		return pose
	if not valid or not paths.has(tier):
		return {"valid":false,"reason_code":"unsigned_SW_material"}
	var revised := pose.duplicate(true)
	for command: Dictionary in revised.commands:
		if command.kind != "equipment":
			continue
		if command.path != paths[0]:
			return {"valid":false,"reason_code":"unexpected_SW_atlas"}
		command.path = paths[tier]
	return revised

func head(tier: int) -> Dictionary:
	return heads.get(tier,{}) if valid else {}
