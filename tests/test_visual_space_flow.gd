extends SceneTree
## True Main/normal input with an isolated five-prop fixture. No campaign,
## human discovery, GPU beauty or physical device claim. No personal saves.
const Driver := preload("res://tests/real_input_driver.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")
const Geometry := preload("res://scripts/visual_prop_geometry.gd")
const PropCatalog := preload("res://scripts/visual_prop_catalog.gd")
const MineralGeometry := preload("res://scripts/resource_geometry.gd")
const WorkApproach := preload("res://tests/work_contact_approach.gd")
const Grid := preload("res://scripts/world_grid.gd")
const Intent := preload("res://scripts/work_intent.gd")
const NormalClock := preload("res://tests/normal_mining_test_contract.gd")
const Space := preload("res://scripts/visual_space.gd")
const Camera := preload("res://scripts/pixel_camera.gd")
const Terrain := preload("res://assets/art/pilot_v1/pilot_terrain.gd")
const MANIFEST := "res://assets/art/pilot_v1/manifest.json"
const PLACEMENTS := {"house":Vector2(400,400), "workshop":Vector2(650,400), "tree":Vector2(1050,400), "arch":Vector2(820,740), "well":Vector2(450,740)}
var game: Node
var main: Node
var driver: RefCounted
var directory := ""
var entries: Dictionary = {}
var checks := 0
var failures: Array[String] = []
var observations: Array[Dictionary] = []
var fixtures: Array[Dictionary] = []

func _initialize() -> void: _run.call_deferred()

func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures.append(message)
		push_error(message)

func _run() -> void:
	root.size=Vector2i(960,540)
	root.content_scale_size=Vector2i(960,540)
	game=root.get_node("Game")
	directory="user://visual_space_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory)
	game.save_override=directory+"/state.json"
	entries=PropCatalog.manifest().entries
	main=load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	driver=Driver.new(main)
	_check(await driver.activate_button("Nova história"),"Title starts through keyboard input")
	_check(await driver.activate_button("Abrir a porta"),"Prologue closes through keyboard input")
	_check(main.started and not main.ui.modal,"Main reaches normal gameplay")
	main.music.set_volume(0)
	_install_fixture()
	await driver.settle()
	await _test_arch()
	await _test_roots_and_roofs()
	await _test_immediate_visibility()
	await _test_raster_water()
	await _test_safe_area_edges()
	await _test_fishing_focus()
	_test_invalid_insertion()
	await _test_mineral_body_and_los()
	await _test_mine_navigation()
	await _test_outdoor_rebuild_and_legacy_continue()
	for failure: String in driver.failures: _check(false,"Input driver: "+failure)
	var report: Dictionary={
		"scope":"Main with synthetic normal keyboard/mouse input and explicit prop/resource fixtures; no campaign, human playtest, GPU render, mobile device or artistic acceptance",
		"checks":checks,"failures":failures,"profile":Space.PROFILE_ID,"scale":Space.WORLD_SCALE,
		"fixtures":fixtures,"observations":observations,"event_count":driver.event_count,
		"frames":driver.frame_count,"simulated_seconds":driver.simulated_seconds,"trace":driver.trace,
		"personal_save":"not used","sources":{}}
	for path: String in ["scripts/main.gd","scripts/world.gd","scripts/pixel_camera.gd","scripts/visual_space.gd","scripts/visual_prop_geometry.gd","scripts/visual_prop_catalog.gd","scripts/resource_geometry.gd","tests/real_input_driver.gd","tests/normal_mining_test_contract.gd","tests/test_visual_space_flow.gd","assets/art/pilot_v1/manifest.json","assets/art/space_v1/manifest.json"]:
		report.sources[path]=FileAccess.get_sha256("res://"+path)
	driver.release_all()
	driver.main=null
	driver.tree=null
	driver=null
	var teardown: Dictionary=await Shutdown.shutdown(self,main)
	main=null
	if not teardown.released: failures.append("Scene/audio teardown: "+str(teardown.retained))
	report.teardown=teardown
	DirAccess.make_dir_recursive_absolute("res://test-results")
	var output:=FileAccess.open("res://test-results/visual_space_flow.json",FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t")+"\n")
	output.close()
	game.save_override=""
	for filename: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)
	print(("PASS" if failures.is_empty() else "FAIL")+": %d visual-space input integration checks, %d failures."%[checks,failures.size()])
	quit(0 if failures.is_empty() else 1)

func _install_fixture() -> void:
	# Sole world fixture after title/prologue. Keep real spawn800,510 and bounds.
	# Clear legacy geometry/targets, then use production insertion for new props.
	var world: Node=main.world
	for key: String in ["props","obstacles","decks","interactions","resources","bugs","exits","portals","ground_details","surface_meshes"]:
		world.get(key).clear()
	world.water_polygon=PackedVector2Array()
	_check(world.set_visual_terrain(Terrain.draw,Terrain.wet),"Runtime accepts shared rendered/raster water provider")
	world.interior_data.clear()
	main.enemies.clear()
	main.npc_states.clear()
	game.plots.clear()
	_check(main.hero==Vector2(800,510),"Fixture preserves actual new-game spawn")
	_check(main.available_npcs().is_empty(),"Farm fixture has no unrelated NPC bodies")
	for id: String in PLACEMENTS:
		var result: Dictionary=world.add_visual_prop(id,entries[id],PLACEMENTS[id])
		_check(result.success,"Production inserts native prop: "+id)
	_check(world.props.size()==5 and world.obstacles.size()==6,"Five new props/six authored bases; no legacy contact")
	_check(world.walkable(main.hero),"Spawn is free in declared fixture")
	_check(not main.camera.position_smoothing_enabled and not main.camera.limit_enabled,"Camera2D does not add fractional follow or clamp")
	_check(str(ProjectSettings.get_setting("display/window/stretch/mode"))=="viewport","Production stretches final viewport")
	_check(str(ProjectSettings.get_setting("display/window/stretch/scale_mode"))=="integer","Production prevents fractional window scaling")
	var placements: Dictionary={}
	for id: String in PLACEMENTS: placements[id]=[PLACEMENTS[id].x,PLACEMENTS[id].y]
	fixtures.append({"kind":"isolated_geometry_arena","region":"farm","spawn":[800,510],"bounds":[world.bounds.x,world.bounds.y],"props":placements,"catalog":"space_v1 production contacts; BL010 source art unchanged","terrain":"BL010 original draw/wet providers; polygon deliberately empty","removed":"legacy props/contacts/decks/portals/transitions/resources/bugs/plots; no actor repositioning within arena","save":"unique process-local user:// directory"})
	driver.mark("fixture_installed",fixtures.back())

