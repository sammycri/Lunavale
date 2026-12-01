extends SceneTree
## Logic-only integration. One declared placement per fixture; no art approval.
const Pilot="res://scripts/review/main_point25_operation04.gd"
const Freeze="res://docs/evidence/e1_point25_consumer_20261030/independent_logic_review01/source_freeze_semantic03.json"
const Plan=preload("res://scripts/review/point25_operation_plan02.gd")
const Driver=preload("res://tests/real_input_driver.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
var main: Node
var game: Node
var driver: RefCounted
var output := ""
var checks := 0
var failures: Array[String]=[]
var rows: Array[Dictionary]=[]
var old_pack: Dictionary={}
var baseline: Dictionary={}
var old_override := ""
var owns := false
var source_before: Dictionary={}
func _initialize() -> void:_run.call_deferred()
func check(ok: bool,label: String) -> bool:
	checks+=1
	if not ok:failures.append(label);push_error(label)
	return ok
func hashes() -> Dictionary:
	var result: Dictionary={}
	var frozen: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(Freeze))
	for path: String in frozen.pins:result[path]=FileAccess.get_sha256(path)
	return result
func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--evidence-root=") and output.is_empty():output=arg.trim_prefix("--evidence-root=")
		else:quit(2);return
	if not output.begins_with("res://test-results/") or ".." in output or DirAccess.dir_exists_absolute(output):quit(2);return
	DirAccess.make_dir_recursive_absolute(output)
	source_before=hashes()
	var frozen: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(Freeze))
	for path: String in frozen.pins:check(source_before[path]==frozen.pins[path],"Finite source before "+path)
	game=root.get_node("Game");old_pack=game.pack().duplicate(true);old_override=str(game.save_override)
	if not check(old_override.is_empty(),"No competing save owner"):await finish();return
	var private_dir: String="user://point25_logic_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not check(not DirAccess.dir_exists_absolute(private_dir) and DirAccess.make_dir_recursive_absolute(private_dir)==OK,"Exclusive private namespace"):await finish();return
	game.save_override=private_dir+"/story.json";owns=true
	var script: Script=load(Pilot) as Script
	if not check(script!=null and script.can_instantiate(),"Deferred private consumer compiles"):await finish();return
	main=script.new();main.point25_enabled=true;root.add_child(main);main.set_process(false)
	if main.music!=null:main.music.set_volume(0)
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	driver=Driver.new(main,1.0/60.0)
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):
		check(false,"Real title and prologue navigation");await finish();return
	baseline=game.pack().duplicate(true)
	for rate: int in [30,60,144]:
		for view: String in Plan.VIEWS:
			await trial(view,rate,0)
			if not failures.is_empty():await finish();return
	for tier: int in [1,2,3]:
		await trial("right",60,tier)
		if not failures.is_empty():await finish();return
	await guards()
	if failures.is_empty():await focused_guards()
	await finish()

func fixture(view: String,tier: int=0) -> Dictionary:
	driver.release_all();main.cancel_tool_action();game.unpack(baseline.duplicate(true));game.equipment=tier
	main.set_region("mine",Vector2(160,160),false,1,false)
	var direction: Vector2=main.WorkIntentScript.DIRECTIONS[Plan.VIEWS.find(view)]
	for resource: Dictionary in main.world.resources:
		if not main.ResourceGeometry.supports(str(resource.kind)) or game.removed.has(resource.id):continue
		var cell: Vector2i=main.WorldGridScript.cell_at(resource.pos)
		for fx: int in [16,6,26]:
			for fy: int in [16,6,26]:
				var position: Vector2=Vector2(cell)*32+Vector2(fx,fy)-direction*25
				if not main.world.walkable(position):continue
				main.hero=position;main.facing=direction;main.tool=3;main.pointer_work_point=Vector2.INF
				var plan: Dictionary=main.point25_preview()
				if not plan.get("valid",false) or plan.effect_selection.cell!=cell:continue
				var geometry: Dictionary=main.mining_preview()
				if geometry.get("resource_id","")!=str(resource.id):continue
				return {"resource":resource,"origin":position,"cell":cell,"id":str(resource.id),"view":view,"tier":tier}
	check(false,"Generated native floor has admissible "+view+" mineral fixture")
	return {}

func step(dt: float) -> void:
	driver.dt=dt;driver.step();await process_frame

