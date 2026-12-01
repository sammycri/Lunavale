extends "res://tests/export_mining_pose_southwest01.gd"
## Offline additional source lanes. No subclass is consumed by the output.
const SouthCycle = preload("res://scripts/review/mining_s_cycle_source01.gd")
const SouthMaterials = preload("res://scripts/review/mining_s_materials_source01.gd")
const SouthBridge = preload("res://tests/mining_south_bridge_layer01.gd")
const SoutheastCycle = preload("res://scripts/review/mining_se_cycle_source01.gd")
const SoutheastMaterials = preload("res://scripts/review/mining_se_materials_source01.gd")
const SoutheastContact = preload("res://scripts/review/mining_se_fixed_contact06.gd")
const SouthBridgeAssets := "res://assets/art/action_v6/mining_frame_family_candidate01/south_bridge/"
const SouthStarts := [0,150,164,190,230,400]
const SouthernSources := {
	"res://tests/review_main_mining_s_forward02.gd":"ad128f57f81ecef7d777cc0cafc65dc8008ee50fd8c6fba58a947d6ac511832f",
	"res://tests/review_main_mining_southern_joint01.gd":"214d5307f92949dfe90c0d0585fc9950155e453d24cc86a1b862b05a8fa5cbdd",
	"res://tests/review_main_mining_joint_all_tiers_se01.gd":"21538953fe9e37f5b652e76b74a2ba800f6fd9b93fd77c8f4c0fb54a52fbe236",
	"res://tests/review_main_mining_joint_all01.gd":"e583a1e91175229d480c557fe7dd9c65d408143e7361b7e93faed6da6f2f38c3",
	"res://tests/mining_south_bridge_layer01.gd":"33d9c9108a0c2987508b5e142c1c8181bf6c61877fecb3e52e88b055352d7786",
}
var view := "down_left"
var south: RefCounted
var bridge: RefCounted
var southeast: RefCounted
var southeast_hit: RefCounted

func _source_commands(index: int, feet: Vector2, tier: int, admitted: bool) -> Dictionary:
	if view == "down_left":
		return super._source_commands(index,feet,tier,admitted)
	if view == "down":
		var start: int = SouthStarts[index]
		if start == 164:
			var intermediate: Dictionary = bridge.pose_for_elapsed(feet,tier,.164)
			for command: Dictionary in intermediate.commands:
				if command.path.begins_with(SouthBridge.BRIDGE_HOME):
					command.path = SouthBridgeAssets + command.path.get_file()
			return intermediate
		var key: int = SouthMaterials.Authored.key_for_elapsed(start / 1000.0)
		var pose: Dictionary = south.pose(key,feet,tier)
		if key == 2:
			var shift := Vector2(-5,-5 if admitted else -7)
			_adjust_grip(pose,shift,Vector2(pose.tool_origin),-14.0 * PI / 180.0)
		return pose
	if index != 2:
		return southeast.pose(index,feet,tier)
	var pose: Dictionary = southeast_hit.pose(feet)
	if not pose.get("valid",false):
		return pose
	if tier > 0:
		for command: Dictionary in pose.commands:
			if command.kind == "equipment":
				command.path = southeast.equipment[tier][2].path
	if not admitted:
		_adjust_grip(pose,Vector2(0,-3),Vector2(pose.tool_origin),1.98 - float(southeast_hit.rotation),1.98)
	return pose

func _adjust_grip(pose: Dictionary, shift: Vector2, origin: Vector2, delta: float, absolute: float = INF) -> void:
	for command: Dictionary in pose.commands:
		if command.kind == "equipment":
			command.origin += shift
			command.rotation = absolute if is_finite(absolute) else float(command.rotation) + delta
		elif command.depth == 20:
			var destination: Rect2 = command.destination
			destination.position += shift
			command.destination = destination
	pose.working_edge = origin + shift + (Vector2(pose.working_edge) - origin).rotated(delta)
	pose.tool_origin = origin + shift

func _remember_texture(path: String) -> bool:
	if view == "down_left":
		return super._remember_texture(path)
	if textures.has(path):
		return true
	if not path.begins_with("res://assets/art/") or not FileAccess.file_exists(path):
		return false
	var image := Image.new()
	var bytes := FileAccess.get_file_as_bytes(path)
	if image.load_png_from_buffer(bytes) != OK:
		return false
	if path.begins_with(SouthBridgeAssets):
		var original := SouthBridge.BRIDGE_HOME + "/" + path.get_file()
		if bytes != FileAccess.get_file_as_bytes(original):
			return false
	var canonical := Family.canonical_texture_hash(ImageTexture.create_from_image(image))
	if not canonical.valid:
		return false
	textures[path] = {"sha256":FileAccess.get_sha256(path),"pixel_sha256":canonical.sha256,"size":[canonical.width,canonical.height]}
	return true

