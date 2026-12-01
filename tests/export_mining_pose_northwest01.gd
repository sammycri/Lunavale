extends "res://tests/export_mining_pose_north_east01.gd"
## NW pose and full signed integer-body projections. Offline only.
const Prototype = preload("res://tests/export_mining_nw_reference01.gd")
const Work = preload("res://scripts/work_intent.gd")
const NWAssets := SourceRoot + "mining_frame_family_candidate01/northwest/"
const NWAudit := "res://docs/evidence/e1_mining_published_four_20261111/northwest_shared01/branch02/tiers01/nw_tier_geometry01.json"
const NWPin := "8e0e3dd7405c06a1f215143818e8a8b161870e92c7d98263cbe1c6f226894228"
const PrototypePin := "5612b1e216170438339c35f7c015133434167087ee2c64d18c1ca812b5a1366a"
const VariantCell := Vector2i(64,60)
const VariantTop := Vector2i(-5,-5)
const VariantColumns := 6
const Stances := [Vector2.ZERO,Vector2(.25,.375),Vector2(.625,.75),Vector2(96,128),Vector2(-.25,-.375),Vector2(-98.625,-128.75),
	Vector2(803.25,210.375),Vector2(930.625,348.75),Vector2(-.5,.5)]
const Recipe := {"tile_size":32,"admitted_row":[19.5,28.6],"admitted_shift":[-4.5,-5],"admitted_angle":16,
	"footprint_y_scale":{"1":.72,"2":1.0},"admitted_clock":[.100,.140,.180,.246],
	"free_shift":[5,0],"free_angle":10,"free_finish_angle":42,"free_finish_clock":[.400,.450],
	"body_taper_rows":[41,47],"grip_tolerance":2.0,"grip_search_step_degrees":1.0}
var original: RefCounted
var body_image: Image
var body_variants: Dictionary = {}
var actual_plans: Dictionary = {}
var raster_variants := 0
var raster_pixels := 0
var gear_comparisons := 0
var clamp_cases := 0

func _vec_key(v: Vector2) -> String:
	return "%d,%d" % [int(v.x),int(v.y)]

func _nw_ref_plan(row: float, size: int) -> Dictionary:
	if size == 0:
		return {"branch":"free","shift":Prototype.NW_FREE_SHIFT,"angle":Prototype.NW_FREE_ROTATION}
	var amount := clampf(inverse_lerp(Prototype.NW_LEAN_ROW_START,Prototype.NW_LEAN_ROW_END,row),0.0,1.0)
	if size == 1:
		amount *= .72
	return {"branch":"admitted","shift":(Prototype.NW_LEAN_SHIFT*amount).round(),"angle":roundf(Prototype.NW_LEAN_ROTATION*amount)}

func _nw_plan(row: float, size: int) -> Dictionary:
	if size == 0:
		return {"branch":"free","shift":_point(Recipe.free_shift),"angle":float(Recipe.free_angle)}
	var interval: Array = Recipe.admitted_row
	var amount := clampf(inverse_lerp(float(interval[0]),float(interval[1]),row),0.0,1.0) * float(Recipe.footprint_y_scale[str(size)])
	return {"branch":"admitted","shift":(_point(Recipe.admitted_shift)*amount).round(),"angle":roundf(float(Recipe.admitted_angle)*amount)}

func _nw_time(age: float, plan: Dictionary) -> Dictionary:
	var clock: Array = Recipe.admitted_clock
	var finish: Array = Recipe.free_finish_clock
	var shift := Vector2(plan.shift)
	if plan.branch == "free":
		if age < float(finish[0]) - .000000001:
			var blend := smoothstep(float(clock[0]),float(clock[1]),age)
			return {"shift":(shift*blend).round(),"angle":roundf(float(plan.angle)*blend)}
		var settle := 1.0 - smoothstep(float(finish[0]),float(finish[1]),age)
		return {"shift":(shift*settle).round(),"angle":float(Recipe.free_finish_angle)}
	var weight := 0.0
	if age > float(clock[0]) and age < float(clock[3]):
		weight = smoothstep(float(clock[0]),float(clock[1]),age) if age < float(clock[1]) else 1.0 - smoothstep(float(clock[2]),float(clock[3]),age)
	return {"shift":(shift*weight).round(),"angle":roundf(float(plan.angle)*weight)}

func _thresholds(delta: Vector2) -> Array:
	var thresholds := [0.0,1.0]
	for axis: float in [absf(delta.x),absf(delta.y)]:
		for integer: int in range(ceili(axis)):
			var fraction := (float(integer)+.5)/axis
			if fraction > 0 and fraction < 1:
				thresholds.append(fraction)
	thresholds.sort()
	var results := thresholds.duplicate()
	for index: int in range(1,thresholds.size()):
		results.append((float(thresholds[index])+float(thresholds[index-1]))*.5)
	return results

