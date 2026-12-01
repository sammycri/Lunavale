extends "res://tests/export_mining_pose_north_east01.gd"
## Northeast body and tool recipe with a separately checked live depth branch.
const Reference = preload("res://tests/export_mining_ne_reference02.gd")
const AssetRoot := SourceRoot + "mining_frame_family_candidate01/northeast/"
const NEAudit := "res://docs/evidence/e1_mining_published_four_20261111/northeast_shared01/fix01/tiers01/ne_tier_geometry01.json"
const AuditPin := "e2c695204eda21959b4985584dfca7edc5ebb522425f45f169c0cedfbba83265"
const Cell := Vector2i(64,60)
const Top := Vector2i(-4,-4)
const Recipe := {"contact_ms":140,"duration_ms":475,"reach_clock":[.100,.140,.180,.246],
	"free_shift":[0,2],"admitted_2x2_shift":[4,-3],"crossed_x_fraction":[.08,.14],"tile_size":32,"taper_rows":[42,50],
	"head_depth_base":-10,"head_depth_foreground":10,"foreground_native_key":2,"foreground_requires_footprint":[2,2]}
const ContextNames := ["free","small","alive_front","depleted","moved","wrong_id","missing","same_plane","behind","invalid_geometry"]
var reference: RefCounted
var body_sheet: Image
var variants: Dictionary = {}
var projected := 0
var depth_counts: Dictionary = {}
var context_counts: Dictionary = {}
var raster_regions := 0
var raster_pixels := 0
var prep_checks := 0
var windup_source: Dictionary = {}

func _key(shift: Vector2) -> String:
	return "%d,%d" % [int(shift.x),int(shift.y)]

func _record_png(output: String, name: String, image: Image) -> String:
	var destination := output + "/" + name
	if image.save_png(destination) != OK:
		return ""
	var pixel := Family.canonical_texture_hash(ImageTexture.create_from_image(image))
	if not pixel.valid:
		return ""
	var path := AssetRoot + name
	textures[path] = {"sha256":FileAccess.get_sha256(destination),"pixel_sha256":pixel.sha256,"size":[image.get_width(),image.get_height()]}
	return path

func _bind_windup(output: String) -> bool:
	var clip: Dictionary = published.directions.up_right.clip
	var source: String = clip.frames[0].layers[0].path
	body_sheet = Image.new()
	if FileAccess.get_sha256(source) != published.source_hashes[source] or body_sheet.load_png_from_buffer(FileAccess.get_file_as_bytes(source)) != OK:
		return false
	body_sheet.convert(Image.FORMAT_RGBA8)
	for material: String in Names:
		reference.ne_windup_gears.append(Motion.decode_equipment(published.equipment[material].ne_contact))
	for key: int in [0,1]:
		var body: Image = reference._ne_joint_body_for_key(body_sheet,clip.frames,key)
		var frame: Dictionary = clip.frames[key]
		var rect: Array = frame.layers[0].rect
		for y: int in range(43,64):
			for x: int in range(64):
				if body.get_pixel(x,y) != body_sheet.get_pixel(int(rect[0])+x,int(rect[1])+y):
					return false
		if body.get_pixelv(Vector2i(Vector2(Reference.NE_PALMS[key]).round())) != Reference.SKIN or body.get_pixelv(Vector2i(Vector2(Reference.NE_OTHER_PALMS[key]).round())) != Reference.SKIN:
			return false
		var path := _record_png(output,"free_windup_K%d.png" % key,body)
		if path.is_empty():
			return false
		reference.ne_windup_frames.append({"body":path,"old_origin":_point(frame.tool.origin)})
		windup_source[str(key)] = path
	return true

