extends RefCounted
## Complete rigid sword family. Activation requires a separately installed pointer.
const Render = preload("res://scripts/semantic_renderer.gd")
const TextureBackend = preload("res://scripts/body_action_family.gd")
const Shape = preload("res://scripts/sword_contact_geometry.gd")
const Actions = preload("res://scripts/action_definitions.gd")
const PUBLICATION := "res://assets/art/rigid_actions_v1/sword/publication.json"
const VIEWS := ["right","down_right","down","down_left","left","up_left","up","up_right"]
const TIERS := ["starter","copper","iron","lunar"]
const STARTS := [0,16,40,80,120,160,215,280,330]
const CANVAS := Vector2(64,64)
const PIVOT := Vector2(32,60)
const GEAR_SIZE := Vector2(40,40)
const DENSITY := 56.0

var textures: Dictionary = {}
var clips: Dictionary = {}
var shapes: Dictionary = {}
var error := "unconfigured"

static func _number(value: Variant) -> bool:
	return typeof(value) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(value))

static func _integer(value: Variant) -> bool:
	return _number(value) and float(value)==floorf(float(value))

static func _point(value: Variant) -> Vector2:
	if value is Array and value.size()==2 and _number(value[0]) and _number(value[1]):
		return Vector2(float(value[0]),float(value[1]))
	return Vector2.INF

static func _rect(value: Variant) -> Rect2:
	if not value is Array or value.size()!=4:
		return Rect2()
	for number: Variant in value:
		if not _integer(number):
			return Rect2()
	return Rect2(value[0],value[1],value[2],value[3])

static func _safe_path(path: Variant, extension: String) -> bool:
	return path is String and path.begins_with("res://") and path.ends_with(extension) and ".." not in path and not path.contains(char(92))

static func _digest(value: Variant) -> bool:
	if not value is String or value.length()!=64:
		return false
	for letter: String in value:
		if letter not in "0123456789abcdef":
			return false
	return true

func _fail(reason: String) -> bool:
	error=reason
	textures.clear()
	clips.clear()
	shapes.clear()
	return false

static func load_production(resolver: Callable) -> Dictionary:
	return read_publication(PUBLICATION,resolver)

static func read_publication(path: String, resolver: Callable) -> Dictionary:
	if not _safe_path(path,".json"):
		return {"selected":true,"success":false,"reason_code":"invalid_publication_path"}
	if not FileAccess.file_exists(path):
		return {"selected":false,"success":true,"reason_code":"not_selected"}
	var pointer: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not pointer is Dictionary or pointer.get("schema")!="lv_sword_publication01" or pointer.get("status")!="approved" or not _safe_path(pointer.get("profile"),".json") or not _digest(pointer.get("profile_sha256")):
		return {"selected":true,"success":false,"reason_code":"invalid_publication_pointer"}
	var profile_path: String = pointer.profile
	if FileAccess.get_sha256(profile_path)!=pointer.profile_sha256:
		return {"selected":true,"success":false,"reason_code":"profile_hash"}
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(profile_path))
	if not raw is Dictionary or raw.get("status")!="approved" or raw.get("normal_publication")!=true:
		return {"selected":true,"success":false,"reason_code":"unapproved_profile"}
	var family: RefCounted = load("res://scripts/sword_action_family02.gd").new()
	if not family.configure(raw,resolver):
		return {"selected":true,"success":false,"reason_code":family.error}
	return {"selected":true,"success":true,"reason_code":"","family":family,"profile_sha256":pointer.profile_sha256}

