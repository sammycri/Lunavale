extends "res://scripts/world_expansion.gd"

const FestivalStage = preload("res://scripts/festivals/stage.gd")
var festival_stage := FestivalStage.new()


func configure(next_region: String, next_floor: int = 1, is_endless: bool = false) -> void:
	super.configure(next_region, next_floor, is_endless)
	install_festival()

func install_festival() -> void:
	festival_stage.install(self)


func festival_target(hero_foot: Vector2, day: int, minutes: float) -> Dictionary:
	return festival_stage.target(self,hero_foot,day,minutes)


func refresh_festival() -> void:
	festival_stage.refresh()
	queue_redraw()


func _draw() -> void:
	super._draw()
	festival_stage.draw_floor(self)


func draw_furnishing(canvas: CanvasItem, kind: String, at: Vector2) -> void:
	if kind.begins_with(FestivalStage.PREFIX):
		festival_stage.draw_prop(canvas, kind, at)
	else:
		super.draw_furnishing(canvas, kind, at)


func festival_pointer_hit(place: Dictionary, point: Vector2) -> bool:
	return festival_stage.pointer_hit(place,point)
