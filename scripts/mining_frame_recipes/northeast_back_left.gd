extends RefCounted
## Raised forearms for a narrow receding contact on the authored copper.
const Family = preload("res://scripts/review/mining_family.gd")
const Grid = preload("res://scripts/world_grid.gd")
const Reach = preload("res://scripts/mining_frame_recipes/northeast_reach.gd")
const ATLAS := "res://assets/art/action_v6/mining_frame_family_candidate01/northeast_back_left01/grips.png"
const ATLAS_BYTES := "e7feada483c15e75d60c4466a5b5f58395142182836bfaaf26d7558b16eed067"
const ATLAS_PIXELS := "f50a7151e878cbfcd6e15953c8e95fd19dc586df3745990892881cc4240a100f"
const ATLAS_SIZE := Vector2(384,120)
const NEIGHBOR_ATLAS := "res://assets/art/action_v6/mining_frame_family_candidate01/northeast_back_neighbors01/grips.png"
const NEIGHBOR_ATLAS_BYTES := "c41362efb50fddbf7b8e8a844edbd22ba2e4880931ffaee32c4fd3dbdad7fe53"
const NEIGHBOR_ATLAS_PIXELS := "8dca21c1c8623cac10f4da1df260f7a27d16d16a5cee02b5cb3efa1773b2a9f9"
const NEIGHBOR_ATLAS_SIZE := Vector2(384,180)
const CELL := Vector2(64,60)
const BODY_ROOT := "res://assets/art/action_v6/mining_frame_family_candidate01/northeast/"
const SHIFT := Vector2(3,-4)
const NEIGHBOR_SHIFT := Vector2(4,-5)
const TURN := 4.0
const SLOTS := {
	"140:256:0:3:-4":Vector2i(0,0),
	"180:256:0:2:-3":Vector2i(64,0),
	"180:256:0:3:-4":Vector2i(128,0),
	"180:256:0:3:-3":Vector2i(192,0),
	"180:192:0:2:-3":Vector2i(256,0),
	"180:192:0:2:-2":Vector2i(320,0),
	"180:128:60:1:-2":Vector2i(0,60),
	"180:128:60:1:-1":Vector2i(64,60),
	"180:128:60:2:-3":Vector2i(128,60),
	"180:128:60:2:-2":Vector2i(192,60),
	"180:64:60:0:-1":Vector2i(256,60),
	"180:64:60:1:-1":Vector2i(320,60),
}

const NEIGHBOR_SLOTS := {
	"140:256:0:4:-5":Vector2i(0,0),
	"180:256:0:3:-4":Vector2i(64,0),
	"180:256:0:3:-3":Vector2i(128,0),
	"180:256:0:4:-5":Vector2i(192,0),
	"180:256:0:4:-4":Vector2i(256,0),
	"180:192:0:2:-3":Vector2i(320,0),
	"180:192:0:3:-4":Vector2i(0,60),
	"180:192:0:3:-3":Vector2i(64,60),
	"180:128:60:1:-2":Vector2i(128,60),
	"180:128:60:1:-1":Vector2i(192,60),
	"180:128:60:2:-3":Vector2i(256,60),
	"180:128:60:2:-2":Vector2i(320,60),
	"180:128:60:3:-3":Vector2i(0,120),
	"180:64:60:0:-1":Vector2i(64,120),
	"180:64:60:1:-1":Vector2i(128,120),
	"180:320:60:0:-1":Vector2i(192,120),
}

static func load_atlas(resolver: Callable, neighbor: bool = false) -> Texture2D:
	var path := NEIGHBOR_ATLAS if neighbor else ATLAS
	if not FileAccess.file_exists(path) and not ResourceLoader.exists(path):
		return null
	var texture: Texture2D = resolver.call(path)
	var bytes := NEIGHBOR_ATLAS_BYTES if neighbor else ATLAS_BYTES
	var pixels := NEIGHBOR_ATLAS_PIXELS if neighbor else ATLAS_PIXELS
	var size := NEIGHBOR_ATLAS_SIZE if neighbor else ATLAS_SIZE
	var checked := Family.source_check(path,bytes,pixels,texture,OS.has_feature("template"))
	return texture if checked.valid and texture.get_size()==size else null

static func choose(pose: Dictionary, geometry: Dictionary, cell: Vector2i,
		observer: RefCounted, resolver: Callable, neighbor_ready: bool) -> Vector2:
	if geometry.get("variant_id")!=Reach.Variant or geometry.get("source")!=Reach.Source \
		or geometry.get("source_sha256")!=Reach.SourcePin or pose.get("contact_head",{}).get("expected_depth")!=-10:
		return Vector2.ZERO
	var footprint: Rect2i = geometry.footprint
	if footprint.size!=Vector2i(2,2) or cell!=footprint.position+Vector2i.DOWN:
		return Vector2.ZERO
	var bounds := Grid.rect(cell)
	var baseline := pose.duplicate(true)
	baseline["contact_bounds"] = bounds
	var before: Dictionary = observer.evaluate(baseline,baseline.contact_head,geometry,pose.feet.y,resolver)
	if before.get("reason_code")!="PresentationRefused:no_closed_pixel_contact":
		return Vector2.ZERO
	var choices := [SHIFT,NEIGHBOR_SHIFT] if neighbor_ready else [SHIFT]
	for reach: Vector2 in choices:
		var candidate := baseline.duplicate(true)
		if not apply(candidate,.140,bounds,reach) or not Reach._registered(candidate,resolver):
			continue
		var after: Dictionary = observer.evaluate(candidate,candidate.contact_head,geometry,pose.feet.y,resolver)
		if after.get("kind") in ["edge","overlap"] and Grid.cell_at(after.point)==cell:
			return reach
	return Vector2.ZERO

static func apply(pose: Dictionary, age: float, bounds: Rect2, reach: Vector2) -> bool:
	var impact: bool = pose.start_ms==140
	if not impact and (pose.start_ms!=180 or age>=.222):
		return false
	var weight := 1.0 if impact else 1.0-smoothstep(.18,.222,age)
	var shift := (reach*weight).round()
	if shift==Vector2.ZERO:
		return false
	var body_path := BODY_ROOT+("body_variants_K2.png" if impact else "body_variants_K3.png")
	var body: Dictionary = {}
	for command: Dictionary in pose.commands:
		if command.kind=="body" and command.path==body_path:
			body = command
			break
	if body.is_empty():
		return false
	var crop: Vector2i = Vector2i(body.source.position)
	var key := "%d:%d:%d:%d:%d" % [pose.start_ms,crop.x,crop.y,int(shift.x),int(shift.y)]
	var neighbor := reach == NEIGHBOR_SHIFT
	var slots := NEIGHBOR_SLOTS if neighbor else SLOTS
	if not slots.has(key):
		return false
	var angle := deg_to_rad(TURN)*weight
	var pivot: Vector2 = pose.commands[0].origin
	body.path = NEIGHBOR_ATLAS if neighbor else ATLAS
	body.source = Rect2(Vector2(slots[key]),CELL)
	for command: Dictionary in pose.commands:
		if command.kind=="equipment":
			command.origin += shift
			command.rotation += angle
	pose.working_edge = pivot+shift+(Vector2(pose.working_edge)-pivot).rotated(angle)
	if impact:
		pose.contact_head.definition.rotation += angle
		pose["contact_bounds"] = bounds
	return true
