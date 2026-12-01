extends "res://scripts/review/main_melee_feedback_family01.gd"
## Read-only observation at the normal draw and contact boundaries.
var family_probe_draw: Dictionary = {}
var family_probe_enemy: Dictionary = {}

func family_snapshot(at: Vector2 = Vector2.INF, height: float = 47.0) -> Dictionary:
	var view: String = actor_direction(sword_facing)
	var snapshot: Dictionary = sword_review_snapshot(at,height) if view == "right" else sword_s_snapshot(at,height)
	snapshot.view = view
	return snapshot

func family_draw_count(view: String) -> int:
	return sword_review_draws if view == "right" else sword_s_draws

func draw_character(id: String, at: Vector2, direction: Vector2, state: String, phase: float, height: float = 47.0, tint: Color = Color.WHITE, equipment_kind: String = "", tier: int = 0, action_target: Vector2 = Vector2.INF) -> void:
	var selected: bool = id == "hero" and equipment_kind == "sword" and sword_active
	var view: String = actor_direction(direction)
	var before: int = family_draw_count(view)
	var snapshot: Dictionary = family_snapshot(at,height) if selected else {}
	super.draw_character(id,at,direction,state,phase,height,tint,equipment_kind,tier,action_target)
	if not selected:
		return
	var gear_paths: Array[String] = []
	for command: Dictionary in snapshot.pose.get("commands",[]):
		if command.kind == "equipment" and not gear_paths.has(command.path):
			gear_paths.append(command.path)
	family_probe_draw = {
		"view":view, "tier":tier, "frame":snapshot.frame, "tint":tint,
		"draws":family_draw_count(view)-before, "gear_paths":gear_paths,
	}

func draw_actor(id: String, at: Vector2, direction: Vector2, time: float, moving: bool, height: float, tint: Color = Color.WHITE) -> void:
	super.draw_actor(id,at,direction,time,moving,height,tint)
	if id not in ["slime","bat","crystal_crab","guardian"]:
		return
	var catalog: Script = art.actor_catalog(id)
	var data: Dictionary = catalog.visual(id)
	var cardinal: String = "left" if direction.x < 0 else "right"
	if absf(direction.y) >= absf(direction.x):
		cardinal = "up" if direction.y < 0 else "down"
	var frame: int = catalog.animation_frame(id,cardinal,time,moving)
	var size: Vector2 = catalog.draw_size(id,frame,height)
	var pivot := Vector2(size.x/2.0,size.y)
	if data.has("pivots"):
		var source_pivot: Array = data.pivots[frame]
		pivot = Vector2(source_pivot[0],source_pivot[1])*height/float(data.source_height)
	var src: Rect2i = catalog.frame_rect(id,frame)
	var dest := Rect2((at-pivot).round(),size.round())
	family_probe_enemy = {
		"id":id, "frame":frame, "at":[at.x,at.y], "tint":tint, "path":str(data.path),
		"src":[src.position.x,src.position.y,src.size.x,src.size.y],
		"dest":[dest.position.x,dest.position.y,dest.size.x,dest.size.y],
	}

