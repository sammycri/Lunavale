extends "res://tests/playtest_mining_family_v3.gd"
## Tier selection is local to the parent's exclusive review campaign slot.
## An active gesture already owns its tier; selection affects the next capture.
const REVIEW_KEYS=[KEY_F1,KEY_F2,KEY_F3,KEY_F4]
const REVIEW_NAMES=["Inicial","Cobre","Ferro","Lunar"]
var review_held: Dictionary={}
var review_label: Label

func _start() -> void:
	await super._start()
	if closing or not is_instance_valid(main) or not is_instance_valid(game):return
	if owned_save.is_empty() or str(game.save_override)!=owned_save:return
	frozen["res://tests/playtest_mining_family_v3_tiers.gd"]=FileAccess.get_sha256("res://tests/playtest_mining_family_v3_tiers.gd")
	frozen["res://tools/review-mining-tiers-v3.ps1"]=FileAccess.get_sha256("res://tools/review-mining-tiers-v3.ps1")
	var layer:=CanvasLayer.new();layer.layer=100;main.add_child(layer)
	review_label=Label.new();review_label.position=Vector2(12,496)
	review_label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	review_label.add_theme_font_size_override("font_size",12);layer.add_child(review_label)
	_update_tier_label()
	session_scope+=" F1-F4 change actual equipment only inside this exclusive campaign slot; next captured gesture, body 47 px, no family/publication approval."

func _update_tier_label() -> void:
	if is_instance_valid(review_label):review_label.text="F1 Inicial | F2 Cobre | F3 Ferro | F4 Lunar · próximo gesto · corpo 47 px · selecionada: "+REVIEW_NAMES[clampi(int(game.equipment),0,3)]

func _observe() -> void:
	super._observe()
	if closing or not is_instance_valid(main) or not is_instance_valid(game):return
	for tier: int in range(REVIEW_KEYS.size()):
		var key: int=REVIEW_KEYS[tier]
		var pressed: bool=Input.is_physical_key_pressed(key)
		var edge: bool=pressed and not bool(review_held.get(key,false))
		review_held[key]=pressed
		if not edge:continue
		if not main.started or not is_instance_valid(main.ui) or main.ui.modal or not DisplayServer.window_is_focused():continue
		if owned_save.is_empty() or str(game.save_override)!=owned_save:continue
		game.equipment=tier
	_update_tier_label()
