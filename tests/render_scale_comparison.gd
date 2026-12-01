extends SceneTree
## BL013 isolated measurement. Does not edit/use the BL010 scene or campaign controller.
const OUTPUT := "res://docs/evidence/e1_scale_comparison/"
const BASE_SCALE := 47.0/56.0
const TOTAL_FRAMES := 96
const FPS := 30
var world: ComparisonWorld
var hud: ComparisonHUD
var camera: Camera2D
var records: Array[Dictionary] = []
var failures: Array[String] = []

class ComparisonWorld extends Node2D:
	const Catalog := preload("res://assets/art/pilot_v1/pilot_catalog.gd")
	const Terrain := preload("res://assets/art/pilot_v1/pilot_terrain.gd")
	const Motion := preload("res://scripts/actor_motion_catalog.gd")
	var hero := Vector2(355,322)
	var objects: Array[Dictionary] = [
		{"id":"house","feet":Vector2(252,284)},
		{"id":"workshop","feet":Vector2(496,284)},
		{"id":"tree","feet":Vector2(730,180)},
		{"id":"arch","feet":Vector2(537,444)},
		{"id":"well","feet":Vector2(282,434)}]
	var hero_sample: Dictionary
	var hero_texture: Texture2D
	func _ready() -> void:
		texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		hero_sample=Motion.sample("hero","idle","down",0.0)
		hero_texture=load(str(hero_sample.path))
		queue_redraw()
	func _draw() -> void:
		draw_rect(Rect2(-400,-300,1800,1200),Terrain.GRASS_BASE)
		Terrain.draw(self)
		var ordered := objects.duplicate()
		ordered.append({"id":"hero","feet":hero})
		ordered.sort_custom(func(a: Dictionary,b: Dictionary): return a.feet.y<b.feet.y)
		for prop: Dictionary in ordered:
			if prop.id!="hero": Catalog.draw_prop(self,prop.id,prop.feet)
			else:
				var rect: Rect2=hero_sample.rect
				var pivot: Vector2=hero_sample.pivot
				var offset: Vector2=hero_sample.registration_offset
				draw_texture_rect_region(hero_texture,Rect2(hero-(pivot-offset)*Catalog.WORLD_SCALE,rect.size*Catalog.WORLD_SCALE),rect)
	func geometry() -> Dictionary:
		var result := {"hero_half":[9.0*scale.x,5.0*scale.y],"props":{}}
		for prop: Dictionary in objects:
			var boxes: Array = []
			for box: Rect2 in Catalog.footprints(prop.id,prop.feet):
				boxes.append([box.position.x*scale.x,box.position.y*scale.y,box.size.x*scale.x,box.size.y*scale.y])
			result.props[prop.id]={"feet":[prop.feet.x*scale.x,prop.feet.y*scale.y],"boxes":boxes}
		return result
	func projected_roi(id: String, native: Rect2, canvas: Transform2D) -> Rect2:
		var feet := Vector2.ZERO
		for prop: Dictionary in objects:
			if prop.id==id: feet=prop.feet
		var entry := Catalog.definition(id)
		var pivot := Vector2(entry.pivot_native[0],entry.pivot_native[1])
		var first := to_global(feet+(native.position-pivot)*Catalog.WORLD_SCALE)
		return Rect2(canvas*first,native.size*Catalog.WORLD_SCALE*scale)

class ComparisonHUD extends Node2D:
	var title := ""
	var tick := 0
	var requested := Vector2.ZERO
	var applied := Vector2.ZERO
	func _draw() -> void:
		var font := ThemeDB.fallback_font
		draw_rect(Rect2(0,0,960,18),Color(0.8,0.35,0.18,0.25))
		draw_rect(Rect2(0,0,24,540),Color(0.8,0.35,0.18,0.25))
		draw_rect(Rect2(936,0,24,540),Color(0.8,0.35,0.18,0.25))
		draw_rect(Rect2(24,374,160,142),Color(0.1,0.2,0.2,0.35))
		draw_rect(Rect2(776,374,160,142),Color(0.1,0.2,0.2,0.35))
		draw_rect(Rect2(24,18,912,46),Color("182b2c"))
		draw_string(font,Vector2(36,38),"BL013 / "+title,HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("efdbac"))
		draw_string(font,Vector2(36,56),"Mesmas fontes e pose fixa · mundo/geometria com escala única · HUD960×540 independente",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("b5c780"))
		draw_rect(Rect2(24,514,912,24),Color("182b2c"))
		draw_string(font,Vector2(36,531),"Quadro %02d · câmera pedida %.3f,%.3f → aplicada %.3f,%.3f · sem smoothing"%[tick,requested.x,requested.y,applied.x,applied.y],HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("efdbac"))