func _object(id: String) -> Dictionary:
	for object: Dictionary in main.world.props:
		if str(object.get("visual_id",""))==id: return object
	return {}

func _go(target: Vector2, label: String) -> void:
	_check(await driver.walk_to(target),label+": reachable by normal input")
	_check(main.hero.distance_to(target)<=3.1,label+": actual arrival")
	_check(main.world.walkable(main.hero),label+": feet remain on ground")
	driver.mark(label)
	_frame_contract(label)

func _hold(direction: Vector2, seconds: float, label: String) -> void:
	driver.steer(direction)
	for index in ceili(seconds/driver.dt):
		driver.step()
		_check(main.world.walkable(main.hero),label+": swept feet valid at frame"+str(index))
		if index%15==0: _frame_contract(label)
		if driver.frame_count%120==0: await process_frame
	driver.release_all()
	await driver.settle(2)
	driver.mark(label)

func _test_arch() -> void:
	await _go(Vector2(820,790),"arch south approach")
	var before: Vector2=main.hero
	await _hold(Vector2.UP,1.1,"arch south to north")
	_check(main.hero.y<670 and absf(main.hero.x-before.x)<0.01,"Full arch crossing north; no invisible lintel")
	_check(absf(main.hero.distance_to(before)-main.WALK_SPEED*ceili(1.1/driver.dt)*driver.dt)<0.1,"Arch traversal uses walking speed")
	await _hold(Vector2.DOWN,1.1,"arch north to south")
	_check(main.hero.distance_to(before)<0.1,"Return through arch reaches starting side")
	var pillars: Array=_object("arch").footprints
	for index in pillars.size():
		var pillar: Rect2=pillars[index]
		await _go(Vector2(pillar.get_center().x,790),"pillar%d approach"%index)
		await _hold(Vector2.UP,0.8,"pillar%d contact"%index)
		_check(main.hero.y>=pillar.end.y+5 and main.hero.y<pillar.end.y+8,"Pillar%d stops feet at base"%index)
		if index==0:
			driver.steer(Vector2.UP)
			driver.press_key(KEY_CTRL)
			_check(main.dash_timer>0,"Dash input starts at blocked pillar")
			driver.release_key(KEY_CTRL)
			await driver.advance(0.30)
			driver.release_all()
			_check(main.hero.y>=pillar.end.y+5 and main.world.walkable(main.hero),"Dash cannot tunnel through pillar")
		await _hold(Vector2.DOWN,0.5,"pillar%d retreat"%index)

func _test_roots_and_roofs() -> void:
	var roots: Rect2=_object("tree").footprints[0]
	await _go(Vector2(1050,450),"tree root approach")
	await _hold(Vector2.UP,0.8,"tree root contact")
	_check(main.hero.y>=roots.end.y+5 and main.hero.y<roots.end.y+8,"Roots block at physical base")
	await _hold(Vector2.DOWN,0.4,"tree retreat")
	await _go(Vector2(1085,420),"tree flank approach")
	var before: Vector2=main.hero
	await _hold(Vector2.UP,0.8,"tree flank to canopy rear")
	_check(main.hero.y<333 and main.hero.distance_to(before)>88,"Pass beside trunk underneath canopy")
	await _go(Vector2(1050,340),"stand behind canopy")
	_check(_object("tree").occlusion_alpha==Space.OCCLUSION_ALPHA,"Canopy reveals hero behind it")
	for id: String in ["house","workshop"]:
		var at: Vector2=PLACEMENTS[id]
		await _go(at+Vector2(-95,-52),id+" rear left approach")
		before=main.hero
		await _hold(Vector2.RIGHT,1.7,id+" rear traversal")
		_check(main.hero.x-before.x>189 and absf(main.hero.y-before.y)<0.01,"Roof not a full-sprite collider: "+id)
		await _go(at+Vector2(0,-52),id+" rear overlap")
		_check(_object(id).occlusion_alpha==Space.OCCLUSION_ALPHA,"Building reveals hero: "+id)
		var building_base: Rect2=_object(id).footprints[0]
		await _hold(Vector2.DOWN,0.4,id+" rear wall contact")
		_check(main.hero.y<=building_base.position.y-5 and main.hero.y>building_base.position.y-8,"Closed building blocks entry through its rear ground edge: "+id)
		_check(not main.world.walkable(at+Vector2(0,-26)),"Former shallow-base interior is now solid: "+id)
		await _go(at+Vector2(-95,-52),id+" rear flank")
		before=main.hero
		await _hold(Vector2.DOWN,0.8,id+" side around ground volume")
		_check(main.hero.y-before.y>88,"Building can be skirted beside its wall: "+id)
		await _go(at+Vector2(0,35),id+" front door approach")
		await _hold(Vector2.UP,0.5,id+" front foundation contact")
		_check(main.hero.y>=building_base.end.y+5 and main.hero.y<building_base.end.y+8,"Front approach stops at foundation, not roof or door artwork: "+id)
	await _go(Vector2(450,770),"well approach")
	await _hold(Vector2.UP,0.45,"well base contact")
	var base: Rect2=_object("well").footprints[0]
	_check(main.hero.y>=base.end.y+5 and main.hero.y<base.end.y+8,"Well shares authored contact")
	await _hold(Vector2.DOWN,0.35,"well retreat")

