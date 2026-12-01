extends SceneTree
## Real viewport events and contact ticks. Fixtures are declared initial states;
## target invalidation is explicit adversarial world mutation, never aim assist.
const Driver=preload("res://tests/real_input_driver.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
const Grid=preload("res://scripts/world_grid.gd")
const Intent=preload("res://scripts/work_intent.gd")
const FrameFamily=preload("res://scripts/mining_frame_family.gd")
const FrameContact=preload("res://scripts/mining_frame_contact.gd")
const NormalClock=preload("res://tests/normal_mining_test_contract.gd")
var game: Node
var main: Node
var driver: RefCounted
var directory: String
var checks:=0
var failures: Array[String]=[]
var observations: Array[Dictionary]=[]
var fixtures: Array[Dictionary]=[]
var signed_contact_probe: RefCounted
var headings: Array[Vector2]=[Vector2.RIGHT,Vector2(1,1).normalized(),Vector2.DOWN,Vector2(-1,1).normalized(),Vector2.LEFT,Vector2(-1,-1).normalized(),Vector2.UP,Vector2(1,-1).normalized()]

func _initialize() -> void: _run.call_deferred()

func _check(value: bool, message: String) -> void:
	checks+=1
	if not value: failures.append(message); push_error(message)

func _run() -> void:
	root.size=Vector2i(960,540)
	root.content_scale_size=Vector2i(960,540)
	game=root.get_node("Game")
	directory="user://work_contact_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory)
	game.save_override=directory+"/state.json"
	main=load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	main.new_game()
	main.ui.close()
	driver=Driver.new(main)
	main.music.set_volume(0)
	for fps in [30,60,144]:
		driver.dt=1.0/fps
		await _soil(fps)
		await _minerals(fps)
		await _large_minerals(fps)
	driver.dt=1.0/60.0
	await _invalidation()
	await _pause()
	for error: String in driver.failures: _check(false,"Input driver: "+error)
	var report={"checks":checks,"failures":failures,"fixtures":fixtures,"observations":observations,"input_events":driver.event_count,"scope":"WorkIntent v2 adjacent8 cell and explicit whole1x1/2x2 occupancy through real deferred input at30/60/144Hz. Q25 is presentation only; no visual-art, survival or human-input certification","sources":{}}
	for path: String in ["scripts/work_intent.gd","scripts/world_grid.gd","scripts/resource_geometry.gd","scripts/main.gd","scripts/world.gd","tests/normal_mining_test_contract.gd","tests/test_work_contact_flow.gd"]: report.sources[path]=FileAccess.get_sha256("res://"+path)
	driver.release_all()
	driver.main=null
	driver.tree=null
	driver=null
	var teardown: Dictionary=await Shutdown.shutdown(self,main)
	main=null
	_check(teardown.released,"Scene/audio release after input flow")
	report.checks=checks
	report.teardown=teardown
	DirAccess.make_dir_recursive_absolute("res://test-results")
	var output:=FileAccess.open("res://test-results/work_contact_flow.json",FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t"))
	output.close()
	game.save_override=""
	for filename: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)
	print("%s: %d fixed-work input/contact checks, %d events, %d failures"%["PASS" if failures.is_empty() else "FAIL",checks,report.input_events,failures.size()])
	quit(0 if failures.is_empty() else 1)

func _fixture(label: String, feet: Vector2, facing: Vector2, slot: int) -> void:
	driver.release_all()
	main.ui.close()
	game.new_game()
	main.set_region("farm",feet,false)
	for key: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes"]: main.world.get(key).clear()
	main.world.water_polygon=PackedVector2Array()
	main.enemies.clear()
	main.facing=facing
	main.tool=slot
	main.elapsed=0
	driver.nav_key=""
	fixtures.append({"label":label,"feet":[feet.x,feet.y],"heading":[facing.x,facing.y],"slot":slot,"dt":driver.dt,"state":"fresh isolated farm, remove ambient solids/actors/portals; terrain test area remains dry"})
	await driver.advance(0)

func _selected_cell(feet: Vector2, direction: Vector2) -> Vector2i:
	# Product expectation: step one cell from the feet cell, not floor(Q25).
	return Vector2i((feet/32.0).floor())+Vector2i(int(signf(direction.x)),int(signf(direction.y)))

func _ore(id: String, cell: Vector2i, size: Vector2i=Vector2i.ONE) -> Dictionary:
	var reservation:=Grid.rect(cell)
	var center:=reservation.position+reservation.size*Vector2(size)*0.5
	return {"id":id,"kind":"copper","pos":center,"tile_origin":cell,"tile_size":size,"hp":2}

func _contact_witness(resource: Dictionary, cell: Vector2i, preview: Dictionary, heading: Vector2) -> Dictionary:
	var family: RefCounted=main.active_mining_family
	if not family is FrameFamily:
		return {"model":"legacy_presentation","point":preview.get("impact_point",Vector2.INF)}
	# Sample the contact key directly, before the deferred gameplay callback.
	# The signed steel/surface observer is the art oracle; a preview anchor
	# alone cannot certify that the pickaxe pixels touch a mineral.
	var geometry: Dictionary=main.tile_resource_pose(resource)
	_check(geometry.get("valid",false),"V4 test reservation has its signed, centered surface")
	if not geometry.get("valid",false):return {"model":"v4_witness","point":Vector2.INF,"reason":"invalid_fixture_surface"}
	var seconds: float=NormalClock.expected(main,heading).contact_seconds
	var phase: float=family.phase_for_elapsed(seconds)
	var target: Dictionary={"id":resource.id,"pos":resource.pos,"removed":game.removed.has(resource.id),"geometry":geometry}
	var resolved: Dictionary=family.resolve_with_target(phase,main.hero,47.0,main.actor_direction(heading),
		int(main.action_equipment_tier),main.world.region,target)
	_check(resolved.get("valid",false),"V4 contact key resolves at the independent clock")
	if not resolved.get("valid",false):return {"model":"v4_witness","point":Vector2.INF,"reason":"missing_contact_key"}
	var prepared: Dictionary=resolved.prepared.duplicate(true)
	if Grid.footprint(resource).size==Vector2i(2,2):
		var cell_bounds:=Grid.rect(cell)
		var signed_bounds: Rect2=prepared.get("contact_bounds",Rect2())
		prepared["contact_bounds"]=cell_bounds.intersection(signed_bounds) if signed_bounds.has_area() else cell_bounds
		if not Rect2(prepared.contact_bounds).has_area():
			return {"model":"v4_witness","point":Vector2.INF,"reason":"signed_contact_bounds_outside_cell"}
	# A separate observer prevents the oracle from warming or poisoning the
	# live controller's per-texture cache before the contact frame.
	if signed_contact_probe==null:
		var signed_surfaces: Array[Dictionary]=[]
		signed_surfaces.assign(main._mining_frame_contact._surfaces.values())
		signed_contact_probe=FrameContact.new()
		var configured: bool=signed_contact_probe.configure_surfaces(signed_surfaces)
		_check(configured and not signed_surfaces.is_empty(),"The oracle owns an independent copy of the signed surface observer")
	var observer: RefCounted=signed_contact_probe
	var head: Dictionary=prepared.get("contact_head",family.contact_head())
	var resolver:=_contact_texture.bind(family)
	_check(not head.is_empty() and observer._surface_pixels_match(geometry,resolver),
		"V4 witness uses a signed tool head and readable mineral surface")
	var witness: Dictionary=observer.evaluate(prepared,head,geometry,main.hero.y,resolver)
	_check(witness.get("witness",false) or witness.get("reason_code")=="PresentationRefused:no_closed_pixel_contact",
		"An optional missing mark requires a valid observation of no closed steel contact")
	var point: Vector2=witness.get("point",Vector2.INF) if witness.get("witness",false) else Vector2.INF
	return {"model":"v4_witness","point":point,"reason":witness.get("reason_code",""),"kind":witness.get("kind","")}

func _contact_texture(path: String, family: RefCounted) -> Texture2D:
	var texture: Texture2D=family.texture(path)
	if texture!=null:
		return texture
	return load(path) as Texture2D if ResourceLoader.exists(path) else null

func _check_mineral_mark(fps: int, cell: Vector2i, size: Vector2i, proof: Dictionary) -> void:
	var expected: Vector2=proof.point
	var found: int=main.contact_marks.size()
	if expected.is_finite():
		var at: Vector2=main.contact_marks[0].position if found==1 else Vector2.INF
		_check(found==1 and at.distance_to(expected)<0.0001 and (proof.model!="v4_witness" or Grid.cell_at(at)==cell),
			"Exactly one marker uses the verified contact point and V4 stays within the frozen cell")
	else:
		_check(found==0,"A valid V4 pose without a signed steel witness emits no mineral marker")
	observations.append({"kind":"mineral_marker","fps":fps,"cell":[cell.x,cell.y],"size":[size.x,size.y],
		"model":proof.model,"witness":expected.is_finite(),"reason":proof.get("reason",""),
		"witness_kind":proof.get("kind",""),"marks":found})

func _soil(fps: int) -> void:
	for direction: Vector2 in headings:
		for slot in [0,2]:
			# Off-center feet distinguish adjacent-cell selection from floor(Q25).
			await _fixture("soil %dHz slot%d"%[fps,slot],Vector2(612,644),direction,slot)
			var origin: Vector2=main.hero
			var q:=origin+direction*25
			var cell:=_selected_cell(origin,direction)
			var center:=Grid.center(cell)
			var key:="%d,%d"%[cell.x,cell.y]
			if slot==2: game.plots[key]={"tilled":true,"planted":true,"crop_id":"turnip","watered":false,"age":0}
			await driver.tap_key(KEY_SPACE)
			_check(main.tool_action_timer>0 and main.active_work_intent.cell==cell,"Normal tool input captures the intended cell")
			_check(main.tool_action_target.is_equal_approx(q),"Q25 remains a frozen presentation point, independent of the logical soil cell")
			var captured: Dictionary=main.active_work_intent.duplicate(true)
			driver.steer(Vector2.RIGHT)
			await driver.tap_key(KEY_5)
			game.equipment=3 # Explicit tier-change adversary after capture.
			await driver.advance(0.1)
			driver.release_all()
			_check(main.hero==origin,"Work pose locks origin without assistance or snapping")
			_check(main.active_work_intent==captured and main.action_equipment_tier==0,"Slot/tier/movement input cannot rewrite committed intent")
			_check(not game.plot_status(cell).watered if slot==2 else not game.plot_status(cell).tilled,"Work does not commit before contact")
			await driver.advance(0.14)
			_check(game.plot_status(cell).watered if slot==2 else game.plot_status(cell).tilled,"Contact changes only captured soil cell")
			_check(game.plots.size()==1 and is_equal_approx(game.energy,97.0),"One contact changes one plot and charges its cost once")
			_check(not main.contact_marks.is_empty() and Vector2(main.contact_marks.back().position).is_equal_approx(center),"Soil contact marker is centered in the captured cell")
			var before: float=game.energy
			await driver.advance(0.2)
			_check(game.energy>=before and game.plots.size()==1,"Recovery cannot charge or apply contact a second time")
			observations.append({"kind":"soil","fps":fps,"slot":slot,"origin":[origin.x,origin.y],"q_presentation":[q.x,q.y],"cell":[cell.x,cell.y],"effect_center":[center.x,center.y]})

func _minerals(fps: int) -> void:
	for direction: Vector2 in headings:
		await _fixture("mineral1x1 %dHz"%fps,Vector2(816,688),direction,3)
		var origin: Vector2=main.hero
		var cell:=_selected_cell(origin,direction)
		var ore:=_ore("test:work_ore",cell)
		main.world.resources.assign([ore])
		var occupant:=Grid.resource_at(main.world.resources,cell,game.removed)
		_check(occupant.valid and occupant.status=="found" and occupant.resource==ore and main.world.walkable(origin),"Declared whole1x1 cell has one occupant and leaves the actor outside its base")
		var preview: Dictionary=main.mining_preview()
		_check(preview.get("cell")==cell and preview.get("resource_id")==ore.id and preview.get("footprint")==Rect2i(cell,Vector2i.ONE),"Preview selects the committed occupied cell rather than requiring a face/head intersection")
		await driver.tap_key(KEY_SPACE)
		_check(main.tool_action_timer>0 and ore.hp==2,"Normal pickaxe input starts windup without early damage")
		_check(NormalClock.capture_matches(main,NormalClock.expected(main,direction)),"Pickaxe capture follows independent directional normal contract")
		_check(main.active_work_intent.get("work_point",Vector2.INF).is_equal_approx(origin+direction*25) and main.tool_action_target.is_equal_approx(origin+direction*25-Vector2(0,12)),"Mining distinguishes frozen ground Q and elevated head center")
		var proof:=_contact_witness(ore,cell,preview,direction)
		await driver.tap_key(KEY_2)
		game.equipment=3
		await driver.advance(0.23)
		_check(ore.hp==1 and game.count("copper")==0 and is_equal_approx(game.energy,96),"Captured tier0 strike damages once, charges once, and grants no premature ore")
		_check(main.hero==origin and main.tool_action_facing.is_equal_approx(direction),"Mining never rotates or snaps origin toward rock center")
		_check_mineral_mark(fps,cell,Vector2i.ONE,proof)
		await driver.advance(0.3)
		_check(ore.hp==1 and main.tool_action_timer<=0,"Complete pickaxe recovery cannot hit twice")

func _large_minerals(fps: int) -> void:
	# Each of four cells addresses the SAME2x2 owner from an outside approach.
	# Initial spawns are declared; no actor is relocated after windup.
	var anchor:=Vector2i(25,22)
	for offset: Vector2i in [Vector2i.ZERO,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.ONE]:
		var direction:=Vector2.DOWN if offset.y==0 else Vector2.UP
		var cell:=anchor+offset
		var feet:=Grid.center(cell-Vector2i(0,1 if offset.y==0 else -1))
		await _fixture("mineral2x2 %dHz cell%s"%[fps,offset],feet,direction,3)
		var ore:=_ore("test:large",anchor,Vector2i(2,2))
		main.world.resources.assign([ore])
		_check(main.hero==feet and main.world.walkable(feet),"2x2 fixture starts outside full occupancy without repositioning")
		for other: Vector2i in [Vector2i.ZERO,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.ONE]:
			_check(not main.world.walkable(Grid.center(anchor+other)),"Every constituent cell of a2x2 mineral blocks the actor")
		await driver.tap_key(KEY_SPACE)
		_check(main.active_work_intent.get("cell")==cell and main.active_mining_contact.get("resource_id")==ore.id,"Each occupied cell selects the2x2 owner, including cells away from its art pivot")
		var proof:=_contact_witness(ore,cell,main.active_mining_contact,direction)
		await driver.advance(0.23)
		_check_mineral_mark(fps,cell,Vector2i(2,2),proof)
		_check(ore.hp==1 and game.count("copper")==0 and is_equal_approx(game.energy,96),"A selected2x2 cell applies one unchanged HP/cost transaction")
		await driver.advance(0.3)
		_check(ore.hp==1 and main.hero==feet and main.tool_action_timer<=0,"Complete2x2 recovery never repeats the effect or moves the actor")

func _invalidation() -> void:
	await _fixture("aim-away/no automatic targeting",Vector2(816,688),Vector2.UP,3)
	var ore:=_ore("test:away",Vector2i(25,22))
	main.world.resources.assign([ore])
	await driver.tap_key(KEY_SPACE)
	await driver.advance(0.5)
	_check(main.tool_action_timer==0 and ore.hp==2 and game.energy==100,"Facing away refuses a nearby ore without autoaim or cost")
	# The gesture captures a cell, not an entity or a face. Moving its art within
	# that cell cannot retarget it; moving the footprint out leaves an empty cell.
	for mutation: String in ["moved_art","moved_cell","replacement","blocked","presentation_revision","actor_displaced","region"]:
		await _fixture("contact revalidation: "+mutation,Vector2(816,688),Vector2.DOWN,3)
		ore=_ore("test:original",Vector2i(25,22))
		var neighbor:=_ore("test:replacement",Vector2i(25,22))
		main.world.resources.assign([ore])
		await driver.tap_key(KEY_SPACE)
		_check(main.tool_action_timer>0,"Invalidation fixture starts a legitimate work action")
		match mutation:
			"moved_art": ore.pos+=Vector2(1,0) # Explicit render-position adversary, footprint unchanged.
			"moved_cell":
				ore.tile_origin+=Vector2i.RIGHT
				ore.pos=Grid.center(ore.tile_origin)
			"replacement": main.world.resources.assign([neighbor])
			"blocked": main.world.obstacles.append(Rect2(800,700,32,3))
			"presentation_revision": main.active_mining_contact.revision="unrecognized-presentation-revision"
			"actor_displaced": main.hero=main.world.move_actor(main.hero,Vector2(0.1,0))
			"region": main.set_region("town",Vector2(816,688),false)
		fixtures.append({"label":"explicit adversarial change after windup","mutation":mutation,"actor_repositioned_for_contact":false})
		await driver.advance(0.5)
		if mutation in ["moved_art","presentation_revision"]:
			_check(ore.hp==1 and neighbor.hp==2 and game.count("copper")==0 and is_equal_approx(game.energy,96),"Frozen occupied cell resolves once despite changed art/presentation: "+mutation)
		elif mutation=="replacement":
			_check(ore.hp==2 and neighbor.hp==1 and game.count("copper")==0 and is_equal_approx(game.energy,96),"Compatible replacement in the committed cell resolves once, without an entity binding")
		else:
			_check(ore.hp==2 and neighbor.hp==2 and game.count("copper")==0 and game.energy==100,"Invalid effect retains no reward/cost while gesture completes: "+mutation)
		_check(main.tool_action_timer<=0 and main.pending_tool_action.is_empty(),"Rejected or completed effect cannot leave a pending gesture: "+mutation)
		if mutation=="actor_displaced": _check(main.hero.distance_to(Vector2(816,688))>0.09,"External physical displacement is not snapped back to recover an old contact")
	await _fixture("list order and overlapping occupancy",Vector2(816,688),Vector2.DOWN,3)
	var a:=_ore("test:a",Vector2i(25,22))
	var b:=_ore("test:b",Vector2i(25,22))
	main.world.resources.assign([b,a])
	_check(main.mining_preview().is_empty(),"Two owners in one cell are ambiguous; list order cannot select either")
	await driver.tap_key(KEY_SPACE)
	await driver.advance(0.5)
	_check(a.hp==2 and b.hp==2 and game.energy==100,"Ambiguous occupancy completes the gesture without damage or cost")
	b.tile_origin+=Vector2i(2,0)
	b.pos=Grid.center(b.tile_origin)
	_check(main.mining_preview().get("resource_id","")==a.id,"Only the committed cell's unique occupant is eligible, independently of list order")
	await driver.tap_key(KEY_SPACE)
	main.world.resources.reverse()
	await driver.advance(0.23)
	_check(a.hp==1 and b.hp==2 and is_equal_approx(game.energy,96),"List reorder cannot change the committed cell's unique occupant or charge twice")

func _pause() -> void:
	await _fixture("paused watering",Vector2(624,656),Vector2.DOWN,2)
	game.plots["19,21"]={"tilled":true,"planted":true,"crop_id":"turnip","watered":false,"age":0}
	await driver.tap_key(KEY_SPACE)
	await driver.advance(0.1)
	await driver.tap_key(KEY_ESCAPE)
	var remaining: float=main.tool_action_timer
	await driver.advance(0.8)
	_check(main.ui.modal and main.tool_action_timer==remaining and not game.plots["19,21"].watered,"Pause freezes both contact clock and effect")
	await driver.tap_key(KEY_ESCAPE)
	await driver.advance(0.13)
	_check(game.plots["19,21"].watered and is_equal_approx(game.energy,97),"Resume applies one pending contact")
