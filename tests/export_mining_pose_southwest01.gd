extends SceneTree
## Offline exporter of the literal SW dispatch used in the private eight-view controller.
const Cycle = preload("res://scripts/review/mining_sw8_source02.gd")
const Contact = preload("res://scripts/review/mining_sw_fixed_contact01.gd")
const Tier = preload("res://tests/mining_southwest_tier_layer01.gd")
const Family = preload("res://scripts/review/mining_family.gd")
const Names := ["starter", "copper", "iron", "lunar"]
const Published := "fca2d75ca6387a7f968bec3388907cdaf00d1b24a3a83be9cc3dcb16c85682ae"
const ReceiptSources := {
	"res://tests/review_main_mining_southern_follow01.gd":"fb835790c5b24a13a5526514b19a664b4b30d42309444a5714178f93e8425463",
	"res://tests/review_main_mining_joint_all_tiers_sw01.gd":"4af3fdaced4377ed6aea24391ebaae59862daf41b36b3010f237369cef639d2a",
	"res://tests/mining_southwest_tier_layer01.gd":"6786965eb072795c70e6bc94682a9a459c9c8f5a1665325ed38b0c835ea9de09",
}
const Feet := [Vector2.ZERO, Vector2(.25,.375), Vector2(.625,.75), Vector2(96,128), Vector2(-.25,-.375),
	Vector2(-98.625,-128.75), Vector2(462.25,181.375), Vector2(1004.625,341.75), Vector2(-.5,.5)]
var cycle: RefCounted
var contact: RefCounted
var tiers: RefCounted
var textures: Dictionary = {}
var reproduced := 0
var compared_commands := 0

func _initialize() -> void:
	call_deferred("_export")

func _refuse(reason: String) -> void:
	push_error(reason)
	quit(1)

func _vector(value: Vector2) -> Array:
	return [value.x,value.y]

func _rect(value: Rect2) -> Array:
	return [value.position.x,value.position.y,value.size.x,value.size.y]

func _point(value: Array) -> Vector2:
	return Vector2(float(value[0]),float(value[1]))

func _source_commands(index: int, feet: Vector2, tier: int, admitted: bool) -> Dictionary:
	if index != Cycle.Authored.CONTACT_SOURCE_KEY:
		return tiers.rebind(cycle.pose(index,feet),tier)
	var pose: Dictionary = contact.pose(feet)
	# Literal `_joint_sw_pose` adjustment. Follow-through moves both palms and
	# the rigid tool by an integer after projection. The supporting body stays.
	var shift := Vector2(-2, -1 if admitted else -2)
	for command: Dictionary in pose.commands:
		if command.kind == "equipment":
			command.origin += shift
		elif command.depth == 20:
			var destination: Rect2 = command.destination
			destination.position += shift
			command.destination = destination
	pose.working_edge += shift
	return tiers.rebind(pose,tier)

func _remember_texture(path: String) -> bool:
	if textures.has(path):
		return true
	if not path.begins_with("res://assets/art/") or not FileAccess.file_exists(path):
		return false
	var image: Image = contact.source_image(path)
	if image == null:
		image = cycle.source_image(path)
	if image == null or image.is_empty():
		return false
	var hash := FileAccess.get_sha256(path)
	if hash.is_empty():
		return false
	var texture: Texture2D = contact.texture(path)
	if texture == null:
		texture = cycle.texture(path)
	var canonical := Family.canonical_texture_hash(texture)
	if not canonical.valid:
		return false
	textures[path] = {"sha256":hash,"pixel_sha256":canonical.sha256,"size":[canonical.width,canonical.height]}
	return true

func _pack_frame(index: int, tier: int, admitted: bool) -> Dictionary:
	var pose := _source_commands(index, Vector2.ZERO, tier, admitted)
	if not pose.get("valid",false):
		return {}
	var fixed := index == Cycle.Authored.CONTACT_SOURCE_KEY
	var pivot := Vector2(32,60) if fixed else Vector2(cycle.samples[index].pivot)
	var tool := Vector2(contact.native_origin) if fixed else Vector2(cycle.samples[index].tool.origin)
	var factor := 47.0 / 56.0
	var body_offset := -pivot * factor
	var tool_offset := (tool - pivot) * factor
	var shift := Vector2(-2, -1 if admitted else -2) if fixed else Vector2.ZERO
	var commands: Array[Dictionary] = []
	var edge: Variant = null
	for original: Dictionary in pose.commands:
		if not _remember_texture(original.path):
			return {}
		var destination: Rect2 = original.destination
		var row := {"kind":original.kind,"path":original.path,"source":_rect(original.source),"depth":original.depth}
		if original.kind == "body":
			row.destination = _rect(Rect2(body_offset,destination.size))
			if fixed and original.depth == 20:
				row.destination_post_snap = _vector(shift)
		elif original.kind == "equipment":
			row.destination = _rect(destination)
			row.origin = _vector(tool_offset)
			if shift != Vector2.ZERO:
				row.origin_post_snap = _vector(shift)
			row.rotation = original.rotation
			row.factor = original.factor
			edge = _vector(Vector2(pose.working_edge) - Vector2(original.origin))
		else:
			return {}
		commands.append(row)
	return {"start_ms":Cycle.Authored.STARTS_MS[index],"commands":commands,"working_edge":edge}