func trial(view: String,rate: int,tier: int) -> void:
	var state: Dictionary=fixture(view,tier)
	if state.is_empty():return
	var resource: Dictionary=state.resource
	var hp: int=int(resource.hp)
	var before_sequence: int=main.work_sequence
	driver.press_key(KEY_SPACE);await driver.settle(2);driver.release_key(KEY_SPACE)
	if not check(main.point25_pending and main.work_sequence==before_sequence+1,"Actual use input commits "+view):return
	check(main.active_work_intent.is_empty(),"No forged WorkIntent3 is stored")
	var captured: Dictionary=main.point25_plan.duplicate(true)
	var strength: int=main.point25_strength
	var expected_cell: Vector2i=state.cell
	main.pointer_work_point=Vector2(900,700);game.equipment=3-tier
	check(main.mining_target_cell_snapshot().cell==expected_cell,"Frozen indicator ignores subsequent pointer/tier")
	var contacts := 0
	while main.tool_action_timer>0:
		var pending: bool=main.point25_pending
		var energy: float=game.energy
		await step(1.0/rate)
		if pending and not main.point25_pending:
			contacts+=1
			check(main.point25_last_result.get("effect",false),"Native transaction applied to frozen current cell")
			check(main.point25_last_result.get("id")==state.id and main.point25_last_result.get("tier")==tier and main.point25_last_result.get("strength")==strength,"Captured identity/tier/strength retained")
			check(absf(game.energy-(minf(game.max_energy(),energy+6.0/rate)-4.0))<0.001,"Native regen then cost4 exactly once")
	check(contacts==1 and int(resource.hp)==maxi(0,hp-strength),"One HP effect across clock crossing")
	check(main.point25_plan==captured,"Plan is immutable over encounter")
	var final_hp: int=int(resource.hp);var final_energy: float=game.energy
	main.resolve_tool_contact()
	check(int(resource.hp)==final_hp and game.energy==final_energy,"Repeated resolver has no effect")
	rows.append({"view":view,"rate":rate,"tier_fixture":tier,"id":state.id,"origin":state.origin,"cell":state.cell,"hp_before":hp,"hp_after":resource.hp,"contacts":contacts,"normal_art_accepted":false})

func guards() -> void:
	var state: Dictionary=fixture("right")
	if state.is_empty():return
	main.pointer_work_point=main.hero+Vector2(200,0)
	var hp: int=int(state.resource.hp)
	var before_guard: Dictionary={"started":main.started,"modal":main.ui.modal,"attack_timer":main.attack_timer,"tool_timer":main.tool_action_timer,"net_timer":main.net_timer,"dash_timer":main.dash_visual_timer,"fishing_present":main.fishing!=null,"preview":main.point25_preview()}
	if not check(main.begin_free_tool_action(3),"Unreachable pointer still begins a free gesture"):
		rows.append({"failed_guard_context":before_guard,"plan_after":main.point25_plan});return
	check(not main.point25_plan.effect_selection.accepted and not main.mining_target_cell_snapshot().effect_accepted,"Unreachable requested cell is explicitly red/refused")
	await step(0.25)
	check(main.point25_last_result.get("reason")=="pointer_cell_unreachable" and int(state.resource.hp)==hp,"No fallback damage to nearby mineral")
	main.cancel_tool_action();check(main.point25_plan.is_empty() and not main.point25_pending,"Cancellation clears bounded action state")
	state=fixture("right");hp=int(state.resource.hp)
	check(main.begin_free_tool_action(3),"Begin before region cancellation")
	main.set_region("farm",Vector2(800,544),false)
	main.resolve_tool_contact()
	check(not main.point25_pending and main.point25_plan.is_empty() and int(state.resource.hp)==hp,"Map cancellation cannot replay old contact")
	state=fixture("right");hp=int(state.resource.hp)
	check(main.begin_free_tool_action(3),"Begin before pause")
	main.show_pause();var old_timer: float=main.tool_action_timer
	await step(0.25)
	check(main.tool_action_timer==old_timer and int(state.resource.hp)==hp,"Pause freezes native timer and contact")
	main.ui.cancel_modal();await step(0.25)
	check(main.point25_last_result.get("effect",false),"Large resumed delta crosses contact once")
	main.cancel_tool_action()

