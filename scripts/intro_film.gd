extends Control
## One transport for the film, subtitles, foley and original score.
signal finished(skipped: bool)

const FilmLayers := preload("res://scripts/intro_film_layers.gd")
const TitleLandscape := preload("res://scripts/title_landscape.gd")
const PAINTING_SIZE := Vector2(768,432)
const PLATES := {
	"yard": "res://assets/art/opening/yard.png",
	"traveler": "res://assets/art/opening/traveler.png",
	"modem": "res://assets/art/opening/modem.png",
	"learning": "res://assets/art/opening/learning.png",
	"study": "res://assets/art/opening/study.png",
	"loss": "res://assets/art/opening/loss.png",
	"first_game": "res://assets/art/opening/first_game.png",
	"last_box": "res://assets/art/opening/last_box.png",
	"departure": "res://assets/art/opening/departure.png",
	"message": "res://assets/art/opening/message.png",
	"childhood": "res://assets/art/opening/childhood.png",
	"city": "res://assets/art/opening/city.png",
	"absence": "res://assets/art/opening/absence.png",
	"window": "res://assets/art/opening/valley_title.png",
	"bridge": "res://assets/art/opening/journey.png",
	"return": "res://assets/art/opening/return.png"
}
# Optical centers inside each painting; zoom 1 keeps its full composition.
const SHOTS := [
	{"cue":"table","plate":"childhood","seconds":8.0,"lead":0.9,"a":Vector2(0.48,0.5),"b":Vector2(0.49,0.47),"zoom":Vector2(1,1.1),
	 "line":"Há muitos anos... Meu pai herdou de um tio um computador antigo.|Pra nós, lá no campo, era coisa de outro mundo."},
	{"cue":"cables","plate":"childhood","seconds":7.0,"lead":0.55,"a":Vector2(0.5,0.5),"b":Vector2(0.68,0.52),"zoom":Vector2(1.11,1.24),
	 "line":"Levamos horas para fazer a tela acender.|Cada vez que achávamos que ia ligar, faltava um cabo."},
	{"cue":"space","plate":"first_game","seconds":8.0,"lead":0.7,"a":Vector2(0.51,0.68),"b":Vector2(0.53,0.52),"zoom":Vector2(1.25,1.13),
	 "line":"Até que a tela acendeu. Fomos mexendo aqui e ali.|Alguém tinha deixado um joguinho instalado."},
	{"cue":"jump","plate":"first_game","seconds":7.0,"lead":0.9,"a":Vector2(0.51,0.42),"b":Vector2(0.54,0.45),"zoom":Vector2(1.35,1.19),
	 "line":"Era só apertar uma tecla para o bonequinho saltar.|Meu pai errou o pulo. Eu pedi para tentar também."},
	{"cue":"outside","plate":"yard","seconds":8.0,"lead":0.55,"a":Vector2(0.5,0.5),"b":Vector2(0.43,0.5),"zoom":Vector2(1,1.09),
	 "line":"Meus amigos me chamavam do quintal. “Já vou!”, eu gritava.|E eu ficava ali no computador. Sempre cabia mais uma partida."},
	{"cue":"wonder","plate":"yard","seconds":7.0,"lead":0.55,"a":Vector2(0.68,0.46),"b":Vector2(0.73,0.48),"zoom":Vector2(1.21,1.29),
	 "line":"Depois, jogar já não bastava. Quem fazia o bonequinho pular?|O que mais dava pra fazer ali?"},
	{"cue":"stranger","plate":"traveler","seconds":8.0,"lead":0.55,"a":Vector2(0.5,0.5),"b":Vector2(0.52,0.49),"zoom":Vector2(1,1.08),
	 "line":"Um dia, puxei conversa com um viajante que passava pela vila.|Quando dei por mim, já estava contando do computador."},
	{"cue":"world","plate":"traveler","seconds":7.0,"lead":0.35,"top_caption":true,"a":Vector2(0.52,0.50),"b":Vector2(0.55,0.55),"zoom":Vector2(1.12,1.24),
	 "line":"Ele desenhou a ligação no verso de um envelope.|“Com a internet, dá pra conhecer o mundo sem sair de casa.”"},
	{"cue":"dial","plate":"modem","seconds":19.0,"lead":0.70,"listen":Vector2(6.45,11.50),"top_caption":true,"a":Vector2(0.50,0.5),"b":Vector2(0.64,0.53),"zoom":Vector2(1,1.19),
	 "line":"Meu pai seguiu o desenho. Tirou o cabo do telefone e ligou no modem do computador.|Ainda hoje sinto saudade desse barulho."},
	{"cue":"learning","plate":"learning","seconds":8.0,"lead":0.55,"top_caption":true,"a":Vector2(0.5,0.5),"b":Vector2(0.59,0.52),"zoom":Vector2(1,1.12),
	 "line":"Na internet, aprendi com gente de longe e comecei a criar.|Consegui fazer a casinha do meu caderno aparecer na tela."},
	{"cue":"sunday","plate":"departure","seconds":8.0,"lead":0.5,"a":Vector2(0.5,0.5),"b":Vector2(0.55,0.48),"zoom":Vector2(1,1.1),
	 "line":"Cresci. Para estudar e tentar trabalhar com tecnologia, tive que ir para a cidade grande.|Prometi ligar todo domingo."},
	{"cue":"notebooks","plate":"study","seconds":7.0,"lead":0.55,"a":Vector2(0.5,0.5),"b":Vector2(0.51,0.5),"zoom":Vector2(1,1.11),
	 "line":"De dia eu estudava. À noite, fazia meus projetos.|Foram alguns dos melhores anos da minha vida."},
	{"cue":"portrait","plate":"loss","seconds":9.0,"lead":0.85,"a":Vector2(0.5,0.5),"b":Vector2(0.69,0.53),"zoom":Vector2(1,1.14),
	 "line":"E foram os mais difíceis. Foi nessa época que perdi meus pais.|Às vezes acontecia uma coisa boa e eu ainda pensava em ligar."},
	{"cue":"curtain","plate":"city","seconds":8.0,"lead":0.45,"a":Vector2(0.5,0.5),"b":Vector2(0.62,0.44),"zoom":Vector2(1,1.13),
	 "line":"Continuei criando. Ali no palco, achei que o mundo nunca tinha visto nada igual.|Era a minha inteligência artificial."},
	{"cue":"demo","plate":"city","seconds":8.0,"lead":0.55,"a":Vector2(0.52,0.36),"b":Vector2(0.55,0.38),"zoom":Vector2(1.41,1.31),
	 "line":"Ensinei a máquina a corrigir seus erros e a melhorar sozinha.|Logo ela melhorava o nosso jeito de trabalhar."},
	{"cue":"call","plate":"city","seconds":7.0,"lead":0.45,"a":Vector2(0.73,0.48),"b":Vector2(0.7,0.48),"zoom":Vector2(1.36,1.27),
	 "line":"Por muito tempo, ela me trouxe dinheiro e bons contatos.|Meu telefone não parava de tocar."},
	{"cue":"client","plate":"absence","seconds":8.0,"lead":0.6,"a":Vector2(0.42,0.44),"b":Vector2(0.36,0.45),"zoom":Vector2(1.38,1.29),
	 "line":"O primeiro cliente que me dispensou fez questão de agradecer.|Ia usar o meu programa para continuar o trabalho."},
	{"cue":"chair","plate":"absence","seconds":9.0,"lead":0.9,"a":Vector2(0.53,0.49),"b":Vector2(0.5,0.5),"zoom":Vector2(1.03,1),
	 "line":"Continuei chegando cedo ao escritório. Puxava a mesma cadeira, abria a mesma tela.|Passei uma manhã inteira sem apertar uma tecla."},
	{"cue":"redundant","plate":"absence","seconds":7.0,"lead":0.55,"a":Vector2(0.49,0.52),"b":Vector2(0.45,0.56),"zoom":Vector2(1.15,1.21),
	 "line":"Ela tinha ficado tão boa no que fazia que já não precisava de mim.|E os clientes também não."},
	{"cue":"badge","plate":"last_box","seconds":8.0,"lead":0.95,"top_caption":true,"a":Vector2(0.49,0.5),"b":Vector2(0.59,0.62),"zoom":Vector2(1,1.24),
	 "line":"Perdi o último contrato. Vendi o que pude.|Sem dinheiro nem trabalho, fiquei sentado sem saber o que fazer."},
	{"cue":"neighbor","plate":"message","seconds":7.0,"lead":0.55,"a":Vector2(0.5,0.5),"b":Vector2(0.51,0.5),"zoom":Vector2(1,1.06),
	 "line":"Recebi uma mensagem de dona Célia, nossa vizinha.|Ela sempre foi uma segunda mãe pra mim."},
	{"cue":"key","plate":"message","seconds":8.0,"lead":0.55,"a":Vector2(0.53,0.5),"b":Vector2(0.54,0.51),"zoom":Vector2(1.09,1.12),
	 "line":"“A chave continua no mesmo lugar.|Não precisa explicar nada, só volta pra casa”."},
	{"cue":"glass","plate":"window","seconds":9.0,"lead":0.9,"a":Vector2(0.345,0.325),"b":Vector2(0.52,0.565),"zoom":Vector2(1.55,1.98),
	 "line":"Na viagem, tentei responder. Escrevi que estava tudo bem, mas não tive coragem de enviar.|Achei melhor só ir."},
	{"cue":"boards","plate":"bridge","seconds":8.0,"lead":0.7,"a":Vector2(0.43,0.49),"b":Vector2(0.53,0.49),"zoom":Vector2(1.13,1.03),
	 "line":"Ali estava a ponte. Uma tábua bateu debaixo do meu sapato.|O caminho de casa ia me devolvendo as lembranças."},
	{"cue":"gate","plate":"return","seconds":8.0,"lead":0.75,"a":Vector2(0.48,0.5),"b":Vector2(0.42,0.52),"zoom":Vector2(1,1.12),
	 "line":"“Só até eu encontrar outro caminho.”|Repeti isso na porteira, como se alguém tivesse perguntado."},
	{"cue":"threshold","plate":"return","seconds":9.0,"lead":1.05,"a":Vector2(0.6,0.49),"b":Vector2(0.66,0.51),"zoom":Vector2(1.2,1.3),
	 "line":"Achei a chave no lugar de sempre. Tinha ensaiado uma explicação a viagem inteira.|Na frente de casa, só quis entrar."},
]
const LIGHT_BY_PLATE := {"childhood": 0, "city": 2, "absence": 4, "bridge": 6, "return": 7}
# Cuts inside the screen/hand sequence stay sharp. Ellipses in time,
# and the decision to go home, have room for a short dip to black.
const DISSOLVE_SECONDS := {
	"table": 1.0, "outside": 0.34, "stranger": 0.45, "learning": 0.32, "portrait": 0.90, "sunday": 0.45, "curtain": 0.28, "badge": 0.62,
	"key": 0.26, "glass": 0.74, "gate": 0.31
}
const SCORE := "res://assets/audio/opening/tema_do_regresso.ogg"
const AMBIENCE := "res://assets/audio/opening/sons_do_regresso.ogg"
const INK := Color("#101c22")
const PAPER := Color("#fff1d7")
const GOLD := Color("#e4bf76")

