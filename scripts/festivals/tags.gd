extends RefCounted
## Material buttons. The nine sections keep the punched corners intact across
## text sizes and mobile panels. Share the immutable skin across controls.
const Art = preload("res://scripts/festivals/illustrations.gd")
static var _skins: Dictionary[String, StyleBox] = {}


static func skin(lit:bool) -> StyleBox:
	var key := "memory_selected" if lit else "memory_tag"
	if not _skins.has(key):
		var style := StyleBoxTexture.new()
		style.texture = Art.texture(key)
		for side in [SIDE_TOP,SIDE_BOTTOM,SIDE_LEFT,SIDE_RIGHT]:
			# Retain the chamfer and perimeter. No intrinsic minimum size.
			style.set_texture_margin(side,8.0 if side in [SIDE_TOP,SIDE_BOTTOM] else 11.0)
			style.set_content_margin(side,0.0)
		_skins[key]=style
	return _skins[key]


static func apply(button: Button, chosen: bool) -> void:
	for key in ["normal","hover","pressed","hover_pressed"]:
		button.add_theme_stylebox_override(key,skin(chosen))
	button.add_theme_stylebox_override("focus",StyleBoxEmpty.new())
	var fg:= Color("fff1d4") if chosen else Color("342319")
	for key in ["font_color","font_pressed_color","font_hover_color","font_focus_color"]:
		button.add_theme_color_override(key,fg)
