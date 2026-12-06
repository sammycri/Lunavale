extends "res://tests/fixtures/festival_campaign.gd"

var actor := ""
var heading := Vector2.DOWN
var figure_walking := false
const FOOT := Vector2(80, 96)

func available_npcs() -> Array:
	return [{"id": actor}] if not actor.is_empty() else super.available_npcs()

func setup_actor(id: String) -> void:
	actor = id
	ui.modal = false
	_prepare_region_actors()

func step_actor(v: Vector2, move: bool) -> void:
	ui.modal = false
	heading = v
	figure_walking = move
	npc_states.clear()
	npc_states[actor] = {"pos":FOOT, "area":world.region, "facing":v, "moving":move, "distance":13.0 if move else 0.0, "time":.27}
	resident_stride.update(npc_states, world.region, 1.0/60, actor_direction)
	_update_celia_walking_pose(1.0/60)
	_update_bento_motion(npc_states.get("bento",{}), 1.0/60)

func _draw() -> void:
	if actor.is_empty():return
	draw_rect(Rect2(Vector2.ZERO, Vector2(160,128)), Color("162837"))
	draw_character(actor, FOOT, heading, "walk" if figure_walking else "idle", .27, 52 if actor in ["rony","clovis"] else 48)