func finish() -> void:
	var teardown: Dictionary={}
	if driver!=null:driver.release_all()
	if is_instance_valid(main):teardown=await Shutdown.shutdown(self,main);main=null;check(teardown.get("released",false),"Scene releases native resources")
	var restored := false
	if owns:restored=game.unpack(old_pack);game.save_override=old_override;check(restored,"Autoload pack restored")
	check(hashes()==source_before,"Selected sources remain unchanged")
	var report: Dictionary={"schema":"lv_point25_private_consumer_focused_semantic03","checks":checks,"failures":failures,"cases":rows,"input_failures":driver.failures if driver!=null else [],"source_before":source_before,"source_after":hashes(),"autoload_restored":restored,"teardown":teardown,"normal_publication":false,"art_contact_accepted":false,"E1_complete":false,"fixture_policy":"Generated native floor; explicitly labelled controlled position/metadata/terrain probes, not a human discoverability test","test_authorship":"Consumer independently reviewed; Point25 pure helper and this harness share an author. No independent reapproval of that helper."}
	var file:=FileAccess.open(output+"/report01.json",FileAccess.WRITE);file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print(JSON.stringify({"checks":checks,"failures":failures.size(),"cases":rows.size()}))
	quit(0 if failures.is_empty() else 1)


# Additional integration guards. No new mathematical-domain campaign.
# Positions are declared fixtures, never a claim of player traversal or art quality.
func focused_guards() -> void:
	guard_count_map_oracle()
	await guard_pointer_accepted()
	for own: bool in [true,false]:await guard_empty(own)
	guard_bad_position()
	await guard_current_occupant()
	await guard_current_los()
	guard_changed_origin()
	await guard_title_save(false)
	await guard_title_save(true)

func guard_pointer_accepted() -> void:
	var state: Dictionary=fixture("right")
	if state.is_empty():return
	var hp: int=int(state.resource.hp)
	var requested: Vector2=main.WorldGridScript.center(state.cell)
	var events: int=driver.event_count
	await driver.mouse_click_world(requested)
	if not check(main.point25_pending,"Accepted pointer begins via real mouse events"):return
	check(driver.event_count>=events+3 and main.point25_request.get("pointer_world")==main.pointer_work_point and main.WorldGridScript.cell_at(main.pointer_work_point)==state.cell,"Mouse pipeline captures its actual projected world pointer in requested cell")
	check(main.point25_plan.pointer_request.accepted and main.point25_plan.effect_selection.cell==state.cell,"Accepted witness keeps requested whole cell")
	var captured: Dictionary=main.point25_plan.duplicate(true)
	main.pointer_work_point=main.hero+Vector2(200,0);main.tool=0
	var energy: float=game.energy
	await step(0.25)
	check(main.point25_last_result.get("effect",false) and int(state.resource.hp)==hp-main.point25_strength,"Captured pointer applies once despite later pointer and slot")
	check(main.point25_plan==captured and absf(game.energy-(minf(game.max_energy(),energy+1.5)-4.0))<0.001,"Pointer action retains capture and one native cost")
	rows.append({"guard":"pointer_accepted","input":"Real mouse motion/press/release","fixture":"Declared native-floor placement","cell":state.cell,"events":driver.event_count-events})
	main.cancel_tool_action()

func empty_fixture(own: bool) -> Dictionary:
	fixture("right")
	main.cancel_tool_action();main.facing=Vector2.RIGHT;main.tool=3;main.pointer_work_point=Vector2.INF
	for y: int in range(2,int(main.world.data.height)-2):
		for x: int in range(2,int(main.world.data.width)-2):
			var position: Vector2=Vector2(x*32+(6 if own else 16),y*32+16)
			if not main.world.walkable(position):continue
			main.hero=position
			var plan: Dictionary=main.point25_preview()
			if not plan.get("valid",false):continue
			var cell: Vector2i=plan.effect_selection.cell
			if (cell==main.WorldGridScript.cell_at(position))!=own:continue
			var found: Dictionary=main.WorldGridScript.resource_at(main.world.resources,cell,game.removed)
			if found.valid and found.status=="empty":return {"origin":position,"cell":cell,"own_cell":own,"plan":plan}
	check(false,"Native floor contains declared empty own/neighbour fixture")
	return {}

