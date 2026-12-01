extends "res://tests/test_combat_feedback_layout02.gd"
## Additive readback with one central slime and one nearby bat outside the S capsule.
const BAR_COLOR := Color("e39c81")
const NUMBER_COLOR := Color("f7e1a0")
const RELEASE_BASE := "res://docs/evidence/e1_combat_feedback_pair_20261111/release_base03.json"
const RELEASE_BASE_SHA := "4194f9cb4492e3a05bd762b84b1482be2a162e71474223d3f29684001b568e9d"
const MAIN_PATH := "res://scripts/main.gd"

var active_fixtures: Dictionary = {}
var overlay_observations: Dictionary = {}
var lethal_only := false
var release_base: Dictionary = {}

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg == "--capture" and not capture:
			capture = true
		elif arg == "--only-60" and not only60:
			only60 = true
		elif arg == "--lethal" and not lethal_only:
			lethal_only = true
		elif arg.begins_with("--evidence-root=") and output.is_empty():
			output = arg.trim_prefix("--evidence-root=")
		else:
			quit(2)
			return
	if not output.begins_with("res://test-results/") or ".." in output or output.contains(char(92)) or DirAccess.dir_exists_absolute(output):
		quit(2)
		return
	if capture and DisplayServer.get_name() == "headless":
		quit(2)
		return
	if DirAccess.make_dir_recursive_absolute(output) != OK:
		quit(2)
		return
	only60 = true
	if not await setup():
		await finish("setup_failed")
		return
	if not check_release_selection("startup"):
		await finish("setup_failed")
		return
	if lethal_only:
		await run_lethal_pair()
		check(reports.size() == 1,"Generated-ID lethal scenario reached reporting")
		await finish("completed" if failures.is_empty() else "case_failed")
		return
	var declared: Dictionary = read(ROUTES)
	var fixture: Dictionary = {}
	for route: Dictionary in declared.get("cases",[]):
		if route.view == "down" and route.tier == 0 and route.expects_hit and route.species == "slime":
			fixture = route
			break
	if not check(not fixture.is_empty(),"Preserved independent south/slime route exists"):
		await finish("fixture_failed")
		return
	for side: int in [1,-1]:
		var state: Dictionary = await approach(declared.frozen_start,fixture,60)
		if not state.is_empty():
			await run_pair(state,side)
			reports.append(state)
	check(reports.size() == 2,"Both flank placements completed")
	await finish("completed" if failures.is_empty() else "case_failed")

