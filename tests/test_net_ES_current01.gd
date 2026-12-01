extends SceneTree
## Private opening-contract successor. Authored mouth admission/ranking; native transaction/clock/bug orbit.
const PILOT_PATH := "res://scripts/review/main_net_east_south01.gd"
const FREEZE := "res://docs/evidence/e1_net_ES_Main_20261030/source_freeze01.json"
const Driver = preload("res://tests/real_input_driver.gd")
const Shutdown = preload("res://tests/scene_shutdown.gd")
const Content = preload("res://scripts/content.gd")
const MS := [0,16,40,80,160,200,240,280,310]
const CONDITIONS := ["empty","front24","mouth_center","mouth_inside3","mouth_touch3","mouth_outside3","feet","side6","behind6","front60","blocked_mouth","moving_mouth"]
const LEGACY_PHASE := 3.015580528974533
var main: Node
var game: Node
var driver: RefCounted
var output_root := ""
var private_dir := ""
var old_override := ""
var old_pack: Dictionary={}
var baseline_pack: Dictionary={}
var owns_progress := false
var before_sources: Dictionary={}
var capture := false
var only60 := false
var checks := 0
var failures: Array[String]=[]
var cases: Array[Dictionary]=[]
var guards: Array[Dictionary]=[]
var rows: Array[Dictionary]=[]
var focus_lost := false
var focus_armed := false
var focus_ledger: Array[Dictionary]=[]
var caption: Label
var png_count := 0

func _initialize() -> void: _run.call_deferred()

func check(ok: bool,label: String) -> bool:
	checks+=1
	if not ok: failures.append(label);push_error(label)
	return ok

func _hashes() -> Dictionary:
	var result: Dictionary = {}
	var freeze: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	for path: String in freeze.pins: result[path]=FileAccess.get_sha256(path)
	result[FREEZE]=FileAccess.get_sha256(FREEZE)
	return result

func _focus_event(event: String) -> void:
	focus_ledger.append({"event":event,"tick_usec":Time.get_ticks_usec(),"focused":DisplayServer.window_is_focused(),"armed":focus_armed,"started":main.started if is_instance_valid(main) else false})
	if event!="out" or not focus_armed: return
	focus_lost=true
	var file := FileAccess.open(output_root+"/focus_abort01.json",FileAccess.WRITE)
	if file!=null:
		file.store_string(JSON.stringify({"reason":"Focus left after first-game-input epoch was armed; no reset/reacquire/optical acceptance","focus_ledger":focus_ledger,"last_completed_row":rows.back() if not rows.is_empty() else {},"personal_save_accessed":false},"\t",true,true));file.close()
	quit(2)

func _focus_start() -> bool:
	root.focus_entered.connect(func():_focus_event("in"))
	root.focus_exited.connect(func():_focus_event("out"))
	_focus_event("establishing_private_title")
	var stable := 0
	for tick: int in range(120):
		if tick%30==0: DisplayServer.window_move_to_foreground();root.grab_focus()
		await process_frame
		stable=stable+1 if DisplayServer.window_is_focused() else 0
		if stable>=8:
			focus_armed=true;_focus_event("armed_before_first_game_input")
			return check(not main.started,"Stable focused title precedes first game input")
	return check(false,"OS did not grant stable title focus")

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture" and not capture:capture=true
		elif arg=="--only-60" and not only60:only60=true
		elif arg.begins_with("--evidence-root=") and output_root.is_empty():output_root=arg.trim_prefix("--evidence-root=")
		else:quit(2);return
	if capture and DisplayServer.get_name()=="headless":quit(2);return
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root):quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	var freeze: Variant=JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	if not freeze is Dictionary or not freeze.get("pins") is Dictionary:quit(2);return
	before_sources=_hashes()
	for path: String in freeze.pins:check(before_sources[path]==str(freeze.pins[path]),"Finite source before "+path)
	if not failures.is_empty():await _finish("setup_failed");return
	game=root.get_node_or_null("Game")
	if not check(game!=null,"Game autoload precedes deferred Main-derived load"):await _finish("setup_failed");return
	old_override=str(game.save_override);old_pack=game.pack().duplicate(true)
	if not check(old_override.is_empty(),"No competing private save owner"):await _finish("setup_failed");return
	private_dir="user://net_ES_opening_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not check(not DirAccess.dir_exists_absolute(private_dir) and DirAccess.make_dir_recursive_absolute(private_dir)==OK,"Exclusive private namespace"):await _finish("setup_failed");return
	game.save_override=private_dir+"/initial.json";owns_progress=true
	if not check(not game.has_save(),"No fabricated initial save"):await _finish("setup_failed");return
	var script: Script=load(PILOT_PATH) as Script
	if not check(script!=null and script.can_instantiate(),"Deferred private Main compiles"):await _finish("setup_failed");return
	var instance: Variant=script.new()
	if not check(instance is Node2D,"Presentation instance created"):await _finish("setup_failed");return
	main=instance;main.net_review_enabled=true;root.add_child(main);main.set_process(false)
	if not check(main.world!=null and main.ui!=null and main.art!=null and main.net_review_source!=null and main.net_review_source.valid and main.net_south_source!=null and main.net_south_source.valid,"Native Main plus E and S sources configured"):await _finish("setup_failed");return
	driver=Driver.new(main,1.0/60.0)
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	if main.music!=null:main.music.set_volume(0)
	if capture and not await _focus_start():await _finish("setup_failed");return
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):
		check(false,"Real title/prologue failed: "+str(_buttons()));await _finish("setup_failed");return
	baseline_pack=game.pack().duplicate(true)
	var layer:=CanvasLayer.new();layer.layer=20;main.add_child(layer)
	caption=Label.new();caption.position=Vector2(12,88);layer.add_child(caption)
	var rates: Array[int]=[]
	if only60:rates.append(60)
	else:rates.assign([30,60,144])
	for rate: int in rates:
		for condition: String in CONDITIONS:
			var state: Dictionary=await _arena(condition,rate,condition+"_"+str(rate))
			if state.is_empty():await _finish("setup_failed");return
			await _begin(state);await _complete(state)
			cases.append(_summary(state))
			if not failures.is_empty():await _finish("case_failed");return
	for guard: Callable in [_guard_energy_capacity,_guard_capture_input,_guard_pause,_guard_map,_guard_nearest_ties,_guard_current_species,_guard_save_tint,_guard_delta_cross,_guard_E_bridge,_guard_title]:
		await guard.call()
		if not failures.is_empty():await _finish("guard_failed");return
	check(cases.size()==rates.size()*CONDITIONS.size() and guards.size()==10,"Exact declared context/guard cardinality")
	await _finish("completed")

