extends "res://tests/review_main_mining_joint_all_tiers_notice01.gd"

func _mining_uses_feedback_layout() -> bool:
	return _sword_feedback_layout != null and started and ui.hud.visible and world.region == "mine" 		and not enemies.is_empty() and (tool == 3 or active_work_intent.get("family") == "pickaxe")

func combat_feedback_visible() -> bool:
	return super.combat_feedback_visible() or _mining_uses_feedback_layout()

func prepare_combat_feedback(motion: Dictionary, visual: Dictionary) -> Dictionary:
	var enemy_visuals := super.prepare_combat_feedback(motion, visual)
	if not _mining_uses_feedback_layout():
		return enemy_visuals
	for bounds: Rect2 in _joint_reward_pickaxe_bounds(motion):
		_sword_feedback_layout.block(_sword_feedback_layout.screen(bounds))
	for mark: Dictionary in contact_marks:
		if mark.kind == "mineral":
			_sword_feedback_layout.block(_sword_feedback_layout.screen(Rect2(mark.position - Vector2(6, 6), Vector2(12, 8))))
	_sword_feedback_layout.seal_blockers()
	return enemy_visuals
