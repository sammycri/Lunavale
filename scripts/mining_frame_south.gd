extends RefCounted
## Authored south impact pose for the signed 2×2 copper surface.
const Grid = preload("res://scripts/world_grid.gd")
const BODY_ATLAS := "res://assets/art/action_v6/mining_reach_pilot01/body/down/cycle_manual03_01/export01/body_atlas.png"
const BODY_REGION := Rect2(128,0,64,96)
const CUFF := "res://assets/art/action_v6/mining_frame_family_candidate01/south_cuff01/body.png"
const EXTENDED_CUFF := "res://assets/art/action_v6/mining_frame_family_candidate01/south_cuff01/body_extended.png"
const CUFF_SIZE := Vector2(64,96)
const CUFF_SOURCE := {
	"size":[64,96],
	"sha256":"d1554a2bb8d10a36949cb407141af185ee61b6da123d884d064451091a9c535b",
	"pixel_sha256":"d150144dc10908c1631383ca46063faa28bd2de5228293731bb7a89e83c0f4b6",
}
const EXTENDED_CUFF_SOURCE := {
	"size":[64,96],
	"sha256":"5505d68620d8a542846a579afbd9412f60786717a93cfd493eaff548b26f272d",
	"pixel_sha256":"0382cc1e1179e162823699f32d705102db872b873f7d07432826dbb31f974b8f",
}
const PALMS := [
	"res://assets/art/action_v6/mining_reach_pilot01/body/down/cycle_manual03_01/export01/hands_atlas.png",
	"res://assets/art/action_v6/mining_frame_family_candidate01/south_bridge/bridge_hands01.png",
]
const SURFACE := "res://assets/art/tile_resources_v1/large_family01/copper_2x2/take02/source.png"
const VARIANT := "copper_2x2_large01_take02"
const SURFACE_PIXELS := "df8019cfe29ab7148d9e41ce837b6815413b4f9c2ea45bc2f94c91c5457221c1"
const SHIFT := Vector2(-3,4)
const LEFT_SHIFT := Vector2(4,3)
const RIGHT_SHIFT := Vector2(-3,7)
const SMALL_SURFACES := {
	"iron_1x1_small02_take01":{
		"source":"res://assets/art/tile_resources_v1/small_family02/iron/take01/source.png",
		"pixels":"7525908e0db2a5e34412f7a6072494b12948d76a098764e6290b471f337c8913"},
	"crystal_1x1_small02_take02":{
		"source":"res://assets/art/tile_resources_v1/small_family02/crystal/take02/source.png",
		"pixels":"95ad753c0b77a3f576dbb4dba83b611d4edfd3f4448bd263d7bad6342423a250"},
}
const SMALL_REACHES := [Vector2.DOWN, Vector2.RIGHT, Vector2(1,1), Vector2(-1,1)]

static func body_matches(command: Dictionary) -> bool:
	return command.kind == "body" and command.depth == 0 and command.path == BODY_ATLAS and command.source == BODY_REGION

static func choose(pose: Dictionary, head: Dictionary, geometry: Dictionary, cell: Vector2i,
	observer: RefCounted, resolver: Callable) -> Vector2:
	if not geometry.get("valid",false) or geometry.get("kind") != "copper" or geometry.get("tile_size") != Vector2i(2,2):
		return Vector2.ZERO
	if geometry.get("variant_id") != VARIANT or geometry.get("source") != SURFACE or geometry.get("source_pixel_sha256") != SURFACE_PIXELS:
		return Vector2.ZERO
	var feet: Vector2 = pose.feet
	var before: Dictionary = observer.evaluate(pose,head,geometry,feet.y,resolver)
	if before.get("reason_code") != "PresentationRefused:no_closed_pixel_contact":
		return Vector2.ZERO
	if _closes(pose,head,geometry,cell,observer,resolver,SHIFT):
		return SHIFT
	var footprint: Rect2i = geometry.footprint
	if not footprint.has_point(cell):
		return Vector2.ZERO
	var reach := LEFT_SHIFT if cell.x == footprint.position.x else RIGHT_SHIFT
	return reach if _closes(pose,head,geometry,cell,observer,resolver,reach) else Vector2.ZERO

static func _closes(pose: Dictionary, head: Dictionary, geometry: Dictionary, cell: Vector2i,
	observer: RefCounted, resolver: Callable, reach: Vector2) -> bool:
	var trial := pose.duplicate(true)
	apply(trial,reach,reach)
	if Grid.cell_at(trial.working_edge) != cell:
		return false
	var after: Dictionary = observer.evaluate(trial,head,geometry,Vector2(pose.feet).y,resolver)
	return after.get("witness",false) and Grid.cell_at(after.point) == cell

static func choose_small(pose: Dictionary, head: Dictionary, geometry: Dictionary, cell: Vector2i,
	observer: RefCounted, resolver: Callable) -> Vector2:
	var surface: Dictionary = SMALL_SURFACES.get(geometry.get("variant_id",""),{})
	if not geometry.get("valid",false) or geometry.get("tile_size") != Vector2i.ONE or surface.is_empty():
		return Vector2.ZERO
	if geometry.get("source") != surface.source or geometry.get("source_pixel_sha256") != surface.pixels:
		return Vector2.ZERO
	var feet: Vector2 = pose.feet
	var before: Dictionary = observer.evaluate(pose,head,geometry,feet.y,resolver)
	if before.get("reason_code") != "PresentationRefused:no_closed_pixel_contact":
		return Vector2.ZERO
	for reach: Vector2 in SMALL_REACHES:
		var trial := pose.duplicate(true)
		trial["contact_bounds"] = Grid.rect(cell)
		apply_small(trial,reach)
		if Grid.cell_at(trial.working_edge) != cell:
			continue
		var after: Dictionary = observer.evaluate(trial,head,geometry,feet.y,resolver)
		if after.get("kind") in ["edge","overlap"] and Grid.cell_at(after.point) == cell:
			return reach
	return Vector2.ZERO

static func small_shift_at(age: float, key_ms: int, reach: Vector2) -> Vector2:
	if key_ms == 190:
		return reach
	if key_ms == 230:
		return (reach * (1.0 - smoothstep(.230,.265,age))).round()
	return Vector2.ZERO

static func apply_small(pose: Dictionary, shift: Vector2) -> void:
	for command: Dictionary in pose.commands:
		if command.kind == "equipment":
			command.origin += shift
		elif command.depth == 20 and command.path in PALMS:
			var destination: Rect2 = command.destination
			destination.position += shift
			command.destination = destination
	pose.working_edge += shift

static func shift_at(age: float, key_ms: int, reach: Vector2) -> Vector2:
	if key_ms < 190:
		return (reach*clampf(inverse_lerp(.164,.19,age),0.0,1.0)).round()
	if key_ms < 230:
		return reach
	var return_step := Vector2(signf(reach.x),1)
	return (return_step*(1.0-clampf(inverse_lerp(.23,.29,age),0.0,1.0))).round()

static func apply(pose: Dictionary, shift: Vector2, reach: Vector2 = SHIFT) -> void:
	var cuff := EXTENDED_CUFF if reach == RIGHT_SHIFT else CUFF
	for command: Dictionary in pose.commands:
		if command.kind == "equipment":
			command.origin += shift
		elif command.depth == 20 and command.path in PALMS:
			var destination: Rect2 = command.destination
			destination.position += shift
			command.destination = destination
		elif reach != LEFT_SHIFT and pose.start_ms == 190 and body_matches(command):
			command.path = cuff
			command.source = Rect2(Vector2.ZERO,CUFF_SIZE)
	pose.working_edge += shift