func run_pair(state: Dictionary, side: int) -> void:
	var flank: String = "east" if side > 0 else "west"
	state.case = "south_pair_bat_%s_60" % flank
	var original: Dictionary = main.enemies[0]
	var companion: Dictionary = original.duplicate(true)
	companion.id = "companion:" + str(state.case)
	companion.kind = "bat"
	companion.pos = Vector2(original.pos) + Vector2(31.0*side,0)
	main.enemies.append(companion)
	var origin: Vector2 = state.origin
	var profile: Dictionary = Own.capture("down",0)
	var shape: Dictionary = Own.local_shape(profile)
	var original_id: String = str(original.id)
	var companion_id: String = str(companion.id)
	active_fixtures = {
		original_id: {"feet":Vector2(original.pos),"kind":"slime","hit":true},
		companion_id: {"feet":Vector2(companion.pos),"kind":"bat","hit":false},
	}
	overlay_observations = {}
	state["schema"] = "lv_combat_feedback_layout02_south_pair03"
	state["normal_base"] = release_receipt()
	state["native_pair_fixtures"] = active_fixtures.duplicate(true)
	state["native_pair_contact"] = []
	state["overlay_observations"] = overlay_observations
	var axis_end: Vector2 = origin + Vector2(shape.b)
	var original_body := Rect2(Vector2(original.pos)+BODY.slime.position,BODY.slime.size)
	var companion_body := Rect2(Vector2(companion.pos)+BODY.bat.position,BODY.bat.size)
	var axis_left: float = origin.x + minf(shape.a.x,shape.b.x)
	var axis_right: float = origin.x + maxf(shape.a.x,shape.b.x)
	var horizontal_gap: float = maxf(companion_body.position.x-axis_right,axis_left-companion_body.end.x)
	state["outside_horizontal_gap"] = horizontal_gap
	check(original_body.has_point(axis_end),"Independent witness: capsule endpoint is inside slime")
	check(horizontal_gap > float(shape.radius)+10.0,"Independent miss: bat stays outside even after the radius")
	for foe: Dictionary in main.enemies:
		check(main.world.has_line_of_sight(origin,foe.pos) and main.world.walkable(foe.pos),"Both bodies on open walkable ground with LOS")
	var inventory: Dictionary = game.inventory.duplicate(true)
	var money: int = game.money
	var skills: Dictionary = game.skills.duplicate(true)
	var receipts: Dictionary = game.reward_receipts.duplicate(true)
	await driver.tap_key(KEY_SPACE)
	if not check(main.sword_active and main.sword_pending and main._s_action.profile == profile and game.energy == 95.0,"One real south sword gesture consumes one fee"):
		return
	var shown: Dictionary = sample_pose(state)
	if capture:
		await save_frame(state,"pair_start",shown)
	var contacts := 0
	for step: int in range(ceili(Timeline.duration("sword")/driver.dt)+2):
		var pending: bool = main.sword_pending
		var contact_due: bool = pending and maxf(0,main.attack_timer-driver.dt) <= Timeline.duration("sword")-Timeline.contact_time("sword")
		if capture and contact_due:
			await save_frame(state,"pair_before_contact",main.family_snapshot())
		driver.step()
		var resolved: bool = pending and not main.sword_pending
		check(resolved == contact_due,"Exactly one native contact crossing")
		if resolved:
			contacts += 1
			state["contact"] = {"resolved":true}
			if not verify_pair_contact(state,profile,shape,original):
				return
		var applied: bool = contacts == 1
		check(main.hero == origin and game.energy == 95.0,"Neither fixture can pull the hero or change the attack fee")
		check(main.enemies.size() == 2 and original.hp == (986.0 if applied else 1000.0) and companion.hp == 1000.0,
			"Only the intersected slime loses HP")
		check(companion.pos == active_fixtures[companion_id].feet,"Bat is never pushed")
		if not main.sword_active:
			break
		shown = sample_pose(state)
		if capture and resolved:
			await save_frame(state,"pair_after_contact",shown)
	check(contacts == 1 and state.keys == [0,1,2,3,4,5,6,7,8] and main._s_action.is_empty(),"Complete native timing with one token and nine sampled pose keys")
	check(game.inventory == inventory and game.money == money and game.skills == skills and game.reward_receipts == receipts,
		"Nonlethal two-actor route has no rewards or receipts")
	driver.step()
	check(main.motion_snapshot().state == "idle","Native action restores idle")
	if capture:
		await save_frame(state,"pair_returned_idle",main.family_snapshot())
	state["after_hp_by_enemy"] = {original_id:original.hp,companion_id:companion.hp}
	state["tagged_particles"] = tagged_numbers()

func tagged_numbers() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for particle: Dictionary in main.particles:
		if particle.has("sword_feedback_enemy"):
			result.append(particle.duplicate(true))
	return result

