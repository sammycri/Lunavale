extends RefCounted
## Repeated idle pixels/identical tool tiers are a LOGICAL fixture only. They
## cannot approve a body pose, palette tier, visibility choice or animation.
const Family=preload("res://scripts/review/mining_family.gd")
const Work=preload("res://scripts/work_intent.gd")
const TOOL:="res://assets/art/action_v5/equipment/pickaxe_short_tail01/east.png"
static var _pixel_cache: Dictionary={}
static func _pixel_hash(path: String) -> String:
	# Fixture provenance only, not an independent pixel-identity oracle. The
	# dedicated source-integrity test supplies literal RGBA buffers separately.
	if not _pixel_cache.has(path):
		var result:=Family.canonical_texture_hash(load(path))
		_pixel_cache[path]=str(result.get("sha256","")) if result.valid else ""
	return str(_pixel_cache[path])
static func build() -> Dictionary:
	var raw: Dictionary={"schema_version":1,"family_id":"synthetic_logical_family_only","review_status":"pending",
		"scope":"Synthetic repeated idle bodies and shared starter PNG in all four tiers. Logical tests only; not artistic acceptance.","directions":{},"equipment":{},"source_hashes":{TOOL:FileAccess.get_sha256(TOOL)},"source_pixel_hashes":{TOOL:_pixel_hash(TOOL)}}
	for tier: String in Family.TIERS: raw.equipment[tier]={}
	for index: int in range(8):
		var direction: String=Family.DIRECTIONS[index]
		var body: String="res://assets/art/motion_v3/hero/idle/"+direction+"/00.png"
		raw.source_hashes[body]=FileAccess.get_sha256(body)
		raw.source_pixel_hashes[body]=_pixel_hash(body)
		var southern: bool=direction in ["down_right","down","down_left"]
		var starts: Array=[0.0,0.150,0.190,0.230,0.400] if southern else [0.0,0.100,0.140,0.180,0.400]
		var contact: float=0.190 if southern else 0.140
		var dataset: String="synthetic_logical_"+direction
		var view_id: String=direction+"_canonical_east"
		var frames: Array=[]
		for key: int in range(5):
			frames.append({"start_phase":float(starts[key])/0.475,"layers":[{"path":body,"rect":[0,0,64,64],"depth":0}],
				"sockets":{"primary_hand":[41,42],"secondary_hand":[41,34],"secondary_active":true},
				"tool":{"view_id":view_id,"origin":[41,42],"rotation":0.0,"depth":10,"visible":true}})
		var contact_native: Vector2=Vector2(32,60)+(Vector2(Work.DIRECTIONS[index])*25.0-Vector2(0,12))*56.0/47.0
		raw.directions[direction]={"duration_seconds":0.475,"contact_seconds":contact,"clip":{"revision":1,"dataset_id":dataset,"review_status":"pending","rigid_trajectory":"","contact_phase":contact/0.475,"contact_frame":2,"canvas":[64,64],"pivot":[32,60],"registration_offset":[0,0],"scale_height":56,"contact_native":[contact_native.x,contact_native.y],"frames":frames}}
		for tier: String in Family.TIERS:
			raw.equipment[tier][view_id]={"id":"synthetic_"+tier+"_"+view_id,"dataset_id":dataset,"review_status":"pending","path":TOOL,"rect":[0,0,40,56],"grip_primary":[14,32],"grip_secondary":[14,24],"working_edge":[24,9],"working_polygon":[],"scale_height":56,"segments":[{"rect":[0,0,40,33],"depth_offset":0},{"rect":[0,33,40,23],"depth_offset":-20}]}
	return raw
