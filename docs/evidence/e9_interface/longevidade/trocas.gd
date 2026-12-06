extends "res://docs/evidence/e9_interface/levantamento/telas.gd"
## Repeated transitions in one resident campaign, in a deterministic permutation.
## Measures construction, frame latency, and retention after releasing each page.
const DIMS:=[Vector2i(960,540),Vector2i(640,360),Vector2i(480,280),Vector2i(840,360)]
var opens:=0
var repeats:=16
var pulse:FileAccess
var origin:Dictionary
var start:int
var seed_:int=658379
var permutations:Array
var held_frames:=3
var fixed:PackedStringArray
var clear_previous:=false
var pair_=null
var haste:=false
var durations:Array[Dictionary]

func run()->void:
	var isolated:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if isolated.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(isolated+"/") or output.is_empty() or DisplayServer.get_name()=="headless":
		quit(2)
		return
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--rounds="):repeats=int(arg.get_slice("=",1))
		if arg=="--rapid":haste=true
		if arg.begins_with("--only="):fixed=arg.get_slice("=",1).split(",")
		if arg=="--clear":clear_previous=true
		if arg=="--pair":pair_=load("res://scripts/interface/postcard.gd")
	start=Time.get_ticks_usec()
	pulse=FileAccess.open(output.path_join("pulso.jsonl"),FileAccess.WRITE)
	scene=load(CANDIDATE).new() if candidate else load(SCENE).instantiate()
	scene.save_directory="user://banco_papeis"
	root.add_child(scene)
	scene.set_process(false)
	game=root.get_node("Game")
	game.new_game()
	scene.set_up_new_progress()
	game.world_seed=206104
	game.day=1
	game.minutes=610
	scene.started=true
	scene.ui.close()
	scene.set_region("town",Vector2(815,620),false)
	scene._process(0.01)
	scene.update_camera(0.0,true)
	await settle(10)
	origin=resources()
	var rng:=RandomNumberGenerator.new()
	rng.seed=seed_
	for sample:int in repeats:
		var keys:=SCREENS.duplicate()
		keys.erase("mundo")
		if fixed:keys.assign(fixed)
		if sample:
			for x in keys.size():
				var k:=rng.randi_range(x,keys.size()-1)
				var tmp:String=keys[x]
				keys[x]=keys[k]
				keys[k]=tmp
		var dims:Vector2i=DIMS[sample%DIMS.size()]
		root.size=dims
		root.content_scale_size=dims
		scene.ui.large_story_text=sample%8>=4
		scene.ui.set_safe_insets(Vector4(22,5,13,9) if sample%4==3 else Vector4.ZERO)
		await settle(3)
		for key:String in keys:
			if clear_previous:
				scene.ui.close()
				await settle(5)
			var discard:=pair_!=null and sample%16<8
			if discard:pair_.clear_prints()
			var frame_start:=Time.get_ticks_usec()
			open_page(key)
			var built:=Time.get_ticks_usec()-frame_start
			if not is_instance_valid(scene.ui.panel) or not scene.ui.modal or scene.ui.panel.is_queued_for_deletion():
				print("absent ",key)
				quit(1)
				return
			var frames:=rng.randi_range(0,2) if haste else held_frames
			var first:=-1
			if frames:
				await RenderingServer.frame_post_draw
				first=Time.get_ticks_usec()-frame_start
				for i:int in frames-1:await process_frame
			durations.append({"key":key,"round":sample,"discard":discard,"build":built,"frame":first,"held":frames,"controls":scene.ui.panel.get_child_count()})
			opens+=1
		scene.ui.close()
		await settle(8)
		var now:=resources()
		now["round"]=sample
		now["width"]=dims.x
		pulse.store_line(JSON.stringify(now))
		pulse.flush()
	pulse.close()
	var out:=FileAccess.open(output.path_join("trocas.json"),FileAccess.WRITE)
	out.store_string(JSON.stringify({"seed":seed_,"opens":opens,"repeats":repeats,"haste":haste,"initial":origin,"final":resources(),"usec":durations}))
	out.close()
	var result:=await Shutdown.shutdown(self,scene)
	print(opens," menus, ",repeats," rounds.")
	quit(0 if result else 1)

func resources()->Dictionary:
	return {"wall_ms":(Time.get_ticks_usec()-start)/1000.0,"count":opens,
		"nodes":get_node_count(),"orphans":int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)),
		"resources":int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),
		"tex":int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)),
		"static":OS.get_static_memory_usage()}
