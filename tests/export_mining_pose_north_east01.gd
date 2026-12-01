extends "res://tests/export_mining_pose_southern01.gd"
## Offline north profile and east spatial/temporal variants from signed sources.
const Motion = preload("res://scripts/semantic_motion.gd")
const Renderer = preload("res://scripts/semantic_renderer.gd")
const Ramp = preload("res://tests/east_grip_ramp01.gd")
const Grip = preload("res://tests/east_grip_presentation01.gd")
const SourceRoot := "res://assets/art/action_v6/"
const NorthAssets := SourceRoot + "mining_frame_family_candidate01/north/"
const Previous := "res://docs/evidence/e1_mining_joint_scene_20261112/all01/tiers01/pose_export01/samples/southern03/"
const Starts := [0,100,140,180,400]
const Bands := ["high","center","low"]
const Pins := {
	SourceRoot + "mining_lunavale_family02/full_approved01/profile_approved01.json":"fca2d75ca6387a7f968bec3388907cdaf00d1b24a3a83be9cc3dcb16c85682ae",
	SourceRoot + "mining_north_lean01/transition01/fixture01.json":"d432c984a9ceb477c95d815aa3095c4c4ea17eeac9e298b67c55fd2f652a6e46",
	SourceRoot + "mining_east_lane_contact01/contact01/fixture01.json":"5aa7c3fed2673ae1e588178ac3cb91f99dc6b8751fc5cf82c5b70ade94859dad",
	"res://docs/evidence/e1_mining_N_lean_20261111/north_tier_source_audit01.json":"7f539769597f0c87a59b50cb76dc242fc2235aa6477befb4193aa664d8ce8dbd",
	"res://docs/evidence/e1_mining_E_lane_20261111/seam_selector01/east_tiers01/east_tier_geometry01.json":"5b256cbde695c2c410de338559a3402e0f986542c2eecbe46cab1a9c1e2c30df",
	"res://docs/evidence/e1_mining_r2_8views_20261030/plan01/head_definitions01.json":"c231af7f269702c2724ec4cd168a6b43dfe170b45df964f2b70d5f5dce3d48d6",
	"res://tests/review_main_mining_joint_north_levels01.gd":"d19becd15cd5c98add01bf44e6a60afb1c8e10d39adadc3a58e7aeb1d6c980cd",
	"res://tests/review_main_mining_joint_north_windup01.gd":"c6086085ff05947d7e6bfa8c4d3c9c8f86adda5bdd281611c58ac36529b51721",
	"res://tests/review_main_mining_joint_north_free01.gd":"0eb36e8b004cbaf5ca2d66d7355062da0444e8f926f321572a1fd27c40eabad9",
	"res://tests/review_main_mining_joint_north_lean01.gd":"bdb5b4464cbb9fc2241f0f35d7598cf814bf94da077ec2f25e1f4b4465979eb3",
	"res://tests/review_main_mining_joint_lateral_east_lanes01.gd":"5eaef84ccfadf4bdf2037a776a0ffb56a6ce3f9bea13610c81f5c1930daf3d20",
	"res://tests/review_main_mining_joint_lateral_east_tiers01.gd":"eebb7830834f97960631d34ea5153140e27747b658c8a0409c16a513353f0343",
	"res://tests/east_grip_ramp01.gd":"2c02204de075ddb7374f01aeda0014dda01822ef2f2da5062bb17ad70fe76463",
	"res://tests/east_grip_presentation01.gd":"43797789cc7775f44b781da8a4db807af4c3b729014486c872431e7a780cff9c",
	NorthAssets + "body_K0.png":"a9580fa645d3dd03d84bf02230a443883207a0e50d02c17417a45604f8db8de9",
	NorthAssets + "body_K1.png":"7c3076b1cc5aacf2dc34ac0276b977d012cdd3b9c302c60c0c8d34a64f1afd16",
	NorthAssets + "body_K2_free01.png":"b6afec36ca6b2a98d7522da8e87accf174af3eefaa1c267c9fbb1a8c498544de",
	Previous + "profile_southern01.json":"5fb36806d2e6953ad3d1480565efac714299515dcaca9205b3adc82c71bde3df",
	Previous + "contact_heads01.json":"00328c44cb93b666465be019c7001de7cebcc14cab1d762bb4cb7fbfb92a7f91",
}
const EastCases := [Vector2(61.99,62),Vector2(62,62),Vector2(63.99,62),Vector2(64,62),Vector2(66.99,62),
	Vector2(67,62),Vector2(64,61.99),Vector2(64,63.99),Vector2(64,64),Vector2(64,65.99),Vector2(64,66),
	Vector2(-32,-32),Vector2(-29.01,-31.99),Vector2(-29,-30),Vector2(121.25,229.375)]
