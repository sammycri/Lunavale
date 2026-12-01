extends SceneTree
## API regressions for reviewed per-direction idle selection. This does not
## infer whether art is neutral; the actual inspection is recorded separately.
const Catalog = preload("res://scripts/npc_visual_catalog.gd")
const Content = preload("res://scripts/content.gd")
var failures: Array[String] = []
var checks := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(condition: bool, message: String) -> void:
	checks+=1
	if not condition: failures.append(message)

func _run() -> void:
	var inspected:=0
	for npc: Dictionary in Content.NPCS:
		if npc.id=="rony": continue
		inspected+=1
		var data: Dictionary=Catalog.visual(npc.id)
		_check(data.get("idle_frames",{}).size()==4,"Four explicit reviewed idle indices: "+str(npc.id))
		_check(data.direction_frames.size()==4,"Do not claim new directional artwork: "+str(npc.id))
		for direction: String in ["down","up","left","right"]:
			var index:=Catalog.idle_index(npc.id,direction)
			_check(index in Catalog.frame_indices(npc.id,direction),"Rest pose belongs to the requested direction: %s/%s"%[npc.id,direction])
			_check(Catalog.animation_frame(npc.id,direction,2.0,false)==index,"Controller animation uses reviewed idle: %s/%s"%[npc.id,direction])
			_check(Catalog.animation_frame(npc.id,direction,37.0,false)==index,"Standing cannot freeze at a timed walk pose: %s/%s"%[npc.id,direction])
			var size:=Catalog.draw_size(npc.id,index,47)
			var source:=Catalog.frame_rect(npc.id,index)
			_check(is_equal_approx(size.y/source.size.y,47.0/float(data.source_height)),"Rest keeps the same body source scale: %s/%s"%[npc.id,direction])
	_check(inspected==23,"Exactly 23 NPC sheets were audited")
	_check(Catalog.visual("clovis").idle_quality=="closest_existing_walk_pose","Clovis's missing standing art is explicit")
	_check(Catalog.visual("ines").idle_quality=="short_step_pose","Ines's imperfect stance is explicit")
	_check(Catalog.idle_index("missing")==0,"Missing idle is safe")
	for failure: String in failures: push_error(failure)
	print(("PASS" if failures.is_empty() else "FAIL")+": %d reviewed NPC idle contracts; 23 existing four-direction sheets, honest quality metadata, fixed scale."%checks)
	quit(0 if failures.is_empty() else 1)