## Used by the standalone film recorder. The playable cut always includes transport controls.
var presentation_only := false
var shot_index := 0
var shot_time := 0.0
var playback_paused := false
var confirming_skip := false
var reduced_motion := false
var text_scale := 1.0
var high_contrast := false
var _insets := Vector4.ZERO
var _ended := false
var _fallback_texture: Texture2D
var _fallback_plate := ""
var _layers := FilmLayers.new()
var _light := ShaderMaterial.new()
var _shade := GradientTexture2D.new()
var _music_level := 0.5
var _effects_level := 0.65
var _score := AudioStreamPlayer.new()
var _ambience := AudioStreamPlayer.new()
var _caption := Label.new()
var _controls := HBoxContainer.new()
var _pause: Button
var _next: Button
var _skip: Button
var _veil := ColorRect.new()
var _dialog := PanelContainer.new()
var _cancel: Button
var _confirm: Button
var _question := Label.new()
var _screen := Rect2()
var _footer_y := 0.0
var _caption_at_top := false
var _caption_parts := PackedStringArray()
var _full_caption := ""
var _caption_boundary := 0.0
var _split_captions := false
var _second_caption := false
var _duration := 0.0

func _ready() -> void:
	name = "IntroFilm"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_light.shader = preload("res://scripts/intro_film_light.gdshader")
	material = _light
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0,0.35,0.70,1.0])
	gradient.colors = PackedColorArray([Color(0.035,0.065,0.08,0.0),Color(0.035,0.065,0.08,0.12),Color(0.035,0.065,0.08,0.48),Color(0.035,0.065,0.08,0.94)])
	_shade.width = 2
	_shade.height = 256
	_shade.fill_from = Vector2.ZERO
	_shade.fill_to = Vector2.DOWN
	_shade.gradient = gradient
	for shot: Dictionary in SHOTS:
		_duration += float(shot.seconds)
	_caption.name = "Subtitulo"
	_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_caption.clip_text = true
	_caption.add_theme_color_override("font_color", PAPER)
	_caption.add_theme_color_override("font_outline_color", Color("#112021"))
	_caption.add_theme_constant_override("outline_size", 4)
	add_child(_caption)
	_controls.alignment = BoxContainer.ALIGNMENT_END
	_controls.add_theme_constant_override("separation", 6)
	add_child(_controls)
	_pause = _button(_controls, "Pausar", toggle_pause)
	_next = _button(_controls, "Avançar", advance)
	_skip = _button(_controls, "Pular filme", request_skip)
	_focus_ring([_pause, _next, _skip])
	_veil.color = Color(0.025,0.05,0.07,0.82)
	_veil.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_veil)
	_veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_veil.add_child(_dialog)
	_dialog.add_theme_stylebox_override("panel", _panel(Color("#17292c"),Color("#9b8962"),15))
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 12)
	_dialog.add_child(body)
	_question.text = "Pular o filme de abertura?"
	_question.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_question.add_theme_color_override("font_color", PAPER)
	body.add_child(_question)
	var choices := HBoxContainer.new()
	choices.alignment = BoxContainer.ALIGNMENT_CENTER
	choices.add_theme_constant_override("separation", 5)
	body.add_child(choices)
	_cancel = _button(choices, "Continuar filme", dismiss_skip)
	_confirm = _button(choices, "Sim, pular", _finish.bind(true))
	_focus_ring([_cancel, _confirm])
	_veil.hide()
	_build_track(_score, SCORE)
	_build_track(_ambience, AMBIENCE)
	set_audio_levels(_music_level, _effects_level)
	_seek_audio(0.0)
	_show_caption()
	resized.connect(_layout)
	_layout()
	_layout.call_deferred()
	_controls.visible = not presentation_only
	if not presentation_only:
		_pause.grab_focus.call_deferred()