func _test_immediate_visibility() -> void:
	await _go(Vector2(970,350),"canopy visibility start outside")
	await driver.advance(0.30)
	_check(_object("tree").occlusion_alpha==1.0,"Occluder recovers completely after exit")
	var crossed:=false
	driver.steer(Vector2.RIGHT)
	for index in 70:
		driver.step()
		var overlaps:=Geometry.should_occlude(entries.tree,PLACEMENTS.tree,Space.WORLD_SCALE,main.hero,Space.HERO_HEIGHT,26.0)
		if overlaps:
			crossed=true
			_check(_object("tree").occlusion_alpha==Space.OCCLUSION_ALPHA,"First overlapping movement frame reveals hero; no fade delay")
			observations.append({"kind":"first_occlusion_frame","frame":driver.frame_count,"alpha":_object("tree").occlusion_alpha,"hero":[main.hero.x,main.hero.y]})
			break
		_check(_object("tree").occlusion_alpha==1.0,"No fade before visual overlap")
	driver.release_all()
	_check(crossed,"Movement crosses visual boundary")
	await _go(Vector2(950,350),"leave canopy visibility")
	var before: float=_object("tree").occlusion_alpha
	driver.step()
	_check(_object("tree").occlusion_alpha>=before,"Opacity recovers monotonically outside")
	await driver.advance(0.3)
	_check(_object("tree").occlusion_alpha==1.0,"Leaving restores original opacity")

func _test_raster_water() -> void:
	_check(main.world.water_polygon.is_empty(),"Raster tests do not hide a mismatch with duplicate polygon")
	var renderer: Callable=main.world.visual_terrain_renderer
	var water: Callable=main.world.visual_terrain_water
	_check(not main.world.set_visual_terrain(Callable(),Terrain.wet),"Invalid terrain provider is refused")
	_check(main.world.visual_terrain_renderer==renderer and main.world.visual_terrain_water==water,"Invalid provider leaves the paired draw/contact contract intact")
	_check(main.world.touches_water(Vector2(810,268)) and not main.world.walkable(Vector2(810,268)),"Raster pond blocks true world movement")
	var sides: Array=[
		[Vector2(680,268),Vector2.RIGHT,"west"],[Vector2(926,268),Vector2.LEFT,"east"],
		[Vector2(810,180),Vector2.DOWN,"north"],[Vector2(810,370),Vector2.UP,"south"]]
	for side: Array in sides:
		await _go(side[0],"raster "+str(side[2])+" approach")
		var before: Vector2=main.hero
		await _hold(side[1],1.1,"raster "+str(side[2])+" contact")
		_check(main.hero.distance_to(before)<70,"Actual input stops at raster shore: "+str(side[2]))
		_check(not main.world.touches_water(main.hero),"Complete ground body remains outside raster: "+str(side[2]))
		_check(main.world.touches_water(main.hero+Vector2(side[1])*4),"Contact is within one movement substep of wet ground: "+str(side[2]))
		observations.append({"kind":"raster_shore_contact","side":side[2],"hero":[main.hero.x,main.hero.y]})
		await _hold(-Vector2(side[1]),0.3,"raster "+str(side[2])+" retreat")

func _frame_contract(label: String) -> void:
	var transform: Transform2D=root.get_canvas_transform()
	_check(transform.origin.distance_to(transform.origin.round())<0.0001,label+": actual viewport origin integer")
	var screen_feet: Vector2=transform*main.hero
	var safe: Rect2=main.ui.safe_ui_rect()
	var envelope:=Rect2(screen_feet-Vector2(60,85),Vector2(120,130))
	_check(Camera.play_rect(safe).grow(0.51).encloses(envelope),label+": declared normal action envelope fits useful area")
	_check(safe.encloses(envelope),label+": action envelope inside actual safe UI")
	if main.touch_controls.enabled():
		for id: String in main.touch_controls.snapshot().controls:
			var control: Rect2=main.touch_controls.get_global_transform_with_canvas()*main.touch_controls.control_rect(id)
			_check(not envelope.intersects(control),label+": avoids real touch zone "+id)

func _test_safe_area_edges() -> void:
	for insets: Vector4 in [Vector4.ZERO,Vector4(40,24,28,20)]:
		# Synthetic display fixture; not a physical notch/device certification.
		main.touch_controls.configure({"mode":"on","safe_insets":insets})
		main._refresh_touch_layout()
		await driver.settle(4)
		fixtures.append({"kind":"synthetic_safe_insets","value":[insets.x,insets.y,insets.z,insets.w]})
		_check(main.touch_controls.enabled(),"Real touch overlay participates in layout")
		var expected:=Rect2(Vector2(insets.x,insets.y),Vector2(960-insets.x-insets.z,540-insets.y-insets.w))
		_check(main.ui.safe_ui_rect().position.distance_to(expected.position)<0.01 and main.ui.safe_ui_rect().size.distance_to(expected.size)<0.01,"HUD uses synthetic safe rectangle")
		for point: Vector2 in [Vector2(22,520),Vector2(780,30),Vector2(1578,520),Vector2(780,1066)]:
			await _go(point,"edge "+str(point)+" / "+str(insets))
			await driver.advance(0.35)
			_frame_contract("settled edge "+str(point))
			var transform: Transform2D=root.get_canvas_transform()
			observations.append({"kind":"map_edge","hero":[main.hero.x,main.hero.y],"screen_feet":[(transform*main.hero).x,(transform*main.hero).y],"safe_rect":[expected.position.x,expected.position.y,expected.size.x,expected.size.y],"canvas_origin":[transform.origin.x,transform.origin.y]})
	_check(main.world.region=="farm" and not main.ui.modal,"Edge walking invokes no transition/modal")

