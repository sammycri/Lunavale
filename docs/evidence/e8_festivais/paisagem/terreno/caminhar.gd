extends "res://docs/evidence/e8_festivais/base/paisagem.gd"
## A real walk through six short passages, with the normal collision
## and camera code. Activate actions only through the private process's
## Input singleton. No keyboard or pointer control reaches the desktop.

const PLANS={
	"cais":{"region":"lake","at":Vector2(1097,669),"day":1,"hour":540,"move":"move_right","steps":70},
	"lampiao":{"region":"lake","at":Vector2(1193,672),"day":1,"hour":1210,"move":"move_right","steps":23},
	"brejo":{"region":"marsh","at":Vector2(1054,705),"day":4,"hour":610,"move":"move_right","steps":70},
	"ciprestes":{"region":"marsh","at":Vector2(352,199),"day":1,"hour":501,"move":"move_right","steps":65},
	"forja":{"region":"stone","at":Vector2(1185,402),"day":1,"hour":570,"move":"move_up","steps":45},
	"geada":{"region":"farm","at":Vector2(902,514),"day":43,"hour":490,"move":"move_left","steps":48}
}
const TICKS=100
const INTERVAL=4
var pixels:PackedByteArray
var pitch:int
var padding:int
var movie:Dictionary={}

func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if output.is_empty() or profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/"):
		quit(2)
		return
	scene=load("res://scenes/release.tscn").instantiate()
	root.add_child(scene)
	scene.set_process(false)
	game=root.get_node("Game")
	game.new_game()
	game.world_seed=31057
	scene.started=true
	scene.ui.close()
	scene.ui.hud.hide()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps=0
	resize_to(PLAYER_VIEW)
	movie={"input":"Input.action_press in a private Godot instance","ticks":TICKS,"hz":60,"interval":INTERVAL,"shots":{}}
	for name:String in PLANS:
		var plan:Dictionary=PLANS[name]
		game.day=plan.day
		game.minutes=plan.hour
		scene.set_region(plan.region,plan.at,false)
		if not scene.world.has_method("has_painted_terrain") or not scene.world.has_painted_terrain():
			errors.append("Missing painting "+plan.region)
			continue
		var surface:Node2D=scene.world._painted
		var im:Image=surface.colors.field.get_image()
		pixels=im.get_data()
		pitch=im.get_width()
		padding=surface.colors.bleed
		if name=="ciprestes":scene.hero=approach_pool()
		scene.update_camera(.0,true)
		for tick in 20:
			game.minutes=plan.hour
			scene._process(1./60)
			await process_frame
		var begin:Vector2=scene.hero
		var row={"region":plan.region,"day":plan.day,"minutes":plan.hour,
			"from":[begin.x,begin.y],"step_count":0,"moves":0,"pool_contact":0,"deep_contact":0,
			"mounted":true,"frames":0}
		var foot:Vector3=surface.last_foot
		var last:Vector2=begin
		Input.action_press(plan.move)
		for tick in TICKS:
			if tick==plan.steps:Input.action_release(plan.move)
			game.minutes=plan.hour
			scene._process(1./60.)
			await process_frame
			await RenderingServer.frame_post_draw
			if scene.world.region!=plan.region:
				errors.append("Early transition "+name)
				break
			var p:Vector2=scene.hero
			if foot!=surface.last_foot:
				foot=surface.last_foot
				row.step_count+=1
			if p!=last:row.moves+=1
			if is_wet(p):row.pool_contact+=1
			if scene.world.touches_water(p):row.deep_contact+=1
			last=p
			if tick%INTERVAL!=0:continue
			save_picture("%s-%03d"%[name,tick])
			row.frames+=1
		Input.action_release(plan.move)
		row["to"]=[last.x,last.y]
		movie.shots[name]=row
		if row.moves<10:errors.append("No walk recorded "+name)
		if name=="ciprestes" and (row.pool_contact<8 or row.deep_contact>0 or row.step_count<3):
			errors.append("Hollow not sampled")
	movie["errors"]=Array(errors)
	print(errors)
	var file:=FileAccess.open(output.path_join("movie.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(movie,"  ")+"\n")
	var clean:=await Shutdown.shutdown(self,scene)
	quit(0 if clean.released and errors.is_empty() else 1)

func is_wet(p:Vector2)->bool:
	var v:int=pixels[(floori(p.y)+padding)*pitch+floori(p.x)+padding]
	return v>=176 and v<=207

func approach_pool()->Vector2:
	# Find the water-washed foot of the cypress grove, clear of obstacles
	# and close to its southern lip so the actor stays visible.
	var candidate:Vector2=PLANS.ciprestes.at
	var best:=-INF
	for y in range(242,124,-6):
		for x in range(260,583,12):
			var count:=0
			var blocked:=false
			for step in range(0,158,4):
				var p:=Vector2(x+step,y)
				if not scene.world.walkable(p):
					blocked=true
					break
				if is_wet(p):count+=1
			if blocked or count<13:continue
			var score:float=y*.9+count*.75
			if score>best:
				best=score
				candidate=Vector2(x,y)
	return candidate