func _shifts() -> Array[Vector2]:
	var admitted := {}
	var amplitude := _point(Recipe.admitted_shift)
	for amount: float in _thresholds(amplitude):
		var outer := (amplitude*amount).round()
		for weight: float in _thresholds(outer):
			var shift := (outer*weight).round()
			if shift != Vector2.ZERO:
				admitted[shift] = true
	for x: int in range(1,6):
		admitted[Vector2(x,0)] = true
	var result: Array[Vector2] = []
	result.assign(admitted.keys())
	result.sort_custom(func(a:Vector2,b:Vector2): return a.x < b.x if a.x != b.x else a.y < b.y)
	return result

func _draw_rows(target: Image, rows: Array, top: Vector2i) -> bool:
	for row: Dictionary in rows:
		var source: Rect2 = row.source
		var dest: Rect2 = row.destination
		for y: int in int(dest.size.y):
			for x: int in int(dest.size.x):
				var to := top + Vector2i(dest.position) + Vector2i(x,y)
				if not Rect2i(Vector2i.ZERO,target.get_size()).has_point(to):
					return false
				var sx := floori(source.position.x + (float(x)+.5)*source.size.x/dest.size.x)
				var sy := floori(source.position.y + (float(y)+.5)*source.size.y/dest.size.y)
				target.set_pixelv(to,body_image.get_pixel(sx,sy))
				raster_pixels += 1
	return true

func _rebuild_rows_for_bake(command: Dictionary, shift: Vector2) -> Array:
	# The body at load is authored at 64×64, displayed at an integer 54×54.
	# Preserve each row source and independently compare the final raster below.
	var result := []
	var source: Rect2 = command.source
	var size: Vector2 = command.destination.size
	var taper: Array = Recipe.body_taper_rows
	var source_row := 0
	for out_y: int in range(int(shift.y),int(size.y)):
		while source_row+1 < int(size.y):
			var boundary := float(source_row+1)
			if boundary + shift.y*(1.0-smoothstep(float(taper[0]),float(taper[1]),boundary)) > float(out_y)+.5:
				break
			source_row += 1
		var center := float(source_row)+.5
		var source_y := floorf(center*source.size.y/size.y)
		var x := roundf(shift.x*(1.0-smoothstep(float(taper[0]),float(taper[1]),center)))
		result.append({"source":Rect2(source.position+Vector2(0,source_y),Vector2(source.size.x,1)),
			"destination":Rect2(Vector2(x,out_y),Vector2(size.x,1))})
	return result

func _make_body_atlases(output: String, shifts: Array[Vector2]) -> bool:
	for key: int in range(1,5):
		var model := _base_model("up_left",key,0)
		var prepared := Renderer.prepare(model.sample,model.gear,Vector2.ZERO,47.0)
		var base: Dictionary
		for command: Dictionary in prepared.commands:
			if command.kind == "body":
				base = command.duplicate()
		if base.is_empty() or body_image.load_png_from_buffer(FileAccess.get_file_as_bytes(base.path)) != OK:
			return false
		body_image.convert(Image.FORMAT_RGBA8)
		var dest: Rect2 = base.destination
		base.destination = Rect2(Vector2.ZERO,dest.size)
		var chosen: Array[Vector2] = []
		for shift: Vector2 in shifts:
			if key != 4 or shift.x > 0.0:
				chosen.append(shift)
		var sheet := Image.create(VariantColumns*VariantCell.x,ceili(float(chosen.size())/VariantColumns)*VariantCell.y,false,Image.FORMAT_RGBA8)
		var frames := {}
		var filename := "body_variants_K%d.png" % key
		var asset_path := NWAssets + filename
		for i: int in chosen.size():
			var shift := chosen[i]
			var proof := Image.create(VariantCell.x,VariantCell.y,false,Image.FORMAT_RGBA8)
			var actual := Image.create(VariantCell.x,VariantCell.y,false,Image.FORMAT_RGBA8)
			if not _draw_rows(proof,original._nw_planted_rows(base,shift),-VariantTop) or not _draw_rows(actual,_rebuild_rows_for_bake(base,shift),-VariantTop):
				return false
			if proof.get_data() != actual.get_data():
				return false
			var cell := Vector2i(i%VariantColumns,i/VariantColumns)*VariantCell
			sheet.blit_rect(actual,Rect2i(Vector2i.ZERO,VariantCell),cell)
			frames[_vec_key(shift)] = {"path":asset_path,"source":_rect(Rect2(Vector2(cell),Vector2(VariantCell))),
				"destination_post_snap":_vector(Vector2(VariantTop))}
			raster_variants += 1
		var output_path := output + "/" + filename
		if sheet.save_png(output_path) != OK:
			return false
		var pixel_hash := Family.canonical_texture_hash(ImageTexture.create_from_image(sheet))
		textures[asset_path] = {"sha256":FileAccess.get_sha256(output_path),"pixel_sha256":pixel_hash.sha256,"size":[sheet.get_width(),sheet.get_height()]}
		body_variants[str(key)] = frames
	return true