func _test_fishing_focus() -> void:
	# Separate explicit initial-state fixture for fishing availability/species.
	# All subsequent aiming/casting/cancel/movement uses the existing driver.
	main.set_region("lake",Vector2(696,270),false)
	_check(not main.world.visual_terrain_renderer.is_valid() and not main.world.visual_terrain_water.is_valid(),"Region configuration clears previous terrain providers")
	for key: String in ["props","obstacles","decks","interactions","resources","bugs","exits","portals","ground_details","surface_meshes"]:
		main.world.get(key).clear()
	main.enemies.clear()
	main.world.water_polygon=PackedVector2Array()
	main.world.set_visual_terrain(Terrain.draw,Terrain.wet)
	game.minutes=720
	game.energy=100
	driver.nav_key=""
	fixtures.append({"kind":"raster_fishing_initial_state","region":"lake","spawn":[696,270],"minutes":720,"energy":100,"terrain":"BL010 draw/wet, polygon empty; legacy props and targets removed"})
	main.touch_controls.configure({"mode":"on","safe_insets":Vector4(40,24,28,20)})
	main._refresh_touch_layout()
	await driver.settle(4)
	await _hold(Vector2.RIGHT,0.03,"aim fishing toward raster pond")
	await driver.tap_key(KEY_6)
	var energy_before: float=game.energy
	await driver.tap_key(KEY_SPACE)
	_check(main.fishing!=null,"Normal cast finds raster water without polygon")
	if main.fishing!=null:
		_check(is_equal_approx(game.energy,energy_before-3),"Real cast charges once after framing preflight")
		_check(main.world.water_at(main.bobber),"Rendered bobber is in authoritative raster water")
		for index in 36:
			driver.step()
			var transform: Transform2D=root.get_canvas_transform()
			var focus: Rect2=transform*main.fishing_frame_bounds()
			_check(Camera.play_rect(main.ui.safe_ui_rect(),true).grow(0.51).encloses(focus),"Entire cast trajectory/body/bobber fit fishing play area")
			_check(transform.origin.distance_to(transform.origin.round())<0.0001,"Fishing camera origin remains integer")
			for id: String in main.touch_controls.snapshot().controls:
				var control: Rect2=main.touch_controls.get_global_transform_with_canvas()*main.touch_controls.control_rect(id)
				_check(not focus.intersects(control),"Fishing focus avoids actual touch zone "+id)
			_check(not focus.intersects(main.ui.hint_label.get_global_rect()),"Fishing instruction does not cover cast")
			if index%12==0: await process_frame
		_check(main.ui.fishing_focus and not main.ui.quest_label.visible and not main.ui.toast_label.visible,"Fishing HUD clears quest/toast during casting")
		observations.append({"kind":"fishing_focus","hero":[main.hero.x,main.hero.y],"bobber":[main.bobber.x,main.bobber.y],"source":"normal Space input / raster water"})
		await driver.tap_key(KEY_ESCAPE)
		driver.step()
		_check(main.fishing==null and not main.ui.modal,"Escape cancels fishing before opening pause")
		_check(not main.ui.fishing_focus and main.ui.quest_label.visible,"Cancel restores normal HUD")
	# A deliberately cramped synthetic safe area must refuse before spending.
	await _go(Vector2(810,180),"north raster bank for cramped cast")
	await _hold(Vector2.DOWN,0.02,"aim cramped cast south")
	main.touch_controls.configure({"mode":"on","safe_insets":Vector4(280,140,280,140)})
	main._refresh_touch_layout()
	await driver.settle(3)
	var target: Vector2=main.fishing_target()
	var focus: Rect2=main.fishing_scene_bounds(target,main.hero.direction_to(target)) if target.is_finite() else Rect2()
	var area: Rect2=Camera.play_rect(main.ui.safe_ui_rect(),true)
	fixtures.append({"kind":"unsupported_cramped_safe_area","insets":[280,140,280,140],"focus_size":[focus.size.x,focus.size.y],"available_size":[area.size.x,area.size.y],"purpose":"atomic cast refusal, not a playable-device claim"})
	_check(target.is_finite() and (focus.size.x>area.size.x or focus.size.y>area.size.y),"Cramped fixture truly exceeds frame capacity")
	energy_before=game.energy
	var rng_before: int=game.rng.state
	await driver.tap_key(KEY_SPACE)
	_check(main.fishing==null and game.energy==energy_before and game.rng.state==rng_before,"Unframeable cast refuses atomically before energy/RNG")
	main.touch_controls.configure({"mode":"on","safe_insets":Vector4.ZERO})
	main._refresh_touch_layout()
	await driver.settle(3)

