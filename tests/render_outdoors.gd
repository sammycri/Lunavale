extends SceneTree
## Deterministic terrain/prop review, independently of the controller. This uses
## Godot's real renderer and existing art; no saves, exports or fabricated images.
const Regions := ["farm","town","forest","lake","marsh","stone","grove"]
const Content = preload("res://scripts/content.gd")
var art: ArtLibrary

class Scenery extends Node2D:
	var world: Node2D
	var art: ArtLibrary
	func _draw() -> void:
		var objects: Array = world.props.duplicate()
		objects.sort_custom(func(a,b): return float(a.sort_y)<float(b.sort_y))
		for object: Dictionary in objects:
			if object.has("furnishing"): world.draw_furnishing(self,object.furnishing,object.pos)
			else: draw_texture_rect(art.get_texture(object.asset),Rect2(object.pos-Vector2(object.size.x*0.5,object.size.y),object.size),false,object.tint)
		# Small location labels identify the designed activity at overview scale.
		var font := ThemeDB.fallback_font
		for marker: Dictionary in world.interactions:
			draw_circle(marker.pos,3,Color("efddac"))
			draw_string(font,marker.pos+Vector2(8,5),str(marker.label).get_slice(" • ",0),HORIZONTAL_ALIGNMENT_LEFT,200,13,Color("f1e5b9"))
		for npc: Dictionary in Content.NPCS:
			if str(npc.region)!=str(world.region): continue
			var at := Vector2(npc.pos[0],npc.pos[1])*32
			var texture := art.actor_texture(npc.id,0)
			var size := Vector2(29,43)
			if npc.id=="rony": size.x=39
			if npc.id=="clovis": size.x=38
			draw_texture_rect(texture,Rect2(at-Vector2(size.x*0.5,size.y),size),false)

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("Use the actual graphics driver for outdoor review")
		quit(1)
		return
	root.size=Vector2i(1600,1088)
	root.content_scale_size=Vector2i(1600,1088)
	art = ArtLibrary.new()
	var world = load("res://scripts/world.gd").new()
	world.art=art
	root.add_child(world)
	var scenery := Scenery.new()
	scenery.world=world
	scenery.art=art
	root.add_child(scenery)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://test-results/outdoors"))
	var selected: Array=Regions.duplicate()
	if not OS.get_cmdline_user_args().is_empty():
		selected.clear()
		for requested: String in OS.get_cmdline_user_args():
			if requested in Regions: selected.append(requested)
	for region: String in selected:
		world.configure(region)
		scenery.queue_redraw()
		for frame in range(3):
			await process_frame
			await RenderingServer.frame_post_draw
		var error := root.get_texture().get_image().save_png("res://test-results/outdoors/%s.png"%region)
		if error!=OK:
			push_error("Capture failed: "+region)
			quit(1)
			return
		print("Captured "+region)
	scenery.free()
	world.free()
	quit(0)