var published: Dictionary
var north_fixture: Dictionary
var north_audit: Dictionary
var east_fixture: Dictionary
var east_audit: Dictionary
var original_heads: Dictionary
var texture_pins: Dictionary = {}
var east_reproduced := 0
var east_shifts: Dictionary = {}

func _read(path: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}

func _write(path: String, value: Dictionary) -> bool:
	var file := FileAccess.open(path,FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(value,"\t",true,true) + "\n")
	file.close()
	return true

func _base_model(direction: String, key: int, tier: int) -> Dictionary:
	var clip: Dictionary = published.directions[direction].clip
	var phase := float(Starts[key]) / 475.0
	var sample := Motion.decode_sample("hero","pickaxe",direction,phase,clip)
	return {"sample":sample,"gear":Motion.decode_equipment(published.equipment[Names[tier]][sample.tool.view_id])}

func _north_model(index: int, tier: int, admitted: bool) -> Dictionary:
	if index == 4 or (index == 0 and admitted):
		return _base_model("up",index,tier)
	var row: Dictionary = north_fixture.frames[index]
	var clip: Dictionary = published.directions.up.clip
	var use_windup := not admitted and index in [0,1]
	var use_air_contact := not admitted and index == 2
	var gear_key := 2 if use_windup else index
	var raw: Dictionary = north_fixture.frames[gear_key].gear if tier == 0 else published.equipment[Names[tier]][clip.frames[gear_key].tool.view_id]
	# The northern custom composer deliberately renders the whole 48×64 view.
	var gear := {"valid":true,"dataset_id":str(raw.dataset_id),"path":str(raw.path),"rect":Motion._rect(raw.rect),
		"scale_height":56.0,"grip_primary":_point(raw.grip_primary),"grip_secondary":_point(raw.grip_secondary),"working_edge":_point(raw.working_edge)}
	var primary := _point(row.primary_hand)
	var secondary := _point(row.secondary_hand)
	var angle := 0.0
	var shift := Vector2.ZERO
	var body: String = row.body
	if use_windup:
		shift = Vector2(0,2) if index == 0 else Vector2(2,7)
		angle = .80 if index == 0 else .25
		body = NorthAssets + "body_K%d.png" % index
	elif use_air_contact:
		shift = Vector2(-1,6)
		angle = .07
		body = NorthAssets + "body_K2_free01.png"
	primary += shift
	secondary += shift
	var sample := {"valid":true,"dataset_id":str(raw.dataset_id),"family":"north_lean_review","direction":"up",
		"canvas":Vector2(64,64),"pivot":Vector2(32,60),"scale_height":56.0,
		"contact_native":primary + (Vector2(gear.working_edge) - Vector2(gear.grip_primary)).rotated(angle),
		"layers":[{"path":body,"rect":Rect2(0,0,64,64),"depth":0}],
		"sockets":{"primary_hand":primary,"secondary_hand":secondary,"secondary_active":index != 0},
		"tool":{"visible":true,"origin":primary,"depth":-10,"rotation":angle}}
	return {"sample":sample,"gear":gear}

func _east_model(index: int, tier: int, band: String) -> Dictionary:
	if index != 2:
		return _base_model("right",index,tier)
	var row: Dictionary = east_fixture.poses[band]
	var gear: Dictionary = _base_model("right",2,tier).gear
	gear.working_edge = Vector2(94.5,11.5) - Vector2(gear.rect.position)
	var origin := _point(row.tool_origin)
	var angle := float(row.rotation)
	var sample := {"valid":true,"dataset_id":gear.dataset_id,"family":"east_lane_review","direction":"right",
		"canvas":Vector2(64,64),"pivot":Vector2(32,60),"scale_height":56.0,
		"contact_native":origin + (Vector2(gear.working_edge) - Vector2(gear.grip_primary)).rotated(angle),
		"layers":[{"path":row.body,"rect":Rect2(0,0,64,64),"depth":0},{"path":row.hands,"rect":Rect2(0,0,64,64),"depth":20}],
		"sockets":{"primary_hand":_point(row.primary_hand),"secondary_hand":_point(row.secondary_hand),"secondary_active":true},
		"tool":{"origin":origin,"rotation":angle,"depth":10,"visible":true}}
	return {"sample":sample,"gear":gear}

