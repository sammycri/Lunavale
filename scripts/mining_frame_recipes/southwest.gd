extends RefCounted

const Southwest = preload("res://scripts/mining_frame_southwest.gd")
const Grid = preload("res://scripts/world_grid.gd")
const SW_1X1_SURFACES := {
 "stone_1x1_tile01": {
  "source": "res://assets/art/tile_resources_v1/pilot_stone01/source.png",
  "pixels": "88235be6296ad3b2ddc512d434a38b5411b19bd9646d4bfe334d536c37093ed2"
 },
 "copper_1x1_small02_take01": {
  "source": "res://assets/art/tile_resources_v1/small_family02/copper/take01/source.png",
  "pixels": "6320f981c670e60ebcae82977ffb086779a3a0319b434e7bf00886143b4bea09"
 },
 "iron_1x1_small02_take01": {
  "source": "res://assets/art/tile_resources_v1/small_family02/iron/take01/source.png",
  "pixels": "7525908e0db2a5e34412f7a6072494b12948d76a098764e6290b471f337c8913"
 },
 "crystal_1x1_small02_take02": {
  "source": "res://assets/art/tile_resources_v1/small_family02/crystal/take02/source.png",
  "pixels": "95ad753c0b77a3f576dbb4dba83b611d4edfd3f4448bd263d7bad6342423a250"
 }
}
const SW_1X1_REACH := [
	Vector2(0,-1), Vector2(0,-2), Vector2(-2,0), Vector2(2,-4),
	Vector2(2,-5), Vector2(3,-6), Vector2(3,-7), Vector2(-3,0), Vector2(0,-8),
]

static func choose(pose: Dictionary, head: Dictionary, geometry: Dictionary, cell: Vector2i,
		observer: RefCounted, resolver: Callable) -> Vector2:
	var surface: Dictionary = SW_1X1_SURFACES.get(geometry.get("variant_id",""),{})
	if (geometry.get("tile_size")!=Vector2i.ONE or not geometry.get("valid",false) or surface.is_empty()
		or geometry.source!=surface.source or geometry.source_pixel_sha256!=surface.pixels):
		return Vector2.ZERO
	var feet: Vector2 = pose.feet
	var before: Dictionary = observer.evaluate(pose,head,geometry,feet.y,resolver)
	if before.get("reason_code")!="PresentationRefused:no_closed_pixel_contact":
		return Vector2.ZERO
	var reaches := SW_1X1_REACH
	if geometry.get("kind") == "crystal":
		reaches = reaches + [Vector2(1,3)]
	for delta: Vector2 in reaches:
		var trial := pose.duplicate(true)
		Southwest.apply(trial,delta)
		if Grid.cell_at(trial.working_edge)!=cell:
			continue
		trial["contact_bounds"] = Grid.rect(cell)
		var hit: Dictionary = observer.evaluate(trial,head,geometry,feet.y,resolver)
		if hit.get("kind") in ["edge","overlap"] and Grid.cell_at(hit.point)==cell:
			return delta
	return Vector2.ZERO

static func choose_large(pose: Dictionary, head: Dictionary, geometry: Dictionary, cell: Vector2i,
		observer: RefCounted, resolver: Callable) -> Vector2:
	if (not geometry.get("valid",false) or geometry.get("tile_size")!=Vector2i(2,2)
		or geometry.get("variant_id")!="copper_2x2_large01_take02"
		or geometry.get("source")!="res://assets/art/tile_resources_v1/large_family01/copper_2x2/take02/source.png"
		or geometry.get("source_pixel_sha256")!="df8019cfe29ab7148d9e41ce837b6815413b4f9c2ea45bc2f94c91c5457221c1"):
		return Vector2.ZERO
	var footprint: Rect2i = geometry.footprint
	if cell!=footprint.position+Vector2i.RIGHT:
		return Vector2.ZERO
	var bounds := Grid.rect(cell)
	var observed := pose.duplicate(true)
	observed["contact_bounds"] = bounds
	var before: Dictionary = observer.evaluate(observed,head,geometry,Vector2(pose.feet).y,resolver)
	if before.get("reason_code")!="PresentationRefused:no_closed_pixel_contact":
		return Vector2.ZERO
	for delta: Vector2 in [Vector2(-4,4),Vector2(-5,4)]:
		var trial := observed.duplicate(true)
		Southwest.apply(trial,delta)
		if Grid.cell_at(trial.working_edge)!=cell:
			continue
		var hit: Dictionary = observer.evaluate(trial,head,geometry,Vector2(pose.feet).y,resolver)
		if hit.get("kind") in ["edge","overlap"] and Grid.cell_at(hit.point)==cell:
			return delta
	return Vector2.ZERO