func configure(raw: Dictionary, resolver: Callable) -> bool:
	_fail("invalid_profile")
	if not resolver.is_valid() or raw.get("schema")!="lv_sword_runtime_profile01" or raw.get("action")!="sword" or raw.get("revision")!=1 or raw.get("tiers")!=TIERS:
		return false
	if _point(raw.get("canvas"))!=CANVAS or _point(raw.get("pivot"))!=PIVOT or raw.get("scale_height")!=DENSITY or raw.get("duration_ms")!=340 or raw.get("contact_ms")!=120:
		return _fail("source_clock_and_registration")
	if Actions.duration("sword")!=.34 or Actions.contact_time("sword")!=.12:
		return _fail("native_clock")
	if not raw.get("images") is Dictionary or raw.images.size()!=380 or not raw.get("clips") is Dictionary or raw.clips.size()!=VIEWS.size():
		return _fail("complete_source_family")
	var sizes: Dictionary = {}
	for path: Variant in raw.images:
		var image: Variant = raw.images[path]
		if not _safe_path(path,".png") or not image is Dictionary or not _digest(image.get("sha256")):
			return _fail("source_image_metadata")
		var size := _point(image.get("size"))
		if size not in [CANVAS,GEAR_SIZE,Vector2(128,64),Vector2(320,64)]:
			return _fail("source_image_size")
		sizes[path]=size
	var used: Dictionary = {}
	var profile_ids: Dictionary = {}
	for view: String in VIEWS:
		var clip: Variant = raw.clips.get(view)
		var registration := Vector2(0,2) if view=="up" else Vector2.ZERO
		var idle := "res://assets/art/motion_v3/hero/idle/%s/00.png" % view
		if not clip is Dictionary or _point(clip.get("registration_offset"))!=registration or clip.get("idle")!=idle or not clip.get("rows") is Array or clip.rows.size()!=STARTS.size():
			return _fail("clip:" + view)
		var shape := _decode_shape(clip.get("contact"),view)
		if shape.is_empty() or profile_ids.has(shape.id):
			return _fail("contact_shape:" + view)
		shapes[view]=shape
		profile_ids[shape.id]=true
		var rows: Array[Dictionary] = []
		for i: int in range(STARTS.size()):
			var row := _decode_key(clip.rows[i],view,registration,idle,i,sizes,used)
			if row.is_empty():
				return _fail("key:%s:%d" % [view,i])
			rows.append(row)
		clips[view]=rows
	if used.size()!=sizes.size():
		return _fail("unused_source")
	for path: String in sizes:
		var loaded: Dictionary = TextureBackend.texture_result(path,raw.images[path].sha256,sizes[path],resolver)
		if not loaded.success:
			return _fail(str(loaded.reason_code)+":"+path)
		textures[path]=loaded.texture
	error=""
	return true

static func _decode_shape(raw: Variant, view: String) -> Dictionary:
	if not raw is Dictionary or not raw.get("id") is String or raw.id.is_empty() or not _integer(raw.get("revision")) or float(raw.revision)<1:
		return {}
	var expected := "world" if view=="right" else "native56"
	if raw.get("units")!=expected or not _number(raw.get("half_width")) or float(raw.half_width)<=0.0:
		return {}
	var a := _point(raw.get("a"))
	var b := _point(raw.get("b"))
	if not a.is_finite() or not b.is_finite() or a==b:
		return {}
	var scale := 1.0 if expected=="world" else 47.0/56.0
	return {
		"id":raw.id,"revision":int(raw.revision),
		"a":Vector2(float(a.x)*scale,float(a.y)*scale),
		"b":Vector2(float(b.x)*scale,float(b.y)*scale),
		"radius":float(raw.half_width)*scale,
	}