func _windup_frame(index: int, tier: int) -> Dictionary:
	var pose: Dictionary = reference.ne_windup_pose(index,Vector2.ZERO,tier)
	if not pose.get("valid",false):
		return {}
	var pivot: Vector2 = Reference.NE_ART_PIVOT
	var body_offset := -pivot * Reference.NE_DENSITY
	var tool_offset := (Vector2(reference.ne_windup_frames[index].old_origin)-pivot)*Reference.NE_DENSITY
	var shift: Vector2 = Reference.NE_SHIFTS[index]
	var commands: Array[Dictionary] = []
	var edge: Variant = null
	for raw: Dictionary in pose.commands:
		var row := {"kind":raw.kind,"path":raw.path,"source":_rect(raw.source),"depth":raw.depth}
		var rect: Rect2 = raw.destination
		if raw.kind == "body":
			row.destination = _rect(Rect2(body_offset,rect.size))
		else:
			if not _remember_texture(raw.path):
				return {}
			row.destination = _rect(rect)
			row.origin = _vector(tool_offset)
			row.origin_post_snap = _vector(shift)
			row.rotation = raw.rotation
			row.factor = raw.factor
			edge = _vector(Vector2(pose.working_edge)-Vector2(raw.origin))
		commands.append(row)
	return {"start_ms":Starts[index],"commands":commands,"working_edge":edge}

func _raster_into(output: Image, rows: Array) -> bool:
	for command: Dictionary in rows:
		var native: Rect2 = command.source
		var dest: Rect2 = command.destination
		for y: int in int(dest.size.y):
			for x: int in int(dest.size.x):
				var target := Vector2i(dest.position)+Vector2i(x,y)-Top
				if not Rect2i(Vector2i.ZERO,Cell).has_point(target):
					return false
				var sx := floori(native.position.x+(float(x)+.5)*native.size.x/dest.size.x)
				var sy := floori(native.position.y+(float(y)+.5)*native.size.y/dest.size.y)
				output.set_pixelv(target,body_sheet.get_pixel(sx,sy))
				raster_pixels += 1
	return true

func _rows_for_bake(base: Dictionary, shift: Vector2) -> Array:
	var old: Rect2 = base.source
	var size: Vector2 = base.destination.size
	var rows := []
	var index := 0
	for y: int in range(int(shift.y),int(size.y)):
		while index+1 < int(size.y):
			var b := float(index+1)
			if b + shift.y * (1.0-smoothstep(42,50,b)) > float(y)+.5:
				break
			index += 1
		var center := float(index)+.5
		var x := roundf(shift.x*(1.0-smoothstep(42,50,center)))
		rows.append({"source":Rect2(old.position+Vector2(0,floorf(center*old.size.y/size.y)),Vector2(old.size.x,1)),
			"destination":Rect2(Vector2(x,y),Vector2(size.x,1))})
	return rows

func _make_atlases(output: String) -> bool:
	for index: int in [1,2,3]:
		var model := _base_model("up_right",index,0)
		var pose := Renderer.prepare(model.sample,model.gear,Vector2.ZERO,47.0)
		var base: Dictionary
		for row: Dictionary in pose.commands:
			if row.kind == "body":
				base = row.duplicate()
		if base.is_empty():
			return false
		base.destination = Rect2(Vector2.ZERO,Vector2(base.destination.size))
		var shifts: Array[Vector2] = []
		for y: int in range(-3,1):
			for x: int in range(2-y):
				if (x != 0 or y != 0) and (index != 2 or y == -3):
					shifts.append(Vector2(x,y))
		if index == 3:
			shifts.append(Vector2(0,1))
		if index in [2,3]:
			shifts.append(Vector2(0,2))
		var sheet := Image.create(Cell.x*6,Cell.y*ceili(float(shifts.size())/6),false,Image.FORMAT_RGBA8)
		var frames := {}
		for i: int in shifts.size():
			var expected := Image.create(Cell.x,Cell.y,false,Image.FORMAT_RGBA8)
			var actual := Image.create(Cell.x,Cell.y,false,Image.FORMAT_RGBA8)
			var shift := shifts[i]
			if not _raster_into(expected,reference._ne_stretched_body(base,shift)) or not _raster_into(actual,_rows_for_bake(base,shift)) or expected.get_data()!=actual.get_data():
				return false
			var pixel := Vector2i(i%6,i/6)*Cell
			sheet.blit_rect(actual,Rect2i(Vector2i.ZERO,Cell),pixel)
			frames[_key(shift)] = {"source":_rect(Rect2(Vector2(pixel),Vector2(Cell))),"destination_post_snap":_vector(Vector2(Top))}
			raster_regions += 1
		var path := _record_png(output,"body_variants_K%d.png" % index,sheet)
		if path.is_empty():
			return false
		variants[str(index)] = {"path":path,"shifts":frames}
	return true

