extends RefCounted
## Northwest extended reach at the lower-left edge of the signed 2x2 copper.
const Grid = preload("res://scripts/world_grid.gd")
const Northwest = preload("res://scripts/mining_frame_northwest.gd")
const Small = preload("res://scripts/mining_frame_recipes/northwest.gd")
const FamilySource = preload("res://scripts/review/mining_family.gd")
const PREFIX := "res://assets/art/action_v6/mining_frame_family_candidate01/northwest_large_extreme01/"
const ATLAS := {
	140:{"path":PREFIX+"extreme_140.png","size":Vector2i(546,70),"columns":7,
		"sha":"05f716a5bec385b05f57e7d0cd1af318eafe837313e8e2eda9850740786a7241",
		"pixels":"00f90b38109ccef4cbc3050991461e3154aa0a77b3d6cc45a7b2a2dae6c846e3",
		"slots":{"0,-9":0,"1,-10":1,"1,-8":2,"2,-8":3,"4,-5":4,"5,-4":5,"6,-5":6}},
	180:{"path":PREFIX+"extreme_180.png","size":Vector2i(780,280),"columns":10,
		"sha":"44f14e3f6b9ff2ab3c15ce62a8730155ab504ad2d7955276f737d37ad857a588",
		"pixels":"ecf2db74d8f22301551aa4a3893741e17f6f72705e73f845a6254bc6528b47be",
		"slots":{"0,-10":0,"0,-9":1,"0,-8":2,"0,-7":3,"0,-6":4,"0,-5":5,"0,-4":6,"0,-3":7,
		"0,-2":8,"1,-10":9,"1,-8":10,"1,-7":11,"1,-6":12,"1,-5":13,"1,-4":14,"1,-3":15,
		"1,-2":16,"1,-1":17,"2,-8":18,"2,-7":19,"2,-6":20,"2,-5":21,"2,-3":22,"2,-2":23,
		"2,-1":24,"3,-5":25,"3,-4":26,"3,-3":27,"3,-2":28,"3,-1":29,"4,-5":30,"4,-4":31,
		"4,-3":32,"5,-5":33,"5,-4":34,"6,-5":35}},
}
const REACH := {
	Vector2(-5,-5):Vector3i(6,-5,4), Vector2(-4,-5):Vector3i(6,-3,0),
	Vector2(-4,-4):Vector3i(4,-5,-4), Vector2(-3,-3):Vector3i(4,-5,-4),
	Vector2(-2,-3):Vector3i(4,-5,-4), Vector2(-2,-2):Vector3i(6,-3,0),
	Vector2(-1,-1):Vector3i(6,-3,0), Vector2.ZERO:Vector3i(6,-5,4),
}
const SURFACE := "res://assets/art/tile_resources_v1/large_family01/copper_2x2/take02/source.png"
const SURFACE_SHA := "23d03a8ba3aa15884fa96380487502bec368d1243af687cadfee5c56d7a8b93f"

static func supports(geometry: Dictionary, cell: Vector2i, feet: Vector2) -> bool:
	if not geometry.get("valid",false) or geometry.get("tile_size")!=Vector2i(2,2) \
		or geometry.get("variant_id")!="copper_2x2_large01_take02" or geometry.get("source")!=SURFACE \
		or geometry.get("source_sha256")!=SURFACE_SHA:
		return false
	var footprint: Rect2i = geometry.footprint
	var local := feet-Grid.rect(footprint.position).position
	return cell==footprint.position+Vector2i.DOWN and geometry.sort_position.y<feet.y \
		and Rect2(12,74,17,17).has_point(local) and absf(local.y-local.x-62.0)<=2.0

static func load_textures(resolver: Callable, atlas_registry: Dictionary = ATLAS) -> Dictionary:
	var result := {}
	for key: int in atlas_registry:
		var item: Dictionary = atlas_registry[key]
		var texture: Variant = resolver.call(item.path)
		var checked := FamilySource.canonical_texture_hash(texture)
		if FileAccess.get_sha256(item.path)!=item.sha or not checked.valid or checked.sha256!=item.pixels \
			or texture.get_size()!=Vector2(item.size):
			return {}
		result[item.path] = texture
	return result