func _buttons() -> Array[String]:
	var result: Array[String]=[]
	if is_instance_valid(main) and is_instance_valid(main.ui.panel):
		for button: Button in main.ui.panel.find_children("*","Button",true,false):
			if button.is_visible_in_tree():result.append(button.text)
	return result

func _species(bug: Dictionary,minutes: float) -> Dictionary:
	# Prospective clock oracle: Game.tick updates time BEFORE net contact.
	var pool: Array=[]
	var night: bool=minutes>=1080 or minutes<360
	for species: Dictionary in Content.SPECIES:
		if species.category=="fish":continue
		if species.region!="any" and species.region!=main.world.region:continue
		if (species.time=="night" and not night) or (species.time=="day" and night):continue
		if species.weather=="rain" and not game.is_raining():continue
		for weight: int in range(4-int(species.rarity)):pool.append(species)
	return pool[posmod(str(bug.id).hash(),pool.size())] if not pool.is_empty() else {"id":"bug_common","name":"Borboleta do vale","category":"butterfly"}

func _position(bug: Dictionary,elapsed_seconds: float) -> Vector2:
	return Vector2(bug.pos)+Vector2(sin(elapsed_seconds*.8+float(bug.phase))*20,cos(elapsed_seconds+float(bug.phase))*9)

func _place(source: Dictionary,offset: Vector2,phase_override: float=INF) -> Dictionary:
	var bug: Dictionary=source.duplicate(true)
	if is_finite(phase_override):bug.phase=phase_override
	var drift:=Vector2(sin(main.elapsed*.8+float(bug.phase))*20,cos(main.elapsed+float(bug.phase))*9)
	bug.pos=main.hero+offset-drift
	return bug # One declared initial placement, never adjusted on subsequent ticks.

func _contact_elapsed(rate: int) -> float:
	var timer:=.32
	var seconds:=0.0
	for tick: int in range(128):
		timer=maxf(0,timer-1.0/rate);seconds+=1.0/rate
		if timer<=.16:return seconds
	return INF

func _mouth_center() -> Vector2:
	var heading: Vector2=main.net_facing if main.net_timer>0 else main.facing
	return main.hero+(Vector2(58.75,-94.0/7.0) if main.actor_direction(heading)=="right" else Vector2(2.0,25.0)*(47.0/56.0))

func _place_contact(source: Dictionary,wanted_world: Vector2,rate: int,phase_override: float=INF) -> Dictionary:
	var bug: Dictionary=source.duplicate(true)
	var contact_seconds: float=main.elapsed+_contact_elapsed(rate)
	bug.phase=phase_override if is_finite(phase_override) else -contact_seconds*.8
	var drift:=Vector2(sin(contact_seconds*.8+float(bug.phase))*20,cos(contact_seconds+float(bug.phase))*9)
	bug.pos=wanted_world-drift
	return bug # One initial base/phase, no write or fitting on subsequent ticks.