func _source_commands(index: int, feet: Vector2, tier: int, admitted: bool) -> Dictionary:
	if view != "up":
		return super._source_commands(index,feet,tier,admitted)
	var model := _north_model(index,tier,admitted)
	return Renderer.prepare(model.sample,model.gear,feet,47.0)

func _pack_model(model: Dictionary, index: int) -> Dictionary:
	var sample: Dictionary = model.sample
	var pose := Renderer.prepare(sample,model.gear,Vector2.ZERO,47.0)
	if not pose.get("valid",false) or sample.get("registration_offset",Vector2.ZERO) != Vector2.ZERO:
		return {}
	var factor := 47.0 / 56.0
	var pivot := Vector2(sample.pivot)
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
			row.destination = _rect(Rect2(body_offset,destination.size))
		else:
			row.destination = _rect(destination)
			row.origin = _vector(tool_offset)
			row.rotation = original.rotation
			row.factor = original.factor
			edge = _vector(Vector2(pose.working_edge) - Vector2(original.origin))
		commands.append(row)
	return {"start_ms":Starts[index],"commands":commands,"working_edge":edge}

func _head_for(direction: String, tier: int, band: String = "center") -> Dictionary:
	var head: Dictionary = original_heads[direction].duplicate(true)
	for field: String in ["command_source","command_destination","head_region"]:
		head[field] = Motion._rect(head[field])
	if direction == "up":
		for row: Dictionary in north_audit.rows:
			if row.tier == Names[tier] and int(row.key) == 2:
				head.source = row.source
				head.source_sha256 = published.source_hashes[row.source]
				head.metal_rgba32 = row.metal_rgba32
				break
	else:
		var row: Dictionary = east_audit.rows[tier]
		head.source = row.source
		head.source_sha256 = row.sha256
		head.metal_rgba32 = row.metal_rgba32
		head.rotation = east_fixture.poses[band].rotation
	return head

func _head_data(head: Dictionary, frame: Dictionary) -> Dictionary:
	for command: Dictionary in frame.commands:
		if command.kind != "equipment" or command.path != head.source or command.source != _rect(head.command_source):
			continue
		if command.destination != _rect(head.command_destination) or command.rotation != head.rotation or command.factor != head.factor:
			return {}
		var output := head.duplicate(true)
		for field: String in ["command_source","command_destination","head_region"]:
			output[field] = _rect(head[field])
		return {"expected_depth":command.depth,"head":output}
	return {}

func _remember_texture(path: String) -> bool:
	if textures.has(path):
		return true
	var expected: String = texture_pins.get(path,"")
	return not expected.is_empty() and FileAccess.get_sha256(path) == expected and super._remember_texture(path)

func _bind_texture_pins() -> bool:
	var shelves := [published.source_hashes,north_fixture.source_hashes,north_fixture.tool_source_hashes,east_fixture.source_hashes]
	for shelf: Dictionary in shelves:
		for path: String in shelf:
			if texture_pins.has(path) and texture_pins[path] != shelf[path]:
				return false
			texture_pins[path] = shelf[path]
	for path: String in Pins:
		if path.begins_with(NorthAssets):
			texture_pins[path] = Pins[path]
	texture_pins[Ramp.BRIDGE_SOURCE] = Ramp.BRIDGE_SHA
	return true

func _north_rows() -> Dictionary:
	view = "up"
	var rows := {}
	var heads := {}
	for tier: int in Names.size():
		var branches := {}
		for branch: String in ["free","admitted"]:
			var frames: Array[Dictionary] = []
			for index: int in Starts.size():
				var admitted := branch == "admitted"
				var frame := _pack_model(_north_model(index,tier,admitted),index)
				if frame.is_empty():
					return {}
				for feet: Vector2 in Feet:
					if not _roundtrip(frame,index,tier,admitted,feet):
						return {}
				if admitted and index == 2:
					var head := _head_data(_head_for("up",tier),frame)
					if head.is_empty():
						return {}
					heads[Names[tier]] = head
				frames.append(frame)
			branches[branch] = frames
		rows[Names[tier]] = branches
	return {"profile":{"contact_ms":140,"tiers":rows},"heads":{"contact_ms":140,"tiers":heads}}

func _east_offsets(band: String, gear: Dictionary) -> Array:
	var row: Dictionary = east_fixture.poses[band]
	var local := Vector2(94.5,11.5) - Vector2(gear.rect.position) - Vector2(gear.grip_primary)
	var angle := float(row.rotation)
	var x: float = (float(row.tool_origin[0]) - 32.0 + float(local.x)*cos(angle) - float(local.y)*sin(angle)) * (47.0 / 56.0)
	var y: float = (float(row.tool_origin[1]) - 60.0 + float(local.x)*sin(angle) + float(local.y)*cos(angle)) * (47.0 / 56.0)
	return [x,y]

