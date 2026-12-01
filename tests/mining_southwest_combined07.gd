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
	for delta: Vector2 in SW_1X1_REACH:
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