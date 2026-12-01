extends SceneTree
## Source-level notification regression with named fixtures, not an Android/iOS
## suspend certification. Uses an isolated slot and never the player's profile.
const Shutdown := preload("res://tests/scene_shutdown.gd")
const WorkApproach := preload("res://tests/work_contact_approach.gd")
var main: Node
var game: Node
var checks := 0
var failures: Array[String]=[]

func _initialize() -> void: _run.call_deferred()
func check(ok: bool, message: String) -> void:
	checks+=1
	if not ok: failures.append(message)

func _run() -> void:
	root.size=Vector2i(960,540)
	root.content_scale_size=Vector2i(960,540)
	game=root.get_node("Game")
	var directory: String="user://lifecycle_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory)
	game.save_override=directory+"/state.json"
	main=load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	main.new_game()
	main.ui.close()
	# Fresh farm cell, full energy, no enemies or ambient resources. Start the
	# real tool action, then interrupt before its contact rather than editing it.
	main.set_region("farm",Vector2(624,656),false)
	main.facing=Vector2.DOWN
	main.tool=0
	game.action_rest=10.0
	main.use_tool()
	main._process(0.10)
	check(not main.pending_tool_action.is_empty(),"Fixture starts a pending hoe contact")
	Input.action_press("move_left")
	Input.action_press("run")
	var result: Dictionary=main.handle_app_interruption("suspend_fixture")
	check(bool(result.success) and game.has_save(),"Interruption checkpoints the isolated session")
	check(main.ui.modal and main.ui.screen_id=="pause","Interruption pauses the live world")
	check(not Input.is_action_pressed("move_left") and not Input.is_action_pressed("run"),"Interruption releases held movement")
	var timer: float=main.tool_action_timer
	main._process(0.7)
	check(is_equal_approx(main.tool_action_timer,timer) and not game.plots.has("19,21"),"Paused interruption cannot advance pending contact")
	var saved_hash: String=FileAccess.get_sha256(game.save_override)
	check(main.handle_app_interruption("focus_after_suspend").reason_code=="already_interrupted" and FileAccess.get_sha256(game.save_override)==saved_hash,"Repeated interruption cannot repeat the checkpoint")
	main.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	check(main.ui.modal,"Resume leaves the pause visible until the player continues")
	main.continue_game()
	check(main.pending_tool_action.is_empty() and main.tool_action_timer==0 and not game.plots.has("19,21") and game.energy==100,"Continue cancels the uncommitted action without energy loss or hidden effect")
	# Real generated floor, first ore: a contact and its removal ledger must
	# survive a notification checkpoint and reconstruction of the same floor.
	main.set_region("mine",Vector2.ZERO,false,1)
	main.enemies.clear()
	var ore: Dictionary=main.world.resources[0]
	var ore_id: String=ore.id
	var starting_hp: int=ore.hp
	var approaches:=WorkApproach.candidates(main.world,ore)
	check(not approaches.is_empty(),"Partial-resource fixture has a body-valid approach to its actual work face")
	if not approaches.is_empty():
		# Explicit independent checkpoint fixture; this suite isolates notification
		# and persistence, while normal walking/input is covered by material_flow.
		main.hero=approaches[0].feet
		main.facing=approaches[0].heading
	main.tool=3
	game.energy=100
	game.action_rest=10
	main.collect_resource(ore)
	main._process(0.22)
	check(int(ore.hp)==maxi(0,starting_hp-1),"Actual pickaxe contact updates the fixture ore")
	var hp_after: int=ore.hp
	main.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	result=main.handle_app_interruption("focus_lost_fixture")
	check(bool(result.success),"Partial-resource checkpoint succeeds")
	main.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	main.continue_game()
	var reconstructed: Dictionary={}
	for candidate: Dictionary in main.world.resources:
		if candidate.id==ore_id: reconstructed=candidate; break
	check(not reconstructed.is_empty() and int(reconstructed.hp)==hp_after,"Continue reconstructs the same partial resource HP")
	check(game.energy==96 and main.pending_tool_action.is_empty(),"Committed contact is neither charged nor applied twice")
	# I/O obstruction is deliberate and local. The last valid primary must stay
	# byte-identical; the live journey stays paused and can be resumed/retried.
	DirAccess.make_dir_recursive_absolute(game.save_override+".tmp")
	var blocker:=FileAccess.open(game.save_override+".tmp/blocker",FileAccess.WRITE)
	blocker.store_string("isolated fixture")
	blocker.close()
	saved_hash=FileAccess.get_sha256(game.save_override)
	main.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	game.money+=1
	result=main.handle_app_interruption("write_failure_fixture")
	check(not bool(result.success) and FileAccess.get_sha256(game.save_override)==saved_hash,"Write failure preserves the last valid primary")
	check(not bool(main.handle_app_interruption("repeat_failed_checkpoint").success),"A repeated notification cannot report a failed checkpoint as saved")
	check(main.ui.modal and main.started,"Failed checkpoint leaves the live session recoverable")
	DirAccess.remove_absolute(game.save_override+".tmp/blocker")
	DirAccess.remove_absolute(game.save_override+".tmp")
	main.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	check(bool(main.handle_app_interruption("retry_fixture").success),"Checkpoint can be retried after I/O recovers")
	var shutdown: Dictionary=await Shutdown.shutdown(self,main)
	main=null
	check(shutdown.released,"Scene/audio teardown releases resources")
	game.save_override=""
	for filename: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)
	for failure: String in failures: push_error(failure)
	print(("PASS" if failures.is_empty() else "FAIL")+": %d app-lifecycle checks; isolated notifications/IO fixtures, no device certification."%checks)
	quit(0 if failures.is_empty() else 1)
