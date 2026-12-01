extends RefCounted
## Preparation for the lower-left edge reach. Contact and recovery use NorthwestEdge.
const ROOT := "res://assets/art/action_v6/mining_frame_family_candidate01/northwest_windup01/"
const SIZE := Vector2(54,54)
const ATLAS := {0:ROOT + "body_0ms.png",100:ROOT + "body_100ms.png"}
const TEXTURES := {
	ROOT + "body_0ms.png":{"size":SIZE,"sha256":"1b31e46b11b6e0a912c81d8e862e2d4b85a29135d51368a34c1fa748dd11b69e",
		"pixel_sha256":"641cd6f6d799e90893c7c67882fda2c20ef69efabfa00170cda510277fb430ac"},
	ROOT + "body_100ms.png":{"size":Vector2(648,54),"sha256":"364df33a86931507348ede5c9d12b99dbcda5c64f602904e8647480f87fe47c8",
		"pixel_sha256":"c47480499d59439900de1b67b00ea9fc55b66f626cca85cf0062f067a6ed36f9"},
}

static func apply(pose: Dictionary, age: float, reach: int, grip: Dictionary) -> void:
	var key: int = pose.start_ms
	var y := -4
	var degrees := -58
	if key == 100:
		y += roundi(11.0 * smoothstep(.111,.139,age))
		degrees = -64 if y < 0 else (-60 if y <= 6 else -62)
	var slot := y + 4
	for command: Dictionary in pose.commands:
		if command.kind == "equipment":
			command.origin += Vector2(-4,y)
			command.rotation += deg_to_rad(degrees)
			pose.working_edge = command.origin + Vector2(grip.edge_native).rotated(command.rotation) * command.factor
		elif command.kind == "body" and command.depth == 0:
			command.path = ATLAS[key]
			command.source = Rect2(Vector2(SIZE.x * slot,0),SIZE)
			command.destination = Rect2(Rect2(command.destination).position,SIZE)
	pose["northwest_w03"] = {"reach":reach,"shift_x":-4,"twist_deg":degrees}