static func _decode_key(row: Variant, view: String, registration: Vector2, idle: String, index: int, sizes: Dictionary, used: Dictionary) -> Dictionary:
	var visible := index not in [0,8]
	if not row is Dictionary or not row.get("id") is String or row.get("index")!=index or row.get("start_ms")!=STARTS[index] or not row.get("visible") is bool or row.visible!=visible or not row.get("layers") is Array or row.layers.is_empty():
		return {}
	if not visible and (row.layers.size()!=1 or not row.layers[0] is Dictionary or row.layers[0].get("path")!=idle):
		return {}
	var layers: Array[Dictionary] = []
	for layer: Variant in row.layers:
		if not layer is Dictionary or not sizes.has(layer.get("path")) or not _integer(layer.get("depth")):
			return {}
		var area := _rect(layer.get("rect"))
		if area.size!=CANVAS or not Rect2(Vector2.ZERO,sizes[layer.path]).encloses(area):
			return {}
		used[layer.path]=true
		layers.append({"path":layer.path,"rect":area,"depth":int(layer.depth)})
	var gear: Variant = row.get("gear")
	var hand := _point(row.get("primary"))
	var other := _point(row.get("secondary"))
	if not gear is Dictionary or not gear.get("paths") is Array or gear.paths.size()!=TIERS.size() or not gear.get("segments") is Array or not _integer(gear.get("depth")) or _point(row.get("origin"))!=hand:
		return {}
	var tool_rect := _rect(gear.get("rect"))
	var grip := _point(gear.get("grip"))
	var edge := _point(gear.get("edge"))
	if tool_rect!=Rect2(Vector2.ZERO,GEAR_SIZE) or not grip.is_finite() or not edge.is_finite():
		return {}
	var dataset := "sword:%s:%d" % [view,index]
	var sample := {
		"valid":true,"family":"sword","direction":view,"dataset_id":dataset,"scale_height":DENSITY,
		"canvas":CANVAS,"pivot":PIVOT,"registration_offset":registration,"contact_native":hand+edge-grip,"layers":layers,
		"sockets":{"primary_hand":hand,"secondary_hand":other,"secondary_active":false},
		"tool":{"origin":hand,"rotation":0.0,"depth":int(gear.depth),"visible":visible},
	}
	var segments: Array[Dictionary] = []
	for segment: Variant in gear.segments:
		if not segment is Dictionary or not _integer(segment.get("depth_offset")):
			return {}
		segments.append({"rect":_rect(segment.get("rect")),"depth_offset":int(segment.depth_offset)})
	var equipment: Array[Dictionary] = []
	for path: Variant in gear.paths:
		if not sizes.has(path) or sizes[path]!=GEAR_SIZE:
			return {}
		used[path]=true
		var tool := {"valid":true,"dataset_id":dataset,"scale_height":DENSITY,"path":path,
			"rect":tool_rect,"grip_primary":grip,"grip_secondary":grip,"working_edge":edge}
		if not segments.is_empty():
			tool.segments=segments
		if not Render.prepare(sample,tool,Vector2(225.25,330.375),47.0).valid:
			return {}
		equipment.append(tool)
	return {"id":row.id,"sample":sample,"equipment":equipment}

func capture(view: String, tier: int) -> Dictionary:
	if not shapes.has(view) or tier<0 or tier>=TIERS.size():
		return {}
	var shape: Dictionary = shapes[view]
	return {"id":shape.id,"revision":shape.revision,"view":view,"tier":tier}

func contact_shape(profile: Dictionary) -> Dictionary:
	var view: Variant = profile.get("view")
	var tier: Variant = profile.get("tier")
	if not view is String or not tier is int or not profile.get("revision") is int or not shapes.has(view) or profile!=capture(view,tier):
		return {}
	return shapes[view].duplicate()

func evaluate(profile: Dictionary, origin: Vector2, kind: String, feet: Vector2) -> Dictionary:
	var shape := contact_shape(profile)
	if shape.is_empty():
		return {"valid":false,"hit":false,"impact_point":Vector2.INF}
	return Shape.evaluate(shape,origin,kind,feet)

func prepare(view: String, elapsed: float, feet: Vector2, height: float, tier: int) -> Dictionary:
	if not clips.has(view) or not is_finite(elapsed) or tier<0 or tier>=TIERS.size():
		return {"valid":false,"reason_code":"selected_source_unavailable"}
	var key := 0
	for index: int in range(STARTS.size()):
		if elapsed>=float(STARTS[index])/1000.0:
			key=index
	var row: Dictionary = clips[view][key]
	var pose := Render.prepare(row.sample,row.equipment[tier],feet,height)
	if pose.valid:
		pose.frame=key
	return pose

func texture(path: String) -> Texture2D:
	return textures.get(path) as Texture2D

func draw_pose(canvas: CanvasItem, pose: Dictionary, tint: Color) -> bool:
	return pose.get("valid",false) and Render.draw_commands(canvas,Render.resolve_commands(pose.commands,Callable(self,"texture")),tint)

