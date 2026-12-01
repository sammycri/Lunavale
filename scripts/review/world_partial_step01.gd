extends "res://scripts/world.gd"
## Opt-in simulation backend. Production World is not modified.
## Collision predicates, geometry, resources and portals remain inherited.
const PartialStep = preload("res://scripts/review/partial_step_motion01.gd")
func move_actor(p: Vector2, movement: Vector2) -> Vector2:
 return PartialStep.move(p, movement, Callable(self, "walkable"))
func original_move_actor(p: Vector2, movement: Vector2) -> Vector2:
 return super.move_actor(p, movement)