func _test_invalid_insertion() -> void:
	var old_props: int=main.world.props.size()
	var old_obstacles: int=main.world.obstacles.size()
	var bad: Dictionary=entries.tree.duplicate(true)
	bad.footprints_native=[]
	var result: Dictionary=main.world.add_visual_prop("invalid",bad,Vector2(800,800))
	_check(not result.success and result.reason_code=="invalid_geometry","Invalid geometry refused before insertion")
	_check(main.world.props.size()==old_props and main.world.obstacles.size()==old_obstacles,"Invalid prop leaves no partial contact/visual")
	bad=entries.tree.duplicate(true)
	bad.path="res://assets/art/not_present_bl013.png"
	result=main.world.add_visual_prop("missing",bad,Vector2(800,800))
	_check(not result.success and result.reason_code=="missing_texture","Missing new art refused without legacy fallback")
	_check(main.world.props.size()==old_props and main.world.obstacles.size()==old_obstacles,"Missing art leaves no invisible collision")

func _test_mineral_body_and_los() -> void:
	# Deliberate spatial fixture, not generator/content evidence. Initial state
	# alone is authored; walking, dash, aiming and every strike use real input.
	game.new_game()
	var front_cell:=Vector2i(25,15)
	var rear_cell:=Vector2i(25,14)
	var spawn:=Grid.center(Vector2i(25,17))
	main.set_region("farm",spawn,false)
	for key: String in ["props","obstacles","decks","interactions","resources","bugs","exits","portals","ground_details","surface_meshes"]:
		main.world.get(key).clear()
	main.world.water_polygon=PackedVector2Array()
	main.enemies.clear()
	main.npc_states.clear()
	var front: Dictionary={"id":"test:visual_mineral_front","kind":"stone","pos":Grid.center(front_cell),"tile_origin":front_cell,"tile_size":Vector2i.ONE,"hp":2}
	var rear: Dictionary={"id":"test:visual_mineral_rear","kind":"copper","pos":Grid.center(rear_cell),"tile_origin":rear_cell,"tile_size":Vector2i.ONE,"hp":1}
	main.world.resources.assign([front,rear])
	driver.nav_key=""
	fixtures.append({"kind":"two_mineral_tile_arena","spawn":[spawn.x,spawn.y],"front":{"id":front.id,"cell":[front_cell.x,front_cell.y],"size":[1,1],"hp":2},"rear":{"id":rear.id,"cell":[rear_cell.x,rear_cell.y],"size":[1,1],"hp":1},"removed":"legacy obstacles, actors and transitions","equipment":0,"purpose":"full32px footprint/body/dash/eight-neighbour target-specific LOS and real delayed mining"})
	var occupied:=Grid.rect(front_cell)
	var body_half: Vector2=main.world.BODY_HALF
	var movement_step: float=main.world.MOVEMENT_STEP
	var south_limit: float=occupied.end.y+body_half.y
	var west_limit: float=occupied.position.x-body_half.x
	_check(not main.world.walkable(front.pos),"Mineral occupied cell blocks the full foot body")
	for corner: Vector2 in [Vector2(1,1),Vector2(31,1),Vector2(1,31),Vector2(31,31)]:
		_check(not main.world.walkable(occupied.position+corner),"Mineral footprint blocks corners independently of sprite alpha")
	await _hold(Vector2.UP,0.8,"mineral frontal body contact")
	_check(main.hero.y>south_limit and main.hero.y<=south_limit+movement_step,"Walking stops at the occupied cell edge plus BODY_HALF")
	_check(not occupied.intersects(Rect2(main.hero-body_half,body_half*2),true),"Walking leaves the whole body outside the mineral footprint")
	var contact: Vector2=main.hero
	driver.steer(Vector2.UP)
	await driver.tap_key(KEY_CTRL)
	_check(main.dash_timer>0,"Normal dash starts toward mineral")
	await _hold(Vector2.UP,0.3,"mineral dash contact")
	_check(main.hero.y>south_limit and main.hero.y<=south_limit+movement_step and main.hero.distance_to(contact)<=movement_step,"Dash substeps stop outside the occupied cell with BODY_HALF clearance")
	_check(not occupied.intersects(Rect2(main.hero-body_half,body_half*2),true),"Dash cannot tunnel any part of the body into the occupied cell")
	await _go(Grid.center(front_cell+Vector2i(-2,0)),"mineral west cell approach")
	var before: Vector2=main.hero
	await _hold(Vector2.RIGHT,0.9,"mineral full-cell side pressure")
	_check(main.hero.x<west_limit and main.hero.x>=west_limit-movement_step and absf(main.hero.y-before.y)<0.01,"Side pressure stops at the whole occupied cell, including sparse sprite margins")
	var sort_point: Vector2=MineralGeometry.sort_position(front)
	var mineral_profile:=MineralGeometry.profile(str(front.kind))
	_check(mineral_profile.has("native_metadata") and mineral_profile.art_approved,"Main uses the reviewed native mineral profile for this physical/depth test")
	var authored_sort: Array=mineral_profile.native_metadata.sort_offset_native
	var expected_sort:=Vector2(front.pos)+Vector2(authored_sort[0],authored_sort[1])*Space.WORLD_SCALE
	_check(sort_point.is_equal_approx(expected_sort),"Mineral depth uses its authored native support at the global density, rather than legacy sprite offsets")
	_check((Vector2(front.pos)-Vector2(0,32)).y<sort_point.y and (Vector2(front.pos)+Vector2(0,32)).y>sort_point.y,"Behind/front actor depths straddle support; actual draw order requires GPU review")
	await _go(Grid.center(front_cell+Vector2i.DOWN),"two minerals neighbouring-cell LOS approach")
	var occluded_origin: Vector2=main.hero
	var front_intent:=Intent.preview(main.hero,Vector2.UP)
	_check(front_intent.cell==front_cell and front_intent.cell!=rear_cell,"One canonical heading selects only the occupied neighbouring cell, not a farther mineral")
	_check(not main.world.has_line_of_sight(main.hero,front.pos),"Unignored target is physically solid in generic LOS")
	_check(main.world.has_line_of_sight(main.hero,front.pos,str(front.id)),"Mining LOS can ignore only its own target")
	_check(not main.world.has_line_of_sight(main.hero,rear.pos,str(rear.id)),"LOS to rear target remains blocked by the other mineral")
	_check(not main.world.has_line_of_sight(main.hero,rear.pos,"missing_id"),"Unknown ignore ID cannot erase any mineral")
	await _strike(front,"front mineral first contact")
	_check(not game.removed.has(front.id) and front.hp==1,"Partial hit keeps base solid")
	_check(not main.world.walkable(front.pos),"Partial damage does not open the occupied cell")
	_check(not game.removed.has(rear.id) and rear.hp==1,"Other mineral remains untouched")
	await _strike(front,"front mineral depletion")
	_check(game.removed.has(front.id),"Second real strike depletes front mineral")
	_check(main.world.walkable(front.pos),"Depletion releases the former occupied cell center for the full body")
	_check(main.world.has_line_of_sight(occluded_origin,rear.pos,str(rear.id)),"Depletion opens LOS from the same initially occluded position")
	await _go(front.pos,"walk into the depleted front cell")
	var rear_intent:=Intent.preview(main.hero,Vector2.UP)
	_check(rear_intent.cell==rear_cell,"Entering the released cell makes the rear mineral the neighbouring target")
	await _strike(rear,"rear mineral through opened passage")
	_check(game.removed.has(rear.id),"Newly exposed mineral is mineable through normal input")
	for cell: Vector2i in [front_cell,rear_cell]:
		for point: Vector2 in [Vector2(1,1),Vector2(31,1),Vector2(16,16),Vector2(1,31),Vector2(31,31)]:
			_check(main.world.walkable(Grid.rect(cell).position+point),"Both depleted footprints release their centers and corners")
	await _go(Grid.center(rear_cell+Vector2i.UP),"walk through both depleted footprints")
	observations.append({"kind":"mineral_body_los","support":[sort_point.x,sort_point.y],"tile_size":Grid.SIZE,"work_point_reach_presentation_only":25,"contact":"normal neighbouring-cell approach/mouse/slot input; delayed runtime occupancy commit","depth_limit":"numeric support and source integration reviewed; no headless pixel occlusion claim"})

