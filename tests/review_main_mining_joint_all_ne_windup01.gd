extends "res://tests/review_main_mining_joint_all_ne_contact01.gd"

const NE_WINDUP_DIR := "res://docs/evidence/e1_mining_published_four_20261111/northeast_shared01/fix01/visual01/windup02/"
const NE_GEAR_VIEW := "ne_contact"
const NE_ANGLES := [1.95, 1.55]
const NE_SHIFTS := [Vector2(3, 9), Vector2(0, 11)]
const NE_PALMS := [Vector2(44.575, 33.723), Vector2(42, 37.106)]
const NE_OTHER_PALMS := [Vector2(45, 39), Vector2(48.061, 39.981)]
const NE_DENSITY := 47.0 / 56.0
const NE_ART_PIVOT := Vector2(32, 60)
const NE_SIZE := Vector2(64, 64)
const INK := Color("#142527")
const SHADE := Color("#1b3e3e")
const CLOTH := Color("#255650")
const LIT_CLOTH := Color("#35634f")
const WRIST := Color("#683b29")
const SKIN := Color("#fea15b")
const SKIN_LIGHT := Color("#f8c17d")
var ne_windup_ready := false
var ne_windup_draw: Dictionary = {}
var ne_windup_frames: Array[Dictionary] = []
var ne_windup_gears: Array[Dictionary] = []
var ne_windup_images: Dictionary = {}
var ne_windup_textures: Dictionary = {}

func _ready() -> void:
	super._ready()
	ne_windup_ready = _load_ne_windup()
	if not ne_windup_ready:
		push_error("Could not assemble the signed NE preparation")

func _ne_joint_polygon(image: Image, vertices: Array[Vector2], ink: Color) -> void:
	var points := PackedVector2Array(vertices)
	for y: int in range(25, 43):
		for x: int in range(34, 57):
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), points):
				image.set_pixel(x, y, ink)

func _ne_joint_hand(body: Image, center: Vector2, narrow: bool) -> void:
	var a := center.round()
	var width := 2.0 if narrow else 3.0
	_ne_joint_polygon(body, [a+Vector2(-width,-1), a+Vector2(-1,-3), a+Vector2(1,-3), a+Vector2(width+1,-1),
		a+Vector2(width+1,1), a+Vector2(1,3), a+Vector2(-2,2), a+Vector2(-width,1)], WRIST)
	_ne_joint_polygon(body, [a+Vector2(-width+1,-1), a+Vector2(0,-2), a+Vector2(width,-1),
		a+Vector2(width,1), a+Vector2(0,2), a+Vector2(-width+1,1)], SKIN)
	body.set_pixelv(Vector2i(a+Vector2(0,-1)),SKIN_LIGHT)
	body.set_pixelv(Vector2i(a),SKIN)

func _ne_joint_body_for_key(source: Image, layers: Array, key: int) -> Image:
	var original: Array = layers[key].layers[0].rect
	var torso: Array = layers[2].layers[0].rect
	var body := source.get_region(Rect2i(int(original[0]),int(original[1]),64,64))
	# Keep head, torso core, back strap and planted lower art. Rebuild the
	# elevated right silhouette at the shoulder using the literal K2 sleeve.
	for y: int in range(11, 37):
		var left := 43 if y < 26 else 42
		for x: int in range(left, 56):
			var fill := source.get_pixel(int(torso[0])+x,int(torso[1])+y) if y >= 28 else Color.TRANSPARENT
			body.set_pixel(x,y,fill)
	var primary: Vector2 = NE_PALMS[key]
	var other: Vector2 = NE_OTHER_PALMS[key]
	_ne_joint_polygon(body, [Vector2(38,28), Vector2(43,27), Vector2(47,29),primary+Vector2(1,-2),
		primary+Vector2(2,2),Vector2(42,37),Vector2(38,34)], INK)
	_ne_joint_polygon(body, [Vector2(39,29),Vector2(43,28),Vector2(46,30),primary+Vector2(0,-1),
		primary+Vector2(1,1),Vector2(42,36),Vector2(39,33)], CLOTH)
	_ne_joint_polygon(body, [Vector2(40,29),Vector2(43,29),Vector2(45,31),primary+Vector2(-1,-1),
		Vector2(43,34),Vector2(41,32)], LIT_CLOTH)
	_ne_joint_polygon(body, [Vector2(43,30),Vector2(46,29),Vector2(50,31),other+Vector2(3,-2),
		other+Vector2(3,2),other+Vector2(-1,3),Vector2(43,35)], INK)
	_ne_joint_polygon(body, [Vector2(44,30),Vector2(46,30),Vector2(49,32),other+Vector2(2,-1),
		other+Vector2(2,1),other+Vector2(-1,2),Vector2(44,34)], SHADE)
	_ne_joint_polygon(body, [Vector2(45,30),Vector2(47,31),Vector2(49,33),other+Vector2(1,-1),other+Vector2(-1,-2)], CLOTH)
	_ne_joint_hand(body,other,true)
	_ne_joint_hand(body,primary,false)
	return body