func _arena(condition: String,rate: int,label: String,region: String="forest") -> Dictionary:
	driver.release_all();main.ui.close();game.save_override=private_dir+"/"+label+".json"
	if not check(game.unpack(baseline_pack.duplicate(true)),"Explicit isolated fresh-story pack fixture restore"):return {}
	main.set_region(region,Vector2(800,544),false)
	var generated: Array=main.world.bugs.duplicate(true)
	if not check(generated.size()>=2,"Native outdoor generation supplies genuine insect IDs"):return {}
	for bug: Dictionary in generated:
		if not check(str(bug.id).begins_with("bug:"+region+":"+str(game.day)+":"),"Real generated current-day region insect ID"):return {}
	for field: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes","ground_details"]:main.world.get(field).clear()
	main.world.water_polygon=PackedVector2Array();main.enemies.clear();main.world.refresh_resource_navigation()
	main.camera.position_smoothing_enabled=false;main.camera.force_update_scroll()
	driver.dt=1.0/60.0
	var arrival: Vector2=main.hero
	driver.steer(Vector2.DOWN)
	for tick: int in range(16):driver.step()
	driver.release_all();driver.step();await driver.settle(2)
	if not check(main.hero.y>arrival.y+20 and main.facing==Vector2.DOWN,"Real S movement establishes controlled approach"):return {}
	await driver.tap_key(KEY_7)
	if not check(main.tool==6 and main.world.walkable(main.hero),"Key7 selects net on free ground"):return {}
	# Explicit one-time fixture baseline, never adjusted while a gesture runs.
	main.elapsed=0.0;main.autosave=0.0;game.minutes=480;game.energy=100;game.action_rest=30
	var wanted_world: Vector2=_mouth_center()
	if condition in ["front24","front60","feet","side6","behind6"]:
		wanted_world=main.hero+{"front24":Vector2(0,24),"front60":Vector2(0,60),"feet":Vector2.ZERO,"side6":Vector2(6,0),"behind6":Vector2(0,-6)}[condition]
	elif condition in ["mouth_inside3","mouth_touch3","mouth_outside3","moving_mouth"]:
		var x: float=14.75-1.0/64.0 if condition=="mouth_inside3" else 14.75 if condition=="mouth_touch3" else 14.75+1.0/64.0 if condition=="mouth_outside3" else 14.5
		wanted_world=main.hero+Vector2(x,25.0*(47.0/56.0))
	var phase: float=PI-_contact_elapsed(rate)*.8 if condition=="moving_mouth" else INF
	var bug: Dictionary=_place_contact(generated[0],wanted_world,rate,phase)
	if not check(_position(bug,_contact_elapsed(rate))==wanted_world,"One fixed initial base/phase reaches prospective F32 point; never fit per tick"):return {}
	if condition!="empty":main.world.bugs.append(bug)
	var wall:=Rect2()
	if condition=="blocked_mouth":
		wall=Rect2(main.hero+Vector2(-20,12),Vector2(40,2));main.world.obstacles.append(wall)
		if not check(main.world.walkable(main.hero) and not main.world.has_line_of_sight(main.hero,wanted_world),"Declared LOS barrier leaves actor standing free and blocks mouth ray"):return {}
	driver.dt=1.0/rate
	return {"case":label,"condition":condition,"rate":rate,"region":region,"view":"down","heading":Vector2.DOWN,"origin":main.hero,"arrival":arrival,"wall":wall,"generated":generated,"initial_bug_position":_position(bug,0),"initial_offset":_position(bug,0)-main.hero,"declared_contact_world":wanted_world,"declared_initial_bug":bug.duplicate(true),"contact_elapsed_planned":_contact_elapsed(rate),"fixture_scope":"Controlled empty native forest/lake arena; genuine generated current-day IDs retained. One declared initial base/phase per bug; no later fitting. Not a natural S approach or human usability test.","inventory_before":game.inventory.duplicate(true),"collection_before":game.collection.duplicate(true),"skills_before":game.skills.duplicate(true),"removed_before":game.removed.duplicate(true),"receipts_before":game.reward_receipts.duplicate(true),"energy_before":float(game.energy),"tokens":0,"ticks":0,"began":false,"keys":[],"expected_capture":false,"captured_id":"","contact_species":{},"capture":capture and rate==60,"continuous":label=="mouth_center_60","expected_hit_class":condition in ["front24","mouth_center","mouth_inside3","mouth_touch3","moving_mouth"],"allow_motion":false,"contact_forecast":{}}

func _begin(state: Dictionary) -> void:
	state.fixture_bugs=main.world.bugs.duplicate(true)
	await _record(state,"idle_before")
	await driver.tap_key(KEY_SPACE)
	state.began=main.net_pending
	check(main.net_pending and main.net_timer==.32 and main.attack_timer==.36,"Real Space starts320/160 with360 reuse")
	check(game.energy==state.energy_before,"Native start prechecks3 but charges nothing")
	check(main.net_facing==state.heading and main.action_equipment_tier==0,"Native requested heading/starter captured")
	check(main.net_region==main.world.region,"Native region captured independently of presentation")
	check(main.active_work_intent.is_empty() and main.pending_tool_action.is_empty(),"No fabricated WorkIntent/target frozen for net")
	var shown: Dictionary=main.net_review_snapshot()
	check(shown.enabled and shown.valid and shown.frame==0 and shown.pose.commands.size()==1,"Canonical source idle at real action begin")
	var id: String="net.S.starter.opening01" if state.view=="down" else "net.E.starter.opening01"
	check(main.net_opening_profile=={"id":id,"revision":1,"view":state.view,"tier":0} and main.net_opening_context=={"sequence":main.net_opening_sequence,"facing":state.heading,"tier":0,"region":state.region},"Own E/S profile plus native context captured only by successful swing")
	check(main.net_opening_records.is_empty(),"New action starts with no prior contact history")
	state.keys.append(0)
	await _record(state,"action_start")

func _geometry_oracle(actor: Vector2,insect: Vector2,view: String) -> Dictionary:
	var center: Vector2=actor+(Vector2(58.75,-94.0/7.0) if view=="right" else Vector2(2,25)*(47.0/56.0))
	var dx: float=float(insect.x)-float(center.x)
	var dy: float=float(insect.y)-float(center.y)
	var squared: float=dx*dx+dy*dy
	if view=="right":return {"hit":squared<=169.0,"center":center,"distance_squared":squared}
	# Independent segment-area distance form, not the helper's projection residual.
	var polygon: Array[Vector2]=[]
	for p: Vector2 in [Vector2(28,78),Vector2(35,78),Vector2(42,80),Vector2(46,83),Vector2(46,87),Vector2(42,90),Vector2(37,92),Vector2(30,92),Vector2(24,90),Vector2(21,87),Vector2(21,83),Vector2(24,80)]:polygon.append(actor+(p-Vector2(32,60))*(47.0/56.0))
	var inside: bool=true
	var best: float=INF
	for i: int in range(12):
		var a: Vector2=polygon[i]
		var b: Vector2=polygon[(i+1)%12]
		var ex: float=float(b.x)-float(a.x)
		var ey: float=float(b.y)-float(a.y)
		var px: float=float(insect.x)-float(a.x)
		var py: float=float(insect.y)-float(a.y)
		var cross: float=ex*py-ey*px
		if cross<0:inside=false
		var projection: float=px*ex+py*ey
		var length: float=ex*ex+ey*ey
		var distance: float=px*px+py*py if projection<=0 else (px-ex)*(px-ex)+(py-ey)*(py-ey) if projection>=length else cross*cross/length
		best=minf(best,distance)
	return {"hit":inside or best<=9.0,"center":center,"distance_squared":squared,"inside_polygon":inside,"edge_distance_squared":best}