func _strike(resource: Dictionary, label: String) -> void:
	var approach:=WorkApproach.input_candidate(main,driver,resource)
	_check(not approach.is_empty(),label+": occupied neighbouring cell has a physically connected input approach")
	if approach.is_empty(): return
	await _go(approach.feet,label+": walk to neighbouring cell")
	var intent:=Intent.preview(main.hero,approach.heading)
	var selected:=Grid.resource_at(main.world.resources,intent.cell,game.removed)
	_check(Grid.footprint(resource).has_point(intent.cell) and selected.valid and selected.status=="found" and str(selected.resource.id)==str(resource.id),label+": actual walked origin selects this mineral in an adjacent cell")
	_check(main.world.has_line_of_sight(main.hero,Grid.center(intent.cell),str(resource.id)),label+": actual walked origin has LOS to the selected cell")
	await driver.advance(0.5)
	# Observe one charge at a naturally recovered full meter, so regeneration
	# during windup cannot disguise or falsely report a second energy effect.
	for recovery_step in 20:
		if is_equal_approx(game.energy,game.max_energy()): break
		await driver.advance(0.25)
	_check(is_equal_approx(game.energy,game.max_energy()),label+": natural idle recovery reaches a stable energy baseline")
	await driver.tap_key(KEY_4)
	var hp_before: int=game.get_resource_hp(str(resource.id),int(resource.get("hp",1)))
	var count_before: int=game.count(str(resource.kind))
	var energy_before: float=game.energy
	await driver.mouse_click_world(main.hero+Vector2(approach.heading)*60)
	# The gesture captures the neighbouring cell, not a preselected resource. Damage/loot
	# assertions below prove which entity the scene resolves at contact.
	_check(main.tool_action_timer>0 and main.pending_tool_action.get("kind")=="work" and main.pending_tool_action.intent.family=="pickaxe" and main.pending_tool_action.intent.heading==approach.heading and main.pending_tool_action.intent.cell==intent.cell and not main.pending_tool_action.has("resource_id"),label+": actual input captures work intent and neighbouring cell without binding target")
	_check(game.get_resource_hp(str(resource.id),hp_before)==hp_before and game.count(str(resource.kind))==count_before and game.energy==energy_before,label+": no early damage, loot or energy")
	var normal_clock:=NormalClock.expected(main,Vector2(approach.heading))
	_check(NormalClock.capture_matches(main,normal_clock),label+": captured normal clock matches literal475/140|190 or420/210")
	# Last whole simulated tick strictly before the independently declared
	# contact. In particular,183ms is not windup for a140ms lateral contact.
	var before_ticks: int=floori((float(normal_clock.contact_seconds)-0.000001)/driver.dt)
	for tick: int in range(before_ticks): driver.step()
	await driver.settle(2)
	_check(game.get_resource_hp(str(resource.id),hp_before)==hp_before,label+": last sampled windup tick preserves HP before the declared directional contact")
	for tick: int in range(2): driver.step()
	await driver.settle(2)
	var hp_after: int=game.get_resource_hp(str(resource.id),hp_before)
	_check(hp_after<hp_before,label+": contact actually damages target")
	_check(is_equal_approx(game.energy,energy_before-4),label+": contact charges energy once")
	var expected_count: int=count_before+(2 if resource.kind=="stone" else 1) if hp_after==0 else count_before
	_check(game.count(str(resource.kind))==expected_count,label+": reward delivered only on depletion")
	await driver.advance(0.5-float(before_ticks+2)*driver.dt)
	_check(game.get_resource_hp(str(resource.id),hp_before)==hp_after and game.count(str(resource.kind))==expected_count and main.tool_action_timer<=0,label+": complete recovery cannot repeat contact")
	driver.mark(label,{"id":resource.id,"hp_before":hp_before,"hp_after":hp_after,"energy_before":energy_before,"energy_after":game.energy})

