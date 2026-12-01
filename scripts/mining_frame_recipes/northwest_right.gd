extends RefCounted
## Northwest reach at the lower-right edge of the signed 2x2 copper.
const Grid = preload("res://scripts/world_grid.gd")
const Extreme = preload("res://scripts/mining_frame_recipes/northwest_extreme.gd")
const PREFIX := "res://assets/art/action_v6/mining_frame_family_candidate01/northwest_large_right01/"
const ATLAS := {
	140:{"path":PREFIX+"right_140.png","size":Vector2i(780,140),"columns":10,
		"sha":"b47c420d23356bebb2631b05586d33c5cb8f75129d7b36b2f63c01d7fcd17700",
		"pixels":"f964588f6cd8672df5433705e6851a0caa7bd33c9adf36797623d1a25a128bf9",
		"slots":{"-4,-8":0,"-4,-7":1,"-4,-6":2,"-3,-8":3,"-3,-7":4,"-3,-6":5,"-3,-5":6,"3,-9":7,
		"3,-8":8,"3,-7":9,"3,-6":10,"4,-9":11,"4,-8":12,"4,-7":13,"4,-6":14}},
	180:{"path":PREFIX+"right_180.png","size":Vector2i(780,210),"columns":10,
		"sha":"5bfd59560b79a86b0adc55ecae79a2ac9b8d8cff93274783bff17c465d556015",
		"pixels":"38548568f0100217a87a5b5b27f8bbb970dd01f800566e97b6a0ce70457527f2",
		"slots":{"-4,-8":0,"-4,-7":1,"-4,-6":2,"-3,-8":3,"-3,-7":4,"-3,-6":5,"-3,-5":6,"-2,-7":7,
		"-2,-6":8,"-2,-5":9,"-2,-4":10,"-1,-5":11,"-1,-4":12,"-1,-3":13,"2,-9":14,"2,-4":15,
		"3,-9":16,"3,-8":17,"3,-7":18,"3,-6":19,"4,-9":20,"4,-8":21,"4,-7":22,"4,-6":23}},
}
const SURFACE := "res://assets/art/tile_resources_v1/large_family01/copper_2x2/take02/source.png"
const SURFACE_SHA := "23d03a8ba3aa15884fa96380487502bec368d1243af687cadfee5c56d7a8b93f"

const CENTER_APPROACH := Rect2(78,78,5,5)
const CENTER_REACHES := {
	Vector2.ZERO: [Vector3i(-4,-8,6), Vector3i(-5,-5,-3)],
	Vector2(-1,-1): [
		Vector3i(-4,-4,-7), Vector3i(-3,-4,-7), Vector3i(-3,-7,-7),
		Vector3i(-2,-3,-5), Vector3i(-3,-7,-9),
	],
	Vector2(-2,-2): [Vector3i(-2,-5,-12)],
}


static func supports(geometry: Dictionary, cell: Vector2i, feet: Vector2) -> bool:
	if not geometry.get("valid",false) or geometry.get("tile_size")!=Vector2i(2,2) \
		or geometry.get("variant_id")!="copper_2x2_large01_take02" or geometry.get("source")!=SURFACE \
		or geometry.get("source_sha256")!=SURFACE_SHA:
		return false
	var footprint: Rect2i = geometry.footprint
	var local := feet-Grid.rect(footprint.position).position
	return cell==footprint.position+Vector2i.ONE and geometry.sort_position.y<feet.y \
		and (CENTER_APPROACH.has_point(local) or (Rect2(44,87,16,4.2).has_point(local) and _correction(local)!=Vector3i.ZERO))

static func _correction(local: Vector2) -> Vector3i:
	var diagonal := local.y-local.x
	if diagonal>=41.0 and diagonal<=44.0:
		return Vector3i(8,-clampi(roundi(local.y-87.0),1,4),-6)
	if diagonal>=31.0 and diagonal<=34.0:
		return Vector3i(1,-clampi(floori(local.y-87.0),1,3),0)
	return Vector3i.ZERO

static func load_textures(resolver: Callable) -> Dictionary:
	return Extreme.load_textures(resolver,ATLAS)

static func choose(pose: Dictionary, geometry: Dictionary, cell: Vector2i, grip: Dictionary, plan: Dictionary,
	variants: Dictionary, observer: RefCounted, resolver: Callable, atlas_ready: bool) -> Dictionary:
	var feet: Vector2 = pose.feet
	if not supports(geometry,cell,feet):
		return {}
	var footprint: Rect2i = geometry.footprint
	var local := feet-Grid.rect(footprint.position).position
	if CENTER_APPROACH.has_point(local):
		for correction: Vector3i in CENTER_REACHES.get(plan.get("shift"),[]):
			var choice := Extreme.choose_correction(
				pose,geometry,cell,grip,plan,variants,observer,resolver,atlas_ready,correction,ATLAS)
			if not choice.is_empty():
				return choice
		return {}
	return Extreme.choose_correction(
		pose,geometry,cell,grip,plan,variants,observer,resolver,atlas_ready,_correction(local),ATLAS)


static func grips_fit(pose: Dictionary, grip: Dictionary, plan: Dictionary, age: float, choice: Dictionary) -> bool:
	return Extreme.grips_fit(pose,grip,plan,age,choice)

static func apply(pose: Dictionary, grip: Dictionary, plan: Dictionary, age: float, choice: Dictionary,
	bounds: Rect2, variants: Dictionary) -> bool:
	return Extreme.apply(pose,grip,plan,age,choice,bounds,variants,ATLAS)