func _pack_frame(index: int, tier: int, admitted: bool) -> Dictionary:
	if view == "down_left":
		return super._pack_frame(index,tier,admitted)
	var pose := _source_commands(index,Vector2.ZERO,tier,admitted)
	if not pose.get("valid",false):
		return {}
	var start: int = SouthStarts[index] if view == "down" else SoutheastMaterials.Authored.STARTS_MS[index]
	var sample: Dictionary
	if view == "down":
		sample = bridge.bridge_sample if start == 164 else south.base.samples[SouthMaterials.Authored.key_for_elapsed(start / 1000.0)]
	elif index == 2:
		sample = {"pivot":Vector2(32,60),"tool":{"origin":southeast_hit.native_origin}}
	else:
		sample = southeast.base.samples[index]
	var pivot := Vector2(sample.pivot)
	var factor := 47.0 / 56.0
	var body_offset := -pivot * factor
	var tool_offset := (Vector2(sample.tool.origin) - pivot) * factor
	var commands: Array[Dictionary] = []
	var edge: Variant = null
	for original: Dictionary in pose.commands:
		if not _remember_texture(original.path):
			return {}
		var destination: Rect2 = original.destination
		var row := {"kind":original.kind,"path":original.path,"source":_rect(original.source),"depth":original.depth}
		if original.kind == "body":
			var shift := destination.position - body_offset.round()
			row.destination = _rect(Rect2(body_offset,destination.size))
			if shift != Vector2.ZERO:
				row.destination_post_snap = _vector(shift)
		elif original.kind == "equipment":
			var origin := Vector2(original.origin)
			var shift := origin - tool_offset.round()
			row.destination = _rect(destination)
			row.origin = _vector(tool_offset)
			if shift != Vector2.ZERO:
				row.origin_post_snap = _vector(shift)
			row.rotation = original.rotation
			row.factor = original.factor
			edge = _vector(Vector2(pose.working_edge) - origin)
		else:
			return {}
		commands.append(row)
	return {"start_ms":start,"commands":commands,"working_edge":edge}

func _export() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not args[0].begins_with("--evidence-root=res://test-results/") or ".." in args[0]:
		_refuse("Provide a fresh --evidence-root under test-results")
		return
	var output := args[0].trim_prefix("--evidence-root=")
	if DirAccess.dir_exists_absolute(output) or DirAccess.make_dir_recursive_absolute(output) != OK:
		_refuse("Fresh output required")
		return
	var pins := ReceiptSources.duplicate()
	pins.merge(SouthernSources)
	for path: String in pins:
		if FileAccess.get_sha256(path) != pins[path]:
			_refuse("Private dispatch source pin changed: " + path)
			return
	cycle = Cycle.new()
	contact = Contact.new()
	tiers = Tier.new(contact,cycle,Published)
	south = SouthMaterials.new(SouthCycle.new())
	bridge = SouthBridge.new(south)
	southeast = SoutheastMaterials.new(SoutheastCycle.new())
	southeast_hit = SoutheastContact.new()
	if not cycle.valid or not contact.valid or not tiers.valid or not south.valid or not bridge.ready or not southeast.valid or not southeast_hit.valid:
		_refuse("Signed Southern inputs refused")
		return
	var directions := {}
	var frame_count := 0
	for selected: String in ["down_left","down","down_right"]:
		view = selected
		var starts: Array = Cycle.Authored.STARTS_MS if view == "down_left" else SouthStarts if view == "down" else SoutheastMaterials.Authored.STARTS_MS
		var variants := {}
		for tier: int in Names.size():
			var branches := {}
			for branch: String in ["free","admitted"]:
				var admitted := branch == "admitted"
				var frames: Array[Dictionary] = []
				for index: int in starts.size():
					var frame := _pack_frame(index,tier,admitted)
					if frame.is_empty():
						_refuse("Empty export: " + str([view,Names[tier],branch,index]))
						return
					for feet: Vector2 in Feet:
						if not _roundtrip(frame,index,tier,admitted,feet):
							_refuse("Projection mismatch: " + str([view,Names[tier],branch,index,feet]))
							return
					frames.append(frame)
					frame_count += 1
				branches[branch] = frames
			variants[Names[tier]] = branches
		directions[view] = {"contact_ms":190,"tiers":variants}
	var profile := {"schema_version":4,"schema":"mining_frame_family","family_id":"lunavale_mining_joint_southern_sample01",
		"review_status":"pending","duration_ms":475,"body_height":47,"directions":directions,"textures":textures}
	var profile_path := output + "/profile_southern01.json"
	var target := FileAccess.open(profile_path,FileAccess.WRITE)
	if target == null:
		_refuse("Cannot write profile")
		return
	target.store_string(JSON.stringify(profile,"\t",true,true) + "\n")
	target.close()
	if not _write_contact_definitions(profile,profile_path,output):
		_refuse("Contact head does not match admitted frame")
		return
	var report := FileAccess.open(output + "/report01.json",FileAccess.WRITE)
	if report == null:
		_refuse("Cannot write receipt")
		return
	report.store_string(JSON.stringify({"profile_sha256":FileAccess.get_sha256(profile_path),"duration_ms":475,
		"frames":frame_count,"textures":textures.size(),"roundtrips":reproduced,"commands":compared_commands,
		"feet":Feet.map(_vector),"source_pins":pins,"passed":true,"published":false},"\t",true,true) + "\n")
	report.close()
	quit(0)

func _contact_head(direction: String, tier: int) -> Dictionary:
	if direction == "down_left":
		return super._contact_head(direction,tier)
	if direction == "down":
		var head: Dictionary = south.head(tier)
		head.rotation -= 14.0 * PI / 180.0
		return head
	if tier == 0:
		return southeast_hit.head()
	var head: Dictionary = southeast.head(tier)
	head.rotation = southeast_hit.rotation
	return head
