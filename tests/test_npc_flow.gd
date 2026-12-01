extends SceneTree
## Continuous production-controller movement, not just path graph reachability.
const SceneShutdown = preload("res://tests/scene_shutdown.gd")
var game: Node
var main: Node
var failures: Array[String]=[]
var checks:=0

func _initialize() -> void: _run.call_deferred()

func _check(ok: bool, text: String) -> void:
	checks+=1
	if not ok and failures.size()<30: failures.append(text)

func _run() -> void:
	game=root.get_node("Game")
	var directory: String="user://npc_flow_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory)
	game.save_override=directory+"/state.json"
	main=load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	main.new_game()
	main.ui.close()
	main.music.set_volume(0)
	for fixture: Array in [["town",1,720.0],["lake",1,900.0],["marsh",4,900.0]]:
		game.day=fixture[1]
		game.minutes=420
		main.set_region(fixture[0],Vector2(1400,1000),false)
		main.update_npcs(0)
		var starts: Dictionary={}
		for npc: Dictionary in main.available_npcs(): starts[npc.id]=main.npc_position(npc)
		game.minutes=fixture[2]
		main.update_npcs(0)
		for npc: Dictionary in main.available_npcs():
			_check(main.npc_position(npc)==starts[npc.id],"Schedule changes never teleport "+str(npc.id))
		for frame: int in range(2700):
			var previous: Dictionary={}
			for npc: Dictionary in main.available_npcs(): previous[npc.id]=main.npc_position(npc)
			main.update_npcs(1.0/30.0)
			for npc: Dictionary in main.available_npcs():
				var now: Vector2=main.npc_position(npc)
				_check(now.distance_to(previous[npc.id])<=26.0/30.0+0.002,"Walking speed cannot jump: "+str(npc.id))
				if frame%30==0: _check(main.world.walkable(now),"Feet remain outside water and furniture: "+str(npc.id))
		for npc: Dictionary in main.available_npcs():
			var destination: Dictionary=main.npc_routine.destination(npc,game.minutes,game.is_raining())
			_check(main.npc_position(npc).distance_to(destination.target)<1.1,"Resident reaches actual routine destination: "+str(npc.id))
			_check(not main.npc_states[npc.id].moving,"Resident settles into idle after arriving: "+str(npc.id))
		var npc: Dictionary=main.available_npcs()[0]
		main.hero=main.npc_position(npc)+Vector2(0,40)
		var before: Vector2=main.npc_position(npc)
		game.minutes=1200
		main.update_npcs(1)
		_check(main.npc_position(npc)==before,"Nearby resident pauses to make interaction possible")
		var saved_position: Vector2=main.npc_position(npc)
		main.set_region("farm",Vector2(800,700),false)
		main.set_region(fixture[0],Vector2(1400,1000),false)
		_check(main.npc_position(npc)==saved_position,"Leaving and returning preserves resident feet within the session")
	game.day=1
	game.flags.boss8=true
	game.clovis=false
	main.set_region("stone",Vector2(1400,1000),false)
	for frame: int in range(30): main.update_npcs(1)
	_check(main.npc_position(main._person("clovis"))==Vector2(928,448) and not main.npc_states.clovis.moving,"Dormant Clovis never walks before repair")
	main.new_game()
	_check(main.npc_states.is_empty(),"New journey clears residents from the previous session")
	var shutdown_result: Dictionary=await SceneShutdown.shutdown(self,main)
	main=null
	_check(shutdown_result.released,"Scene/audio teardown: "+str(shutdown_result.retained))
	game.save_override=""
	for file: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+file)
	DirAccess.remove_absolute(directory)
	for failure: String in failures: push_error(failure)
	print(("PASS" if failures.is_empty() else "FAIL")+": %d continuous NPC controller checks; %d failures; isolated saves."%[checks,failures.size()])
	quit(0 if failures.is_empty() else 1)