func _forecast() -> Dictionary:
	var next_elapsed: float=main.elapsed+driver.dt
	var view: String=main.actor_direction(main.net_facing)
	var center: Vector2=_mouth_center()
	var best: float=INF
	var result: Dictionary={"id":"","distance":-1.0,"distance_squared":-1.0,"species":{},"permitted":false,"prospective_elapsed":next_elapsed,"prospective_minutes":minf(game.minutes+driver.dt*1.35,1439),"mouth_center":[center.x,center.y],"contract":"Own S convex polygon/insect3 or unchanged E disk; current eligible nearest center, never feet68/near12"}
	for bug: Dictionary in main.world.bugs:
		if game.removed.has(bug.id):continue
		var at: Vector2=_position(bug,next_elapsed)
		var geometry: Dictionary=_geometry_oracle(main.hero,at,view)
		var squared: float=geometry.distance_squared
		if not geometry.hit or squared>=best:continue
		if not main.world.has_line_of_sight(main.hero,at):continue
		best=squared;result.id=str(bug.id);result.position=at;result.position_components=[at.x,at.y];result.distance=sqrt(squared);result.distance_squared=squared;result.species=_species(bug,result.prospective_minutes)
	if not result.id.is_empty():result.permitted=game.energy>=3 and game.count(str(result.species.category))<game.MAX_COUNT and game.removed.size()<100000
	return result

func _balances(state: Dictionary) -> void:
	var inventory: Dictionary=state.inventory_before.duplicate(true)
	var collection: Dictionary=state.collection_before.duplicate(true)
	var skills: Dictionary=state.skills_before.duplicate(true)
	var removed: Dictionary=state.removed_before.duplicate(true)
	var charge:=0.0
	if state.expected_capture:
		var species: Dictionary=state.contact_species
		inventory[species.category]=int(inventory.get(species.category,0))+1
		collection[species.category]=mini(game.MAX_COUNT,int(collection.get(species.category,0))+1)
		collection[species.id]=mini(game.MAX_COUNT,int(collection.get(species.id,0))+1)
		skills.nature=mini(game.MAX_COUNT,int(skills.get("nature",0))+18)
		removed[state.captured_id]=true;charge=3.0
	check(game.inventory==inventory and game.collection==collection and game.skills==skills and game.removed==removed,"Native inventory/collection/XP/removed exactly one contact or no effect")
	check(absf(float(game.energy)-(float(state.energy_before)-charge))<.000001,"Only successful contact charges3, no begin fee/refund")
	check(game.reward_receipts==state.receipts_before,"Net uses removed ledger, never combat receipts")

func _step(state: Dictionary) -> void:
	var was_pending: bool=main.net_pending
	var active: bool=main.started and not main.ui.modal
	var crossing: bool=active and was_pending and maxf(0,main.net_timer-driver.dt)<=.16
	var forecast: Dictionary={}
	if crossing:
		forecast=_forecast();state.contact_forecast=forecast.duplicate(true);state.contact_removed_before=game.removed.duplicate(true)
		await _record(state,"contact_before")
	driver.step();state.ticks=int(state.ticks)+1
	if was_pending and not main.net_pending:
		state.tokens=int(state.tokens)+1
		if not check(not main.net_opening_records.is_empty(),"Actual selected opening event records one decision"):return
		var event_record: Dictionary=main.net_opening_records.back()
		check(event_record.sequence==main.net_opening_sequence and event_record.elapsed==forecast.prospective_elapsed and event_record.origin==main.hero,"One native callback after elapsed/Game.tick uses current actor and captured sequence")
		check(event_record.choice.valid and str(event_record.choice.id)==str(forecast.get("id","")) and event_record.choice.found==(not str(forecast.get("id","")).is_empty()),"Actual pure selector matches independent current mouth/LOS/ranking oracle")

		for candidate: Dictionary in event_record.candidates:
			var current: Dictionary={}
			for bug: Dictionary in main.world.bugs:
				if str(bug.id)==str(candidate.id):current=bug;break
			if check(not current.is_empty(),"Event value candidate still has its declared generated identity"):
				check(candidate.position==_position(current,main.elapsed) and candidate.LOS==main.world.has_line_of_sight(main.hero,candidate.position) and candidate.removed==state.contact_removed_before.has(candidate.id),"Every event candidate is current after elapsed/tick with pre-transaction removed flag")
		check(crossing,"Native pending consumed only at160ms crossing")
		state.expected_capture=bool(forecast.get("permitted",false))
		if state.expected_capture:state.captured_id=forecast.id;state.contact_species=forecast.species
		check(state.expected_capture==state.expected_hit_class,"Declared new-contract fixture agrees with prospective mouth/capacity predicate")
		if not forecast.get("id","").is_empty():
			for bug: Dictionary in main.world.bugs:
				if str(bug.id)==str(forecast.id):check(main.bug_position(bug)==forecast.position and main.bug_species(bug)==forecast.species,"Current oscillator/species AFTER elapse+Game.tick are the contact oracle")
	check(main.net_opening_records.size()<=1,"Diagnostic history bounded to current action record")
	check(main.world.bugs==state.fixture_bugs,"Declared bug base/phase/ID rows remain unchanged after begin; native orbit only")
	_balances(state)
	if not state.allow_motion:check(main.hero==state.origin,"No foot fitting or motion during controlled gesture")
	if main.net_timer>0:
		var motion: Dictionary=main.motion_snapshot()
		var shown: Dictionary=main.net_review_snapshot()
		check(motion.direction==state.view and int(motion.equipment_tier)==0 and motion.vector==state.heading,"Native motion_snapshot retains captured E/S starter despite idle inputs")
		check(shown.enabled and shown.valid and shown.source_loads==1 and shown.cached_sources==17,"One strong17PNG cache selected")
		check(main.net_review_source.loads==1 and main.net_review_source.textures.size()==17 and main.net_south_source.loads==1 and main.net_south_source.textures.size()==17,"Both finite E/S caches remain configured once")
		var wanted:=0
		for key: int in range(MS.size()):
			if .32-main.net_timer>=float(MS[key])/1000:wanted=key
		check(shown.frame==wanted and shown.pose.frame==wanted and absf(float(shown.phase)-float(motion.phase))<1e-12,"Native elapsed samples source key/phase without retiming")
		if not state.keys.has(wanted):state.keys.append(wanted)
	await _record(state,"contact_after" if crossing else "active" if main.net_timer>0 else "idle_after")