func _frame_grip(model: Dictionary, frame: Dictionary) -> Dictionary:
	var sample: Dictionary = model.sample
	var gear: Dictionary = model.gear
	var canvas := Vector2(sample.canvas)
	var size := (canvas * (47.0/56.0)).round()
	var grips: Dictionary = sample.sockets
	return {"primary_body_pixels":_vector(Vector2(grips.primary_hand)*size/canvas),
		"secondary_body_pixels":_vector(Vector2(grips.secondary_hand)*size/canvas),"secondary_active":grips.secondary_active,
		"secondary_equipment_native":_vector(Vector2(gear.grip_secondary)-Vector2(gear.grip_primary)),
		"edge_equipment_native":_vector(Vector2(gear.working_edge)-Vector2(gear.grip_primary)),"frame":frame}

func _sample_angle(data: Dictionary, body: Vector2, origin: Vector2, base: float, factor: float, wanted: float) -> float:
	if wanted == 0.0:
		return base
	var first := body + _point(data.primary_body_pixels)
	var second := body + _point(data.secondary_body_pixels)
	var delta := _point(data.secondary_equipment_native)
	for step: int in range(ceili(wanted)+1):
		var angle := base + deg_to_rad(move_toward(wanted,0.0,float(step)))
		var grip := origin + delta.rotated(angle)*factor
		if first.distance_to(origin) <= float(Recipe.grip_tolerance) and (not data.secondary_active or second.distance_to(grip) <= float(Recipe.grip_tolerance)):
			return angle
	return base

func _reconstruct(data: Dictionary, feet: Vector2, projection: Dictionary, key: int) -> Dictionary:
	var base_body := Vector2.INF
	var commands: Array[Dictionary] = []
	var edge := Vector2.INF
	var shift: Vector2 = projection.shift
	for row: Dictionary in data.frame.commands:
		if row.kind == "body":
			base_body = (feet + _point(row.destination)).round()
	for row: Dictionary in data.frame.commands:
		var rect := Motion._rect(row.destination)
		var output := {"kind":row.kind,"path":row.path,"source":Motion._rect(row.source),"depth":row.depth}
		if row.kind == "equipment":
			var base_origin := (feet + _point(row.origin)).round()
			var angle := _sample_angle(data,base_body,base_origin,row.rotation,row.factor,projection.angle)
			if angle != float(row.rotation) + deg_to_rad(float(projection.angle)):
				clamp_cases += 1
			output.merge({"origin":base_origin+shift,"rotation":angle,"factor":row.factor})
			edge = base_origin + _point(data.edge_equipment_native).rotated(angle)*float(row.factor) + shift
		else:
			rect.position = base_body
			if shift != Vector2.ZERO:
				var variant: Dictionary = body_variants.get(str(key),{}).get(_vec_key(shift),{})
				if variant.is_empty():
					return {}
				output.path = variant.path
				output.source = Motion._rect(variant.source)
				rect = Rect2(base_body+_point(variant.destination_post_snap),Vector2(VariantCell))
		output.destination = rect
		commands.append(output)
	return {"commands":commands,"working_edge":edge}

func _check_nw(model: Dictionary, data: Dictionary, feet: Vector2, age: float, key: int, plan: Dictionary) -> bool:
	var base := Renderer.prepare(model.sample,model.gear,feet,47.0)
	var reference: Dictionary = original._nw_prepare({"valid":base.valid,"prepared":base,"sample":model.sample,"equipment":model.gear},feet,age,plan)
	var projection := _nw_time(age,plan)
	var candidate := _reconstruct(data,feet,projection,key)
	if candidate.is_empty() or not reference.get("valid",false) or reference.nw_shift != projection.shift or not Vector2(reference.working_edge).is_equal_approx(candidate.working_edge):
		return false
	var expected: Array = reference.commands.filter(func(row: Dictionary): return row.kind == "equipment")
	var equipment: Array = candidate.commands.filter(func(row: Dictionary): return row.kind == "equipment")
	if equipment != expected:
		return false
	gear_comparisons += 1
	return true

