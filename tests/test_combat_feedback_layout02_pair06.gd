extends "res://tests/test_combat_feedback_layout02_pair04.gd"
## Foreground bar draw order, unchanged anchors, and the live cave grade.

const Multi = preload("res://tests/test_combat_feedback_layout02_pair04.gd")
const FOREGROUND_CONTROLLER := "res://scripts/review/main_sword_feedback_bar_layer01.gd"
const FOREGROUND_SHA := "8f1b67d667a0f297e6cadab6a4c9dd8744e6615fc76cb1777737cb9aa7a3db98"

func setup() -> bool:
	freeze = read(FREEZE)
	if not check(freeze.get("schema") == "lv_combat_feedback_private_Main_freeze02","Finite family source manifest"):
		return false
	pins("before")
	if not failures.is_empty():
		return false
	game = root.get_node_or_null("Game")
	if not check(game != null,"Native autoload available"):
		return false
	old_override = str(game.save_override)
	old_pack = game.pack().duplicate(true)
	if not check(old_override.is_empty(),"Exclusive private save ownership"):
		return false
	private_dir = "user://combat_feedback_stable_Main_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	if not check(not DirAccess.dir_exists_absolute(private_dir) and DirAccess.make_dir_recursive_absolute(private_dir) == OK,"Create fresh private progress namespace"):
		return false
	game.save_override = private_dir+"/initial.json"
	owns_progress = true
	if not check(not game.has_save(),"No preloaded test progress"):
		return false
	if not check(FileAccess.get_sha256(FOREGROUND_CONTROLLER)==FOREGROUND_SHA,"Exact foreground-only controller source"):
		return false
	var script: Script = load(FOREGROUND_CONTROLLER) as Script
	if not check(script != null and script.can_instantiate(),"Late-load the private native controller"):
		return false
	main = script.new()
	main.sword_review_enabled = true
	main.sword_s_enabled = true
	main.sword_arc_enabled = true
	main.combat_feedback_layout_enabled=true
	root.add_child(main)
	main.set_process(false)
	if not check(main.sword_review_source.valid and main.sword_s_source.material_valid and main.sword_arc_source.valid,"All three independent source readers initialized"):
		return false
	check(main.sword_review_source.textures.size() == 24 and main.sword_s_source.textures.size() == 46 and main.sword_arc_source.textures.size() == 310,"Exact finite source caches for E/S/Arc6")
	driver = Driver.new(main,1.0/60.0)
	root.size = Vector2i(960,540)
	root.content_scale_size = Vector2i(960,540)
	root.title = "Lunavale - private sword family 8x4 controller"
	if main.music != null:
		main.music.set_volume(0)
	if capture and not await arm_focus():
		return false
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):
		return check(false,"Fresh title and prologue input failed")
	if not check(main.started and not main.ui.modal and game.equipment == 0,"Actual new story selected"):
		return false
	var layer := CanvasLayer.new()
	layer.layer = 20
	main.add_child(layer)
	caption = Label.new()
	caption.position = Vector2(12,88)
	caption.add_theme_color_override("font_color",Color("f3d1a0"))
	layer.add_child(caption)
	east_body = read(E_BODY)
	east_gear = read(E_GEAR)
	south_gear = read(S_GEAR)
	arc_gear = read(ARC_GEAR)
	main._combat_feedback = Multi.OccupiedLayout.new(Callable(self,"enemy_world_bounds"))
	check(main._combat_feedback is Multi.OccupiedLayout,"Same multi-enemy placement with a foreground health-bar pass")
	return failures.is_empty()