func _find_mining_case() -> Dictionary:
	# Inspect geometry for autopilot only; do not relocate or collect actors.
	driver._prepare_nav()
	var cases: Array[Dictionary]=[]
	for resource: Dictionary in main.world.resources:
		if not MineralGeometry.supports(str(resource.kind)) or game.removed.has(resource.id): continue
		var approach:=WorkApproach.input_candidate(main,driver,resource)
		if not approach.is_empty(): cases.append({"resource":resource,"feet":approach.feet,"heading":approach.heading,"distance":main.hero.distance_squared_to(approach.feet)})
	cases.sort_custom(func(a,b): return float(a.distance)<float(b.distance))
	return cases[0] if not cases.is_empty() else {}

func _test_mine_navigation() -> void:
	game.new_game()
	main.set_region("mine",Vector2.ZERO,false,1)
	main.enemies.clear()
	main.world.portals.clear()
	driver.nav_key=""
	fixtures.append({"kind":"real_generated_floor_mining","seed":game.world_seed,"day":game.day,"floor":1,"spawn":"actual generated spawn","removed":"combat and automatic floor portals only","energy":100,"equipment":0,"purpose":"normal-input mining updates physical and AStar access; not survival/campaign"})
	var stairs: PackedVector2Array=main.world.navigation.get_point_path(main.world.data.spawn,main.world.data.exit)
	_check(stairs.size()>1,"Actual staircase navigation route exists before any mining")
	for waypoint: Vector2 in stairs:
		_check(main.world.walkable(waypoint),"Guaranteed staircase route is physically clear before mining")
	var selection:=_find_mining_case()
	_check(not selection.is_empty(),"Actual generated floor offers an input-reachable mineral")
	if selection.is_empty(): return
	var resource: Dictionary=selection.resource
	await _go(selection.feet,"generated mineral approach")
	var cell:=Vector2i(Vector2(resource.pos)/32)
	_check(main.world.navigation.is_point_solid(cell),"Live generated mineral cell blocks AStar")
	_check(not main.world.walkable(resource.pos),"Live generated mineral base blocks actor")
	var revision: int=main.world.navigation_revision
	var nav_key_before: String=driver.nav_key
	var hits:=0
	while not game.removed.has(resource.id) and hits<5:
		await _strike(resource,"generated mineral hit%d"%hits)
		hits+=1
	_check(game.removed.has(resource.id),"Generated mineral depletes via timed input contacts")
	_check(main.world.navigation_revision>revision,"Depletion changes navigation cache revision")
	_check(not main.world.navigation.is_point_solid(cell),"Depletion opens actual AStar mineral cell")
	_check(main.world.walkable(resource.pos),"Depleted generated mineral base is physically open")
	await _go(resource.pos,"enter depleted mineral cell using rebuilt route")
	_check(driver.nav_key!=nav_key_before,"Normal input driver automatically invalidates stale resource navigation")
	var from: Vector2i=Vector2i(Vector2(main.hero)/32)
	_check(not main.world.navigation.get_point_path(from,main.world.data.exit).is_empty(),"Newly opened cell connects to real staircase navigation")
	observations.append({"kind":"mining_navigation","id":resource.id,"hits":hits,"revision_before":revision,"revision_after":main.world.navigation_revision,"initial_stairs_waypoints":stairs.size()})
	await _test_mine_legacy_continue()

func _test_mine_legacy_continue() -> void:
	var spawn: Vector2=(Vector2(main.world.data.spawn)+Vector2(0.5,0.5))*32
	var legacy: Dictionary={}
	for candidate: Dictionary in main.world.resources:
		if MineralGeometry.supports(str(candidate.kind)) and not game.removed.has(candidate.id) and candidate.pos.distance_to(spawn)>96:
			legacy=candidate
			break
	_check(not legacy.is_empty(),"Legacy mine fixture is a real unmined base far from entry")
	if legacy.is_empty(): return
	var blocked: Vector2=legacy.pos+Vector2(0,-10)
	_check(not main.world.walkable(blocked),"Legacy mine coordinate overlaps the new solid base")
	var hp_before: int=game.get_resource_hp(str(legacy.id),int(legacy.hp))
	var saved_progress: Dictionary={}
	for key: String in ["inventory","skills","flags","removed","dungeon_state","outdoor_resource_hp"]:
		saved_progress[key]=game.get(key).duplicate(true)
	game.player_pos=blocked
	_check(game.save_game(),"Isolated mine legacy-position fixture saves normally")
	fixtures.append({"kind":"legacy_mine_position_save","seed":game.world_seed,"day":game.day,"floor":1,"id":legacy.id,"position":[blocked.x,blocked.y],"mutation":"only saved player_pos inside newly solid mineral; existing real mining progress preserved"})
	main.show_title()
	_check(await driver.activate_button("Continuar"),"Continue legacy mine save through actual title keyboard input")
	_check(main.world.region=="mine" and main.world.floor_index==1 and main.world.walkable(main.hero),"Continue mine returns playable position on the same floor")
	_check(main.hero.distance_to(blocked)>0 and main.hero.distance_to(blocked)<=32,"Legacy mine overlap recovers locally, not at staircase spawn")
	_check(main.hero.distance_to(spawn)>64,"Mine recovery did not silently substitute the entrance")
	for key: String in saved_progress:
		# JSON parses numbers as floats; dictionary equality distinguishes nested
		# int/float Variants. Compare the serialized save-domain values on both
		# sides, preserving every key/value instead of dropping fields.
		var old_json: Variant=JSON.parse_string(JSON.stringify(saved_progress[key]))
		var new_json: Variant=JSON.parse_string(JSON.stringify(game.get(key)))
		_check(new_json==old_json,"Local mine recovery preserves progression ledger: "+key)
		if new_json!=old_json:
			observations.append({"kind":"legacy_ledger_difference","field":key,"before":old_json,"after":new_json})
	_check(not game.removed.has(legacy.id) and game.get_resource_hp(str(legacy.id),hp_before)==hp_before,"Recovery does not remove or damage obstructing mineral")
	_check(game.player_pos==main.hero,"Recovered mine position updates current persistence coordinate")
	var recovered: Vector2=main.hero
	driver.step()
	_check(main.hero==recovered,"Normal mine update does not repeat arrival recovery")
	observations.append({"kind":"legacy_mine_recovery","id":legacy.id,"saved":[blocked.x,blocked.y],"recovered":[main.hero.x,main.hero.y],"entry":[spawn.x,spawn.y],"original_hp":hp_before})

