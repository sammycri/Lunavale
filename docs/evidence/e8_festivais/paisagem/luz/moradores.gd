extends SceneTree
## Capture the actual idle pose of each resident through the game's actor
## renderer. Their shadows retain the distinguishing hats and clothing.
const Bank = preload("res://scripts/landscape/light/cutouts.gd")
const Roster = preload("res://scripts/content.gd")
const DIRECTIONS := [Vector2.DOWN,Vector2.LEFT,Vector2.UP,Vector2.RIGHT]
const CELL := Vector2i(64,72)
const FOOT := Vector2(32,61)
const COLS := 12

func _initialize()->void:run.call_deferred()
func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	var output:=OS.get_environment("LUNAVALE_E8_OUTPUT")
	if output.is_empty() or profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/"):
		quit(2);return
	var ids:=PackedStringArray(["hero"])
	for npc in Roster.NPCS:ids.append(npc.id)
	var view:=SubViewport.new()
	view.disable_3d=true
	view.transparent_bg=true
	view.size=CELL*Vector2i(COLS,ceili(ids.size()*4./COLS))
	view.world_2d=World2D.new()
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var app:Node2D=load("res://docs/evidence/e8_festivais/paisagem/luz/grupo.gd").new()
	view.add_child(app)
	app.camera.enabled=false
	app.set_process(false)
	app.set_physics_process(false)
	app.world.hide()
	for child in app.find_children("*","CanvasLayer",true,false):child.hide()
	app.ui.hide()
	view.canvas_transform=Transform2D.IDENTITY
	var bank:=Bank.new()
	var count:=0
	for id:String in ids:
		for k in 4:
			var cell:=Vector2i(count%COLS,floori(float(count)/COLS))*CELL
			var slot:={"id":id,"feet":Vector2(cell)+FOOT,"look":DIRECTIONS[k]}
			app.slots.append(slot)
			bank.outlines[id+str(k)]=Rect2i(cell/2,CELL/2)
			count+=1
	app.queue_redraw()
	for i in 4:
		await process_frame
		await RenderingServer.frame_post_draw
	var photo:=view.get_texture().get_image()
	photo.save_png(output.path_join("roster.png"))
	photo.resize(photo.get_width()/2,photo.get_height()/2,Image.INTERPOLATE_LANCZOS)
	var mask:=Image.create_empty(photo.get_width(),photo.get_height(),false,Image.FORMAT_LA8)
	var any_error:=false
	for key:String in bank.outlines:
		var tile:=bank.outlines[key]
		var content:=photo.get_region(tile).get_used_rect()
		if content.size.y<15 or content.size.y>=tile.size.y or content.size.x>=tile.size.x:
			push_error("Silhouette "+key+" "+str(content))
			any_error=true
	for y in photo.get_height():
		for x in photo.get_width():mask.set_pixel(x,y,Color(1,1,1,photo.get_pixel(x,y).a))
	mask.resource_scene_unique_id="RosterMask"
	bank.shapes=ImageTexture.create_from_image(mask)
	bank.shapes.resource_scene_unique_id="People"
	bank.resource_scene_unique_id="Residents"
	if ResourceSaver.save(bank,output.path_join("residents.res"),ResourceSaver.FLAG_COMPRESS)!=OK:any_error=true
	view.queue_free()
	await process_frame
	await process_frame
	print("%d views · %d residents"%[count,ids.size()])
	quit(1 if any_error else 0)
