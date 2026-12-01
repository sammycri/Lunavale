extends "res://scripts/main.gd"
## Presentation override only; all action/seed/contact transactions inherited.
const SeedBody=preload("res://scripts/review/seed_south_body01.gd")
var seed_review_enabled:=false
var seed_body: RefCounted
var seed_review_errors: Array[String]=[]
var seed_review_draws:=0

func _ready() -> void:
	super._ready()
	if seed_review_enabled:
		seed_body=SeedBody.new()
		if not seed_body.configure(Callable(art,"motion_texture")):seed_review_errors.append("body_only_source_unavailable")

func seed_review_pose(phase: float,feet: Vector2,height: float=47.0) -> Dictionary:
	if not seed_review_enabled or seed_body==null:return {}
	return seed_body.prepare(phase,feet,height)

func draw_character(id: String,at: Vector2,direction: Vector2,state: String,phase: float,height: float=47.0,tint: Color=Color.WHITE,equipment_kind: String="",tier: int=0,action_target: Vector2=Vector2.INF) -> void:
	if seed_review_enabled and id=="hero" and equipment_kind=="seed" and actor_direction(direction)=="down":
		if seed_body==null or not seed_body.draw(self,phase,at,height,tint):
			if not seed_review_errors.has("body_only_draw_failed"):seed_review_errors.append("body_only_draw_failed")
		else:seed_review_draws+=1
		return
	super.draw_character(id,at,direction,state,phase,height,tint,equipment_kind,tier,action_target)