func _complete(state: Dictionary) -> void:
	if not state.began:return
	for tick: int in range(ceili(.32*float(state.rate))+2):
		if main.net_timer<=0:break
		await _step(state)
	check(main.net_timer==0 and not main.net_pending and state.tokens==1,"One contact and natural320ms completion, no epsilon override")
	check(not main.net_review_snapshot().enabled,"Source stops with native active timer")
	if state.condition=="moving_mouth":
		var at: Vector2=state.contact_forecast.position
		check(at.distance_to(state.initial_bug_position)>.1 and not _geometry_oracle(state.origin,state.initial_bug_position,state.view).hit and _geometry_oracle(state.origin,at,state.view).hit,"Actual orbit moves from outside to inside own mouth before contact")
	if not bool(state.get("skip_idle_steps",false)):
		for tick: int in range(2):driver.step();await _record(state,"idle_bookend")
	_balances(state)

func _summary(state: Dictionary) -> Dictionary:
	var result: Dictionary=state.duplicate(true)
	result.energy_final=game.energy;result.completed=main.net_timer==0 and state.tokens==1
	return result

func _record(state: Dictionary,stage: String) -> void:
	var shown: Dictionary=main.net_review_snapshot()
	var sample: Dictionary={"enabled":shown.enabled,"valid":shown.valid,"frame":shown.frame,"phase":shown.phase,"source_loads":shown.source_loads,"cached_sources":shown.cached_sources}
	if shown.valid:
		var edge: Vector2=shown.pose.working_edge
		sample.opening_world=[edge.x,edge.y];sample.primary_error=shown.pose.primary_error;sample.opening_rounding_error=shown.pose.contact_error;sample.commands=shown.pose.commands.size()
	var insects: Array[Dictionary]=[]
	for bug: Dictionary in main.world.bugs:
		var at: Vector2=main.bug_position(bug)
		insects.append({"id":str(bug.id),"phase":float(bug.phase),"base":[bug.pos.x,bug.pos.y],"position":[at.x,at.y],"removed":game.removed.has(bug.id)})
	var row: Dictionary={"case":state.case,"condition":state.condition,"rate":state.rate,"stage":stage,"tick":state.ticks,"elapsed":.32-main.net_timer if main.net_timer>0 else .32 if state.began else 0.0,"world_elapsed":main.elapsed,"minutes":game.minutes,"net_timer":main.net_timer,"pending":main.net_pending,"reuse_remaining":main.attack_timer,"hero":[main.hero.x,main.hero.y],"facing":[main.facing.x,main.facing.y],"captured_facing":[main.net_facing.x,main.net_facing.y],"tier":main.action_equipment_tier,"current_tier":game.equipment,"slot":main.tool,"energy":game.energy,"bugs":insects,"source":sample,"tokens":state.tokens,"real_input_events":driver.event_count,"png":""}
	row.driver_frame=driver.frame_count;row.driver_simulated_seconds=driver.simulated_seconds
	row.continuous_temporal_sample=bool(state.continuous) and stage in ["action_start","active","contact_after","idle_after","idle_bookend"]
	row.region=main.world.region;row.captured_region=main.net_region
	row.motion=main.motion_snapshot()
	row.opening_profile=main.net_opening_profile.duplicate(true);row.opening_context=main.net_opening_context.duplicate(true);row.opening_sequence=main.net_opening_sequence
	row.last_opening_event=main.net_opening_records.back().duplicate(true) if not main.net_opening_records.is_empty() else {}
	if stage in ["contact_before","contact_after"]:
		row.forecast=state.contact_forecast.duplicate(true)
		if shown.valid and not state.contact_forecast.get("id","").is_empty():row.opening_to_current_contact_point=Vector2(shown.pose.working_edge).distance_to(state.contact_forecast.position)
	var photo: bool=bool(state.capture) and (bool(state.continuous) or stage in ["idle_before","action_start","contact_before","contact_after","idle_after","tint"])
	if photo:
		caption.text="NET E+S / STARTER | "+str(state.case)+" | "+stage+" | "+str(row.elapsed)+"s | current bug / controlled arena"
		main.queue_redraw()
		for wait_tick: int in range(2):await process_frame
		await RenderingServer.frame_post_draw
		check(DisplayServer.window_is_focused() and not focus_lost and not main._app_interrupted,"Strict native focus for every readback")
		var image: Image=root.get_texture().get_image()
		check(image.get_size()==Vector2i(960,540),"Actual original960x540")
		var path: String=output_root+"/%03d_%s_%s.png"%[png_count,str(state.case),stage]
		check(image.save_png(path)==OK,"Save real-controller original")
		row.png=path;row.png_sha256=FileAccess.get_sha256(path)
		var screen: Vector2=driver.world_to_screen(main.hero)
		row.hero_screen=[screen.x,screen.y];row.actor_and_net_crop=[floori(screen.x)-48,floori(screen.y)-70,160,128];png_count+=1
	rows.append(row)

