extends SceneTree
## Authoring metadata from the ACTUAL merged idle catalog; no runtime edits.
const Motion=preload("res://scripts/actor_motion_catalog.gd")
const OUT="res://assets/art/motion_v5/directions/neutral_context.json"
const MAP={"south":"down","south-east":"down_right","east":"right","north-east":"up_right","north":"up","north-west":"up_left","west":"left","south-west":"down_left"}

func _initialize() -> void:
	Motion.reload()
	var actor:=Motion.visual("hero")
	var result: Dictionary={"scope":"Exact merged production idle metadata for constant registration in directional dash authoring; not a pixel normalization", "directions":{},"sources":{}}
	for source: String in ["res://scripts/actor_motion_catalog.gd",Motion.MANIFEST_PATH,Motion.ACTIONS_PATH,Motion.REFINEMENTS_PATH]:
		result.sources[source]=FileAccess.get_sha256(source)
	for direction: String in MAP:
		var clip: Dictionary=actor.states.idle[str(MAP[direction])]
		var frame: Dictionary=clip.frames[0]
		var offset: Array=frame.get("registration_offset",[0,0])
		for idle_frame: Dictionary in clip.frames:
			if idle_frame.get("registration_offset",[0,0])!=offset:
				push_error("Idle is not constant in "+direction+"; refuse inferred registration"); quit(1); return
		var path:=str(frame.get("path",clip.get("path","")))
		result.directions[direction]={"motion_direction":str(MAP[direction]),"path":path,"source_sha256":FileAccess.get_sha256(path),"rect":frame.get("rect",[0,0,64,64]),"pivot":frame.get("pivot",actor.get("pivot",[32,60])),"registration_offset":offset,"scale_height":actor.get("scale_height",56)}
	var output:=FileAccess.open(OUT,FileAccess.WRITE)
	output.store_string(JSON.stringify(result,"\t")+"\n")
	output.close()
	print("PASS: inherited exact neutral metadata for8 directions "+JSON.stringify(result.directions))
	quit(0)