func _load_ne_windup() -> bool:
	if not ne_tiers_ready:
		return false
	var profile: Dictionary = _mining_family_production.family_snapshot()
	var frames: Array = profile.directions.up_right.clip.frames
	for material: String in NE_MATERIALS:
		var raw: Dictionary = profile.equipment[material][NE_GEAR_VIEW]
		var gear: Dictionary = SemanticMotionScript.decode_equipment(raw)
		if not gear.get("valid",false):
			return false
		ne_windup_gears.append(gear)
	var source_path: String = frames[0].layers[0].path
	var source := Image.new()
	if FileAccess.get_sha256(source_path) != profile.source_hashes[source_path] 		or source.load_png_from_buffer(FileAccess.get_file_as_bytes(source_path)) != OK:
		return false
	source.convert(Image.FORMAT_RGBA8)
	for key: int in [0,1]:
		var body := _ne_joint_body_for_key(source,frames,key)
		var body_path := NE_WINDUP_DIR + "composed_body_K%d.png" % key
		var original: Array = frames[key].layers[0].rect
		for y: int in range(43,64):
			for x: int in range(64):
				if body.get_pixel(x,y) != source.get_pixel(int(original[0])+x,int(original[1])+y):
					return false
		if body.get_pixelv(Vector2i(NE_PALMS[key].round())) != SKIN 			or body.get_pixelv(Vector2i(NE_OTHER_PALMS[key].round())) != SKIN:
			return false
		ne_windup_images[body_path] = body
		ne_windup_textures[body_path] = ImageTexture.create_from_image(body)
		ne_windup_frames.append({"body":body_path,"old_origin":Vector2(frames[key].tool.origin[0],frames[key].tool.origin[1])})
	return true

func _ne_free_intent() -> bool:
	var intent := _ne_intent()
	return ne_windup_ready and not intent.is_empty() and not _ne_contact_for_pose(intent).get("allowed", false)

func _windup_active_key() -> int:
	if active_mining_family == null or not _ne_free_intent():
		return -1
	var key: int = active_mining_family.key_for_elapsed(tool_timeline_elapsed())
	return key if key in [0,1] else -1

func ne_windup_pose(key: int, feet: Vector2, tier: int) -> Dictionary:
	if not ne_windup_ready or key not in [0,1] or tier not in [0,1,2,3]:
		return {"valid":false}
	var frame: Dictionary = ne_windup_frames[key]
	var gear: Dictionary = ne_windup_gears[tier]
	var angle: float = NE_ANGLES[key]
	var primary: Vector2 = NE_PALMS[key]
	var original_origin: Vector2 = (feet+(frame.old_origin-NE_ART_PIVOT)*NE_DENSITY).round()
	var world_origin: Vector2 = original_origin + NE_SHIFTS[key]
	var tool_origin: Vector2 = NE_ART_PIVOT + (world_origin-feet)/NE_DENSITY
	var sample := {"valid":true,"family":"ne_free_windup_review","direction":"up_right","dataset_id":gear.dataset_id,
		"canvas":NE_SIZE,"pivot":NE_ART_PIVOT,"scale_height":56.0,"contact_native":tool_origin+(gear.working_edge-gear.grip_primary).rotated(angle),
		"layers":[{"path":frame.body,"rect":Rect2(Vector2.ZERO,NE_SIZE),"depth":0}],
		"sockets":{"primary_hand":primary,"secondary_hand":NE_OTHER_PALMS[key],"secondary_active":key==1},
		"tool":{"visible":true,"depth":-10,"rotation":angle,"origin":tool_origin}}
	var pose := SERender.prepare(sample,gear,feet,47.0)
	pose.merge({"ne_windup_key":key,"gear_source":gear.path,"source_gear":NE_GEAR_VIEW,
		"primary_native":primary,"secondary_native":NE_OTHER_PALMS[key],"secondary_active":key==1},true)
	return pose