func _band_for(feet: Vector2, recipe: Dictionary) -> String:
	var row := fposmod(feet.y, float(recipe.tile_size))
	if row < float(recipe.band_high_before):
		return "high"
	return "low" if row > float(recipe.band_low_after) else "center"

func _east_shift(head: Vector2, age: float, key: int, recipe: Dictionary) -> Vector2:
	var tile := float(recipe.tile_size)
	var window := float(recipe.row_window)
	var amount := float(recipe.shift_pixels)
	var row := fposmod(head.y + tile * .5,tile) - tile * .5
	var x := amount if fposmod(head.x,tile) < float(recipe.column_before) else 0.0
	var y := 0.0
	if -window <= row and row < 0.0:
		y = -amount
	elif 0.0 <= row and row < window:
		y = amount
	var offset := Vector2(x,y)
	var stages: Array = recipe.ramp_seconds
	if key == 2:
		return offset
	var factor := smoothstep(float(stages[0]),float(stages[1]),age) if age < float(stages[1]) else 1.0 if age < float(stages[2]) else 1.0 - smoothstep(float(stages[2]),float(stages[3]),age)
	return (offset * factor).round()

func _east_rebuild(frame: Dictionary, feet: Vector2, key: int, shift: Vector2, recipe: Dictionary) -> Dictionary:
	var out: Array[Dictionary] = []
	var edge := Vector2.INF
	for raw: Dictionary in frame.commands:
		var destination := Motion._rect(raw.destination)
		var command := {"kind":raw.kind,"path":raw.path,"source":Motion._rect(raw.source),"depth":raw.depth}
		if raw.kind == "body":
			destination.position = (feet + destination.position).round()
			if raw.depth == recipe.palm_depth:
				destination.position += shift
				if key == 0 and shift.y < 0.0:
					command.path = recipe.negative_key_zero_bridge
					command.source = Rect2(0,0,64,64)
		else:
			command.origin = (feet + _point(raw.origin)).round() + shift
			command.rotation = raw.rotation
			command.factor = raw.factor
			edge = Vector2(command.origin) + _point(frame.working_edge)
		command.destination = destination
		out.append(command)
	return {"commands":out,"working_edge":edge}

func _check_east_case(model: Dictionary, frame: Dictionary, feet: Vector2, head: Vector2, age: float, key: int, recipe: Dictionary) -> bool:
	var expected := Renderer.prepare(model.sample,model.gear,feet,47.0)
	expected = Grip.prepare_east_k2(expected,head) if key == 2 else Ramp.prepare(expected,head,age,key)
	if not expected.get("valid",false):
		return false
	var shift := _east_shift(head,age,key,recipe)
	var observed := _east_rebuild(frame,feet,key,shift,recipe)
	if observed.commands != expected.commands or not Vector2(observed.working_edge).is_equal_approx(expected.working_edge):
		return false
	east_reproduced += 1
	east_shifts[str(shift)] = true
	return true