func _focus_ring(buttons: Array) -> void:
	for i in buttons.size():
		var button: Button = buttons[i]
		var previous: NodePath = button.get_path_to(buttons[posmod(i-1,buttons.size())])
		var next: NodePath = button.get_path_to(buttons[(i+1)%buttons.size()])
		button.focus_previous = previous
		button.focus_neighbor_left = previous
		button.focus_neighbor_top = previous
		button.focus_next = next
		button.focus_neighbor_right = next
		button.focus_neighbor_bottom = next

func _panel(fill: Color, border: Color, padding: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	style.content_margin_left = padding
	style.content_margin_right = padding
	style.content_margin_top = maxf(3.0,padding*0.55)
	style.content_margin_bottom = style.content_margin_top
	return style

func _button(parent: Control, caption: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_stylebox_override("normal",_panel(Color("#15232a"),Color("#48595a"),9))
	button.add_theme_stylebox_override("hover",_panel(Color("#263a3d"),Color("#b59a6c"),9))
	button.add_theme_stylebox_override("pressed",_panel(Color("#394747"),GOLD,9))
	var border := _panel(Color.TRANSPARENT,GOLD,9)
	border.draw_center = false
	border.set_border_width_all(2)
	button.add_theme_stylebox_override("focus",border)
	button.add_theme_color_override("font_color",PAPER)
	button.pressed.connect(callback)
	parent.add_child(button)
	return button

func configure(less_motion: bool, caption_scale: float = 1.0, use_high_contrast: bool = false) -> void:
	reduced_motion = less_motion
	_light.set_shader_parameter("motion", 0.0 if reduced_motion else 1.0)
	text_scale = clampf(caption_scale, 0.85, 1.55)
	high_contrast = use_high_contrast
	if is_node_ready():
		_layout()

func set_safe_insets(insets: Vector4) -> void:
	_insets = insets
	if is_node_ready():
		_layout()

func set_audio_volume(volume: float) -> void:
	set_audio_levels(volume,volume)

func set_audio_levels(music_level: float, effects_level: float) -> void:
	_music_level = clampf(music_level,0.0,1.0)
	_effects_level = clampf(effects_level,0.0,1.0)
	_score.volume_db = linear_to_db(maxf(0.00001,_music_level))
	_ambience.volume_db = linear_to_db(maxf(0.00001,_effects_level))

func _build_track(player: AudioStreamPlayer, path: String) -> void:
	add_child(player)
	player.stream = load(path)

func _seek_audio(clock: float) -> void:
	for player: AudioStreamPlayer in [_score,_ambience]:
		if player.stream != null:
			player.play(clock)
			player.stream_paused = playback_paused or confirming_skip

func _freeze_tracks() -> void:
	for player: AudioStreamPlayer in [_score,_ambience]:
		player.stream_paused = playback_paused or confirming_skip

func _elapsed() -> float:
	var value := shot_time
	for i in range(shot_index):
		value += float(SHOTS[i].seconds)
	return value

func _layout() -> void:
	var safe := Rect2(Vector2(_insets.x,_insets.y),Vector2(maxf(1.0,size.x-_insets.x-_insets.z),maxf(1.0,size.y-_insets.y-_insets.w)))
	_split_captions = _caption_parts.size() == 2 and (SHOTS[shot_index].has("listen") or (safe.size.x < 450.0 and text_scale > 1.2))
	_second_caption = _split_captions and shot_time >= _caption_boundary
	if _split_captions:
		_caption.text = _caption_parts[1 if _second_caption else 0]
	else:
		_caption.text = _full_caption
	var base := clampf(safe.size.y/540.0,0.58 if safe.size.x < 450.0 else 0.70,1.36)
	var caption_font := maxi(14,roundi(22.0*base*text_scale))
	var button_font := maxi(12,roundi(15.0*base))
	var button_height := roundf(39.0*base)
	var margin := clampf(safe.size.x*0.022,6.0,24.0)
	for button: Button in [_pause,_next,_skip,_cancel,_confirm]:
		button.add_theme_font_size_override("font_size",button_font)
		button.custom_minimum_size.y = button_height
	_question.add_theme_font_size_override("font_size",maxi(16,roundi(20*base*text_scale)))
	_controls.reset_size()
	_footer_y = safe.end.y-button_height-clampf(8*base,4,10)
	if presentation_only:
		_footer_y = safe.end.y
	_controls.position = Vector2(safe.end.x-margin-_controls.size.x,_footer_y).round()
	_caption.add_theme_font_size_override("font_size",caption_font)
	var w := minf(safe.size.x-margin*2,780.0*base)
	var bounds := _caption.get_theme_font("font").get_multiline_string_size(_caption.text, HORIZONTAL_ALIGNMENT_CENTER, w-2.0, caption_font, -1, TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE)
	var h := maxf(caption_font*2.9,bounds.y+8.0)
	if safe.size.x < 450.0:
		h += caption_font*(0.80 if _split_captions else 1.30)
	_caption.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_caption.size = Vector2(w,h).round()
	var caption_margin := roundf(18.0*base) if presentation_only else 8.0
	_caption.position = Vector2(safe.get_center().x-w*0.5,_footer_y-_caption.size.y-caption_margin).round()
	_dialog.reset_size()
	_dialog.position = (safe.get_center()-_dialog.size*0.5).round()
	var stage := Vector2(size.x, maxf(1.0,_footer_y))
	var frame := Vector2(minf(stage.x,stage.y*16/9),minf(stage.y,stage.x*9/16))
	_screen = Rect2(((stage-frame)*0.5).round(),frame.round())
	var top_y := maxf(safe.position.y,_screen.position.y)+caption_margin
	_caption_at_top = SHOTS[shot_index].get("top_caption",false) and top_y+_caption.size.y <= _screen.end.y
	if _caption_at_top:
		_caption.position.y = top_y
	queue_redraw()

func _update_caption_exposure() -> void:
	var shot: Dictionary = SHOTS[shot_index]
	var opacity := smoothstep(float(shot.lead)-0.3,float(shot.lead),shot_time)
	opacity *= 1.0-smoothstep(float(shot.seconds)-0.75,float(shot.seconds)-0.42,shot_time)
	if shot.has("listen"):
		var quiet: Vector2 = shot.listen
		var resume := smoothstep(quiet.y,quiet.y+0.30,shot_time)
		opacity *= 1.0-smoothstep(quiet.x-0.30,quiet.x,shot_time)+resume
	_caption.modulate.a = 1.0 if playback_paused else opacity

func _show_caption() -> void:
	_light.set_shader_parameter("shot_id",int(LIGHT_BY_PLATE.get(SHOTS[shot_index].plate,-1)))
	var shot: Dictionary = SHOTS[shot_index]
	_caption_parts = String(shot.line).split("|")
	_full_caption = " ".join(_caption_parts)
	_caption.text = _full_caption
	var fraction := float(_caption_parts[0].length()) / maxi(1,_full_caption.length())
	_caption_boundary = float(shot.lead)+(float(shot.seconds)-float(shot.lead)-0.63)*fraction
	if shot.has("listen"):
		_caption_boundary = Vector2(shot.listen).y
	_update_caption_exposure()
	_next.text = "Concluir filme" if shot_index == SHOTS.size()-1 else "Avançar"

func toggle_pause() -> void:
	if _ended or confirming_skip:
		return
	playback_paused = not playback_paused
	_pause.text = "Retomar" if playback_paused else "Pausar"
	_update_caption_exposure()
	_freeze_tracks()
	_layout()

func request_skip() -> void:
	if _ended or confirming_skip:
		return
	confirming_skip = true
	_controls.hide()
	_veil.show()
	_freeze_tracks()
	_layout()
	_cancel.grab_focus()

func dismiss_skip() -> void:
	if not confirming_skip:
		return
	confirming_skip = false
	_veil.hide()
	_controls.show()
	_skip.grab_focus()
	_freeze_tracks()
	queue_redraw()

func advance() -> void:
	if _ended or confirming_skip:
		return
	if shot_index == SHOTS.size()-1:
		_finish(false)
		return
	shot_index += 1
	shot_time = 0.0
	_show_caption()
	_layout()
	_seek_audio(_elapsed())

func _finish(skipped: bool) -> void:
	if _ended:
		return
	_ended = true
	_score.stop()
	_ambience.stop()
	set_process(false)
	set_process_input(false)
	finished.emit(skipped)

func _process(delta: float) -> void:
	if _ended or confirming_skip or playback_paused:
		return
	shot_time += delta
	while shot_time >= float(SHOTS[shot_index].seconds):
		if shot_index == SHOTS.size()-1:
			_finish(false)
			return
		shot_time -= float(SHOTS[shot_index].seconds)
		shot_index += 1
		_show_caption()
		_layout()
	if _split_captions and not _second_caption and shot_time >= _caption_boundary:
		_layout()
	_update_caption_exposure()
	queue_redraw()

func _input(event: InputEvent) -> void:
	if _ended or not is_visible_in_tree() or (event is InputEventKey and event.echo):
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		if confirming_skip: dismiss_skip()
		else: request_skip()


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED] and is_node_ready() and not _ended:
		playback_paused = true
		_pause.text = "Retomar"
		_freeze_tracks()
		_layout()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),INK)
	if _screen.size.x < 1.0 or _duration <= 0.0:
		return
	_update_caption_exposure()
	var painting_time := shot_time
	for prior in range(shot_index-1,-1,-1):
		if SHOTS[prior].plate != SHOTS[shot_index].plate:
			break
		painting_time += float(SHOTS[prior].seconds)
	_light.set_shader_parameter("film_time",painting_time)
	var shot: Dictionary = SHOTS[shot_index]
	var phase := clampf(shot_time/float(shot.seconds),0.0,1.0)
	var travel := 0.45 if reduced_motion else smoothstep(0.0,1.0,phase)
	if shot.plate == "window":
		# Travel from the ridgeline to the houses in a single, uninterrupted view.
		# With reduced motion, hold the destination where the village is already visible.
		travel = 1.0 if reduced_motion else phase
	var pixels := TitleLandscape.NATIVE if shot.plate == "window" else PAINTING_SIZE
	var zoom := lerpf(shot.zoom.x,shot.zoom.y,travel)
	var peak := Vector2(shot.a).lerp(shot.b,travel)
	var area := pixels / zoom
	var aspect := _screen.size.x/_screen.size.y
	if area.x/area.y > aspect: area.x = area.y*aspect
	else: area.y = area.x/aspect
	var origin := (peak*pixels-area*0.5).clamp(Vector2.ZERO,pixels-area)
	var crop := Rect2(origin/pixels,area/pixels)
	if not _layers.draw(self,str(shot.plate),_screen,crop,painting_time,reduced_motion):
		if _fallback_plate != shot.plate:
			_fallback_plate = str(shot.plate)
			_fallback_texture = load(PLATES[shot.plate])
		if _fallback_texture != null:
			draw_texture_rect_region(_fallback_texture,_screen,Rect2(origin.round(),area.round()),Color.WHITE,false,true)
	elif _fallback_texture != null:
		_fallback_texture = null
		_fallback_plate = ""
	_draw_atmosphere(str(shot.plate),0.0 if reduced_motion else painting_time,crop)
	var shade_height := minf(_screen.size.y*0.52,_caption.size.y+33.0)
	var shade_tint := Color(1,1,1,1.0 if high_contrast else 0.90)
	if _caption_at_top:
		draw_set_transform(Vector2(_screen.position.x,_screen.position.y+shade_height),0.0,Vector2(1,-1))
		draw_texture_rect(_shade,Rect2(0,0,_screen.size.x,shade_height),false,shade_tint)
		draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)
	else:
		draw_texture_rect(_shade,Rect2(_screen.position.x,_footer_y-shade_height,_screen.size.x,shade_height),false,shade_tint)
	var opening := float(DISSOLVE_SECONDS.get(shot.cue,0.0))
	var closing := 1.10 if shot_index == SHOTS.size()-1 else float(DISSOLVE_SECONDS.get(SHOTS[shot_index+1].cue,0.0))
	var fade := 0.0
	if opening > 0.0:
		fade = 1.0-smoothstep(0.0,opening,shot_time)
	if closing > 0.0:
		fade = maxf(fade,smoothstep(float(shot.seconds)-closing,float(shot.seconds),shot_time))
	if fade > 0.0:
		draw_rect(_screen,Color(INK,fade))
	if not presentation_only:
		draw_rect(Rect2(0,_footer_y-2,size.x,1),Color("#3b4b4e"))
		draw_rect(Rect2(0,_footer_y-2,size.x*_elapsed()/_duration,1),GOLD)