func guard_empty(own: bool) -> void:
	var state: Dictionary=empty_fixture(own)
	if state.is_empty():return
	var stored: Dictionary=game.dungeon_state.duplicate(true)
	var inventory: Dictionary=game.inventory.duplicate(true)
	var energy: float=game.energy
	driver.press_key(KEY_SPACE);await driver.settle(2);driver.release_key(KEY_SPACE)
	check(main.point25_pending and main.point25_plan.effect_selection.cell==state.cell,"Actual use begins on empty own/neighbour cell")
	await step(0.25)
	check(main.point25_last_result.get("reason")=="no_eligible_current_occupant" and not main.point25_last_result.get("effect",true),"Empty whole cell consumes gesture without redirect")
	check(absf(game.energy-minf(game.max_energy(),energy+1.5))<0.001 and game.dungeon_state==stored and game.inventory==inventory,"Empty action has no cost, resource ledger or rewards")
	rows.append({"guard":"empty_cell","input":"Real Space","fixture":"Declared native-floor placement","own_cell":own,"cell":state.cell,"origin":state.origin})
	main.cancel_tool_action()

func guard_bad_position() -> void:
	# Deliberately malformed metadata, no intervening draw/process while corrupted.
	# An explicit footprint remains valid, exposing the consumer's own pos guard.
	for value: Variant in [null,"bad-position",Vector2.INF,Vector2(NAN,0)]:
		var state: Dictionary=fixture("right")
		if state.is_empty():return
		var resource: Dictionary=state.resource
		var original: Dictionary=resource.duplicate(true)
		var energy: float=game.energy
		var hp: int=int(resource.hp)
		check(main.begin_free_tool_action(3),"Begin before controlled invalid-pos probe")
		resource["tile_origin"]=state.cell;resource["tile_size"]=Vector2i.ONE;resource["pos"]=value
		var occupied: Dictionary=main.WorldGridScript.resource_at(main.world.resources,state.cell,game.removed)
		check(occupied.valid and occupied.status=="found","Explicit footprint remains admissible during pos probe")
		check(main.mining_preview().is_empty(),"Consumer refuses invalid/nonfinite position before presentation")
		main.resolve_tool_contact()
		check(not main.point25_pending and not main.point25_last_result.get("effect",true) and game.energy==energy and int(resource.hp)==hp,"Invalid pos cannot crash presentation or consume cost/HP")
		resource.clear();resource.merge(original,true)
		rows.append({"guard":"invalid_position","input":"Direct context/presentation guard probe, not timed gameplay","fixture":"Controlled metadata mutation restored before draw","value_type":type_string(typeof(value))})
		main.cancel_tool_action()

func guard_current_occupant() -> void:
	var state: Dictionary=fixture("right")
	if state.is_empty():return
	check(main.begin_free_tool_action(3),"Begin before native concurrent depletion fixture")
	var external: Dictionary=game.resource_action_result(state.resource,int(state.resource.hp),0.0)
	check(external.get("success",false) and external.get("depleted",false),"Controlled intervening native transaction depletes original occupant")
	var inventory: Dictionary=game.inventory.duplicate(true)
	var skills: Dictionary=game.skills.duplicate(true)
	var energy: float=game.energy
	await step(0.25)
	check(not main.point25_last_result.get("effect",true) and main.point25_last_result.get("reason")=="no_eligible_current_occupant","Contact queries current occupancy, not captured resource reference")
	check(game.inventory==inventory and game.skills==skills and absf(game.energy-minf(game.max_energy(),energy+1.5))<0.001,"No duplicate reward, XP or cost after intervening depletion")
	rows.append({"guard":"current_occupant","fixture":"Native resource transaction after capture; no fabricated resource ID","external_transaction":external})
	main.cancel_tool_action()

func guard_current_los() -> void:
	var state: Dictionary=fixture("right")
	if state.is_empty():return
	check(main.begin_free_tool_action(3),"Begin with native clear LOS")
	var cell: Vector2i=state.cell
	var old_tile: int=int(main.world.data.tiles[cell.y][cell.x])
	var hp: int=int(state.resource.hp)
	var energy: float=game.energy
	main.world.data.tiles[cell.y][cell.x]=0
	check(not main.world.has_line_of_sight(main.hero,main.WorldGridScript.center(cell),state.id),"Controlled target-tile wall blocks current LOS")
	await step(0.25)
	check(main.point25_last_result.get("reason")=="no_eligible_current_occupant" and int(state.resource.hp)==hp and absf(game.energy-minf(game.max_energy(),energy+1.5))<0.001,"Contact rechecks LOS without charging or damaging through wall")
	main.world.data.tiles[cell.y][cell.x]=old_tile
	rows.append({"guard":"current_los","fixture":"Controlled terrain cell changed after capture and restored; not native world generation","cell":cell})
	main.cancel_tool_action()

