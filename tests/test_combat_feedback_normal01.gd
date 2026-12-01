extends SceneTree

const Driver = preload("res://tests/real_input_driver.gd")
const Shutdown = preload("res://tests/scene_shutdown.gd")
const Layout = preload("res://scripts/combat_feedback_layout.gd")

var main: Node
var game: Node
var driver: RefCounted
var failures: Array[String] = []
var checks := 0

func _initialize() -> void:
	run.call_deferred()

func check(condition: bool, label: String) -> bool:
	checks += 1
	if not condition:
		failures.append(label)
		push_error(label)
	return condition

func run() -> void:
	root.size = Vector2i(960,540)
	root.content_scale_size = root.size
	game = root.get_node("Game")
	var progress := "user://combat_feedback_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(progress)
	game.save_override = progress + "/state.json"
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	driver = Driver.new(main)
	if check(await driver.activate_button("Nova história") and await driver.activate_button("Abrir a porta"),
			"Normal scene opens through the title and prologue"):
		game.world_seed = 82424 - 997
		if check(game.select_dungeon_generation(2,["copper/1x1","copper/2x2"],[Vector2i.ONE,Vector2i(2,2)],false).get("valid",false),
				"Archived copper generation is available"):
			await west_bar()
			await east_damage(0,8)
			root.content_scale_size = Vector2i(640,360)
			root.size = Vector2i(640,360)
			await east_damage(3,2)
			await blocked_guardian()
	driver.release_all()
	driver = null
	var released: Dictionary = await Shutdown.shutdown(self,main)
	check(released.released, "Scene and audio released")
	game.save_override = ""
	for filename: String in DirAccess.get_files_at(progress):
		DirAccess.remove_absolute(progress+"/"+filename)
	DirAccess.remove_absolute(progress)
	print("COMBAT FEEDBACK | %d checks | %d failures" % [checks,failures.size()])
	quit(0 if failures.is_empty() else 1)

func setup(stance: Vector2, facing: Vector2, tier: int) -> void:
	main.set_region("mine",stance,false,1,false)
	main.facing = facing
	game.equipment = tier
	game.hp = game.max_hp()
	game.energy = game.max_energy()
	game.action_rest = 0.0
	main.hurt_timer = 0.0
	main.nav_timer = 100.0
	for enemy: Dictionary in main.enemies:
		enemy.cooldown = 100.0
		enemy.windup = 0.0
		enemy.path = PackedVector2Array()
	await driver.tap_key(KEY_4)

func west_bar() -> void:
	await setup(Vector2(627.3494,657.0878),Vector2.LEFT,3)
	var enemy := find_enemy("enemy:1:1:false:2")
	if not check(not enemy.is_empty(),"Original west slime is present"):
		return
	enemy.pos = Vector2(666.5941,657.3324)
	driver.press_key(KEY_SPACE)
	driver.release_key(KEY_SPACE)
	for step: int in range(18):
		driver.step()
		if step not in [4,8,14]:
			continue
		var layout := await draw_feedback()
		var bar: Dictionary = layout.bars.get(enemy.id,{})
		var placed: Rect2 = bar.get("placed",Rect2())
		if not check(placed.has_area(),"West slime keeps its own visible HP bar"):
			continue
		var actor: Rect2 = layout.local(bar.enemy)
		check(not main._enemy_bar_connected(layout.local(bar.preferred),actor,enemy.pos),
			"Original fixed-height bar crosses mine wall")
		check(main._enemy_bar_connected(layout.local(placed),actor,enemy.pos),
			"Registered bar and connecting path clear the wall")
		check(enemy.hp>0 and enemy.hp<=enemy.max_hp,"The HP fraction comes from the same live enemy")

func east_damage(tier: int, expected: int) -> void:
	await setup(Vector2(525.4031,145.7469),Vector2.RIGHT,tier)
	var enemy := find_enemy("enemy:1:1:false:0")
	if not check(not enemy.is_empty(),"Original east slime is present"):
		return
	enemy.pos = Vector2(525.2703,163.3286)
	enemy.windup = .145
	var before: float = game.hp
	if not check(main.world.has_line_of_sight(enemy.pos,main.hero),"Slime has an unobstructed attack"):
		return
	driver.press_key(KEY_SPACE)
	driver.release_key(KEY_SPACE)
	for step: int in 15:
		driver.step()
	check(is_equal_approx(before-game.hp,float(expected)),"Applied damage matches equipped defense")
	check(main.hurt_timer>0.0 and main.tool_action_timer>0.0,"Invincibility and mining recovery overlap")
	var labels: Array = main.particles.filter(func(p: Dictionary) -> bool: return p.get("hero_damage",false))
	if check(labels.size()==1,"The attack creates a single hero damage label"):
		check(labels[0].text=="−%d" % expected,"Visible label uses the applied damage")
	var layout := await draw_feedback()
	var shown_bars := 0
	for bar: Dictionary in layout.bars.values():
		shown_bars += int(Rect2(bar.placed).has_area())
	var body_boxes: Array[Rect2] = layout.blockers
	if check(body_boxes.size()==layout.base_blocker_count+shown_bars+1,"The queued native draw placed a damage label"):
		var glyph: Rect2 = body_boxes.back().grow(-Layout.MARGIN)
		check(layout.safe.encloses(glyph),"Label stays in the playable area")
		for index: int in range(layout.base_blocker_count):
			check(not glyph.intersects(body_boxes[index]),"Label clears a registered body, tool or HUD obstacle")
	var after: float = game.hp
	enemy.windup = .01
	driver.step()
	check(game.hp==after,"A repeat attack during invincibility changes no HP")

func blocked_guardian() -> void:
	var positions := PackedVector2Array()
	var grid: Array = main.world.data.tiles
	for y: int in range(2,grid.size()-2):
		for x: int in range(2,grid[y].size()-2):
			if grid[y][x]!=1:
				continue
			var near := Vector2(x+.5,y+.5)*32
			for step: Vector2 in [Vector2(2,0),Vector2(0,2),Vector2(2,1),Vector2(1,2),Vector2(2,-1),Vector2(-1,2),Vector2(1,1)]:
				var far := near+step*32
				if main.world.walkable(near) and main.world.walkable(far) and not main.world.has_line_of_sight(near,far):
					positions = [near,far]
					break
			if positions.size()==2:
				break
		if positions.size()==2:
			break
	if not check(positions.size()==2,"Generated floor supplies a short route separated by a wall"):
		return
	await setup(positions[0],Vector2.RIGHT,0)
	var guardian := {"id":"wall_guardian","kind":"guardian","pos":positions[1],"hp":100.0,
		"max_hp":100.0,"windup":.01,"cooldown":1.0,"hurt":0.0,"path":PackedVector2Array()}
	main.enemies.append(guardian)
	var before: float = game.hp
	check(not main.world.has_line_of_sight(guardian.pos,main.hero) and guardian.pos.distance_to(main.hero)<90.0,
		"Guardian is within range across a wall")
	driver.step()
	check(game.hp==before and main.particles.is_empty(),"Blocked attack causes no damage or label")

func find_enemy(id: String) -> Dictionary:
	for enemy: Dictionary in main.enemies:
		if enemy.id==id:
			return enemy
	return {}

func draw_feedback() -> RefCounted:
	main.queue_redraw()
	await process_frame
	await process_frame
	return main._sword_feedback_layout