func _map_point(uv: Vector2, crop: Rect2) -> Vector2:
	return (_screen.position+(uv-crop.position)/crop.size*_screen.size).round()

func _draw_atmosphere(plate: String, clock: float, crop: Rect2) -> void:
	if plate == "window":
		_draw_window_frame()
		return
	if reduced_motion:
		return
	var unit := maxf(1.0,roundf(_screen.size.y/300.0))
	match plate:
		"childhood","bridge","return":
			for i in range(13):
				var u := fposmod(i*0.127+clock*(0.003 if plate=="childhood" else 0.008),0.94)
				var v := 0.20+fposmod(i*0.091-clock*0.004,0.53)
				var pos := _map_point(Vector2(u,v),crop)
				if _screen.grow(-3).has_point(pos):
					var glint := maxf(0.0,sin(i*2.7+clock*0.57))*0.45
					draw_rect(Rect2(pos,Vector2(unit,unit)),Color(0.99,0.82,0.53,glint))
		"city":
			# Local camera bulbs below the stage; no full-frame flashes.
			for i in 3:
				var pos := _map_point(Vector2(0.20+i*0.235,0.72+i*0.027),crop)
				if _screen.grow(-3).has_point(pos):
					var glint := pow(maxf(0.0,sin(clock*2.8+i*2.7)),22)*0.65
					draw_rect(Rect2(pos-Vector2(2,0)*unit,Vector2(5,1)*unit),Color(0.80,0.89,1,glint))
					draw_rect(Rect2(pos-Vector2(0,1)*unit,Vector2(1,3)*unit),Color(0.80,0.89,1,glint))
		"absence":
			draw_rect(_screen,Color(0.2,0.55,0.70,0.015+0.012*sin(clock*1.14)))

func _draw_window_frame() -> void:
	draw_set_transform(_screen.position,0,_screen.size/Vector2(480,270))
	draw_rect(Rect2(0,236,480,13),Color("#273438"))
	draw_rect(Rect2(0,235,480,2),Color("#ab9a77"))
	draw_rect(Rect2(0,246,480,3),Color("#18262a"))
	draw_rect(Rect2(0,249,480,21),Color("#384044"))
	draw_rect(Rect2(0,0,5,245),Color("#29373b"))
	draw_rect(Rect2(5,0,2,237),Color("#a79877"))
	draw_rect(Rect2(0,0,480,3),Color("#344045"))
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)

