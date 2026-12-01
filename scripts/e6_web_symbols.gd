extends RefCounted
## Adds the game's direction glyphs to the original UI and world fonts.

const SYMBOLS: FontFile = preload("res://assets/fonts/lunavale_symbols.ttf")

static func install() -> void:
	_append_symbols(ThemeDB.fallback_font)
	for theme: Theme in [ThemeDB.get_default_theme(), ThemeDB.get_project_theme()]:
		if theme == null:
			continue
		_append_symbols(theme.default_font)
		for theme_type: StringName in theme.get_font_type_list():
			for font_name: StringName in theme.get_font_list(theme_type):
				_append_symbols(theme.get_font(font_name, theme_type))

static func _append_symbols(font: Font) -> void:
	if font == null or font == SYMBOLS or SYMBOLS in font.fallbacks:
		return
	var available := font.fallbacks
	available.append(SYMBOLS)
	font.fallbacks = available
