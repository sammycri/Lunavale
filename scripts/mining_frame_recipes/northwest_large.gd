extends RefCounted
## Northwest reach along the lower-left edge of the signed 2x2 copper.
const Grid = preload("res://scripts/world_grid.gd")
const Northwest = preload("res://scripts/mining_frame_northwest.gd")
const Small = preload("res://scripts/mining_frame_recipes/northwest.gd")
const FamilySource = preload("res://scripts/review/mining_family.gd")
const PREFIX := "res://assets/art/action_v6/mining_frame_family_candidate01/northwest_large_corridor01/"
const ATLAS := {
	140:{"path":PREFIX+"arms_140.png","size":Vector2i(136,64),
		"sha":"01ff17157254e653e6883f79e923c68d4a1d55a78b0fd28ed4667fb6ac65857d",
		"pixels":"10ceb7b0b5745ee32287e01760a51d37e73a30c1a2ca4e36c75f9908767461a2",
		"slots":{"-5,-8":0,"-4,-6":1}},
	180:{"path":PREFIX+"arms_180.png","size":Vector2i(340,64),
		"sha":"00763d9836fde8ebfb64321e7216bbc26f56ed65e0dfcd590fdecf8aeaf199b2",
		"pixels":"66e2effbfe2385a592acfa3a8134bd0c297809a2cb22f56a5445292d859da608",
		"slots":{"-5,-8":0,"-4,-7":1,"-4,-6":2,"-3,-5":3,"-2,-4":4}},
}
const FIXED := [
	Vector3i(0,0,-4), Vector3i(0,-1,4), Vector3i(0,-1,-2), Vector3i(0,-1,-7), Vector3i(0,-2,1),
]
const ARMS := {Vector2.ZERO:[Vector3i(2,0,0)],Vector2(-5,-5):[Vector3i(1,-1,-5),Vector3i(0,-3,-5)]}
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
		and Rect2(16,69,28,22).has_point(local)

static func load_textures(resolver: Callable) -> Dictionary:
	var result := {}
	for key: int in ATLAS:
		var item: Dictionary = ATLAS[key]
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
	var head: Dictionary = pose.get("contact_head",{})
	var original := pose.duplicate(true)
	original["contact_bounds"] = Grid.rect(cell)
	var before: Dictionary = observer.evaluate(original,head,geometry,feet.y,resolver)
	if before.get("reason_code")!="PresentationRefused:no_closed_pixel_contact":
		return {}
	for correction: Vector3i in FIXED:
		var fixed := {"correction":correction,"sleeve":false}
		if _trial(pose,geometry,cell,grip,plan,variants,observer,resolver,fixed):
			return fixed
	if atlas_ready:
		for reach: Vector3i in ARMS.get(Vector2(plan.shift),[]):
			var arms := {"correction":reach,"sleeve":true}
			if _trial(pose,geometry,cell,grip,plan,variants,observer,resolver,arms):
				return arms
	return {}

static func _trial(pose: Dictionary, geometry: Dictionary, cell: Vector2i, grip: Dictionary, plan: Dictionary,
	variants: Dictionary, observer: RefCounted, resolver: Callable, choice: Dictionary) -> bool:
	if not grips_fit(pose,grip,plan,.14,choice):
		return false
	var trial := pose.duplicate(true)
	if not apply(trial,grip,plan,.14,choice,Grid.rect(cell),variants):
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
	bounds: Rect2, variants: Dictionary) -> bool:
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
				return false
			item = {"path":atlas.path,"source":Rect2(Vector2(68*slot,0),Vector2(68,64)),"post_snap":Vector2(-7,-8)}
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