func _roundtrip(frame: Dictionary, index: int, tier: int, admitted: bool, feet: Vector2) -> bool:
	var expected := _source_commands(index,feet,tier,admitted)
	if not expected.get("valid",false) or frame.commands.size() != expected.commands.size():
		return false
	for i: int in frame.commands.size():
		var command: Dictionary = frame.commands[i]
		var reference: Dictionary = expected.commands[i]
		if command.kind != reference.kind or command.path != reference.path or command.depth != reference.depth or command.source != _rect(reference.source):
			return false
		if command.kind == "body":
			var offset := _point(command.destination)
			var delta := _point(command.get("destination_post_snap",[0,0]))
			var position := (feet + offset).round() + delta
			var size := Vector2(command.destination[2],command.destination[3])
			if Rect2(position,size) != reference.destination:
				return false
		else:
			var origin := (feet + _point(command.origin)).round() + _point(command.get("origin_post_snap",[0,0]))
			if origin != reference.origin or command.destination != _rect(reference.destination) or command.rotation != reference.rotation or command.factor != reference.factor:
				return false
			if not (origin + _point(frame.working_edge)).is_equal_approx(expected.working_edge):
				return false
		compared_commands += 1
	reproduced += 1
	return true

func _export() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not args[0].begins_with("--evidence-root=res://test-results/") or ".." in args[0]:
		_refuse("Provide a fresh --evidence-root under test-results")
		return
	var output := args[0].trim_prefix("--evidence-root=")
	if DirAccess.dir_exists_absolute(output) or DirAccess.make_dir_recursive_absolute(output) != OK:
		_refuse("Fresh output required")
		return
	for path: String in ReceiptSources:
		if FileAccess.get_sha256(path) != ReceiptSources[path]:
			_refuse("Private dispatch source pin changed: " + path)
			return
	cycle = Cycle.new()
	contact = Contact.new()
	tiers = Tier.new(contact,cycle,Published)
	if not cycle.valid or not contact.valid or not tiers.valid:
		_refuse("Signed Southwest inputs refused")
		return
	var variants := {}
	for tier: int in Names.size():
		var branches := {}
		for branch: String in ["free","admitted"]:
			var admitted := branch == "admitted"
			var frames: Array[Dictionary] = []
			for index: int in Cycle.Authored.STARTS_MS.size():
				var frame := _pack_frame(index,tier,admitted)
				if frame.is_empty():
					_refuse("Empty export: " + str([Names[tier],branch,index]))
					return
				for feet: Vector2 in Feet:
					if not _roundtrip(frame,index,tier,admitted,feet):
						_refuse("Projection mismatch: " + str([Names[tier],branch,index,feet]))
						return
				frames.append(frame)
			branches[branch] = frames
		variants[Names[tier]] = branches
	var profile := {"schema_version":4,"schema":"mining_frame_family","family_id":"lunavale_mining_joint_sw_sample01",
		"review_status":"pending","duration_ms":475,"body_height":47,
		"directions":{"down_left":{"contact_ms":190,"tiers":variants}},"textures":textures}
	var profile_path := output + "/profile_southwest01.json"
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
		"frames":64,"textures":textures.size(),"roundtrips":reproduced,"commands":compared_commands,
		"feet":Feet.map(_vector),"source_pins":ReceiptSources,"passed":true,"published":false},"\t",true,true) + "\n")
	report.close()
	quit(0)

func _contact_head(_view: String, tier: int) -> Dictionary:
	return tiers.head(tier)

func _write_contact_definitions(profile: Dictionary, profile_path: String, output: String) -> bool:
	var definitions := {}
	for direction: String in profile.directions:
		var row: Dictionary = profile.directions[direction]
		var material_heads := {}
		for tier: int in Names.size():
			var head := _contact_head(direction,tier)
			var matched := false
			for frame: Dictionary in row.tiers[Names[tier]].admitted:
				if frame.start_ms != row.contact_ms:
					continue
				for command: Dictionary in frame.commands:
					if command.kind != "equipment" or command.path != head.source or command.source != _rect(head.command_source):
						continue
					if matched or command.destination != _rect(head.command_destination) or not is_equal_approx(float(command.rotation),float(head.rotation)) or command.factor != head.factor:
						return false
					matched = true
					head.rotation = command.rotation
					material_heads[Names[tier]] = {"expected_depth":command.depth,"head":{
						"source":head.source,"source_sha256":head.source_sha256,"command_source":command.source,
						"command_destination":command.destination,"rotation":command.rotation,"factor":command.factor,
						"head_region":_rect(head.head_region),"metal_rgba32":head.metal_rgba32}}
			if not matched or head.source_sha256 != profile.textures[head.source].sha256:
				return false
		definitions[direction] = {"contact_ms":row.contact_ms,"tiers":material_heads}
	var target := FileAccess.open(output + "/contact_heads01.json",FileAccess.WRITE)
	if target == null:
		return false
	var raw := {"schema":"mining_contact_head_sources01","profile_sha256":FileAccess.get_sha256(profile_path),"directions":definitions}
	target.store_string(JSON.stringify(raw,"\t",true,true) + "\n")
	target.close()
	return true
