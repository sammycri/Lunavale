extends SceneTree
## Actual title/action/inventory input. Deliberate fixtures: generated floor4,
## guardian reduced to one HP, capped inventory/money. This isolates the final
## blow/reward transaction; it is not a combat-balance or discovery playtest.
const Driver := preload("res://tests/real_input_driver.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")
var main: Node
var game: Node
var driver: RefCounted
var checks := 0
var failures: Array[String]=[]

func _initialize() -> void: _run.call_deferred()
func check(ok: bool, message: String) -> void:
	checks+=1
	if not ok: failures.append(message)
func click(prefix: String) -> void:
	check(await driver.activate_button(prefix),"Input activates "+prefix)
func _run() -> void:
	root.size=Vector2i(960,540)
	root.content_scale_size=Vector2i(960,540)
	game=root.get_node("Game")
	var directory: String="user://reward_flow_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory)
	game.save_override=directory+"/state.json"
	main=load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	driver=Driver.new(main)
	await click("Nova história")
	await click("Abrir a porta")
	main.set_region("mine",Vector2.ZERO,false,4)
	var guardian: Dictionary={}
	for enemy: Dictionary in main.enemies:
		if enemy.kind=="guardian": guardian=enemy; break
	check(not guardian.is_empty(),"Real generated floor has its guardian")
	if not guardian.is_empty():
		guardian.hp=1.0
		main.enemies=[guardian]
		var found := false
		for direction: Vector2 in [Vector2.DOWN,Vector2.UP,Vector2.RIGHT,Vector2.LEFT]:
			var feet: Vector2=guardian.pos+direction*24
			if main.world.walkable(feet) and main.world.has_line_of_sight(feet,guardian.pos):
				main.hero=feet
				main.facing=-direction
				found=true
				break
		check(found,"Final-blow fixture has a valid approach")
		for id: String in ["copper","crystal","stew"]: game.inventory[id]=game.MAX_COUNT
		game.money=game.MAX_COUNT
		game.energy=100
		game.action_rest=20
		var xp: int=int(game.skills.combat)
		await driver.tap_key(KEY_5)
		await driver.tap_key(KEY_SPACE)
		await driver.advance(0.14)
		check(game.flag("boss4") and game.removed.get(guardian.id,false) and main.enemies.is_empty(),"A real sword contact commits guardian removal and opens the path")
		check(game.pending_rewards.size()==1 and int(game.skills.combat)==xp+45,"Capped loot is preserved while combat XP is granted exactly once")
		check(game.count("copper")==game.MAX_COUNT and game.money==game.MAX_COUNT,"Overflow never wraps or discards current items/currency")
		await driver.tap_key(KEY_ESCAPE)
		await click("Menu principal")
		await click("Continuar")
		check(game.pending_rewards.size()==1 and game.flag("boss4") and int(game.skills.combat)==xp+45,"Title/Continue preserves pending loot, XP and guardian state")
		var guardians := 0
		for enemy: Dictionary in main.enemies:
			if enemy.kind=="guardian": guardians+=1
		check(guardians==0,"Rebuilding the floor cannot revive the defeated guardian")
		await driver.tap_key(KEY_I)
		await click("Ver recompensas")
		await click("Recolher recompensas")
		check(game.pending_rewards.size()==1 and int(game.skills.combat)==xp+45,"Claim with no capacity preserves the debt and cannot repeat XP")
		# Undo only the artificial capacity fixture using the normal transaction.
		# Existing storage/sale suites separately exercise player capacity relief.
		check(game.consume({"copper":1,"crystal":3,"stew":2}),"Fixture capacity is released through a validated transaction")
		game.money-=25
		await click("Recolher recompensas")
		check(game.pending_rewards.is_empty() and game.count("copper")==game.MAX_COUNT and game.count("crystal")==game.MAX_COUNT and game.count("stew")==game.MAX_COUNT and game.money==game.MAX_COUNT,"Claim grants the whole stored guardian loot once")
		check(int(game.skills.combat)==xp+45,"Successful claim never repeats combat XP")
		await driver.tap_key(KEY_ESCAPE)
		await driver.tap_key(KEY_ESCAPE)
		await driver.tap_key(KEY_ESCAPE)
		await click("Menu principal")
		await click("Continuar")
		check(game.pending_rewards.is_empty() and int(game.skills.combat)==xp+45,"Claim survives another title/Continue without reappearing")
	for failure: String in driver.failures: check(false,"Input: "+failure)
	var events: int=driver.event_count
	driver.release_all()
	driver.main=null
	driver.tree=null
	driver=null
	var shutdown: Dictionary=await Shutdown.shutdown(self,main)
	main=null
	check(shutdown.released,"Scene/audio teardown releases resources")
	game.save_override=""
	for filename: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)
	for failure: String in failures: push_error(failure)
	print(("PASS" if failures.is_empty() else "FAIL")+": %d reward-input checks; %d real input events; isolated full-stack fixtures."%[checks,events])
	quit(0 if failures.is_empty() else 1)