const SIGNED_COPPER_IMPACT := Vector2(-5,8)
const COPPER_IMPACT_BODY := "res://assets/art/action_v6/mining_SW_fixed_gesture01/contact01/body.png"
const COPPER_RELEASE_BODY := "res://assets/art/action_v6/mining_southwest_cycle01/native01/body_K3.png"
const COPPER_EXTENSION_ATLAS := "res://assets/art/action_v6/mining_frame_bundle01/recipes/southwest/body.png"
const COPPER_EXTENSION_SHA := "0237bdc9fa12ab73e0cf0278db6c30a1d5b487557a4056bf914d9604a2645d4e"
const COPPER_EXTENSION_PIXELS := "ee4198c0ecc982dbad8ceac983e6dcce0f99b2d1bb93b42d9ea05f43b537b517"
const BodySource = preload("res://scripts/review/mining_family.gd")

static func load_copper_extension(resolver: Callable) -> Texture2D:
	if FileAccess.get_sha256(COPPER_EXTENSION_ATLAS)!=COPPER_EXTENSION_SHA:
		return null
	var texture: Texture2D = resolver.call(COPPER_EXTENSION_ATLAS)
	var signed := BodySource.canonical_texture_hash(texture)
	if not signed.get("valid",false) or signed.get("sha256")!=COPPER_EXTENSION_PIXELS:
		return null
	return texture if texture.get_size()==Vector2(128,96) else null


static func choose_copper_extension(pose: Dictionary, head: Dictionary, geometry: Dictionary, cell: Vector2i,
		observer: RefCounted, resolver: Callable) -> bool:
	if (not geometry.get("valid",false) or geometry.get("tile_size")!=Vector2i(2,2)
		or geometry.get("kind")!="copper" or geometry.get("variant_id")!="copper_2x2_large01_take02"
		or geometry.get("source")!="res://assets/art/tile_resources_v1/large_family01/copper_2x2/take02/source.png"
		or geometry.get("source_pixel_sha256")!="df8019cfe29ab7148d9e41ce837b6815413b4f9c2ea45bc2f94c91c5457221c1"):
		return false
	var footprint: Rect2i = geometry.footprint
	if cell!=footprint.position+Vector2i.RIGHT or pose.start_ms!=190 or not pose.commands.any(_impact_body):
		return false
	var tested := pose.duplicate(true)
	tested["contact_bounds"] = Grid.rect(cell)
	var before: Dictionary = observer.evaluate(tested,head,geometry,Vector2(pose.feet).y,resolver)
	if before.get("reason_code")!="PresentationRefused:no_closed_pixel_contact":
		return false
	apply_copper_extension(tested,.19,tested.contact_bounds)
	var hit: Dictionary = observer.evaluate(tested,head,geometry,Vector2(pose.feet).y,resolver)
	return hit.get("kind") in ["edge","overlap"] and Grid.cell_at(hit.point)==cell


static func _impact_body(command: Dictionary) -> bool:
	return command.kind=="body" and command.depth==0 and command.path==COPPER_IMPACT_BODY


static func _release_body(command: Dictionary) -> bool:
	return command.kind=="body" and command.depth==0 and command.path==COPPER_RELEASE_BODY


static func apply_copper_extension(pose: Dictionary, age: float, bounds: Rect2) -> void:
	var shift := Vector2.ZERO
	if pose.start_ms==190:
		pose["contact_bounds"] = bounds
		shift = SIGNED_COPPER_IMPACT
		for body: Dictionary in pose.commands.filter(_impact_body):
			body.path = COPPER_EXTENSION_ATLAS
			body.source = Rect2(0,0,64,96)
	elif pose.start_ms==230:
		if age < .250:
			shift = Vector2(-3,4)
			for body: Dictionary in pose.commands.filter(_release_body):
				body.path = COPPER_EXTENSION_ATLAS
				body.source = Rect2(64,0,64,96)
		elif age < .270:
			shift = Vector2(-1,2)
		elif age < .290:
			shift = Vector2(-1,1)
	if shift!=Vector2.ZERO:
		Southwest.apply(pose,shift)
