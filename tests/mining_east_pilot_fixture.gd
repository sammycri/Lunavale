extends RefCounted
## Synthetic geometry fixture for clock/dispatcher tests only. Five repeated
## idle rasters are NOT mining keyposes, palm certification or artistic approval.
const Pilot=preload("res://scripts/review/mining_east_pilot.gd")
const BODY:="res://assets/art/motion_v3/hero/idle/right/00.png"
const TOOL:="res://assets/art/action_v5/equipment/pickaxe_short_tail01/east.png"

static func build() -> Dictionary:
	var dataset:="BL01105_synthetic_clock_geometry_only"
	var frames: Array=[]
	for index: int in range(5):
		frames.append({"start_phase":float(Pilot.KEY_STARTS[index])/Pilot.DURATION_SECONDS,
			"synthetic_key":index,"layers":[{"path":BODY,"rect":[0,0,64,64],"depth":0}],
			"sockets":{"primary_hand":[41,42],"secondary_hand":[41,34],"secondary_active":true},
			"tool":{"view_id":"canonical_east","visible":true,"origin":[41,42],"rotation":0.0,"depth":10}})
	var contact:=Vector2(32,60)+Vector2(25,-12)*56.0/47.0
	var clip: Dictionary={"revision":1,"dataset_id":dataset,"review_status":"pending","rigid_trajectory":"",
		"contact_phase":Pilot.CONTACT_SECONDS/Pilot.DURATION_SECONDS,"contact_frame":2,
		"canvas":[64,64],"pivot":[32,60],"registration_offset":[0,0],"scale_height":56,
		"contact_native":[contact.x,contact.y],"frames":frames}
	var tool: Dictionary={"id":"synthetic_clock_short_east","dataset_id":dataset,"path":TOOL,"rect":[0,0,40,56],
		"grip_primary":[14,32],"grip_secondary":[14,24],"working_edge":[24,9],"working_polygon":[],"scale_height":56,
		"segments":[{"rect":[0,0,40,33],"depth_offset":0},{"rect":[0,33,40,23],"depth_offset":-20}]}
	return {"schema_version":1,"pilot_id":dataset,"duration_seconds":Pilot.DURATION_SECONDS,"contact_seconds":Pilot.CONTACT_SECONDS,
		"clip":clip,"equipment":{"starter":{"canonical_east":tool}},
		"source_hashes":{BODY:FileAccess.get_sha256(BODY),TOOL:FileAccess.get_sha256(TOOL)},
		"scope":"Synthetic repeated idle raster and numeric sockets only. No animation, anatomical palm, fluency or mining art approval."}