func _world_spawn_snapshot() -> Dictionary:
	var result: Dictionary={"resources":{},"bugs":{}}
	for resource: Dictionary in main.world.resources:
		result.resources[str(resource.id)]={"kind":str(resource.kind),"pos":[resource.pos.x,resource.pos.y]}
	for bug: Dictionary in main.world.bugs:
		result.bugs[str(bug.id)]={"kind":str(bug.kind),"pos":[bug.pos.x,bug.pos.y],"phase":float(bug.phase)}
	return result

func _test_outdoor_rebuild_and_legacy_continue() -> void:
	game.new_game()
	main.set_region("farm",Vector2(800,510),false)
	driver.nav_key=""
	var initial:=_world_spawn_snapshot()
	fixtures.append({"kind":"actual_outdoor_rebuild","seed":game.world_seed,"day":game.day,"region":"farm","spawn":[800,510],"removed":"nothing; actual exterior geometry/resources/insects","purpose":"mining must not change generation retry/RNG positions on same-day rebuild"})
	var selection:=_find_mining_case()
	_check(not selection.is_empty(),"Actual farm has a reachable mineral for reconstruction regression")
	if selection.is_empty(): return
	var resource: Dictionary=selection.resource
	await _go(selection.feet,"actual outdoor mineral approach")
	await _strike(resource,"actual outdoor mineral depletion")
	_check(game.removed.has(resource.id),"Actual outdoor mineral was depleted by player action")
	var feet_before: Vector2=main.hero
	main.set_region("farm",feet_before,false)
	_check(main.hero.distance_to(feet_before)<0.01,"Valid exterior arrival is not relocated")
	var rebuilt:=_world_spawn_snapshot()
	_check(initial.resources==rebuilt.resources,"Same-day resource IDs/kinds/positions stay identical after removal and rebuild")
	_check(initial.bugs==rebuilt.bugs,"Same-day insect IDs/kinds/positions/phases stay identical after mineral removal")
	_check(game.removed.has(resource.id) and main.world.walkable(resource.pos),"Removed outdoor mineral stays passable after rebuild")
	# Explicit legacy-save fixture: a previous version allowed feet inside this
	# newly solid base. Persist only that coordinate; Continue is real UI input.
	var legacy: Dictionary={}
	for candidate: Dictionary in main.world.resources:
		if MineralGeometry.supports(str(candidate.kind)) and not game.removed.has(candidate.id):
			legacy=candidate
			break
	_check(not legacy.is_empty(),"Legacy recovery fixture has an unmined real base")
	if legacy.is_empty(): return
	var blocked: Vector2=legacy.pos+Vector2(0,-10)
	_check(not main.world.walkable(blocked),"Legacy saved coordinate truly overlaps new mineral base")
	game.player_pos=blocked
	_check(game.save_game(),"Legacy coordinate is saved to isolated slot")
	fixtures.append({"kind":"legacy_position_save","id":legacy.id,"position":[blocked.x,blocked.y],"mutation":"only saved player_pos; models pre-contact-version position","action":"real title Continue keyboard activation"})
	main.show_title()
	_check(await driver.activate_button("Continuar"),"Continue legacy coordinate through title input")
	_check(not main.ui.modal and main.world.region=="farm" and main.world.walkable(main.hero),"Continue recovers a valid playable foot position")
	_check(main.hero.distance_to(blocked)>0 and main.hero.distance_to(blocked)<=32,"Legacy overlap recovery stays local rather than returning to map spawn")
	_check(game.player_pos==main.hero,"Recovered coordinate becomes current persistence position")
	_check(_world_spawn_snapshot()==rebuilt,"Continue/recovery preserves all same-day generated identities")
	var recovered: Vector2=main.hero
	driver.step()
	_check(main.hero==recovered,"Normal idle update does not teleport after one arrival recovery")
	observations.append({"kind":"outdoor_rebuild","removed_id":resource.id,"resource_count":initial.resources.size(),"bug_count":initial.bugs.size(),"legacy_saved":[blocked.x,blocked.y],"recovered":[main.hero.x,main.hero.y],"save":"isolated unique user:// slot"})
