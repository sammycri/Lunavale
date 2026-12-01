extends "res://tests/test_combat_feedback_layout02_pair04.gd"
## Private cave-occlusion and composition readback, with the original mine intact.

const Pair = preload("res://tests/test_combat_feedback_layout02_pair04.gd")
const Mineral = preload("res://scripts/resource_geometry.gd")

class MineOccupiedLayout extends Pair.OccupiedLayout:
	var read_minerals: Callable
	var mineral_occupancy: Dictionary = {}

	func _init(actors: Callable, minerals: Callable) -> void:
		super(actors)
		read_minerals = minerals

	func seal_blockers() -> void:
		mineral_occupancy.clear()
		var world_bounds: Dictionary = read_minerals.call()
		for id: String in world_bounds:
			var visible: Rect2 = screen(world_bounds[id])
			if visible.has_area() and visible.grow(MARGIN).intersects(safe):
				mineral_occupancy[id] = visible
				block(visible)
		super.seal_blockers()

	func snapshot() -> Dictionary:
		var data: Dictionary = super.snapshot()
		data["mineral_occupancy"] = mineral_occupancy.duplicate(true)
		return data

func setup() -> bool:
	if not await super.setup():
		return false
	main._combat_feedback = MineOccupiedLayout.new(Callable(self,"enemy_world_bounds"),Callable(self,"mine_mineral_bounds"))
	return check(main._combat_feedback is MineOccupiedLayout,"Private cave layout also reserves rendered mineral silhouettes")

func mine_mineral_bounds() -> Dictionary:
	var result: Dictionary = {}
	if main.world.region != "mine":
		return result
	var resolver := Callable(main.art,"motion_texture")
	for resource: Dictionary in main.world.resources:
		if game.removed.has(resource.id) or not Mineral.supports(str(resource.kind)):
			continue
		var registered: Dictionary = main.tile_resource_pose(resource)
		var source: String
		var destination: Rect2
		if registered.get("enabled",false):
			if not registered.valid:
				continue
			source = registered.source
			destination = registered.draw_rect
		else:
			var profile: Dictionary = Mineral.render_profile(str(resource.kind))
			if profile.is_empty():
				continue
			source = profile.source
			destination = Rect2((Vector2(resource.pos)-Vector2(profile.draw_pivot)).round(),Vector2(profile.draw_size).round())
		var texture: Texture2D = main.art.motion_texture(source)
		if texture != null:
			var source_region := Rect2(Vector2.ZERO,texture.get_size())
			var opaque: Rect2 = main._combat_feedback.image_bounds(source,source_region,destination,resolver)
			if opaque.has_area():
				result[str(resource.id)] = opaque
	return result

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
	check(DisplayServer.window_is_focused() and not main._app_interrupted,"Actual focused cave readback")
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
		pixels[key] = count_color(image,number.placed,number_color)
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
		"bar_rgb":bar_color.to_html(false),"number_rgb":number_color.to_html(false),"pair_exact_color_pixels":pixels,
	})
	capture_count += 1