func verify_pair_contact(state: Dictionary, profile: Dictionary, shape: Dictionary, victim: Dictionary) -> bool:
	var records: Array = main._s_action.contacts
	if not check(records.size() == 2 and main._s_action.resolve_count == 1 and not main._s_action.token_pending,
		"Single token evaluates each enemy exactly once"):
		return false
	var seen: Dictionary = {}
	var origin: Vector2 = state.origin
	for item: Dictionary in records:
		var id: String = item.id
		if not check(active_fixtures.has(id) and not seen.has(id),"Distinct native enemy contact identity"):
			return false
		seen[id] = true
		var foe: Dictionary = active_fixtures[id]
		var kind: String = foe.kind
		var local: Rect2 = BODY[kind]
		var body := Rect2(Vector2(foe.feet)+local.position,local.size)
		var result: Dictionary = item.geometry
		check(item.origin == origin and item.captured_origin == origin and item.profile == profile and item.enemy_before == foe.feet,
			"Pre-recoil position and committed profile are captured per enemy")
		check(item.token_consumed_before_callbacks and item.LOS and result.valid and result.body == body
			and result.axis_a == origin + Vector2(shape.a) and result.axis_b == origin + Vector2(shape.b) and result.radius == shape.radius,
			"Actual contact uses the registered per-species body and literal authored capsule")
		check(item.admitted == foe.hit and result.hit == foe.hit,"Independent hit and miss outcomes agree")
		if foe.hit:
			check(result.distance_squared == 0.0 and Own.Backend.closed_contains(body,item.point_before_knockback),"Hit witness belongs to the pre-recoil slime")
			var push: Vector2 = (Vector2(foe.feet)-origin).normalized()*12.0
			var after: Vector2 = main.world.move_actor(foe.feet,push)
			check(victim.pos == after,"Exactly one native 12px knockback on the intersected enemy")
			var numbers: Array[Dictionary] = tagged_numbers()
			check(numbers.size() == 1 and numbers[0].sword_feedback_enemy == id and numbers[0].text == "14"
				and numbers[0].sword_feedback_start == after-Vector2(0,42),"One tagged damage number uses the hit enemy's post-recoil origin")
		else:
			check(result.distance_squared >= pow(float(state.outside_horizontal_gap)-0.001,2.0)
				and item.point_before_knockback == Vector2.INF,"Miss has positive independent separation and no impact witness")
	state["native_pair_contact"] = records.duplicate(true)
	return true

func check_feedback_frame(layout: Dictionary, state: Dictionary, stage: String) -> void:
	if not check(not layout.is_empty() and layout.safe.has_area(),"Native pair frame has an actual safe region"):
		return
	var avoid: Array[Rect2] = []
	for index: int in range(int(layout.base_blocker_count)):
		avoid.append(layout.blockers[index])
	var wanted: bool = not state.contact.is_empty()
	var deceased: bool = bool(state.get("lethal",false)) and wanted
	var active_ids: Array = active_fixtures.keys()
	if deceased:
		active_ids.erase(state.victim_id)
	check(layout.bars.size() == active_ids.size(),"Each live foe has a distinct visible bar")
	for id: String in layout.bars:
		var bar: Dictionary = layout.bars[id]
		var chosen: Rect2 = bar.placed
		check(active_ids.has(id) and chosen.has_area() and Layout.fits(chosen,layout.safe,avoid),
			"Bar clears hero, weapon, effects, HUD and all earlier bars")
		check(bar.enemy.has_area() and not chosen.intersects(bar.enemy) and rect_gap(chosen,bar.enemy) <= 24.0,
			"Bar stays visibly close to its own registered enemy silhouette")
		for other: Dictionary in layout.bars.values():
			check(not chosen.intersects(other.enemy),"Bar leaves both enemy silhouettes clear")
		avoid.append(chosen.grow(2.0))
	check(layout.numbers.size() == int(wanted),"Only the real hit has a visible damage number")
	for number: Dictionary in layout.numbers:
		var chosen: Rect2 = number.placed
		check(active_fixtures[number.enemy].hit and chosen.has_area() and Layout.fits(chosen,layout.safe,avoid),
			"Number identifies the hit enemy and clears hero, effects, HUD and both bars")
		if deceased:
			check(number.enemy == state.victim_id and not layout.bars.has(number.enemy),
				"Only the deceased enemy's tagged number remains; its bar is gone")
			var last_feet: Vector2 = driver.world_to_screen(state.lethal_feet)
			check(chosen.get_center().distance_to(last_feet) <= 72.0,"Lethal number stays near the last recorded hit position")
		else:
			var target: Rect2 = layout.bars[number.enemy].enemy
			check(rect_gap(chosen,target) <= 24.0,"Number stays near the enemy that took damage")
		for bar: Dictionary in layout.bars.values():
			check(not chosen.intersects(bar.enemy),"Damage number leaves both enemy silhouettes clear")
		avoid.append(chosen.grow(2.0))
	check(layout.texture_reads == layout.source_bounds_cache,"One image read per exact source region")
	var bars: Array = layout.bars.values()
	var collision: bool = bars.size() == 2 and bars[0].anchor.intersects(bars[1].anchor)
	if not bool(state.get("lethal",false)) and stage in ["pair_start","pair_before_contact"]:
		check(collision,"The two ordinary enemy-relative bar anchors overlap before layout")
	overlay_observations[stage] = {"layout":layout,"bar_anchors_intersect":collision}

