extends "res://docs/evidence/e8_festivais/base/paisagem.gd"

const STUDY := "res://docs/evidence/e8_festivais/paisagem/interiores/estudo.gd"
var rooms:= {}
var report:Dictionary={}
func run()->void:
	var profile := OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile + "/") or output.is_empty() or DisplayServer.get_name()=="headless":
		quit(2)
		return
	scene = load(STUDY).new() if "--pilot" in OS.get_cmdline_user_args() else load("res://scenes/release.tscn").instantiate()
	root.add_child(scene)
	if "--garden" in OS.get_cmdline_user_args():scene.world.interior_renderer=load("res://scripts/landscape/rooms/yard/renderer.gd").new()
	scene.set_process(false)
	game=root.get_node("Game")
	game.new_game()
	game.pet=true
	scene.started=true
	scene.ui.close()
	for area:String in SITES:
		scene.set_region(area,SITES[area],false)
		for door:Dictionary in scene.world.portals:
			if not door.target in SITES and not door.target=="mine":
				rooms[door.target]={"area":area,"pos":door.arrival}
	for level in [1,2]:rooms["farm_house_"+str(level)]=rooms.farm_house
	var only:=""
	for arg:String in OS.get_cmdline_user_args():
		if arg.begins_with("--only="):only=arg.trim_prefix("--only=")
	for room:String in rooms:
		if not only.is_empty() and only!=room:continue
		var real_name:=room
		if room.begins_with("farm_house_"):
			game.house_level=int(room.right(1))
			real_name="farm_house"
		scene.set_region(real_name,rooms[room].pos,false)
		var data:Dictionary=scene.world.interior_data
		if data.is_empty():continue
		var dimensions:Vector2i=Vector2i(data.bounds)
		resize_to(dimensions)
		var info:Dictionary={"area":rooms[room].area,"bounds":numeric(data.bounds),"rooms":numeric(data.rooms),
			"portals":numeric(scene.world.portals),"props":numeric(scene.world.props),"floor":numeric(data)}
		report[room]=info
		for pair:Array in [["dia",600],["noite",1260]]:
			if pair[0]=="noite" and not "--night" in OS.get_cmdline_user_args():continue
			game.minutes=pair[1]
			for pass_index in 3:
				scene._process(1.0/60.0)
				scene.ui.hud.hide()
				await process_frame
				await RenderingServer.frame_post_draw
			save_picture(room+"-"+pair[0])
	var file:=FileAccess.open(output.path_join("plantas.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"  ")+"\n")
	var freed:=await Shutdown.shutdown(self,scene)
	print(report.size()," salas examinadas.")
	quit(0 if freed.released and errors.is_empty() and report.size()>=(34 if only.is_empty() else 1) else 1)

func numeric(value:Variant)->Variant:
	match typeof(value):
		TYPE_VECTOR2, TYPE_VECTOR2I:return [value.x,value.y]
		TYPE_RECT2, TYPE_RECT2I:return [value.position.x,value.position.y,value.size.x,value.size.y]
		TYPE_COLOR:return value.to_html()
		TYPE_OBJECT:return null
		TYPE_ARRAY, TYPE_PACKED_VECTOR2_ARRAY:
			var seq:=[]
			for item:Variant in value:seq.append(numeric(item))
			return seq
		TYPE_DICTIONARY:
			var record:={}
			for key:Variant in value:record[str(key)]=numeric(value[key])
			return record
		_:return value
