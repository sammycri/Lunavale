extends SceneTree
## Actual graphical getters under viewport/integer presentation, with synthetic
## global display safe rectangles. No native-phone or rendered-layout approval.
const Controls=preload("res://scripts/touch_controls.gd")
const LOGICAL=Vector2(960,540)
var rows: Array[Dictionary]=[]
var failures: Array[String]=[]
var sources_before: Dictionary={}

func _initialize() -> void: _run.call_deferred()

func _run() -> void:
	sources_before=_hashes()
	if DisplayServer.get_name()=="headless":
		push_error("This probe requires the graphical Window backend")
		quit(1)
		return
	root.content_scale_size=Vector2i(LOGICAL)
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_VIEWPORT
	root.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_KEEP
	root.borderless=true
	var layer:=CanvasLayer.new()
	layer.layer=6
	root.add_child(layer)
	var controls:=Controls.new()
	controls.size=LOGICAL
	layer.add_child(controls)
	controls.configure({"mode":"on","safe_insets":Vector4.ZERO})
	controls.set_gameplay_active(true)
	for requested: Vector2i in [Vector2i(960,540),Vector2i(1440,810),Vector2i(1920,1080),Vector2i(2400,1080)]:
		root.size=requested
		root.position=Vector2i(19,31)
		for frame: int in range(4): await process_frame
		await RenderingServer.frame_post_draw
		for variant: int in range(4):
			root.gui_embed_subwindows=variant<2
			var local_offset:=Vector2.ZERO if variant%2==0 else Vector2(7,11)
			controls.position=local_offset
			await process_frame
			var native:=Vector2(DisplayServer.window_get_size())
			var window_origin:=Vector2(DisplayServer.window_get_position())
			var scale:=maxf(1.0,floorf(minf(native.x/LOGICAL.x,native.y/LOGICAL.y)))
			var letterbox:=(native-LOGICAL*scale)/2
			var actual_area:=Rect2(window_origin+letterbox,LOGICAL*scale)
			var expected:=Transform2D(Vector2(scale,0),Vector2(0,scale),actual_area.position+local_offset*scale)
			var safe_local:=Rect2(40,24,892,496)
			var safe_global: Rect2=expected*safe_local
			var canvas_screen:=controls.get_screen_transform()
			var viewport_screen:=root.get_screen_transform()
			var global_canvas:=controls.get_global_transform_with_canvas()
			var final:=root.get_final_transform()
			var stretch:=root.get_stretch_transform()
			var candidate:=Transform2D(0,window_origin)*final*global_canvas
			var live_mapping: Variant=controls.local_to_display_transform()
			if not live_mapping is Transform2D:
				failures.append("Actual HUD getter rejected native Window")
				continue
			if not (live_mapping as Transform2D).is_equal_approx(expected): failures.append("Actual HUD getter mismatched presentation transform")
			var current_insets:=Controls.safe_insets_for_rect(safe_global,canvas_screen,controls.size)
			var candidate_insets:=Controls.safe_insets_for_rect(safe_global,live_mapping,controls.size)
			if not candidate_insets.is_equal_approx(Vector4(40,24,28,20)): failures.append("Candidate mismatch "+str(requested)+" offset "+str(local_offset))
			var notch_cases: Array[Dictionary]=[]
			if local_offset==Vector2.ZERO:
				var invasions:=[letterbox.x+60*scale]
				if letterbox.x>=100: invasions.append(100.0)
				for removed_pixels: float in invasions:
					var area:=Rect2(window_origin+Vector2(removed_pixels,0),native-Vector2(removed_pixels,0))
					var expected_inset:=maxf(0,(removed_pixels-letterbox.x)/scale)
					var actual:=Controls.safe_insets_for_rect(area,live_mapping,controls.size)
					if not actual.is_equal_approx(Vector4(expected_inset,0,0,0)): failures.append("Notch mismatch "+str(requested)+" "+str(removed_pixels))
					notch_cases.append({"left_cut_pixels":removed_pixels,"safe_display_rect":str(area),"expected_insets":str(Vector4(expected_inset,0,0,0)),"candidate_insets":str(actual),"old_canvas_getter_insets":str(Controls.safe_insets_for_rect(area,canvas_screen,controls.size))})
			rows.append({"requested_window":str(requested),"actual_window":str(native),"window_position":str(root.position),"display_window_position":str(window_origin),"logical_viewport":str(root.get_visible_rect()),"embedded_subwindows":root.gui_embed_subwindows,"local_offset":str(local_offset),"canvas_screen":str(canvas_screen),"global_transform_with_canvas":str(global_canvas),"viewport_screen":str(viewport_screen),"viewport_stretch":str(stretch),"viewport_final":str(final),"independent_presentation_area":str(actual_area),"synthetic_global_safe_rect":str(safe_global),"expected_local_to_screen":str(expected),"current_insets":str(current_insets),"candidate_local_to_screen":str(candidate),"actual_hud_getter":str(live_mapping),"candidate_insets":str(candidate_insets),"notch_cases":notch_cases})
	controls.queue_free()
	layer.queue_free()
	await process_frame
	if sources_before!=_hashes(): failures.append("Source changed during graphical probe")
	var report:={"captured_at_utc":Time.get_datetime_string_from_system(true),"engine":Engine.get_version_info(),"display_server":DisplayServer.get_name(),"renderer":RenderingServer.get_current_rendering_method(),"rows":rows,"failures":failures,"sources_before":sources_before,"sources_after":_hashes(),"scope":"Read actual graphical getters. Safe rectangles are synthetic fixtures derived independently from requested integer presentation settings and actual native client size/position; no physical mobile notch."}
	var output:=FileAccess.open("res://test-results/safe_area_viewport_probe.json",FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t"))
	output.close()
	print(JSON.stringify(report))
	quit(0 if failures.is_empty() else 1)

func _hashes() -> Dictionary:
	return {"probe":FileAccess.get_sha256("res://tests/probe_safe_area_viewport.gd"),"controls":FileAccess.get_sha256("res://scripts/touch_controls.gd"),"project":FileAccess.get_sha256("res://project.godot")}