static func choose(pose: Dictionary, geometry: Dictionary, cell: Vector2i, grip: Dictionary, plan: Dictionary,
	variants: Dictionary, observer: RefCounted, resolver: Callable, atlas_ready: bool) -> Dictionary:
	var feet: Vector2 = pose.feet
	if not supports(geometry,cell,feet):
		return {}
	var correction: Vector3i = REACH.get(Vector2(plan.shift),Vector3i.ZERO)
	return choose_correction(pose,geometry,cell,grip,plan,variants,observer,resolver,atlas_ready,correction)


static func choose_correction(pose: Dictionary, geometry: Dictionary, cell: Vector2i, grip: Dictionary, plan: Dictionary,
	variants: Dictionary, observer: RefCounted, resolver: Callable, atlas_ready: bool, correction: Vector3i,
	atlas_registry: Dictionary = ATLAS) -> Dictionary:
	if not atlas_ready or correction==Vector3i.ZERO:
		return {}
	var feet: Vector2 = pose.feet
	var head: Dictionary = pose.get("contact_head",{})
	var original := pose.duplicate(true)
	original["contact_bounds"] = Grid.rect(cell)
	var before: Dictionary = observer.evaluate(original,head,geometry,feet.y,resolver)
	if before.get("reason_code")!="PresentationRefused:no_closed_pixel_contact":
		return {}
	var choice := {"correction":correction,"sleeve":true}
	if _trial(pose,geometry,cell,grip,plan,variants,observer,resolver,choice,atlas_registry):
		return choice
	return {}


static func _trial(pose: Dictionary, geometry: Dictionary, cell: Vector2i, grip: Dictionary, plan: Dictionary,
	variants: Dictionary, observer: RefCounted, resolver: Callable, choice: Dictionary, atlas_registry: Dictionary) -> bool:
	if not grips_fit(pose,grip,plan,.14,choice):
		return false
	var trial := pose.duplicate(true)
	if not apply(trial,grip,plan,.14,choice,Grid.rect(cell),variants,atlas_registry):
		return false
	var witness: Dictionary = observer.evaluate(trial,trial.contact_head,geometry,Vector2(pose.feet).y,resolver)
	return witness.get("kind","")=="edge" and int(witness.get("visible_head_pixels",0))>=20

static func grips_fit(pose: Dictionary, grip: Dictionary, plan: Dictionary, age: float, choice: Dictionary) -> bool:
	var offset := Small.correction_at(age,pose.start_ms,choice.correction)
	if choice.sleeve:
		offset.x=0
		offset.y=0
	return Small.grips_fit(pose,grip,plan,age,offset)

static func apply(pose: Dictionary, grip: Dictionary, plan: Dictionary, age: float, choice: Dictionary,
	bounds: Rect2, variants: Dictionary, atlas_registry: Dictionary = ATLAS) -> bool:
	var offset := Small.correction_at(age,pose.start_ms,choice.correction)
	if offset==Vector3i.ZERO:
		return true
	var delta := Vector2(offset.x,offset.y)
	if choice.sleeve and delta!=Vector2.ZERO:
		var shift: Vector2 = Northwest.at_time(plan,age).shift
		var total := shift+delta
		var index := "%d,%d" % [int(total.x),int(total.y)]
		var item: Dictionary = variants.get(index,{})
		if item.is_empty():
			var atlas: Dictionary = ATLAS.get(pose.start_ms,{})
			var slot: int = atlas.get("slots",{}).get(index,-1)
			if slot<0:
				atlas = atlas_registry.get(pose.start_ms,{})
				slot = atlas.get("slots",{}).get(index,-1)
				if slot<0:
					return false
			var columns: int = atlas.columns
			var tile := Vector2(slot%columns,floori(float(slot)/columns))
			item = {"path":atlas.path,"source":Rect2(tile*Vector2(78,70),Vector2(78,70)),"post_snap":Vector2(-12,-14)}
		for command: Dictionary in pose.commands:
			if command.kind=="body":
				var base: Vector2 = command.destination.position
				if shift!=Vector2.ZERO:
					base += Vector2(5,5)
				command.path = item.path
				command.source = item.source
				command.destination = Rect2(base+Vector2(item.post_snap),Rect2(item.source).size)
				break
	Small.apply(pose,grip,age,choice.correction,bounds)
	return true

