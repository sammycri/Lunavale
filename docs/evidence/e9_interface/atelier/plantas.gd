extends SceneTree
## Tiny reproductions of the live room at all upgrade levels.
## Drawn by the release room renderer at true size, then reduced together
## with all its furnishings. All positions are relative to room_shell.rect.
const SOURCE="res://scripts/landscape/rooms/world.gd"
const SIZE=Vector2i(260,196)
const DEST="res://assets/art/interface/atelier/plantas.png"

class Stamp extends Node2D:
	var plan:Dictionary
	var canvas=load("res://scripts/landscape/rooms/renderer.gd").new()
	var tex:Texture2D
	func _draw():
		draw_texture(tex,plan.room_shell.rect.position)
		var things:Array=plan.props.duplicate()
		things.sort_custom(func(a:Dictionary,b:Dictionary):return a.pos.y<b.pos.y)
		for prop:Dictionary in things:canvas.draw_prop(self,prop)

func _initialize()->void:
	_render.call_deferred()

func _render():
	if DisplayServer.get_name()=="headless" or OS.get_environment("LUNAVALE_E8_PROFILE").is_empty():
		quit(2)
		return
	var atlas:=Image.create_empty(SIZE.x,SIZE.y*4,false,Image.FORMAT_RGBA8)
	var source=load(SOURCE).new()
	for i in 4:
		var plan:Dictionary=source.build_interior_plan("marsh_house" if i==3 else "farm_house",i%3)
		var rect:Rect2=plan.room_shell.rect
		var vp:=SubViewport.new()
		vp.size=Vector2i(rect.size)
		vp.disable_3d=true
		vp.transparent_bg=true
		vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS
		root.add_child(vp)
		var layer:=Stamp.new()
		layer.plan=plan
		layer.position=-rect.position
		layer.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		layer.tex=load(plan.room_shell.path)
		vp.add_child(layer)
		await process_frame
		await RenderingServer.frame_post_draw
		var plate:=vp.get_texture().get_image()
		var target:=Vector2i((rect.size*minf(float(SIZE.x)/rect.size.x,float(SIZE.y)/rect.size.y)).round())
		plate.resize(target.x,target.y,Image.INTERPOLATE_LANCZOS)
		atlas.blit_rect(plate,Rect2i(Vector2i.ZERO,target),Vector2i(0,i*SIZE.y))
		vp.queue_free()
		print(plan.room_shell.key," ",rect," ",target)
	source.free()
	var result:=atlas.save_png(DEST)
	await process_frame
	quit(0 if result==OK else 1)