func guard_changed_origin() -> void:
	var state: Dictionary=fixture("right")
	if state.is_empty():return
	check(main.begin_free_tool_action(3),"Begin before origin-context guard")
	var hp: int=int(state.resource.hp)
	var energy: float=game.energy
	main.hero+=Vector2(0.125,0)
	main.resolve_tool_contact()
	check(main.point25_last_result.get("reason")=="invalid_context" and not main.point25_pending and int(state.resource.hp)==hp and game.energy==energy,"Changed world root invalidates contact, never retargets")
	main.hero=state.origin
	rows.append({"guard":"origin_context","fixture":"Explicit invalid-context mutation, restored before process"})
	main.cancel_tool_action()

func guard_title_save(after_contact: bool) -> void:
	var state: Dictionary=fixture("right")
	if state.is_empty():return
	var hp_before: int=int(state.resource.hp)
	driver.press_key(KEY_SPACE);await driver.settle(2);driver.release_key(KEY_SPACE)
	if not check(main.point25_pending,"Actual use before private save/title guard"):return
	await step(0.25 if after_contact else 0.01)
	var expected_hp: int=game.get_resource_hp(state.id,hp_before)
	var inventory: Dictionary=game.inventory.duplicate(true)
	var skills: Dictionary=game.skills.duplicate(true)
	var typed_before: Dictionary=_typed_save_value({"hp":expected_hp,"inventory":inventory,"skills":skills,"resource_hp":state.resource.hp})
	if after_contact:check(expected_hp==hp_before-main.point25_strength,"Partial native resource HP exists before save")
	else:check(expected_hp==hp_before and main.point25_pending,"Pre-contact save does not prepay contact")
	await driver.tap_key(KEY_ESCAPE)
	if not check(main.ui.modal,"Actual pause opens before title"):return
	if not await driver.activate_button("Menu principal"):check(false,"Real save-and-title menu");return
	check(not main.started and not main.point25_pending and main.point25_plan.is_empty() and main.point25_request.is_empty() and main.point25_timing.is_empty(),"Title cancels all active private capture state")
	var saved: Variant=JSON.parse_string(FileAccess.get_file_as_string(str(game.save_override)))
	check(saved is Dictionary and int(saved.get("version",0))==5 and not "point25" in JSON.stringify(saved),"Exclusive private Save5 contains native data, no experimental action schema")
	if not await driver.activate_button("Continuar"):check(false,"Real Continue from private Save5");return
	check(main.started and str(main.world.region)=="mine" and int(main.world.floor_index)==1,"Continue regenerates same native floor")
	var hp_after: int=game.get_resource_hp(state.id,hp_before)
	var component_results: Dictionary={"hp_equal":hp_after==expected_hp,"inventory_equal":game.inventory==inventory,"skills_equal":game.skills==skills,"inventory_semantic_equal":_strict_count_map_equal(inventory,game.inventory),"skills_semantic_equal":_strict_count_map_equal(skills,game.skills)}
	var raw_saved_groups: Dictionary={}
	if saved is Dictionary:
		raw_saved_groups={"inventory":saved.get("inventory"),"skills":saved.get("skills"),"version":saved.get("version")}
	rows.append({"guard":"save_semantic03","after_contact":after_contact,"id":state.id,"component_results":component_results,"typed_before":typed_before,"typed_saved_json":_typed_save_value(raw_saved_groups),"typed_after_continue":_typed_save_value({"hp":hp_after,"inventory":game.inventory,"skills":game.skills}),"raw_before":{"hp":expected_hp,"inventory":inventory.duplicate(true),"skills":skills.duplicate(true)},"raw_after":{"hp":hp_after,"inventory":game.inventory.duplicate(true),"skills":game.skills.duplicate(true)},"original_compound_assertion_retained":false,"normalization_applied":false,"comparison_contract":"String keys and exact native bounded integral counts; HP separate"})
	check(hp_after==expected_hp,"Native resource HP persists exactly")
	check(_strict_count_map_equal(inventory,game.inventory),"Native inventory counts persist exactly across JSON numeric types")
	check(_strict_count_map_equal(skills,game.skills),"Native skill XP counts persist exactly across JSON numeric types")
	var energy: float=game.energy
	main.resolve_tool_contact()
	check(main.point25_plan.is_empty() and not main.point25_pending and game.get_resource_hp(state.id,hp_before)==expected_hp and game.energy==energy,"Continue has no active action or replayable old contact")
	var loaded_resource: Dictionary={}
	for resource: Dictionary in main.world.resources:
		if str(resource.id)==state.id:loaded_resource=resource;break
	check(not loaded_resource.is_empty() and int(loaded_resource.hp)==expected_hp,"Regenerated occupant reads saved native partial HP")
	rows.append({"guard":"title_save","input":"Real Space, Escape, Menu principal and Continuar","fixture":"Exclusive private Save5, native generated floor","after_contact":after_contact,"id":state.id,"hp":expected_hp})