func _guard_energy_capacity() -> void:
	var start: int=failures.size()
	var state: Dictionary=await _arena("mouth_center",60,"guard_low_start")
	if state.is_empty():return
	game.energy=2;state.energy_before=2.0
	var old_profile: Dictionary=main.net_opening_profile.duplicate(true)
	var old_context: Dictionary=main.net_opening_context.duplicate(true)
	await driver.tap_key(KEY_SPACE)
	check(main.net_opening_profile==old_profile and main.net_opening_context==old_context,"Failed native begin preserves previous committed context")
	check(main.net_timer==0 and not main.net_pending and main.attack_timer==0 and not main.net_review_snapshot().enabled,"Precheck3 rejects without gesture/fee")
	_balances(state)
	for kind: String in ["low_contact","capacity","removed_before_contact"]:
		state=await _arena("mouth_center",60,"guard_"+kind)
		if state.is_empty():return
		if kind=="capacity":
			var species: Dictionary=_species(main.world.bugs[0],480)
			game.inventory[species.category]=game.MAX_COUNT;state.inventory_before=game.inventory.duplicate(true)
		await _begin(state)
		for tick: int in range(3):await _step(state)
		state.expected_hit_class=false
		if kind=="low_contact":game.energy=2;state.energy_before=2.0
		elif kind=="removed_before_contact":main.world.bugs.clear();state.fixture_bugs=[]
		state.perturbation=kind+" explicit controlled mutation before160; no normal logic override"
		await _complete(state)
		check(not state.expected_capture,"Rejected contact cannot grant/remove/charge")
	guards.append({"guard":"precheck_contact_energy_inventory_capacity_target_absence","passed":failures.size()==start})

func _guard_capture_input() -> void:
	var start: int=failures.size()
	var state: Dictionary=await _arena("mouth_center",60,"guard_capture_input")
	if state.is_empty():return
	state.skip_idle_steps=true
	await _begin(state)
	var committed_context: Dictionary=main.net_opening_context.duplicate(true)
	var committed_profile: Dictionary=main.net_opening_profile.duplicate(true)
	await driver.tap_key(KEY_SPACE)
	check(main.net_timer==.32 and main.attack_timer==.36 and game.energy==100 and main.net_opening_context==committed_context and main.net_opening_profile==committed_profile and main.net_opening_sequence==committed_context.sequence,"Repeated start press cannot restart/debit/replace profile")
	driver.steer(Vector2.UP);await _step(state);driver.release_all()
	check(main.hero==state.origin,"Actual movement input is locked during active320ms")
	await driver.tap_key(KEY_1);await driver.mouse_click_world(main.hero-Vector2(60,0));game.equipment=3
	state.perturbation="Actual slot1/opposite mouse plus unearned current tier3 stress; captured tier0 remains original"
	check(main.tool==0 and main.facing.x<0 and main.net_facing==Vector2.DOWN and main.action_equipment_tier==0,"Competing idle inputs/tier actually change, active values do not")
	await _complete(state)
	check(main.attack_timer>0,"Movement320 endpoint still retains input recovery until360")
	var released_from: Vector2=main.hero
	check(main.world.walkable(released_from+Vector2.UP*112.0*driver.dt),"Declared post-lock UP endpoint is free")
	driver.steer(Vector2.UP);driver.step();driver.release_all()
	check(main.hero.y<released_from.y and main.attack_timer>0,"Real movement resumes before360 input recovery finishes")
	await driver.tap_key(KEY_7);await driver.tap_key(KEY_SPACE)
	check(main.net_timer==0,"320..360 recovery still refuses a second gesture")
	for tick: int in range(8):driver.step()
	check(main.attack_timer==0,"Native input recovery eventually releases")
	driver.steer(Vector2.DOWN);driver.step();driver.release_all()
	await driver.tap_key(KEY_SPACE)
	check(main.net_pending and main.action_equipment_tier==3 and main.net_opening_profile.is_empty() and not main.net_review_snapshot().enabled,"Next tier3 gesture explicitly outside source pilot; no fake starter override")
	main.set_region("forest",main.hero,false)
	# A new starter empty sweep over an already removed genuine ID proves no duplicate.
	state=await _arena("mouth_center",60,"guard_dedup")
	if state.is_empty():return
	await _begin(state);await _complete(state)
	for tick: int in range(8):driver.step()
	var balance: Dictionary={"energy":game.energy,"items":game.inventory.duplicate(true),"collection":game.collection.duplicate(true),"skills":game.skills.duplicate(true),"removed":game.removed.duplicate(true)}
	await driver.tap_key(KEY_SPACE)
	check(main.net_pending,"Native reuse begins a genuinely new sweep")
	for tick: int in range(22):
		if main.net_timer<=0:break
		driver.step()
	check(game.energy==balance.energy and game.inventory==balance.items and game.collection==balance.collection and game.skills==balance.skills and game.removed==balance.removed,"Removed ledger prevents duplicate capture/reward/fee on later action")
	guards.append({"guard":"captured_slot_facing_tier_repeat_recovery_removed_idempotence","passed":failures.size()==start})

func _guard_pause() -> void:
	var start: int=failures.size()
	var state: Dictionary=await _arena("mouth_center",60,"guard_pause")
	if state.is_empty():return
	await _begin(state)
	for tick: int in range(3):await _step(state)
	await driver.tap_key(KEY_ESCAPE)
	var timer: float=main.net_timer
	var elapsed: float=main.elapsed
	var frame: int=main.net_review_snapshot().frame
	for tick: int in range(30):driver.step()
	check(main.ui.modal and main.net_pending and main.net_timer==timer and main.elapsed==elapsed and main.net_review_snapshot().frame==frame,"Pause freezes active clock/bug orbit/body, no hidden capture")
	_balances(state)
	await driver.tap_key(KEY_ESCAPE);await _complete(state)
	guards.append({"guard":"pause_resume_preserves_pending_current_bug_clock","passed":failures.size()==start})

func _guard_map() -> void:
	var start: int=failures.size()
	for after_contact: bool in [false,true]:
		var state: Dictionary=await _arena("mouth_center",60,"guard_map_"+str(after_contact))
		if state.is_empty():return
		await _begin(state)
		for tick: int in range(11 if after_contact else 3):await _step(state)
		game.flags.visited_town=true
		await driver.tap_key(KEY_M)
		if not check(await driver.activate_button("Lunavale"),"Actual map UI destination available: "+str(_buttons())):return
		check(main.world.region=="town" and main.net_timer==0 and not main.net_pending and not main.net_review_snapshot().enabled,"Map transition cancels native timer and source scope")
		for tick: int in range(12):driver.step()
		_balances(state)
	guards.append({"guard":"real_map_cancel_before_and_after_capture","passed":failures.size()==start})

