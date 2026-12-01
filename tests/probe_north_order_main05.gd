extends "res://scripts/main.gd"
const OrderRenderer = preload("res://scripts/review/semantic_renderer_order01.gd")
## Source03 successor: isolated CanvasItem probe, NOT a playable Main scene. Never calls Main._ready.
## Only the normal draw delegates to Main.draw_character; semantic draw delegates
## directly to the unchanged Renderer with the prepared01 north phase1 sample.
var probe_clip: Dictionary = {}
var probe_equipment: Dictionary = {}
var probe_sample: Dictionary = {}
var probe_equivalent_sample: Dictionary = {}
var probe_normal_meta: Dictionary = {}
var probe_feet := Vector2.ZERO
var probe_camera_translation := Vector2.ZERO
var probe_case_id := "unconfigured"
var probe_mode := "none"
var probe_draw_count := 0
var probe_draw_ok := false

func _ready() -> void:
	# No preferences, title, world, Camera2D, music, input, Game transaction or save.
	set_process(false)
	set_physics_process(false)
	set_process_input(false)
	set_process_unhandled_input(false)
	set_process_unhandled_key_input(false)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art = ArtLibrary.new()
	probe_normal_meta = art.motion_sample("hero", "idle", "up", 0.0)
	if not probe_normal_meta.is_empty(): art.motion_texture(str(probe_normal_meta.path))
	for layer: Dictionary in probe_sample.get("layers", []): art.motion_texture(str(layer.path))
	if not probe_equipment.is_empty(): art.motion_texture(str(probe_equipment.path))

func configure_profile(raw: Dictionary) -> void:
	probe_clip = raw.actors.hero.families.hoe.directions.up.duplicate(true)
	probe_sample = SemanticMotionScript.decode_sample("hero", "hoe", "up", 1.0, probe_clip)
	# Third diagnostic representation only. Preserve all original source data;
	# this clone is never installed in any manifest or written as an art asset.
	probe_equivalent_sample = probe_sample.duplicate(true)
	probe_equivalent_sample.pivot = Vector2(32, 60)
	probe_equivalent_sample.registration_offset = Vector2(0, 2)
	var view: String = str(probe_sample.tool.view_id)
	probe_equipment = SemanticMotionScript.decode_equipment(raw.equipment.hoe.starter[view])

func configure_case(case_id: String, world_feet: Vector2, camera_translation: Vector2, mode: String) -> void:
	probe_case_id = case_id
	probe_feet = world_feet
	probe_camera_translation = camera_translation
	probe_mode = mode
	# Translation applies AFTER each production draw function computes WORLD F32
	# positions. Never subtract the camera from feet before either draw call.
	position = camera_translation
	probe_draw_ok = false
	queue_redraw()

func normal_destination_diagnostic() -> Rect2:
	# Diagnostic only: mirror the CURRENT Main expression order to record its
	# declared rect. This value NEVER supplies a destination to the actual draw.
	if probe_normal_meta.is_empty(): return Rect2()
	var factor: float = 47.0 / float(probe_normal_meta.scale_height)
	var source_rect: Rect2 = probe_normal_meta.rect
	var pivot: Vector2 = Vector2(probe_normal_meta.pivot) * factor
	var offset: Vector2 = Vector2(probe_normal_meta.get("registration_offset", Vector2.ZERO)) * factor
	return Rect2((probe_feet - pivot + offset).round(), (source_rect.size * factor).round())

