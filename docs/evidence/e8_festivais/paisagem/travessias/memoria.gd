extends "res://docs/evidence/e8_festivais/base/paisagem.gd"
## Inventory references for textures alive in the resource cache at selected
## route points. RGBA8 size estimates exclude multi-pass rendering surfaces
## and resources made at runtime, and do not substitute allocator measures.
const Inventory := preload("res://addons/lunavale_export/release_inventory.gd")
var inventory:Dictionary
var frames:= {}

func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty() or DisplayServer.get_name()=="headless":
		quit(2)
		return
	inventory=Inventory.collect()
	observe("startup")
	var packed:=load("res://scenes/release.tscn") as PackedScene
	observe("packed")
	scene=packed.instantiate()
	scene.save_directory="user://measure"
	root.add_child(scene)
	game=root.get_node("Game")
	await settle()
	observe("title")
	game.new_game()
	scene.started=true
	scene.ui.close()
	for zone in ["farm","town","lake","farm_house","forest","town","mine","farm_house"]:
		scene.set_region(zone, SITES.get(zone,Vector2(405,504)),false)
		await settle()
		observe(zone+"2" if frames.has(zone) else zone)
	var finish:=await Shutdown.shutdown(self,scene)
	observe("released")
	var log_output:=FileAccess.open(output.path_join("uso.json"),FileAccess.WRITE)
	log_output.store_string(JSON.stringify(frames))
	log_output.close()
	quit(0 if finish.released else 1)

func settle()->void:
	for n in 8:
		await process_frame
		await RenderingServer.frame_post_draw

func observe(key:String)->void:
	var paths:Dictionary={}
	var bytes:=0
	for ref:String in inventory:
		if not ResourceLoader.has_cached(ref):continue
		var object:=ResourceLoader.get_cached_ref(ref)
		if object is Texture2D:
			var tex:=object as Texture2D
			var estimate:=tex.get_width()*tex.get_height()*4
			paths[ref]=estimate
			bytes+=estimate
	var actual:=int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED))
	frames[key]={"paths":paths,"rgba":bytes,"texture":actual,"static":OS.get_static_memory_usage()}
	print("%s %d MB RGBA8 named / %d MB measured" % [key,bytes/1048576,actual/1048576])