func _selection() -> Dictionary:
	var clip: Dictionary = published.directions.up_right.clip
	var tool: Dictionary = clip.frames[2].tool
	var raw: Dictionary = published.equipment.starter[tool.view_id]
	var local_x := 107.5 - float(raw.rect[0]) - float(raw.grip_primary[0])
	var local_y := 18.5 - float(raw.rect[1]) - float(raw.grip_primary[1])
	var theta := float(tool.rotation)
	var scale := 47.0 / float(clip.scale_height)
	var x := (float(tool.origin[0])-float(clip.pivot[0])+local_x*cos(theta)-local_y*sin(theta))*scale
	var y := (float(tool.origin[1])-float(clip.pivot[1])+local_x*sin(theta)+local_y*cos(theta))*scale
	return {"semantic_offset":[x,y],"atlas_anchor":[107.5,18.5],"quantize_cell":"floor_scalar_before_Vector2"}

func _new_shift(feet: Vector2, contact: Dictionary, age: float) -> Vector2:
	var clock: Array = Recipe.reach_clock
	if age <= float(clock[0]) or age >= float(clock[3]):
		return Vector2.ZERO
	var factor := smoothstep(float(clock[0]),float(clock[1]),age) if age < float(clock[1]) else 1.0 - smoothstep(float(clock[2]),float(clock[3]),age)
	if not contact.get("allowed",false):
		return (_point(Recipe.free_shift)*factor).round()
	if contact.footprint.size != Vector2i(2,2):
		return Vector2.ZERO
	var width := float(contact.footprint.size.x*Recipe.tile_size)
	var fraction := (feet.x-float(contact.resource_position.x))/width
	var shift := _point(Recipe.admitted_2x2_shift)
	shift.x *= 1.0-smoothstep(float(Recipe.crossed_x_fraction[0]),float(Recipe.crossed_x_fraction[1]),fraction)
	return (shift*factor).round()

func _new_depth(feet: Vector2, key: int, contact: Dictionary, resources: Array, removed: Dictionary) -> bool:
	if key != int(Recipe.foreground_native_key) or not contact.get("allowed",false) or contact.footprint.size != Vector2i(2,2):
		return false
	for resource: Dictionary in resources:
		if resource.id == contact.resource_id and resource.pos == contact.resource_position and not removed.has(resource.id):
			return resource.geometry.valid and float(resource.geometry.sort_position.y)>feet.y
	return false

func _prepared(frame: Dictionary, feet: Vector2, key: int, shift: Vector2, raised: bool, head: Dictionary) -> Dictionary:
	var output: Array[Dictionary] = []
	var edge := Vector2.INF
	for raw: Dictionary in frame.commands:
		var rect := Motion._rect(raw.destination)
		var row := {"kind":raw.kind,"source":Motion._rect(raw.source),"depth":raw.depth,"path":raw.path}
		if raw.kind == "body":
			rect.position = (feet+rect.position).round()
			if shift != Vector2.ZERO:
				var atlas: Dictionary = variants.get(str(key),{})
				var variant: Dictionary = atlas.get("shifts",{}).get(_key(shift),{})
				if variant.is_empty():
					return {}
				row.path = atlas.path
				row.source = Motion._rect(variant.source)
				rect = Rect2(rect.position+_point(variant.destination_post_snap),Vector2(Cell))
		else:
			var origin := (feet+_point(raw.origin)).round()+_point(raw.get("origin_post_snap",[0,0]))+shift
			row.merge({"origin":origin,"rotation":raw.rotation,"factor":raw.factor})
			if raised and row.path == head.source and row.source == head.command_source:
				row.depth = int(Recipe.head_depth_foreground)
			if edge == Vector2.INF:
				edge = origin+_point(frame.working_edge)
		row.destination = rect
		output.append(row)
	output.sort_custom(func(a:Dictionary,b:Dictionary): return int(a.depth)<int(b.depth))
	return {"commands":output,"working_edge":edge}