func save_frame(state: Dictionary, stage: String, shown: Dictionary) -> void:
	var world_time: float = main.elapsed
	var timer: float = main.attack_timer
	var draw_count: int = main.family_draw_count(state.view)
	var expected_tint: Color = Color(1,.65,.6) if main.damage_flash_timer>0 and int(world_time*15)%2 == 0 else Color.WHITE
	caption.text = "%s | %s | %s | %.1f ms" % [state.view,state.material,stage,1000.0*(.34-timer)]
	main.family_probe_enemy.clear()
	main.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	if focus_lost:
		return
	check(DisplayServer.window_is_focused() and not main._app_interrupted,"Actual focused foreground readback")
	check(main.elapsed == world_time and main.attack_timer == timer,"Capture holds native clock")
	var draw: Dictionary = main.family_probe_draw.duplicate(true)
	if shown.enabled:
		check(main.family_draw_count(state.view)>draw_count and draw.draws==1 and draw.view==state.view
			and draw.tier==state.tier and draw.frame==shown.frame and draw.gear_paths==expected_gear(state,shown.frame)
			and draw.tint==expected_tint,"Native gear, phase and tint reached the actual viewport")
	else:
		check(main.family_draw_count(state.view)==draw_count,"Native idle keeps its ordinary draw")
	var image: Image = root.get_texture().get_image()
	check(image.get_size()==Vector2i(960,540),"Native viewport size")
	var path := output+"/%03d_%s_%s.png" % [capture_count,state.case,stage]
	check(image.save_png(path)==OK,"Write an original native PNG")
	var layout: Dictionary = main.combat_feedback_snapshot()
	check_feedback_frame(layout,state,stage)
	var emitted: Dictionary = {}
	for row: Dictionary in main.foreground_bars:
		check(not emitted.has(row.id),"Each foreground bar is drawn once")
		emitted[row.id]=row.rect
	for id: String in layout.get("bars",{}):
		var placed: Rect2 = layout.bars[id].placed
		check(emitted.has(id)==placed.has_area(),"Foreground pass refuses the unplaced/offscreen bar")
		if placed.has_area():
			check(main._combat_feedback.screen(emitted[id]).is_equal_approx(placed),"Foreground draw uses the exact resolved rectangle")
	var shade: Color = main.overlay.color if main.overlay.is_visible_in_tree() else Color.TRANSPARENT
	var bar_color: Color = BAR_COLOR.blend(shade)
	var number_color: Color = NUMBER_COLOR.blend(shade)
	var pixels: Dictionary = {}
	for id: String in layout.get("bars",{}):
		var bar: Dictionary = layout.bars[id]
		pixels[id] = count_color(image,bar.placed,bar_color)
		check(pixels[id]>=100,"At least 100 composited health-bar fill pixels remain unobscured")
	for number: Dictionary in layout.get("numbers",[]):
		var key: String = "number:"+str(number.enemy)
		pixels[key] = composed_number_pixels(image,number.placed,number_color)
		check(pixels[key]>0,"Native composed damage glyph is readable")
	var enemies: Dictionary = {}
	for foe: Dictionary in main.enemies:
		enemies[foe.id] = driver.world_to_screen(foe.pos)
	if overlay_observations.has(stage):
		overlay_observations[stage]["exact_color_pixels"] = pixels
	frames.append({
		"case":state.case,"stage":stage,"elapsed":.34-timer,"frame":shown.frame,"hero_screen":driver.world_to_screen(main.hero),
		"enemy_screen_by_id":enemies,"feedback":layout,"path":path,"sha256":FileAccess.get_sha256(path),
		"draw":draw,"pose":shown.pose if shown.enabled else {},"shade":shade,
		"bar_rgb":bar_color.to_html(false),"number_rgb":number_color.to_html(false),"number_rgb_tolerance":1,
		"pair_exact_color_pixels":pixels,"foreground_drawn_bars":emitted,
	})
	capture_count += 1

static func composed_number_pixels(image: Image, rect: Rect2, color: Color) -> int:
	var left: int = maxi(0,floori(rect.position.x)-1)
	var top: int = maxi(0,floori(rect.position.y)-1)
	var right: int = mini(image.get_width(),ceili(rect.end.x)+1)
	var bottom: int = mini(image.get_height(),ceili(rect.end.y)+1)
	var count := 0
	for y: int in range(top,bottom):
		for x: int in range(left,right):
			var observed: Color = image.get_pixel(x,y)
			if absi(observed.r8-color.r8)<=1 and absi(observed.g8-color.g8)<=1 and absi(observed.b8-color.b8)<=1:
				count += 1
	return count