func _guard_nearest_ties() -> void:
	var start: int=failures.size()
	for mode: String in ["nearer","tie","rank","swap"]:
		var state: Dictionary=await _arena("mouth_center",60,"guard_mouth_order_"+mode)
		if state.is_empty():return
		var center: Vector2=_mouth_center()
		var t: float=_contact_elapsed(60)
		var first_offset:=Vector2(10,0)
		var second_offset:=Vector2(1,0)
		if mode=="tie":first_offset=Vector2(-3,0);second_offset=Vector2(3,0)
		elif mode=="rank":first_offset=Vector2(0,-6);second_offset=Vector2(0,-1)
		elif mode=="swap":first_offset=Vector2(3,0);second_offset=Vector2(2,0)
		var first: Dictionary=_place_contact(state.generated[0],center+first_offset,60,-t*.8)
		var second: Dictionary=_place_contact(state.generated[1],center+second_offset,60,PI-t*.8 if mode=="swap" else -t*.8)
		if mode=="rank":check(_position(first,t).distance_to(main.hero)<_position(second,t).distance_to(main.hero),"Declared rank inversion has first bug nearer feet, second nearer mouth")
		if mode=="swap":check(main.bug_position(first).distance_to(center)<main.bug_position(second).distance_to(center),"Native-orbit rank swap starts with first bug nearer mouth")
		main.world.bugs.assign([first,second])
		state.perturbation="Two genuine generated IDs, each assigned one declared initial base/phase. New nearest-to-mouth/tie/rank/current-orbit contract; no fitting during gesture."
		state.order_fixture={"mode":mode,"mouth":[center.x,center.y],"initial_rows":[first.duplicate(true),second.duplicate(true)],"planned_contact_rows":[_position(first,t),_position(second,t)]}
		await _begin(state);await _complete(state)
		check(state.captured_id==str(first.id if mode=="tie" else second.id),"Eligible nearest mouth wins; exact tie retains current world order")
		check(game.removed.size()==int(state.removed_before.size())+1,"Only one current live bug per pending contact")
	guards.append({"guard":"nearest_mouth_exact_tie_rank_inversion_live_orbit_swap","passed":failures.size()==start})

func _guard_current_species() -> void:
	var start: int=failures.size()
	var state: Dictionary=await _arena("mouth_center",60,"guard_species_boundary","lake")
	if state.is_empty():return
	var chosen: Dictionary={}
	for bug: Dictionary in state.generated:
		if _species(bug,1079.9).id!=_species(bug,1080.2).id:chosen=bug;break
	if not check(not chosen.is_empty(),"A genuine generated ID differentiates day/night current-species pool"):return
	main.world.bugs.assign([_place_contact(chosen,_mouth_center(),60)]);game.minutes=1079.9
	var previous_species: String=str(_species(chosen,1079.9).id)
	state.perturbation="Initial time1079.9 crosses native night1080 via Game.tick before contact; no species or oscillator override"
	await _begin(state);await _complete(state)
	check(state.expected_capture and state.contact_species.id!=previous_species and game.minutes>1080,"Current contact species, never prospective begin species frozen into award")
	guards.append({"guard":"Game_tick_before_contact_current_species","passed":failures.size()==start})

func _guard_save_tint() -> void:
	var start: int=failures.size()
	var state: Dictionary=await _arena("mouth_center",60,"guard_Save5_tint")
	if state.is_empty():return
	await _begin(state)
	main.damage_flash_timer=.3 # Presentation-only fixture, no enemy damage claim.
	for tick: int in range(3):await _step(state)
	await _record(state,"tint")
	if capture:
		var expected_tint: Color=Color(1,.65,.6) if main.damage_flash_timer>0 and int(main.elapsed*15)%2==0 else Color.WHITE
		check(main.net_review_last_tint==expected_tint,"Exact native blink tint reaches authored S body and net")
	var timer: float=main.net_timer
	var pending: bool=main.net_pending
	var saved: bool=game.save_game()
	var data: Variant=JSON.parse_string(FileAccess.get_file_as_string(str(game.save_override))) if saved else null
	check(saved and data is Dictionary and int(data.get("version",-1))==5 and main.net_timer==timer and main.net_pending==pending,"Real private Save5 while active leaves runtime contact/clock untouched")
	await _complete(state)
	check(game.save_game(),"Native Save5 after capture")
	data=JSON.parse_string(FileAccess.get_file_as_string(str(game.save_override)))
	check(data is Dictionary and data.removed.has(state.captured_id) and not data.has("net_timer") and not data.has("net_pending"),"Save5 stores actual removed ledger, no deferred action/session")
	guards.append({"guard":"private_Save5_write_and_normal_hurt_tint","passed":failures.size()==start,"load_roundtrip_claimed":false})

func _guard_title() -> void:
	var start: int=failures.size()
	var state: Dictionary=await _arena("mouth_center",60,"guard_title")
	if state.is_empty():return
	await _begin(state)
	for tick: int in range(3):await _step(state)
	await driver.tap_key(KEY_ESCAPE)
	if not check(await driver.activate_button("Menu principal"),"Real pause/title UI available: "+str(_buttons())):return
	check(not main.started and main.net_timer==0 and not main.net_pending and not main.net_review_snapshot().enabled,"Actual title cancels source/net runtime")
	for tick: int in range(30):driver.step()
	_balances(state)
	var had_save: bool=game.has_save()
	if not check(await driver.activate_button("Nova história"),"Actual new history after title"):return
	if had_save:
		if not check(await driver.activate_button("Iniciar nova jornada"),"Real confirmation only because private save exists"):return
	if not check(await driver.activate_button("Abrir a porta"),"Real new-story prologue"):return
	check(main.started and main.net_timer==0 and not main.net_pending and not main.net_review_snapshot().enabled and game.equipment==0,"No captured presentation leak into next actual story")
	guards.append({"guard":"real_title_cancel_and_new_story","passed":failures.size()==start})