func _context(name: String, feet: Vector2, fraction: float) -> void:
	var position := Vector2(feet.x-fraction*64,feet.y+24)
	var size := Vector2i.ONE if name == "small" else Vector2i(2,2)
	var y := feet.y+4 if name not in ["same_plane","behind"] else feet.y if name == "same_plane" else feet.y-4
	var resource := {"id":"other" if name == "wrong_id" else "ore","pos":position+Vector2(1,0) if name == "moved" else position,
		"geometry":{"valid":name != "invalid_geometry","sort_position":Vector2(position.x,y)}}
	reference.hero = feet
	reference.active_mining_contact = {"allowed":name != "free","resource_id":"ore","resource_position":position,"footprint":Rect2i(Vector2i.ZERO,size)}
	reference.world.resources = [] if name == "missing" else [resource]
	reference.Game.removed = {"ore":true} if name == "depleted" else {}

func _prove(model: Dictionary, frame: Dictionary, free_frame: Dictionary, tier: int, key: int, feet: Vector2, age: float, name: String, fraction: float) -> bool:
	_context(name,feet,fraction)
	reference.is_contact_key = key == 2
	var is_windup := name == "free" and key in [0,1]
	var original: Dictionary = reference.ne_windup_pose(key,feet,tier) if is_windup else Renderer.prepare(model.sample,model.gear,feet,47.0)
	if not original.get("valid",false):
		push_error("NE reference refused " + str([key,tier,feet,original.get("reason_code")]))
		return false
	var moved: Vector2 = Vector2.ZERO if is_windup else reference._ne_eased_shift(age)
	var shift := Vector2.ZERO if is_windup else _new_shift(feet,reference.active_mining_contact,age)
	if moved != shift:
		return false
	var raised: bool = not reference._ne_target_after().is_empty()
	if raised != _new_depth(feet,key,reference.active_mining_contact,reference.world.resources,reference.Game.removed):
		return false
	original = reference._ne_apply_lean(original,moved)
	if raised:
		original = reference._ne_raise_head(original)
	var actual := _prepared(free_frame if is_windup else frame,feet,key,shift,raised,reference.head)
	if actual.is_empty() or not Vector2(actual.working_edge).is_equal_approx(original.working_edge):
		return false
	var expected: Array = original.commands.filter(func(row:Dictionary):return row.kind=="equipment" or shift==Vector2.ZERO)
	var observed: Array = actual.commands.filter(func(row:Dictionary):return row.kind=="equipment" or shift==Vector2.ZERO)
	if expected != observed:
		return false
	if is_windup:
		prep_checks += 1
	projected += 1
	context_counts[name] = int(context_counts.get(name,0))+1
	if key == 2:
		var depth := 10 if raised else -10
		var kind := name+":"+str(depth)
		depth_counts[kind] = int(depth_counts.get(kind,0))+1
	return true