func _east_rows() -> Dictionary:
	view = "right"
	var recipe := {"tile_size":32,"band_high_before":13.0,"band_low_after":19.0,"column_before":3.0,"row_window":2.0,
		"shift_pixels":2.0,"palm_depth":20,"ramp_seconds":[.04,.14,.18,.28],"negative_key_zero_bridge":Ramp.BRIDGE_SOURCE}
	if not Ramp.bridge_ready() or not _remember_texture(recipe.negative_key_zero_bridge):
		return {}
	var rows := {}
	for tier: int in Names.size():
		var common := []
		var models := {}
		for key: int in [0,1,3,4]:
			var model := _east_model(key,tier,"center")
			models[key] = model
			var frame := _pack_model(model,key)
			if frame.is_empty():
				return {}
			common.append(frame)
		var contacts := {}
		var contact_models := {}
		for band: String in Bands:
			var model := _east_model(2,tier,band)
			var frame := _pack_model(model,2)
			if frame.is_empty():
				return {}
			var head := _head_data(_head_for("right",tier,band),frame)
			if head.is_empty():
				return {}
			contacts[band] = {"frame":frame,"head":head,"semantic_offset":_east_offsets(band,model.gear)}
			contact_models[band] = model
		for feet: Vector2 in Feet + [Vector2(100,12.999),Vector2(100,13),Vector2(100,19),Vector2(100,19.001),Vector2(-100,-13)]:
			var band := _band_for(feet,recipe)
			var phase := fposmod(feet.y,32.0) - 16.0
			var reference_band := "high" if phase < -3.0 else "low" if phase > 3.0 else "center"
			if band != reference_band:
				return {}
			var offset: Array = contacts[band].semantic_offset
			var head := Vector2(float(feet.x) + float(offset[0]),float(feet.y) + float(offset[1]))
			for ms: int in range(475):
				var age := ms / 1000.0
				var key := 0 if ms < 100 else 1 if ms < 140 else 2 if ms < 180 else 3 if ms < 400 else 4
				var index := key if key < 2 else key - 1
				var frame: Dictionary = contacts[band].frame if key == 2 else common[index]
				var model: Dictionary = contact_models[band] if key == 2 else models[key]
				if not _check_east_case(model,frame,feet,head,age,key,recipe):
					push_error("East exact mismatch: " + str([Names[tier],feet,head,age,key]))
					return {}
		for head: Vector2 in EastCases:
			for ms: int in [0,40,41,69,70,99,100,139,140,179,180,181,249,279,280,399,400,474]:
				var key := 0 if ms < 100 else 1 if ms < 140 else 2 if ms < 180 else 3 if ms < 400 else 4
				var index := key if key < 2 else key - 1
				var frame: Dictionary = contacts.center.frame if key == 2 else common[index]
				var model: Dictionary = contact_models.center if key == 2 else models[key]
				if not _check_east_case(model,frame,Vector2(.625,.75),head,ms / 1000.0,key,recipe):
					return {}
		rows[Names[tier]] = {"common_frames":common,"contact_by_band":contacts}
	return {"schema":"mining_east_pose_variants01","review_status":"pending","direction":"right","contact_ms":140,
		"duration_ms":475,"branch_applies_to":["free","admitted"],"recipe":recipe,"tiers":rows,"textures":textures}

func _export() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not args[0].begins_with("--evidence-root=res://test-results/") or ".." in args[0]:
		_refuse("Provide a fresh --evidence-root under test-results")
		return
	var output := args[0].trim_prefix("--evidence-root=")
	if DirAccess.dir_exists_absolute(output) or DirAccess.make_dir_recursive_absolute(output) != OK:
		_refuse("Fresh output required")
		return
	for path: String in Pins:
		if FileAccess.get_sha256(path) != str(Pins[path]).to_lower():
			_refuse("Pinned source changed: " + path)
			return
	published = _read(SourceRoot + "mining_lunavale_family02/full_approved01/profile_approved01.json")
	north_fixture = _read(SourceRoot + "mining_north_lean01/transition01/fixture01.json")
	east_fixture = _read(SourceRoot + "mining_east_lane_contact01/contact01/fixture01.json")
	north_audit = _read("res://docs/evidence/e1_mining_N_lean_20261111/north_tier_source_audit01.json")
	east_audit = _read("res://docs/evidence/e1_mining_E_lane_20261111/seam_selector01/east_tiers01/east_tier_geometry01.json")
	original_heads = _read("res://docs/evidence/e1_mining_r2_8views_20261030/plan01/head_definitions01.json").directions
	if not _bind_texture_pins():
		_refuse("Contradictory texture pins")
		return
	var north := _north_rows()
	if north.is_empty():
		_refuse("North pose roundtrip/head failed")
		return
	var profile := _read(Previous + "profile_southern01.json")
	profile.family_id = "lunavale_mining_joint_four_static01"
	profile.directions.up = north.profile
	profile.textures.merge(textures)
	var profile_path := output + "/profile_four_static01.json"
	if not _write(profile_path,profile):
		_refuse("Cannot save four static directions")
		return
	var heads := _read(Previous + "contact_heads01.json")
	heads.directions.up = north.heads
	heads.profile_sha256 = FileAccess.get_sha256(profile_path)
	textures = {}
	var east := _east_rows()
	if east.is_empty() or not _write(output + "/east_variants01.json",east):
		_refuse("East variant roundtrip/head failed")
		return
	if not _write(output + "/contact_heads01.json",heads):
		_refuse("Cannot save four static directions' contact heads")
		return
	var receipt := {"passed":true,"published":false,"static_profile_sha256":FileAccess.get_sha256(profile_path),
		"east_variants_sha256":FileAccess.get_sha256(output + "/east_variants01.json"),"north_frames":40,"north_roundtrips":reproduced,
		"north_commands":compared_commands,"east_roundtrips":east_reproduced,"east_shift_vectors":east_shifts.keys(),
		"north_feet":Feet.map(_vector),"pinned_sources":Pins}
	if not _write(output + "/report01.json",receipt):
		_refuse("Cannot save receipt")
		return
	quit(0)