func probe_f32_calibration() -> Dictionary:
	# Observation/calibration only. None of these intermediates supply drawing
	# destinations; normal remains Main.draw_character and both semantic passes
	# remain the unchanged Renderer. Vector2 products expose actual real_t values.
	var factor: float = 47.0 / float(probe_normal_meta.scale_height)
	var factor_as_f32: float = Vector2(factor, 0.0).x
	var p58: Vector2 = Vector2(0.0, float(probe_sample.pivot.y)) * factor
	var p60: Vector2 = Vector2(0.0, float(probe_normal_meta.pivot.y)) * factor
	var r2: Vector2 = Vector2(0.0, float(probe_normal_meta.registration_offset.y)) * factor
	return {
		"factor_scalar_double": factor,
		"factor_stored_in_Vector2_F32": factor_as_f32,
		"58f_Vector2_product_y_F32": p58.y,
		"60f_Vector2_product_y_F32": p60.y,
		"2f_Vector2_product_y_F32": r2.y,
		"source_semantic_pivot_y": probe_sample.pivot.y,
		"source_normal_pivot_y": probe_normal_meta.pivot.y,
		"source_normal_registration_y": probe_normal_meta.registration_offset.y,
		"scope": "Engine-recorded Vector2 intermediates for requested58f/60f/2f; diagnostic only, no new renderer or model pass"
	}

func probe_metadata() -> Dictionary:
	var semantic: Dictionary = SemanticRendererScript.prepare(probe_sample, probe_equipment, probe_feet, 47.0)
	var equivalent: Dictionary = OrderRenderer.prepare(probe_equivalent_sample, probe_equipment, probe_feet, 47.0)
	return {
		"normal_meta": probe_normal_meta,
		"F32_calibration_diagnostic_only": probe_f32_calibration(),
		"normal_destination_diagnostic_only": normal_destination_diagnostic(),
		"normal_draw_authority": "Main.draw_character(hero, world_feet, Vector2.UP, idle, 0, 47, WHITE, empty_tool)",
		"semantic_meta": probe_sample,
		"semantic_prepared": semantic,
		"equivalent_metadata_candidate": probe_equivalent_sample,
		"equivalent_prepared": equivalent,
		"feet_world_F32": probe_feet,
		"camera_integer_translation_after_world_math": probe_camera_translation,
		"canvas_transform": get_global_transform_with_canvas(),
		"actual_mode": probe_mode,
		"draw_count": probe_draw_count,
		"draw_ok": probe_draw_ok,
		"scope": "Isolated draw-function/Renderer positions, not gameplay movement or a playtest"
	}

func _draw() -> void:
	if probe_mode not in ["normal", "original_semantic", "equivalent_metadata_candidate"]: return
	# All layout, background and text are identical for BOTH passes of a case.
	# Mode appears only in JSON/filename, never in rendered text or scene layout.
	var screen_origin := -probe_camera_translation
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(screen_origin, Vector2(480, 320)), Color("263b36"))
	draw_string(ThemeDB.fallback_font, screen_origin + Vector2(16, 28), "North world-order raster probe", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("e6dfc6"))
	draw_string(ThemeDB.fallback_font, screen_origin + Vector2(16, 52), probe_case_id, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("c0cbb8"))
	draw_string(ThemeDB.fallback_font, screen_origin + Vector2(16, 296), "Isolated draw probe / original47 / no gameplay", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("c0cbb8"))
	probe_draw_count += 1
	if probe_mode == "normal":
		# Actual production normal draw. No local equation is used for rendering.
		super.draw_character("hero", probe_feet, Vector2.UP, "idle", 0.0, 47.0, Color.WHITE, "", 0)
		probe_draw_ok = not probe_normal_meta.is_empty() and art.motion_texture(str(probe_normal_meta.path)) != null
	else:
		var selected: Dictionary = probe_equivalent_sample if probe_mode == "equivalent_metadata_candidate" else probe_sample
		if probe_mode == "equivalent_metadata_candidate":
			probe_draw_ok = OrderRenderer.draw(self, selected, probe_equipment, probe_feet, 47.0, Color.WHITE, Callable(art, "motion_texture"))
		else:
			probe_draw_ok = SemanticRendererScript.draw(self, selected, probe_equipment, probe_feet, 47.0, Color.WHITE, Callable(art, "motion_texture"))
