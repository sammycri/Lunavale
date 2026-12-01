extends RefCounted
## Hand registrations for the additional reachable northeast supports.
const Reach = preload("res://scripts/mining_frame_northeast_reach.gd")
const Grid = preload("res://scripts/world_grid.gd")
const ROOT := "res://assets/art/action_v6/mining_frame_family_candidate01/northeast_supplement01/"
const GRIPS := ROOT + "grips.png"
const VERTEX := ROOT + "vertex.png"
const RECOVERY := ROOT + "recovery.png"
const TEXTURES := {
	GRIPS:{"size":Vector2(256,60),"sha256":"84d13719b6b038739a4d3a6c6150d381712acf5529053d2c3f1f4196808d2038",
		"pixel_sha256":"d3919f7ea7074f8708bebdae54d1e63302aaf01938d729ec2bf3dfb85b49b553"},
	VERTEX:{"size":Vector2(128,60),"sha256":"956102685a56bfeac5e8219e9da6462ecd1433b68c2a4b4c4d792321a638a9fb",
		"pixel_sha256":"12539788aa11132c18eae56bd3f90c9c1efd3f1d0804b8ebbc674085cd25593f"},
	RECOVERY:{"size":Vector2(384,540),"sha256":"4ec8b779a03bec06edc9cc2bbed6ab149916abb37206ce83f9f86f68d2b33104",
		"pixel_sha256":"c42364e87c200b95c37489d312aa23d372885c83682015168271d56c97091a8f"},
}
const OPTIONS := [
	["hands_wrist22",22.0,Vector2.ZERO,3,GRIPS,Vector2(44,41),Vector2(50,41)],
	["hands_wrist28",28.0,Vector2.ZERO,2,GRIPS,Vector2(44,41),Vector2(50,41)],
	["hands_reach28",28.0,Vector2(2,1),0,GRIPS,Vector2(47,42),Vector2(53,42)],
	["hands_reach28",28.0,Vector2(2,1),1,GRIPS,Vector2(46,42),Vector2(52,42)],
	["vertex30",30.0,Vector2(2,1),0,VERTEX,Vector2(47,41),Vector2(53,41)],
	["vertex30",30.0,Vector2(2,1),1,VERTEX,Vector2(46,41),Vector2(52,41)],
]
const RECOVERY_SLOTS := {
	# Supplemental registrations. Existing slots retain their original atlas.
	"1,-1|42,44|47,41|43,44|48,41":Vector2i(0,240),
	"1,-1|42,44|47,41|43,44|48,42":Vector2i(64,240),
	"2,-1|43,44|48,41|44,44|49,42":Vector2i(128,240),
	"2,-2|42,42|47,39|43,43|48,42":Vector2i(192,240),
	"2,-2|42,43|47,40|43,44|48,42":Vector2i(256,240),
	"2,-2|43,42|48,39|44,43|49,42":Vector2i(320,240),
	"2,-2|43,43|48,40|44,44|49,42":Vector2i(0,300),
	"3,-2|43,42|48,39|44,43|50,42":Vector2i(64,300),
	"3,-2|43,43|48,40|43,43|48,42":Vector2i(128,300),
	"3,-2|43,43|48,40|43,43|49,42":Vector2i(192,300),
	"3,-2|43,43|48,40|44,44|49,42":Vector2i(256,300),
	"3,-2|43,43|48,40|44,44|49,43":Vector2i(320,300),
	"3,-2|43,43|48,40|45,44|50,43":Vector2i(0,360),
	"3,-2|43,43|48,40|45,44|51,43":Vector2i(64,360),
	"3,-2|44,42|49,39|45,43|51,42":Vector2i(128,360),
	"3,-2|44,43|49,40|45,44|50,42":Vector2i(192,360),
	"3,-2|44,43|49,40|45,44|50,43":Vector2i(256,360),
	"3,-2|44,43|49,40|46,44|51,43":Vector2i(320,360),
	"3,-2|44,43|49,40|46,44|52,43":Vector2i(0,420),
	"3,-3|43,42|48,39|43,42|48,41":Vector2i(64,420),
	"3,-3|43,42|48,39|43,42|49,41":Vector2i(128,420),
	"3,-3|43,42|48,39|45,43|51,42":Vector2i(192,420),
	"3,-3|44,42|49,39|46,43|52,42":Vector2i(256,420),
	"4,-3|44,41|49,38|46,42|52,42":Vector2i(320,420),
	"4,-3|44,42|49,39|44,42|49,41":Vector2i(0,480),
	"4,-3|44,42|49,39|44,42|50,41":Vector2i(64,480),
	"4,-3|44,42|49,39|46,43|52,42":Vector2i(128,480),
	"4,-3|45,41|50,38|47,42|53,42":Vector2i(192,480),
	"4,-3|45,42|50,39|47,43|53,42":Vector2i(256,480),
}

static func choose(pose: Dictionary, geometry: Dictionary, cell: Vector2i, observer: RefCounted, resolver: Callable) -> Array:
	if geometry.get("variant_id") != Reach.Variant or geometry.get("source") != Reach.Source \
		or geometry.get("source_sha256") != Reach.SourcePin or pose.get("contact_head",{}).get("expected_depth") != 10:
		return []
	var base: Dictionary = observer.evaluate(pose,pose.contact_head,geometry,pose.feet.y,resolver)
	if base.get("reason_code") != "PresentationRefused:no_closed_pixel_contact":
		return []
	var handle: Dictionary = pose.commands[0]
	var body: Dictionary = pose.commands[1]
	var bounds := Grid.rect(cell)
	for option: Array in OPTIONS:
		var first := Vector2(handle.origin) + Vector2(option[2]) - Vector2(body.destination.position)
		var angle := float(handle.rotation) + deg_to_rad(float(option[1]))
		var second := first + Reach.GripDelta.rotated(angle) * float(handle.factor)
		if first.round() != option[5] or second.round() != option[6]:
			continue
		var candidate := Reach.apply_impact(pose,option,bounds)
		if not Reach._registered(candidate,resolver):
			continue
		var witness: Dictionary = observer.evaluate(candidate,candidate.contact_head,geometry,pose.feet.y,resolver)
		if witness.get("kind") in ["edge","overlap"] and Grid.cell_at(witness.point) == cell:
			return option
	return []
