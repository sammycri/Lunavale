extends SceneTree
## Render the live draw_character on a blank canvas. Each actor takes one
## idle per facing then turns through the same headings while walking.

const Shutdown := preload("res://tests/scene_shutdown.gd")

var app: Node2D
var output := OS.get_environment("LUNAVALE_E8_OUTPUT")
var gpu := DisplayServer.get_name()!="headless"
var failures := PackedStringArray()

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if output.is_empty() or profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/"):
		quit(2)
		return
	app=load("res://scenes/release.tscn").instantiate()
	app.set_script(load("res://docs/evidence/e8_festivais/desempenho/cinco/palco.gd"))
	root.add_child(app)
	app.set_process(false)
	app.started=true
	app.ui.close()
	for child:Node in app.get_children():
		if child is CanvasItem or child is CanvasLayer:child.hide()
	root.content_scale_size=Vector2i(160,128)
	root.size=root.content_scale_size
	for camera:Camera2D in root.find_children("*","Camera2D",true,false):camera.enabled=false
	for layer:CanvasLayer in root.find_children("*","CanvasLayer",true,false):layer.hide()
	app.show()
	root.canvas_transform=Transform2D.IDENTITY
	app.transform=Transform2D.IDENTITY
	var roster:Array=app.resident_stride.OPTIONAL_ART.keys()
	roster.append_array(["celia","bento","rony","clovis","iara"])
	var results:Dictionary={}
	for id:String in roster:
		if "--rony" in OS.get_cmdline_user_args() and id!="rony": continue
		var t:=Time.get_ticks_usec()
		app.setup_actor(id)
		var prepared:=Time.get_ticks_usec()-t
		var entry:Dictionary={"prepare_us":prepared,"images":[],"pause_images":[],"first_us":0,"pause_us":0,"start_assets":app.art.textures.size()}
		for move:bool in [false,true]:
			for i in 8:
				var direction:=Vector2.RIGHT.rotated(TAU*i/8)
				t=Time.get_ticks_usec()
				app.step_actor(direction,move)
				await present()
				if not move and i==0:entry.first_us=Time.get_ticks_usec()-t
				if gpu:entry.images.append(image())
				if move:
					app.ui.modal=true
					t=Time.get_ticks_usec()
					await present()
					if i==0:entry.pause_us=Time.get_ticks_usec()-t
					if gpu:entry.pause_images.append(image())
		entry["end_assets"]=app.art.textures.size()
		results[id]=entry
	var file:=FileAccess.open(output.path_join("poses.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(results))
	file.close()
	var clean:=await Shutdown.shutdown(self,app)
	for error in failures:push_error(error)
	quit(0 if clean.released and failures.is_empty() else 1)

func present() -> void:
	app.queue_redraw()
	await process_frame
	if gpu:await RenderingServer.frame_post_draw

func image() -> String:
	var img:=root.get_texture().get_image()
	if img.is_empty():
		failures.append(app.actor+" sem figura no centro do enquadramento")
	if app.actor=="rony" and app.figure_walking and app.heading==Vector2.RIGHT:
		img.save_png(output.path_join("rony-menu.png" if app.ui.modal else "rony.png"))
	var h:=HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	h.update(img.get_data())
	return h.finish().hex_encode()