static func rect_gap(a: Rect2, b: Rect2) -> float:
	var x: float = maxf(0,maxf(a.position.x-b.end.x,b.position.x-a.end.x))
	var y: float = maxf(0,maxf(a.position.y-b.end.y,b.position.y-a.end.y))
	return Vector2(x,y).length()

func save_frame(state: Dictionary, stage: String, shown: Dictionary) -> void:
	var count: int = frames.size()
	await super.save_frame(state,stage,shown)
	if frames.size() != count+1:
		return
	var row: Dictionary = frames.back()
	var image: Image = Image.load_from_file(ProjectSettings.globalize_path(row.path))
	if not check(not image.is_empty(),"Actual pair viewport PNG readable"):
		return
	var layout: Dictionary = row.feedback
	if layout.is_empty():
		return
	var pixels: Dictionary = {}
	for id: String in layout.bars:
		pixels[id] = count_color(image,layout.bars[id].placed,BAR_COLOR)
		check(pixels[id] >= 100,"Each full-color enemy bar rendered distinctly in its own native box")
	for number: Dictionary in layout.numbers:
		pixels["number:"+str(number.enemy)] = count_color(image,number.placed,NUMBER_COLOR)
		check(pixels["number:"+str(number.enemy)] > 0,"Damage glyph has visible native fill pixels")
	row["pair_exact_color_pixels"] = pixels
	row["enemy_screen_by_id"] = {}
	for foe: Dictionary in main.enemies:
		row.enemy_screen_by_id[foe.id] = driver.world_to_screen(foe.pos)
	overlay_observations[stage]["exact_color_pixels"] = pixels

static func count_color(image: Image, rect: Rect2, color: Color) -> int:
	var left: int = maxi(0,floori(rect.position.x)-1)
	var top: int = maxi(0,floori(rect.position.y)-1)
	var right: int = mini(image.get_width(),ceili(rect.end.x)+1)
	var bottom: int = mini(image.get_height(),ceili(rect.end.y)+1)
	var count := 0
	for y: int in range(top,bottom):
		for x: int in range(left,right):
			if image.get_pixel(x,y).to_rgba32() == color.to_rgba32():
				count += 1
	return count

func mine_corridor() -> Vector2:
	for y: int in range(2,int(main.world.data.height)-5):
		for x: int in range(2,int(main.world.data.width)-2):
			var center := Vector2(x*32+16,y*32+16)
			var clear: bool = main.world.has_line_of_sight(center,center+Vector2(0,80))
			for dy: int in range(0,81,4):
				clear = clear and main.world.walkable(center+Vector2(0,dy))
			var flank := center+Vector2(22,10)
			if clear and main.world.walkable(flank) and main.world.has_line_of_sight(center,flank):
				return center
	return Vector2.INF