func _write_tiers(output: String) -> bool:
	var audit := _read(NEAudit)
	var rows := {}
	for tier: int in Names.size():
		var material: String = Names[tier]
		var signed: Dictionary = audit.rows[tier]
		if signed.material != material or not signed.same_K2_mask or not signed.same_alpha or not signed.same_grips_and_segments or FileAccess.get_sha256(signed.source) != signed.sha256:
			return false
		var head: Dictionary = original_heads.up_right.duplicate(true)
		head.source = signed.source
		head.source_sha256 = signed.sha256
		head.metal_rgba32 = signed.metal_rgba32
		for field: String in ["command_source","command_destination","head_region"]:
			head[field] = Motion._rect(head[field])
		reference.head = head
		var regular := []
		var windup := []
		var contact_head := {}
		for key: int in Starts.size():
			var model := _base_model("up_right",key,tier)
			var frame := _pack_model(model,key)
			if frame.is_empty() or model.gear.path != signed.source:
				return false
			regular.append(frame)
			var free_frame := {}
			if key in [0,1]:
				free_frame = _windup_frame(key,tier)
				if free_frame.is_empty():
					return false
				windup.append(free_frame)
			if key == 2:
				contact_head = _head_data(head,frame)
				if contact_head.is_empty():
					return false
			var ages: Array = [[0,51,99],[100,101,121,139],[140,155,179],[180,181,200,220,245,246,399],[400,440,474]][key]
			for ms: int in ages:
				for name: String in ContextNames:
					for i: int in Feet.size():
						var fractions := [-.15,.079,.08,.081,.10,.12,.139,.14,.21]
						var feet: Vector2 = Feet[i]
						if not _prove(model,frame,free_frame,tier,key,feet,ms/1000.0,name,fractions[i]):
							push_error("NE parity failed " + str([material,key,ms,name,feet,fractions[i]]))
							return false
		rows[material] = {"common_frames":regular,"free_windup":windup,"head_at_base_depth":contact_head}
	return _write(output+"/northeast_variants01.json",{"schema":"mining_northeast_pose_variants01","review_status":"pending",
		"direction":"up_right","recipe":Recipe,"tiers":rows,"textures":textures,"body_variants_by_key":variants,"selection":_selection(),
		"freeze":["sequence","cell","branch","footprint","target_id","resource_position"],
		"live_depth":["target_id_matches","position_matches","not_removed","geometry_valid","sort_y_strictly_greater_than_feet_y"]})

func _export() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not args[0].begins_with("--evidence-root=res://test-results/") or ".." in args[0]:
		_refuse("Provide a fresh --evidence-root under test-results")
		return
	var output := args[0].trim_prefix("--evidence-root=")
	if DirAccess.dir_exists_absolute(output) or DirAccess.make_dir_recursive_absolute(output) != OK:
		_refuse("Fresh output required")
		return
	var profile_path := SourceRoot + "mining_lunavale_family02/full_approved01/profile_approved01.json"
	var head_path := "res://docs/evidence/e1_mining_r2_8views_20261030/plan01/head_definitions01.json"
	if FileAccess.get_sha256(profile_path) != Published or FileAccess.get_sha256(NEAudit) != AuditPin or FileAccess.get_sha256(head_path) != Pins[head_path]:
		_refuse("Signed NE inputs changed")
		return
	view = "up_right"
	published = _read(profile_path)
	texture_pins = published.source_hashes.duplicate()
	original_heads = _read(head_path).directions
	reference = Reference.new()
	if not _bind_windup(output) or not _make_atlases(output) or not _write_tiers(output):
		_refuse("NE source, raster or recipe failed")
		return
	var receipt := {"passed":true,"published":false,"north_east_sha256":FileAccess.get_sha256(output+"/northeast_variants01.json"),
		"raster_regions":raster_regions,"raster_pixels_compared":raster_pixels/2,"tool_pose_comparisons":projected,"windup_checks":prep_checks,
		"context_counts":context_counts,"K2_depth_counts":depth_counts,"stances":Feet.map(_vector),"windup_assets":windup_source}
	if not _write(output+"/report01.json",receipt):
		_refuse("Cannot save NE receipt")
		return
	quit(0)
