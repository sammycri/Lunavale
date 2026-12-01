extends "res://tests/export_mining_pose_west01.gd"
## Run the West cases against the reader that actually supplies the Main.
const FrameFamily = preload("res://scripts/mining_frame_family.gd")
const FrameContact = preload("res://scripts/mining_frame_contact.gd")
const SampleProfile := "res://docs/evidence/e1_mining_joint_scene_20261112/all01/tiers01/pose_export02/samples/profile_four_static01.json"
const WestProfile := "res://assets/art/action_v6/mining_frame_family_candidate01/west/west_variants01.json"
const WestSha := "2587f9ad21344f7238dd5809a75fdc3d3b52e8f54fbea07874d640323551f187"
var reader := FrameFamily.new()
var observer := FrameContact.new()
var consumer_ready := false
var consumer_cases := 0
var consumer_follow := 0

func _configure_consumer() -> bool:
	if FileAccess.get_sha256(WestProfile) != WestSha:
		return false
	var configured := reader.configure_family(_read(SampleProfile), review.art.motion_texture)
	var dynamic := reader.configure_west(_read(WestProfile), review.art.motion_texture)
	if not configured.valid or not dynamic.valid:
		push_error("West reader sources: " + str([configured,dynamic]))
		return false
	var surfaces: Array[Dictionary] = []
	surfaces.assign(review.west_lattice_surfaces.values())
	return observer.configure_surfaces(surfaces)

func _check_stance(frame: Dictionary, at: Vector2, tier: int, ore: Dictionary, allowed: bool, label: String, recipe: Dictionary) -> bool:
	if not super._check_stance(frame, at, tier, ore, allowed, label, recipe):
		return false
	if not consumer_ready:
		consumer_ready = _configure_consumer()
		if not consumer_ready:
			return false
	var native := _proof_intent(at,tier)
	var selection := Selector.select_cell(native)
	var admitted := allowed and Grid.footprint(ore).has_point(selection.reached)
	var current := reader.capture_branch(native,admitted)
	if not current.valid:
		return false
	var family: RefCounted = current.capture
	var geometry: Dictionary = review.tile_resource_pose(ore)
	var followed: bool = family.choose_west_follow(geometry,observer,_consumer_texture.bind(family))
	var reference: Dictionary = review._west_grounded_pose(at)
	if followed != reference.has("joint_west_follow") or family.choose_west_follow({},observer,_consumer_texture.bind(family)):
		return false
	for age: float in [.14,.15,.1799]:
		var actual: Dictionary = family.resolve(family.phase_for_elapsed(age),at,47.0,"left",tier,str(native.region))
		if not actual.valid or not _same_pose(actual.prepared,reference):
			push_error("West reader differs from signed pose " + str([label,at,tier,followed,age]))
			return false
	consumer_cases += 1
	consumer_follow += int(followed)
	return true

func _consumer_texture(path: String, family: RefCounted) -> Texture2D:
	var texture: Texture2D = family.texture(path)
	return texture if texture != null else review.art.motion_texture(path)

func _write(path: String, value: Dictionary) -> bool:
	if path.ends_with("/report01.json"):
		value["reader_cases"] = consumer_cases
		value["reader_follow"] = consumer_follow
		value["reader_sha256"] = FileAccess.get_sha256("res://scripts/mining_frame_family.gd")
		value["west_reader_sha256"] = FileAccess.get_sha256("res://scripts/mining_frame_west.gd")
	return super._write(path,value)
