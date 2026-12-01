extends SceneTree

const WebSymbols := preload("res://scripts/e6_web_symbols.gd")
const ARROWS := "←↑→↓↔↕↖↗↘↙"

func _initialize() -> void:
	_check_fonts.call_deferred()

func _check_fonts() -> void:
	var sample := Label.new()
	sample.theme = Theme.new()
	root.add_child(sample)
	var original_world := ThemeDB.fallback_font
	var original_ui := sample.get_theme_font("font")
	var text := "A Fazenda do Recomeço · Pedra Clara"
	var world_size := original_world.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14)
	var ui_size := original_ui.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16)
	var failures: Array[String] = []
	WebSymbols.install()
	WebSymbols.install()
	if original_world != ThemeDB.fallback_font or original_ui != sample.get_theme_font("font"):
		failures.append("A instalação trocou uma fonte original.")
	if world_size != original_world.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14) \
			or ui_size != original_ui.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16):
		failures.append("A instalação mudou as métricas do texto original.")
	for font: Font in [ThemeDB.fallback_font, sample.get_theme_font("font")]:
		if font.fallbacks.count(WebSymbols.SYMBOLS) != 1:
			failures.append("A fonte não contém exatamente uma entrada do fallback.")
		for codepoint: String in ARROWS:
			var glyph := codepoint.unicode_at(0)
			if not WebSymbols.SYMBOLS.has_char(glyph) or not font.has_char(glyph):
				failures.append("Seta indisponível: " + codepoint)
			var glyph_size := WebSymbols.SYMBOLS.get_string_size(codepoint, HORIZONTAL_ALIGNMENT_LEFT, -1, 14)
			if glyph_size.x < 8.0 or glyph_size.x > 14.0:
				failures.append("Largura fora da placa: %s/%s" % [codepoint, glyph_size.x])
	for failure: String in failures:
		push_error(failure)
	print("%s: dez setas, duas fontes originais e métricas de texto preservadas." % ["PASS" if failures.is_empty() else "FAIL"])
	quit(0 if failures.is_empty() else 1)