func run_lethal_pair() -> void:
	driver.release_all()
	main.ui.close()
	game.save_override = private_dir + "/lethal_pair.json"
	game.set_flag("talk_rony")
	main.show_mine_entry(false)
	if not check(await driver.activate_button("Entrar no piso 1"),"Real mine entry and current floor identity"):
		return
	var corridor: Vector2 = mine_corridor()
	if not check(corridor.is_finite(),"Generated mine has an open vertical corridor and a nearby flank"):
		return
	main.set_region("mine",corridor,false,1,false)
	var generated: Dictionary = {}
	for foe: Dictionary in main.enemies:
		if foe.kind == "slime" and game._valid_current_dungeon_id(str(foe.id)):
			generated = foe.duplicate(true)
			break
	if not check(not generated.is_empty(),"Lethal actor uses a real generated slime identity"):
		return
	main.enemies.clear()
	driver.steer(Vector2.DOWN)
	driver.step()
	driver.release_all()
	await driver.tap_key(KEY_5)
	var origin: Vector2 = main.hero
	var victim: Dictionary = generated.duplicate(true)
	victim.pos = origin+Vector2(0,23)
	victim.hp = 1.0
	victim.max_hp = 1.0
	victim.cooldown = 10.0
	victim.windup = 0.0
	victim.path = PackedVector2Array()
	victim.moving = false
	var companion: Dictionary = victim.duplicate(true)
	companion.id = "review:lethal-companion"
	companion.kind = "bat"
	companion.pos = origin+Vector2(22,8)
	companion.hp = 1000.0
	companion.max_hp = 1000.0
	main.enemies.assign([victim,companion])
	var profile: Dictionary = Own.capture("down",0)
	var shape: Dictionary = Own.local_shape(profile)
	var gap: float = 22.0-7.0-maxf(shape.a.x,shape.b.x)
	if not check(main.world.walkable(companion.pos) and main.world.walkable(victim.pos)
		and main.world.has_line_of_sight(origin,companion.pos) and main.world.has_line_of_sight(origin,victim.pos)
		and gap > float(shape.radius)+2.0,"Controlled generated-ID target and fixture companion are on open valid geometry"):
		return
	var victim_id: String = str(victim.id)
	active_fixtures = {
		victim_id:{"feet":Vector2(victim.pos),"kind":"slime","hit":true},
		companion.id:{"feet":Vector2(companion.pos),"kind":"bat","hit":false},
	}
	overlay_observations = {}
	var lethal_feet: Vector2 = main.world.move_actor(victim.pos,Vector2(0,12))
	var floor_namespace: String = game.current_dungeon_namespace()
	var receipt := "combat:"+floor_namespace+":"+victim_id
	var state: Dictionary = {
		"schema":"lv_combat_feedback_layout02_south_lethal03","case":"south_pair_lethal_60","normal_base":release_receipt(),
		"lethal":true,"view":"down","material":"starter","tier":0,"species":"slime","expects_hit":true,
		"victim_id":victim_id,"lethal_feet":lethal_feet,"contact":{},"origin":origin,"expected_damage":14.0,
		"outside_horizontal_gap":gap,"keys":[],"native_pair_fixtures":active_fixtures.duplicate(true),
		"overlay_observations":overlay_observations,"namespace":floor_namespace,"receipt":receipt,
	}
	reports.append(state)
	game.energy = 100.0
	game.action_rest = 30
	var money: int = game.money
	var copper: int = game.count("copper")
	var xp: int = game.skills.combat
	var receipts: int = game.reward_receipts.size()
	await driver.tap_key(KEY_SPACE)
	if not check(main.sword_active and main.sword_pending and game.energy == 95.0,"Real south hit on generated-ID target"):
		return
	var shown: Dictionary = sample_pose(state)
	if capture:
		await save_frame(state,"lethal_start",shown)
	for step: int in range(ceili(Timeline.duration("sword")/driver.dt)+2):
		var pending: bool = main.sword_pending
		var due: bool = pending and maxf(0,main.attack_timer-driver.dt) <= Timeline.duration("sword")-Timeline.contact_time("sword")
		if capture and due:
			await save_frame(state,"lethal_before_contact",main.family_snapshot())
		driver.step()
		var resolved: bool = pending and not main.sword_pending
		check(resolved == due,"Single lethal contact at the same native crossing")
		if resolved:
			state.contact = {"resolved":true}
			if not verify_pair_contact(state,profile,shape,victim):
				return
			check(main.enemies.size() == 1 and main.enemies[0].id == companion.id and companion.hp == 1000.0,
				"Native reward removes only the generated target; the untouched companion survives")
		if not main.sword_active:
			break
		shown = sample_pose(state)
		if capture and resolved:
			await save_frame(state,"lethal_after_contact",shown)
	check(not state.contact.is_empty() and main._s_action.is_empty() and game.energy == 95.0,
		"Lethal action releases its context with the ordinary fee")
	check(game.reward_receipts.has(receipt) and game.reward_receipts.size() == receipts+1 and game.removed.has(victim_id)
		and game.money == money+5 and game.count("copper") == copper+1 and game.skills.combat == xp+10,
		"Exactly one native receipt, removal, item, money and XP awarded")
	driver.step()
	check(main.motion_snapshot().state == "idle" and tagged_numbers().size() == 1,
		"The deceased target's number outlives the active swing")
	if capture:
		await save_frame(state,"lethal_returned_idle",main.family_snapshot())
	state["after_hp_by_enemy"] = {victim_id:victim.hp,companion.id:companion.hp}
	state["tagged_particles"] = tagged_numbers()

