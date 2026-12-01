extends "res://tests/test_combat_feedback_layout02_pair03.gd"
## Only occupancy changes. Layout02 still owns every anchor and fallback.

class OccupiedLayout:
	extends "res://scripts/review/combat_feedback_layout02.gd"

	var read_enemy_bounds: Callable
	var enemy_occupancy: Dictionary = {}

	func _init(reader: Callable) -> void:
		read_enemy_bounds = reader

	func seal_blockers() -> void:
		enemy_occupancy.clear()
		var world_bounds: Dictionary = read_enemy_bounds.call()
		for id: String in world_bounds:
			var visible: Rect2 = screen(world_bounds[id])
			if visible.has_area() and visible.grow(MARGIN).intersects(safe):
				enemy_occupancy[id] = visible
				block(visible)
		super.seal_blockers()

	func snapshot() -> Dictionary:
		var data: Dictionary = super.snapshot()
		data["enemy_occupancy"] = enemy_occupancy.duplicate(true)
		return data

func setup() -> bool:
	if not await super.setup():
		return false
	main._combat_feedback = OccupiedLayout.new(Callable(self,"enemy_world_bounds"))
	return check(main._combat_feedback is OccupiedLayout,"Private feedback uses all visible enemy silhouettes")

func enemy_world_bounds() -> Dictionary:
	var result: Dictionary = {}
	for enemy: Dictionary in main.enemies:
		var frame: String = "crystal_crab" if enemy.kind == "machine" else str(enemy.kind)
		var height: float = 72.0 if enemy.kind == "guardian" else 36.0
		var animation_time: float = main.elapsed + posmod(str(enemy.id).hash(),13) if enemy.kind == "bat" else float(enemy.get("anim_time",0.0))
		result[str(enemy.id)] = main._feedback_enemy_bounds(frame,enemy.pos,animation_time,bool(enemy.get("moving",false)),height)
	return result

func check_feedback_frame(layout: Dictionary, state: Dictionary, stage: String) -> void:
	super.check_feedback_frame(layout,state,stage)
	if not check(layout.has("enemy_occupancy"),"Native frame records enemy occupancy before the first overlay"):
		return
	var occupancy: Dictionary = layout.enemy_occupancy
	check(occupancy.size() == layout.bars.size(),"Every on-screen actor reserves its own opaque silhouette")
	for id: String in layout.bars:
		var bar: Dictionary = layout.bars[id]
		check(occupancy.get(id,Rect2()) == bar.enemy,"Reserved silhouette matches the actual bar's renderer frame and placement")