func _guard_delta_cross() -> void:
	var start: int=failures.size()
	var state: Dictionary=await _arena("mouth_center",60,"guard_delta190")
	if state.is_empty():return
	await _begin(state)
	driver.dt=.19;state.perturbation="One real native190ms delta crosses160; then ordinary60Hz. No elapsed/session fitting."
	await _step(state)
	check(state.tokens==1 and state.expected_capture and not main.net_pending and main.net_timer>0,"Single large delta crosses contact exactly once at actual current position")
	driver.dt=1.0/60.0;await _complete(state)
	check(main.net_opening_records.size()==1,"Large delta never accumulates extra diagnostic events")
	guards.append({"guard":"native_delta190_crosses160","passed":failures.size()==start})

func _guard_E_bridge() -> void:
	var start: int=failures.size()
	for hit: bool in [true,false]:
		var state: Dictionary=await _arena("mouth_center",60,"guard_E_bridge_"+str(hit))
		if state.is_empty():return
		driver.steer(Vector2.RIGHT);driver.step();driver.release_all()
		state.origin=main.hero;state.view="right";state.heading=Vector2.RIGHT;state.expected_hit_class=hit
		var wanted: Vector2=main.hero+(Vector2(58.75,-94.0/7.0) if hit else Vector2(24,0))
		var bug: Dictionary=_place_contact(state.generated[0],wanted,60)
		main.world.bugs.assign([bug]);state.initial_bug_position=main.bug_position(bug);state.declared_initial_bug=bug.duplicate(true);state.declared_contact_world=wanted
		state.perturbation="Focused E parent compatibility only: one current-mouth success or front24 miss, no repeat of accepted33-case E matrix."
		await _begin(state);await _complete(state)
		check(not main.net_south_action_selected and main.net_opening_profile.view=="right" and state.expected_capture==hit,"E profile/geometry/source delegate unchanged parent")
		check(main.net_opening_records.size()==1,"E diagnostics capped at one latest action event")
	guards.append({"guard":"E_literal_parent_hit_and_miss_bridge","cases":2,"passed":failures.size()==start})

func _finish(status: String) -> void:
	if driver!=null:
		for message: String in driver.failures:check(false,"RealInputDriver "+message)
		driver.release_all();driver.main=null;driver.tree=null;driver=null
	if is_instance_valid(main):
		check(main.net_opening_errors.is_empty(),"No selected new-contract profile/identity error")
		check(main.net_review_errors.is_empty(),"No selected source/draw error")
		if capture:check(main.net_review_draws>0 and main.net_south_draws>0 and main.net_review_legacy_suppressed>0 and not focus_lost,"Own E/S source actually drawn, legacy net suppressed and focus intact")
	if capture and focus_armed:
		check(DisplayServer.window_is_focused(),"Focused at final readback")
		_focus_event("all_readbacks_finished");focus_armed=false
	var after: Dictionary=_hashes() if not before_sources.is_empty() else {}
	if not before_sources.is_empty():check(after==before_sources,"Finite source and normal witness bytes remain stable")
	var teardown: Dictionary={"released":true,"not_instantiated":true}
	if is_instance_valid(main):teardown=await Shutdown.shutdown(self,main);main=null;check(teardown.released,"Scene/audio release")
	var pack_restored:=false
	if owns_progress:
		pack_restored=game.unpack(old_pack);check(pack_restored,"Restore in-memory pre-test pack")
		game.save_override=old_override
		for name: String in DirAccess.get_files_at(private_dir):check(DirAccess.remove_absolute(private_dir+"/"+name)==OK,"Remove own private progress file")
		check(DirAccess.remove_absolute(private_dir)==OK,"Remove own private namespace")
	var report: Dictionary={"schema":"lv_net_ES_starter_opening_Main01","scope":"Private S12conditions at30/60/144 or12GPU60 plus10focused groups including E compatibility2cases. Own S polygon and unchanged E parent/disk. Real generated IDs and current orbit/transaction. Controlled arena, not natural S usability. Continuous S mouth-center includes every60Hz sample and tail240/280/310 before source fluency gate.","status":status,"passed":failures.is_empty() and status=="completed","checks":checks,"failures":failures,"capture":capture,"cases":cases,"guards":guards,"rows":rows,"PNGs":png_count,"focus_lost":focus_lost,"focus_ledger":focus_ledger,"sources_before":before_sources,"sources_after":after,"teardown":teardown,"personal_save_accessed":false,"autoload_pack_restored":pack_restored,"private_override_restored":not owns_progress or game.save_override==old_override,"Save5_load_roundtrip_claimed":false,"visual_contact_accepted":false,"contract_change":"Adds own flattened S polygon/insect3 at authored near20.98px center; E disk remains literal. S/E reach difference retained for future eight-view usability review; no inflated equalization.","normal_publication":false,"E1_complete":false}
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file!=null:file.store_string(JSON.stringify(_json(report),"\t",true,true));file.close()
	print(JSON.stringify({"checks":checks,"failed":failures.size(),"cases":cases.size(),"guards":guards.size(),"PNGs":png_count,"report":output_root+"/report01.json"}))
	quit(0 if report.passed else 1)


func _json(value: Variant) -> Variant:
	if value is Vector2:return [value.x,value.y] if value.is_finite() else null
	if value is Color:return [value.r,value.g,value.b,value.a]
	if value is Dictionary:
		var result: Dictionary={}
		for key: Variant in value:result[str(key)]=_json(value[key])
		return result
	if value is Array:
		var result: Array=[]
		for item: Variant in value:result.append(_json(item))
		return result
	return value