func pins(phase: String) -> void:
	if not check(FileAccess.get_sha256(RELEASE_BASE) == RELEASE_BASE_SHA,phase+" exact rod/net release base manifest"):
		return
	release_base = read(RELEASE_BASE)
	if not check(release_base.get("schema") == "lv_combat_feedback_pair_release_base03"
		and release_base.historical.path == FREEZE
		and FileAccess.get_sha256(FREEZE) == release_base.historical.sha256
		and freeze.pins.size() == int(release_base.historical.pins)
		and freeze.pins[MAIN_PATH] == release_base.historical.main_sha256,
		phase+" historical freeze is preserved and has the expected predecessor"):
		return
	for path: String in freeze.pins:
		var expected: String = release_base.main.sha256 if path == MAIN_PATH else freeze.pins[path]
		check(FileAccess.get_sha256(path) == expected,phase+" exact base/source pin "+path)
	for tool: String in ["rod","net"]:
		var selection: Dictionary = release_base.selection[tool]
		var pointer_path: String = selection.pointer
		var pointer: Dictionary = read(pointer_path)
		check(FileAccess.get_sha256(pointer_path) == selection.pointer_sha256
			and pointer == selection.document and pointer.get("review_status") == "approved"
			and FileAccess.get_sha256(selection.document.path) == selection.document.sha256,
			phase+" exact approved "+tool+" pointer and profile")
	for path: String in release_base.pins:
		check(FileAccess.get_sha256(path) == release_base.pins[path],phase+" published tool source "+path)
	if phase == "after" and is_instance_valid(main):
		check_release_selection("teardown")

func check_release_selection(phase: String) -> bool:
	var rod: bool = main._rod_selected and main._rod_presentation != null
	var net: bool = main._net_selected and main._net_motion != null
	return check(rod and net,phase+" native Main actually loaded both selected tool families")

func release_receipt() -> Dictionary:
	return {
		"commit":release_base.commit,"main_sha256":release_base.main.sha256,"manifest_sha256":RELEASE_BASE_SHA,
		"historical_freeze_sha256":release_base.historical.sha256,
		"rod":release_base.selection.rod.pointer_sha256,
		"net":release_base.selection.net.pointer_sha256,
		"rod_loaded":main._rod_selected and main._rod_presentation != null,
		"net_loaded":main._net_selected and main._net_motion != null,
	}