func _observe_image(path: String) -> Image:
	return ne_windup_images[path] if ne_windup_images.has(path) else super._observe_image(path)

func _ne_joint_windup_texture(path: String) -> Texture2D:
	return ne_windup_textures[path] if ne_windup_textures.has(path) else active_mining_family.texture(path)

func _published_contact_pose() -> Dictionary:
	var key := _windup_active_key()
	if key >= 0:
		return ne_windup_pose(key,hero,int(active_work_intent.tier))
	return super._published_contact_pose()

func draw_semantic_action(id: String, at: Vector2, direction: Vector2, family: String, phase: float,
	height: float = 47.0, tint: Color = Color.WHITE, tier: int = 0, allow_pending: bool = false) -> bool:
	if id=="hero" and family=="pickaxe" and height==47.0 and actor_direction(direction)=="up_right" \
		and active_mining_family!=null and _ne_tier_scope(active_work_intent) and tier==int(active_work_intent.tier):
		var pose := _published_contact_pose()
		if not pose.get("valid",false):
			return false
		var commands := SERender.resolve_commands(pose.commands,Callable(self,"_ne_joint_windup_texture"))
		var okay := SERender.draw_commands(self,commands,tint)
		ne_windup_draw = {"okay":okay,"key":active_mining_family.key_for_elapsed(tool_timeline_elapsed()),
			"tier":tier,"age":tool_timeline_elapsed(),"command_count":commands.size()}
		return okay
	return super.draw_semantic_action(id,at,direction,family,phase,height,tint,tier,allow_pending)

func ne_presentation_probe() -> Dictionary:
	var key := _windup_active_key()
	if key < 0:
		return super.ne_presentation_probe()
	var pose := ne_windup_pose(key,hero,int(active_work_intent.tier))
	return {"valid":pose.get("valid",false),"rigid_tool":true,"planted_feet":true,"shift":Vector2.ZERO,
		"windup_key":key,"primary_error":pose.get("primary_error"),"secondary_error":pose.get("secondary_error"),
		"secondary_active":key==1,"gear_source":pose.gear_source}

func ne_windup_optical(resource: Dictionary, key: int, tier: int) -> Dictionary:
	var pose := ne_windup_pose(key,hero,tier)
	var geometry: Dictionary = tile_resource_pose(resource)
	if not pose.get("valid",false) or not geometry.get("valid",false):
		return {"valid":false,"reason":"prepare_or_resource"}
	var head: Dictionary = ne_tier_heads[tier].duplicate(true)
	head.rotation = NE_ANGLES[key]
	var surface: Dictionary = _sw_surface(geometry)
	var witness: Dictionary = depth_witness.evaluate(pose.commands,geometry,Callable(self,"_observe_image"),
		head,surface,pose.working_edge,-10,geometry.sort_position.y>hero.y)
	return {"valid":witness.get("valid",false) or witness.get("reason_code")=="PresentationRefused:no_closed_pixel_contact",
		"closed":witness.get("witness",false),"visible_head":witness.get("visible_head_pixels",0),
		"primary_error":pose.primary_error,"secondary_error":pose.secondary_error,"key":key,
		"source":head.source,"reason":witness.get("reason_code","")}

func ne_tier_readback() -> Dictionary:
	var key := _windup_active_key()
	if key < 0:
		return super.ne_tier_readback()
	var tier: int = active_work_intent.tier
	var pose := ne_windup_pose(key,hero,tier)
	var good: bool = pose.get("valid",false) and pose.primary_error<=2.0 and (key==0 or pose.secondary_error<=2.0)
	return {"valid":good and tier==action_equipment_tier and pose.gear_source==ne_tier_heads[tier].source,
		"gear_source":pose.gear_source,"captured_tier":tier,"display_tier":action_equipment_tier,
		"native_key":key,"primary_error":pose.get("primary_error"),"secondary_error":pose.get("secondary_error"),
		"secondary_active":key==1}