func _initialize() -> void: _run.call_deferred()

func _capture_variant(id: String, target_scale: float, integer_camera: bool) -> void:
	var ratio := target_scale/BASE_SCALE
	world.scale=Vector2.ONE*ratio
	var base_center := Vector2(520,275)*ratio
	hud.title=("1:1 / corpo56" if target_scale==1.0 else "47/56 / corpo47")+(" / câmera inteira" if integer_camera else " / câmera fracionária")
	var folder := OUTPUT+id+"/"
	DirAccess.make_dir_recursive_absolute(folder)
	var frame_records: Array[Dictionary] = []
	for frame in TOTAL_FRAMES:
		var progress := clampf(float(frame-16)/63.0,0.0,1.0)
		var requested := base_center+Vector2(24,12)*progress
		var applied := requested.round() if integer_camera else requested
		camera.position=applied
		camera.force_update_scroll()
		hud.tick=frame
		hud.requested=requested
		hud.applied=applied
		hud.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var capture := root.get_texture().get_image()
		var error := capture.save_png(folder+"%03d.png"%frame)
		if error!=OK: failures.append("PNG write "+id+"/"+str(frame))
		if frame==0: capture.save_png(OUTPUT+id+"_1x.png")
		var canvas := root.canvas_transform
		var rois: Dictionary = {}
		for spec: Array in [["house",Rect2(35,35,110,38)],["workshop",Rect2(48,43,105,28)],["arch",Rect2(97,58,13,45)]]:
			var roi := world.projected_roi(spec[0],spec[1],canvas)
			rois[spec[0]]=[roi.position.x,roi.position.y,roi.size.x,roi.size.y]
		frame_records.append({"frame":frame,"camera_requested":[requested.x,requested.y],"camera_applied":[applied.x,applied.y],"canvas_origin":[canvas.origin.x,canvas.origin.y],"rois":rois})
	var entry := {"id":id,"source_pixel_to_logical":target_scale,"global_transform_ratio_to_pilot":ratio,"camera_rounding":integer_camera,"camera_smoothing":false,"hero_source_body":56,"hero_logical_body":56.0*target_scale,"geometry":world.geometry(),"frames":frame_records}
	records.append(entry)
	print("SCALE_CAPTURE ",id," frames=",TOTAL_FRAMES)

func _run() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("GPU display required for scale comparison")
		quit(1)
		return
	root.size=Vector2i(960,540)
	root.content_scale_size=Vector2i(960,540)
	root.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	world=ComparisonWorld.new()
	root.add_child(world)
	camera=Camera2D.new()
	camera.position_smoothing_enabled=false
	camera.zoom=Vector2.ONE
	root.add_child(camera)
	camera.make_current()
	var canvas_layer := CanvasLayer.new()
	root.add_child(canvas_layer)
	hud=ComparisonHUD.new()
	canvas_layer.add_child(hud)
	for warmup in 4: await process_frame
	await _capture_variant("fractional_scale_fractional_camera",BASE_SCALE,false)
	await _capture_variant("fractional_scale_integer_camera",BASE_SCALE,true)
	await _capture_variant("native_scale_fractional_camera",1.0,false)
	await _capture_variant("native_scale_integer_camera",1.0,true)
	var report := {"scope":"Isolated BL013 visual experiment; no campaign input, platform export, save or changed pilot010 source","fps":FPS,"frames_per_variant":TOTAL_FRAMES,"viewport":[960,540],"gpu":RenderingServer.get_video_adapter_name(),"transform_pixel_snap":ProjectSettings.get_setting("rendering/2d/snap/snap_2d_transforms_to_pixel",false),"vertex_pixel_snap":ProjectSettings.get_setting("rendering/2d/snap/snap_2d_vertices_to_pixel",false),"hero_pose":"Existing idle down phase0 held fixed to isolate camera sampling","manifest010_sha256":FileAccess.get_sha256("res://assets/art/pilot_v1/manifest.json"),"pilot_scene010_sha256":FileAccess.get_sha256("res://assets/art/pilot_v1/pilot_scene.gd"),"harness_sha256":FileAccess.get_sha256("res://tests/render_scale_comparison.gd"),"variants":records,"failures":failures}
	var file := FileAccess.open(OUTPUT+"capture.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"  ")+"\n")
	world.queue_free()
	camera.queue_free()
	canvas_layer.queue_free()
	for cleanup in 4: await process_frame
	print("SCALE_COMPARISON variants=4 frames=",TOTAL_FRAMES*4," failures=",failures)
	quit(0 if failures.is_empty() else 1)
