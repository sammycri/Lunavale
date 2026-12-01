extends RefCounted

const North = preload("res://scripts/mining_frame_recipes/north.gd")
const Base = preload("res://scripts/review/mining_family.gd")
const Grid = preload("res://scripts/world_grid.gd")
const ATLAS := "res://assets/art/action_v6/mining_frame_bundle01/recipes/north/north_large_k2k3_atlas.png"
const ASSETS := {
	"res://assets/art/action_v6/mining_frame_bundle01/recipes/north/north_large_k2k3_atlas.png":{"sha256":"27160187f52c959db9c6386cee7285378e8dc1c2bb54703fcf6c1399cb058115","pixels":"6e4abadddd2d6bbd2f6d7a4f8649218572198e13e1ed992ce22cb35765801672","size":Vector2i(384,64)},
	"res://assets/art/action_v6/mining_frame_bundle01/recipes/north/north_large_prep_0.png":{"sha256":"df92ffa71a1949d978a7a906b003b9999abe5e1f6308a7ba5f250b779d226f1b","pixels":"3abd423709d75e75d8f6e5a8b5e7569b6dfaab9c5341463eeca5f7808fa3516a","size":Vector2i(64,64)},
	"res://assets/art/action_v6/mining_frame_bundle01/recipes/north/north_large_prep_100.png":{"sha256":"fb63dd76921dc7286a3ae16afb12738f220239e21f6d3214c9b1219e4c6004df","pixels":"07dffd1fb5adb77a29dfd58cba746aa7ee952349b16fc44ac85a0be686bacc54","size":Vector2i(64,64)}
}
const PREPARATION := {
	0:{"path":"res://assets/art/action_v6/mining_frame_bundle01/recipes/north/north_large_prep_0.png","shift":Vector2(-4,3)},
	100:{"path":"res://assets/art/action_v6/mining_frame_bundle01/recipes/north/north_large_prep_100.png","shift":Vector2(-3,3)}
}
const PLAN := [
	[{"shift":Vector2(1,-2),"angle":16,"slot":0,"hands":[Vector2(32,20),Vector2(36,15)]},{"shift":Vector2(1,-1),"angle":8,"slot":1,"hands":[Vector2(33,30),Vector2(36,24)]}],
	[{"shift":Vector2(4,-2),"angle":16,"slot":2,"hands":[Vector2(36,20),Vector2(39,15)]},{"shift":Vector2(2,-1),"angle":8,"slot":3,"hands":[Vector2(34,30),Vector2(37,24)]}],
	[{"shift":Vector2(4,-4),"angle":28,"slot":4,"hands":[Vector2(36,17),Vector2(40,12)]},{"shift":Vector2(2,-2),"angle":14,"slot":5,"hands":[Vector2(34,28),Vector2(38,23)]}]
]
const LEGACY := 3
const PREP_SHORT := 1
const PREP_NUDGE := 2
const PREP_RETREAT := 3

static func load_textures(resolver: Callable) -> Dictionary:
	var decoded := {}
	for path: String in ASSETS:
		var row: Dictionary = ASSETS[path]
		if FileAccess.get_sha256(path) != row.sha256:
			return {}
		var texture := resolver.call(path) as Texture2D
		if texture == null or Vector2i(texture.get_size()) != row.size:
			return {}
		if Base.canonical_texture_hash(texture).get("sha256") != row.pixels:
			return {}
		decoded[path] = texture
	return decoded

static func choose(pose: Dictionary, head: Dictionary, geometry: Dictionary, cell: Vector2i,
		observer: RefCounted, resolver: Callable) -> int:
	if not North.signed_surface(geometry) or geometry.get("tile_size") != Vector2i(2,2) 		or geometry.get("variant_id") != "copper_2x2_large01_take02" 		or geometry.get("source_pixel_sha256") != "df8019cfe29ab7148d9e41ce837b6815413b4f9c2ea45bc2f94c91c5457221c1" 		or pose.start_ms != 140 or pose.commands.size() != 2 or not North.body_matches(pose.commands[1],140):
		return -1
	var area: Rect2i = geometry.footprint
	if area.position + Vector2i.DOWN != cell:
		return -1
	var bounds := Grid.rect(cell)
	var base := pose.duplicate(true)
	base["contact_bounds"] = bounds
	var previous: Dictionary = observer.evaluate(base,head,geometry,Vector2(pose.feet).y,resolver)
	if previous.get("reason_code") != "PresentationRefused:no_closed_pixel_contact":
		return -1
	for index: int in [LEGACY,0,1,2]:
		if index != LEGACY and not _registered(pose,index):
			continue
		var trial := pose.duplicate(true)
		apply(trial,.14,bounds,index,head)
		var tested_head: Dictionary = trial.get("contact_head",head)
		var after: Dictionary = observer.evaluate(trial,tested_head,geometry,Vector2(pose.feet).y,resolver)
		if after.get("kind") in ["edge","overlap"] and Grid.cell_at(after.point)==cell 			and after.get("visible_head_pixels",0)>=30:
			return index
	return -1

static func _registered(pose: Dictionary, index: int) -> bool:
	var tool: Dictionary = pose.commands[0]
	var body: Dictionary = pose.commands[1]
	if tool.kind != "equipment" or tool.depth != -10 or tool.rotation != 0.0 		or tool.source != Rect2(96,0,48,64) or tool.destination != Rect2(-23,-58,48,64) 		or not is_equal_approx(tool.factor,47.0/56.0) or body.destination.size != Vector2(54,54):
		return false
	var row: Dictionary = PLAN[index][0]
	var primary: Vector2 = tool.origin + row.shift - body.destination.position
	var secondary := primary + (Vector2(2,-6)*(47.0/56.0)).rotated(deg_to_rad(row.angle))
	return primary.distance_to(row.hands[0]*(54.0/64.0))<=1.4 		and secondary.distance_to(row.hands[1]*(54.0/64.0))<=1.4

static func apply(pose: Dictionary, age: float, bounds: Rect2, index: int, head: Dictionary) -> void:
	if index==LEGACY:
		if pose.start_ms==140:
			North.apply(pose,Vector2i(2,2))
			pose["contact_bounds"]=bounds
		return
	var key: int=pose.start_ms
	var stage: int
	if key==140:
		stage=0
		pose["contact_bounds"]=bounds
	elif key==180 and age<.215:
		stage=1
	else:
		return
	var row: Dictionary=PLAN[index][stage]
	var tool: Dictionary=pose.commands[0]
	var old: Vector2=tool.origin
	var rotation := deg_to_rad(row.angle)
	tool.origin+=row.shift
	tool.rotation+=rotation
	var body: Dictionary=pose.commands[1]
	body.path=ATLAS
	body.source=Rect2(float(row.slot)*64.0,0.0,64.0,64.0)
	pose.working_edge=tool.origin+(pose.working_edge-old).rotated(rotation)
	if stage==0:
		var adjusted:=head.duplicate(true)
		adjusted.definition.rotation=tool.rotation
		pose["contact_head"]=adjusted

static func apply_retreat(pose: Dictionary) -> void:
	var row: Dictionary = PREPARATION.get(pose.start_ms,{})
	if row.is_empty():
		return
	for command: Dictionary in pose.commands:
		if command.kind=="equipment":
			command.origin+=row.shift
		elif command.kind=="body":
			command.path=row.path
	pose.working_edge+=row.shift