func _selection_rule() -> Dictionary:
	var clip: Dictionary = published.directions.up_left.clip
	var tool: Dictionary = clip.frames[2].tool
	var raw: Dictionary = published.equipment.starter[tool.view_id]
	var local_x := 110.5 - float(raw.rect[0]) - float(raw.grip_primary[0])
	var local_y := 14.5 - float(raw.rect[1]) - float(raw.grip_primary[1])
	var theta := float(tool.rotation)
	var scale := 47.0 / float(clip.scale_height)
	var x := (float(tool.origin[0])-float(clip.pivot[0])+local_x*cos(theta)-local_y*sin(theta))*scale
	var y := (float(tool.origin[1])-float(clip.pivot[1])+local_x*sin(theta)+local_y*cos(theta))*scale
	return {"semantic_offset":[x,y],"atlas_anchor":[110.5,14.5],"quantize_cell":"floor_scalar_before_Vector2",
		"accepted_footprints":[[1,1],[2,2]],"head_is_visual_projection_input_only":true}

func _write_nw(output: String) -> bool:
	var audit := _read(NWAudit)
	var head_base: Dictionary = original_heads.up_left
	var rows := {}
	for tier: int in Names.size():
		var material := str(Names[tier])
		var signed: Dictionary = audit.rows[tier]
		if signed.material != material or not signed.same_geometry or not signed.same_K2_mask or not signed.same_alpha or FileAccess.get_sha256(signed.source) != signed.sha256:
			push_error("NW tier pin "+material)
			return false
		var frames := []
		var models := []
		for key: int in Starts.size():
			var model := _base_model("up_left",key,tier)
			var frame := _pack_model(model,key)
			if frame.is_empty() or model.gear.path != signed.source:
				push_error("NW frame failed "+str([tier,key,model.gear.path,signed.source]))
				return false
			frames.append(_frame_grip(model,frame))
			models.append(model)
		var head := head_base.duplicate(true)
		head.source = signed.source
		head.source_sha256 = signed.sha256
		head.metal_rgba32 = signed.metal_rgba32
		for field: String in ["command_source","command_destination","head_region"]:
			head[field] = Motion._rect(head[field])
		var match := _head_data(head,frames[2].frame)
		if match.is_empty():
			push_error("NW head failed "+str([tier,head,frames[2].frame]))
			return false
		rows[material] = {"frames":frames,"head_at_base_rotation":match}
		for size: int in [0,1,2]:
			# Every 1/8 px over the entire selected-row range; endpoint and
			# intermediate smoothstep ages, across positive/negative subpixel feet.
			for step: int in range(257 if size != 0 else 1):
				var row := float(step)*.125
				var plan := _nw_plan(row,size)
				if plan != _nw_ref_plan(row,size):
					push_error("NW plan failed "+str([row,size,plan,_nw_ref_plan(row,size)]))
					return false
				actual_plans[str(size)+"/"+_vec_key(plan.shift)+"/"+str(plan.angle)] = true
				for ms: int in [0,100,101,110,121,130,139,140,155,179,180,181,197,212,230,245,246,399,400,410,425,440,450,474]:
					var key := 0 if ms<100 else 1 if ms<140 else 2 if ms<180 else 3 if ms<400 else 4
					var feet: Vector2 = Stances[(ms+step)%Stances.size()]
					if not _check_nw(models[key],frames[key],feet,ms/1000.0,key,plan):
						push_error("NW parity failed: " + str([material,size,row,ms,feet,plan]))
						return false
	return _write(output + "/northwest_variants01.json",{"schema":"mining_northwest_pose_variants01","review_status":"pending",
		"direction":"up_left","duration_ms":475,"contact_ms":140,"recipe":Recipe,"tiers":rows,"textures":textures,
		"selection":_selection_rule(),"body_variants_by_key":body_variants,
		"freeze":["sequence","cell","branch","footprint","target_id","shift","angle"]})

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
	if FileAccess.get_sha256("res://tests/review_main_mining_joint_all_nw_recovery01.gd") != PrototypePin or FileAccess.get_sha256(profile_path) != Published or FileAccess.get_sha256(NWAudit) != NWPin or FileAccess.get_sha256(head_path) != Pins[head_path]:
		_refuse("Signed NW inputs changed")
		return
	view = "up_left"
	published = _read(profile_path)
	texture_pins = published.source_hashes.duplicate()
	original_heads = _read(head_path).directions
	body_image = Image.new()
	original = Prototype.new()
	var shifts := _shifts()
	var passed := _make_body_atlases(output,shifts) and _write_nw(output)
	original = null
	if not passed:
		_refuse("NW composition, texture or recipe failed")
		return
	var receipt := {"passed":true,"published":false,"northwest_sha256":FileAccess.get_sha256(output+"/northwest_variants01.json"),
		"shift_variants":shifts.map(_vector),"distinct_frozen_plans":actual_plans.size(),"raster_variants":raster_variants,
		"raster_pixels_compared":raster_pixels/2,"gear_comparisons":gear_comparisons,"grip_rotation_clamp_cases":clamp_cases,
		"stances":Stances.map(_vector),"prototype_sha256":PrototypePin,"tier_audit_sha256":NWPin}
	if not _write(output+"/report01.json",receipt):
		_refuse("Cannot save NW receipt")
		return
	quit(0)