# Diagnostics only. Type names survive JSON serialization; values are never changed.
func _typed_save_value(value: Variant) -> Dictionary:
	var result: Dictionary={"type":type_string(typeof(value))}
	if value is Dictionary:
		var entries: Array[Dictionary]=[]
		for key: Variant in value:
			entries.append({"key":_typed_save_value(key),"value":_typed_save_value(value[key])})
		result["entries"]=entries
	elif value is Array:
		var items: Array[Dictionary]=[]
		for item: Variant in value:items.append(_typed_save_value(item))
		result["items"]=items
	else:result["value"]=value
	return result


# Native inventory/skills permit int or finite integral float in [0,1e9].
# Every integer in this range is exactly representable in scalar64. No epsilon,
# rounding, clamping, deletion of keys or mutation is used for this test oracle.
func _strict_native_count(value: Variant) -> bool:
	if not value is int and not value is float:return false
	var number: float=float(value)
	return is_finite(number) and number>=0.0 and number<=1000000000.0 and number==floorf(number)

func _strict_count_map_equal(expected: Variant,actual: Variant) -> bool:
	if not expected is Dictionary or not actual is Dictionary:return false
	if expected.size()!=actual.size():return false
	for key: Variant in actual:
		if not key is String:return false
	for key: Variant in expected:
		if not key is String or not actual.has(key):return false
		if not _strict_native_count(expected[key]) or not _strict_native_count(actual[key]):return false
		if float(expected[key])!=float(actual[key]):return false
	return true

func guard_count_map_oracle() -> void:
	var named: Dictionary={}
	named[StringName("seed")]=12
	var cases: Array[Dictionary]=[
		{"id":"exact_int_float","a":{"seed":12,"herb":5},"b":{"seed":12.0,"herb":5.0},"accept":true},
		{"id":"empty_maps","a":{},"b":{},"accept":true},
		{"id":"native_bounds","a":{"zero":0,"maximum":1000000000},"b":{"zero":0.0,"maximum":1000000000.0},"accept":true},
		{"id":"missing_key","a":{"seed":12,"herb":5},"b":{"seed":12.0},"accept":false},
		{"id":"extra_key","a":{"seed":12},"b":{"seed":12.0,"herb":5.0},"accept":false},
		{"id":"fractional","a":{"seed":12},"b":{"seed":12.25},"accept":false},
		{"id":"nan","a":{"seed":12},"b":{"seed":NAN},"accept":false},
		{"id":"infinity","a":{"seed":12},"b":{"seed":INF},"accept":false},
		{"id":"text_count","a":{"seed":12},"b":{"seed":"12"},"accept":false},
		{"id":"changed_count","a":{"seed":12},"b":{"seed":13.0},"accept":false},
		{"id":"negative_count","a":{"seed":0},"b":{"seed":-1},"accept":false},
		{"id":"above_native_max","a":{"seed":1000000000},"b":{"seed":1000000001.0},"accept":false},
		{"id":"bool_count","a":{"seed":1},"b":{"seed":true},"accept":false},
		{"id":"StringName_key","a":{"seed":12},"b":named,"accept":false},
		{"id":"wrong_container","a":{"seed":12},"b":[12],"accept":false},
		{"id":"fraction_both_sides","a":{"seed":12.25},"b":{"seed":12.25},"accept":false}
	]
	var proofs: Array[Dictionary]=[]
	for item: Dictionary in cases:
		var forward: bool=_strict_count_map_equal(item.a,item.b)
		var backward: bool=_strict_count_map_equal(item.b,item.a)
		check(forward==item.accept,"Count-map oracle forward "+str(item.id))
		check(backward==item.accept,"Count-map oracle reverse "+str(item.id))
		proofs.append({"id":item.id,"expected":item.accept,"forward":forward,"reverse":backward})
	rows.append({"guard":"count_map_oracle","cases":proofs,"scope":"Pure test-oracle counterexamples; not production mutations","native_max":1000000000,"epsilon":0,"input_values_mutated":false})
