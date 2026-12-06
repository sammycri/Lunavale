extends "res://docs/evidence/e8_festivais/base/paisagem.gd"
## Same tick in the live game, first with full-size source art, then with
## the small lighting textures. Only the source of the masks changes.
const Bank=preload("res://scripts/landscape/light/cutouts.gd")
const KEY="res://assets/art/landscape/light/cutouts.res"
var loaded:Bank
var raw:=Bank.new()

func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if output.is_empty() or profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/"):
		quit(2)
		return
	var cls:=load("res://docs/evidence/e8_festivais/paisagem/luz/campanha.gd") as Script
	if not cls or not cls.can_instantiate():quit(1);return
	scene=cls.new()
	root.add_child(scene)
	scene.set_process(false)
	scene.set_physics_process(false)
	game=root.get_node("Game")
	game.new_game()
	scene.started=true
	scene.ui.close()
	scene.ui.hud.hide()
	loaded=load(KEY)
	for area in SITES:
		for moment in [487,1210]:
			game.minutes=moment
			scene.set_region(area,SITES[area],false)
			await resize_to(PLAYER_VIEW)
			for i in 4:
				scene._process(1./60.)
				await process_frame
			var sky:Node=scene.lightkit
			for enabled in [false,true]:
				if "--pitch" in OS.get_cmdline_user_args():
					sky.sample_pitch=3.0 if enabled else 2.0
				else:
					sky.field.bank=loaded if enabled else raw
				scene.world.lighting_generation+=1
				scene.sync_lighting()
				scene.queue_redraw()
				await process_frame
				await RenderingServer.frame_post_draw
				await process_frame
				await RenderingServer.frame_post_draw
				var suffix:="atlas" if enabled else "raw"
				save_picture("%s-%s-%s"%[area,moment,suffix])
				var img:Image=sky.view.get_texture().get_image()
				img.save_png(output.path_join("%s-%s-%s-field.png"%[area,moment,suffix]))
	var clean:=await Shutdown.shutdown(self,scene)
	quit(0 if clean.released and errors.is_empty() else 1)
