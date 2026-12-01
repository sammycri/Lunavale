extends "res://tests/probe_copper_large_approach_distance.gd"
## Native-input full authored SE starter cycle plus R2/partial World/contact FX; review only.
const SE_MAIN="res://tests/review_main_r2_se_cycle01.gd"
const ReachR2=preload("res://scripts/review/cell_reach_r2.gd")
const MAIN_SHA="5321d2abbfba1fdb11ea51ffdba8efbac57e73d258d406841d0c860f810e4ae6"
const MANIFEST="res://assets/art/action_v5/manifest.json"
const MANIFEST_SHA="a85903bbda314b23206cf7fb4e06ab010f19857d839d9c38af71a456d96b5efd"
const CENTER_FEET=Vector2(913.28515625,338.85614013671875)
const ORIGINAL_PROBE_SHA="0a419d5b3ffb4ae3d0472ee4467ae70244c6a21887bc399d492c1cee8482719b"
const SECache=preload("res://scripts/review/mining_se_cycle_source01.gd")
const NormalRender=preload("res://scripts/semantic_renderer.gd")
var rate:=60
var only60:=false
var case_capture:=false
var contexts: Array[Dictionary]=[]
var observations: Array[Dictionary]=[]
var stance_reference: Dictionary={}
var caption: Label
var hits:=0
var denials:=0
var old_pack: Dictionary={}
var guard_rows: Array[Dictionary]=[]
var setup_completed:=false
var pack_restored:=false

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture" and not capture:capture=true
		elif arg=="--only-60" and not only60:only60=true
		elif arg.begins_with("--evidence-root=") and output_root.is_empty():output_root=arg.trim_prefix("--evidence-root=")
		else:push_error("Only --capture, --only-60 and one --evidence-root");quit(2);return
	if capture and DisplayServer.get_name()=="headless":push_error("GPU required for originals");quit(2);return
	var token: String="%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if output_root.is_empty():output_root="res://test-results/R2_SE_cycle_Main_"+token
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):push_error("Fresh bounded output required");quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	game=root.get_node_or_null("Game")
	if not _check(game!=null,"Actual Game autoload exists before loading Main subclass"):await _finish_se();return
	old_override=str(game.save_override);old_pack=game.pack().duplicate(true)
	if not _check(old_override.is_empty(),"No competing progress owner"):await _finish_se();return
	owned_root="user://R2_SE_cycle_Main_"+token
	if not _check(not DirAccess.dir_exists_absolute(owned_root) and DirAccess.make_dir_recursive_absolute(owned_root)==OK,"Exclusive diagnostic progress root"):await _finish_se();return
	owns_override=true;source_before=_hashes()
	if not _check(FileAccess.get_sha256("res://scripts/main.gd")==MAIN_SHA and FileAccess.get_sha256(MANIFEST)==MANIFEST_SHA,"Root-dispatched Main and normal hoe manifest exact pins"):await _finish_se();return
	_check(FileAccess.get_sha256("res://tests/probe_copper_large_approach_distance.gd")==ORIGINAL_PROBE_SHA and FileAccess.get_sha256("res://tests/test_copper_large_visual_matrix.gd")==MATRIX_SHA and FileAccess.get_sha256("res://tests/test_copper_large_main_flow.gd")==BASE_SHA,"Exact inherited native navigation/geometry/input helpers")
	_pure_range_guards()
	if not failures.is_empty():await _finish_se();return
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	if capture:root.focus_exited.connect(_on_focus_exited)
	var rates: Array[int]=[]
	if only60:rates.append(60)
	else:rates.append(30);rates.append(60);rates.append(144)
	var stop:=false
	for next_rate: int in rates:
		rate=next_rate;case_capture=capture
		for condition: String in ["center","first_eligible","first_collision"]:
			current_case=contexts.size();probe_condition=condition;probe_pair_id="southeast_corner"
			current_pair=PAIRS[8].duplicate(true);current_pair[0]="SEcycle_%d_%s"%[rate,condition]
			var directory: String=owned_root+"/case_"+str(current_case)
			if not _check(DirAccess.make_dir_recursive_absolute(directory)==OK,"Fresh case slot"):stop=true;break
			game.save_override=directory+"/state.json"
			print("R2 SE CYCLE MAIN | "+str(current_pair[0])+" | starter0 | navigation60Hz")
			if not await _case():stop=true;break
			if rate==rates.back() and condition=="first_collision" and not await _binding_guards():stop=true;break
			await _destroy_main()
		if stop:break
	await _finish_se()

func _create_main() -> bool:
	# Main-derived Script MUST load after Game autoload registration, never const preload.
	var scene: PackedScene=load("res://scenes/main.tscn") as PackedScene
	var review: Script=load(SE_MAIN) as Script
	if not _check(scene!=null and scene.can_instantiate(),"Main scene loads and can instantiate"):return false
	if not _check(review!=null and review.can_instantiate(),"Late-loaded R2 Main script compiles and can instantiate"):return false
	main=scene.instantiate()
	if not _check(is_instance_valid(main),"Main scene instance exists before setup"):return false
	main.set_script(review)
	if not _check(main.get_script()==review and main.has_method("r2_snapshot") and main.has_method("se_cycle_snapshot"),"Review script attached with diagnostic methods"):
		main.free();main=null;return false
	root.add_child(main);main.set_process(false)
	if not _check(is_instance_valid(main.world) and is_instance_valid(main.ui) and is_instance_valid(main.camera) and main.world.get_script().resource_path=="res://scripts/review/world_partial_step01.gd","Virtual factory creates partial World before normal ready config, UI and camera"):
		return false
	driver=Driver.new(main,1.0/60.0)
	if main.music!=null:main.music.set_volume(0)
	await driver.settle()
	var publication: Dictionary=main.mining_family_production_snapshot()
	if not _check(publication.get("enabled",false) and publication.get("valid",false) and publication.get("profile_sha256","")==PUBLISHED_SHA and main.mining_family_review_snapshot().is_empty() and not main.mineral_profile_fixture,"Official mining controller/family native; presentation overlay only, no catalog installation"):return false
	var source: Dictionary=main.se_source.snapshot()
	if not _check(source.valid and source.error.is_empty() and source.loads==1 and source.cached_textures==5 and source.verified_images==5 and source.parsed_keys==5,"Accepted five-key SE source cached once per Main"):return false
	var normal: Dictionary=NormalRender.prepare(main.se_source.samples[2],main.se_source.equipment[2],Vector2(120.25,180.375),47)
	_check(not normal.get("valid",false) and normal.get("reason_code")=="noncanonical_contact","Normal renderer still rejects authored ground source honestly")
	var definitions: Array=[]
	for path: String in [SMALL_VARIANT,LARGE_VARIANT]:definitions.append(JSON.parse_string(FileAccess.get_file_as_string(path)))
	if not _check(main.configure_tile_resource_review(definitions).get("valid",false),"Original copper take02 geometry without fitting"):return false
	var layer: CanvasLayer=CanvasLayer.new();main.add_child(layer);caption=Label.new();caption.position=Vector2(14,88);caption.add_theme_color_override("font_color",Color("f3d1a0"));layer.add_child(caption)
	setup_completed=true
	return true

func _case() -> bool:
	var before: int=failures.size()
	if not await _create_main():return false
	if case_capture and not await _acquire_focus():return false
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):return false
	_check(game.equipment==0 and game.world_seed==81427 and game.day==1,"Fresh real starter0 save")
	if not _check(game.select_dungeon_generation(2,CAPABILITIES,SIZES,false).get("valid",false),"Explicit V2 before floor"):return false
	canonical=Dispatch.generate(2,"82424",1,false,CAPABILITIES,SIZES)
	main.set_region("mine",Vector2.ZERO,false,1,false)
	_check(main.world.data==canonical.data and main.enemies.size()==canonical.data.enemies.size() and main.world.resources.size()==canonical.data.ores.size()+canonical.data.chests.size(),"Canonical floor, every actor and resource retained")
	var chosen: Dictionary=_matrix_anchor()
	if not _check(not chosen.is_empty(),"Original generated copper selected"):return false
	ore_id=str(chosen.id);ore_origin=chosen.tile_origin;target_template=chosen.duplicate(true);neighbors_before=_neighbors()
	_check(ore_id=="ore:1:1:false:1" and int(chosen.hp)==2 and game.get_resource_hp(ore_id,2)==2 and _footprint_count(ore_id)==4,"Original HP2 target and four-cell reservation")
	var approach: Dictionary=_pair_approach(chosen,current_pair)
	if not _check(approach.valid,"Original SE approach reachable") or not await _walk_pair(approach):return false
	_check(main.hero.distance_to(CENTER_FEET)<.0001,"Original SE center endpoint reached through input")
	await driver.tap_key(KEY_4)
	_check(main.tool==3 and game.equipment==0,"Real key4 before Space")
	var trace: Array[Dictionary]=[]
	var eligible:=false
	if probe_condition=="first_eligible":
		_check(not bool(main.r2_snapshot().eligible),"Center starts outside R2")
		driver.steer(Vector2.ONE)
		for tick: int in range(48):
			var previous: Vector2=main.hero;driver.step();var status: Dictionary=main.r2_snapshot()
			trace.append({"tick":tick,"before":previous,"after":main.hero,"R2":status})
			# Stop at first eligibility, before reading occupant; never seek a favorable later cell.
			if bool(status.eligible) or main.hero==previous:break
		driver.release_all();driver.step()
		if not _check(not trace.is_empty() and bool(trace.back().R2.eligible),"First sampled R2 eligibility reached by held SE input"):return false
		_check(trace.size()==1 or not bool(trace[trace.size()-2].R2.eligible),"Immediately previous sampled SE step still denied")
	elif probe_condition=="first_collision":
		var collision: Dictionary=await _walk_until_first_collision(approach)
		trace.append({"first_collision":collision})
		if not bool(collision.completed):return false
	var status: Dictionary=main.r2_snapshot()
	var occupant: Dictionary=Grid.resource_at(main.world.resources,status.cell,game.removed)
	eligible=bool(status.eligible)
	if not _check(eligible==(probe_condition!="center"),"Measured R2 status classifies stance; failure retained without fitting"):return false
	if not _check(status.cell==approach.cell and occupant.get("status","")=="found" and occupant.resource.id==ore_id,"First eligibility/collision chosen native cell still owns original copper"):return false
	if stance_reference.has(probe_condition):_check(main.hero==stance_reference[probe_condition],"Same naturally reached stance across action deltas")
	else:stance_reference[probe_condition]=main.hero
	driver.dt=1.0/rate
	var row: Dictionary={"case":current_pair[0],"rate":rate,"navigation_rate":60,"condition":probe_condition,"feet":main.hero,"walk_trace":trace,"selected_occupant":occupant,"R2":main.r2_snapshot(),"approach":approach,"completed":false}
	contexts.append(row)
	if not await _gesture(eligible):return false
	if eligible:hits+=1
	else:denials+=1
	_check(_neighbors()==neighbors_before and main.world.data==canonical.data and _footprint_count(ore_id)==4,"Partial/denied event keeps all geometry/actors/neighbours intact")
	row["strike"]=strike_rows.back()
	var saved: bool=game.save_game()
	var save_data: Variant=JSON.parse_string(FileAccess.get_file_as_string(str(game.save_override))) if saved else null
	_check(saved and save_data is Dictionary and int(save_data.get("version",-1))==5,"Native private Save5 created after stance gesture")
	row["private_save"]={"path":str(game.save_override),"saved":saved,"sha256":FileAccess.get_sha256(str(game.save_override)) if saved else ""}
	row["completed"]=failures.size()==before
	return failures.size()==before

func _gesture(eligible: bool) -> bool:
	var before: int=failures.size();var feet: Vector2=main.hero;var direction: Vector2=main.facing
	var hp: int=game.get_resource_hp(ore_id,2);var copper: int=game.count("copper");var xp: int=int(game.skills.mining)
	if not await _frame("idle_before",0):return false
	var idle_before: Dictionary=observations.back()
	await driver.tap_key(KEY_SPACE)
	var native: Dictionary=main.active_work_intent.duplicate(true);var pending: Dictionary=main.pending_tool_action.duplicate(true)
	if not _check(main.active_mining_family!=null and Intent.validate(native) and native.tier==0 and int(pending.get("strength",-1))==1,"Actual starter family/intent/strength captured independently of optical witness"):return false
	_check(native.cell==ore_origin+Vector2i(current_pair[2]) and ReachR2.matches(main.r2_binding_snapshot().committed,native,feet,main.world.region),"Actual captured intent retains declared cell and native R2 binding")
	var captured_binding: Dictionary=main.r2_binding_snapshot()
	_check(not bool(captured_binding.admitting) and captured_binding.admission.is_empty() and captured_binding.native_intent==native,"Synchronous admission clears; final binding uses actual committed intent")
	_check(main.active_mining_contact==main.mining_preview(native) and (not main.active_mining_contact.is_empty())==eligible,"Initial synchronous preview matches committed binding, denied context included")
	var family: Dictionary=main.active_mining_family.snapshot()
	_check(family.family_id==PUBLISHED_FAMILY and family.intent==native and absf(main.tool_timeline_duration()-.475)<.000000001 and absf(main.tool_timeline_contact()-.190)<.000000001,"Native SE475/190ms clock remains official")
	if not await _frame("K0_start",0):return false
	var keys_seen: Array[int]=[0]
	var debit_count:=0;var spent:=0.0;var hp_changes:=0;var previous_hp:=hp;var tokens:=0
	var samples: Array[Dictionary]=[observations.back()]
	for tick: int in range(1,ceili(.475*rate)+2):
		var expected_energy: float=_expected_energy_after_tick(driver.dt);var was_pending: bool=not main.pending_tool_action.is_empty()
		driver.step()
		if was_pending and main.pending_tool_action.is_empty():tokens+=1
		var debit: float=expected_energy-float(game.energy)
		if absf(debit)>.0001:debit_count+=1;spent+=debit
		var next_hp: int=game.get_resource_hp(ore_id,2)
		if next_hp!=previous_hp:hp_changes+=1
		previous_hp=next_hp
		_check(main.hero==feet and main.facing==direction and game.equipment==0,"Hero feet/direction/tier never fitted to source or mineral")
		if main.tool_action_timer>0:
			_check(main.active_work_intent==native and main.action_equipment_tier==0,"Frozen native intent and captured tier unchanged")
			if main.tool_timeline_elapsed()<.190:_check(main.pending_tool_action==pending,"Pending data unchanged before contact")
			else:_check(main.pending_tool_action.is_empty(),"Pending consumed once at native event")
			var display: Dictionary=main.se_cycle_snapshot();var key: int=int(display.actual_key)
			_check(display.enabled and display.source_key==key and key>=0 and key<=4 and display.pose.get("valid",false),"Every active native key uses corresponding authored SE pose")
			if not keys_seen.has(key):keys_seen.append(key)
			if not await _frame("K%d - tick%d"%[key,tick],tick):return false
			samples.append(observations.back())
		else:
			if not await _frame("idle_after",tick):return false
			break
	_check(keys_seen==[0,1,2,3,4],"All five authored keys visited at this fixed action delta")
	_check(main.pending_tool_action.is_empty() and main.active_work_intent.is_empty() and main.active_mining_family==null and main.tool_action_timer==0 and tokens==1,"Native gesture completes with one consumed token")
	_check(game.get_resource_hp(ore_id,2)==hp-(1 if eligible else 0) and hp_changes==(1 if eligible else 0) and debit_count==(1 if eligible else 0) and absf(spent-(4.0 if eligible else 0))<.0001,"One allowed HP2-to1/cost4; denied0/0 independent of presentation")
	_check(game.count("copper")==copper and int(game.skills.mining)==xp,"No partial-hit/denied rewards")
	var events: Array=main.contact_fx_snapshot().events
	_check(events.size()==(1 if eligible else 0),"One presentation event per allowed native hit; denied gesture has none")
	if eligible:
		var event: Dictionary=events[0];var witness: Dictionary=event.witness
		_check(event.success and event.hp_before==hp and event.hp_after==hp-1 and event.strength==1 and event.energy_cost==4.0 and absf(float(event.energy_before)-float(event.energy_after)-4.0)<.0001,"Presentation hook leaves native damage/strength/energy unchanged")
		_check(witness.get("witness",false) and witness.get("pose_freshly_prepared_at_hit",false) and witness.intent==native and witness.direction=="down_right","Eligible natural K2 has fresh own source-metal/rock witness with immutable intent")
		_check(event.replacement==witness.point and Vector2(event.replacement).is_finite() and event.marks_after==event.marks_before+1 and not event.PresentationRefused,"Native spark uses the actual closed-source contact point")
		_check(float(witness.elapsed)>=.190-.000000001 and float(witness.elapsed)<.230,"FX event occurs during authored K2, never an earlier cached frame")
	_check(main.se_last_error.is_empty() and main.se_source.snapshot().loads==1,"No authored source fallback or repeated parse")
	var idle_after: Dictionary=observations.back()
	for tick: int in range(3):driver.step()
	_check(not main.se_cycle_snapshot().enabled and main.pending_tool_action.is_empty() and main.motion_snapshot().equipment_kind.is_empty(),"Normal idle resumes without authored source residue")
	if not await _frame("idle_settled",-1):return false
	strike_rows.append({"case":current_pair[0],"rate":rate,"eligible":eligible,"feet":feet,"intent":native,"family":family,"hp_before":hp,"hp_after":game.get_resource_hp(ore_id,2),"charged":spent,"debits":debit_count,"hp_changes":hp_changes,"token_count":tokens,"keys_seen":keys_seen,"samples":samples,"idle_before":idle_before,"idle_after":idle_after,"idle_settled":observations.back(),"FX_events":events,"timing_scope":"Fixed action delta; navigation60Hz, not measured presentation FPS","full_SE_cycle_displayed":true,"other_views_or_tiers_accepted":false})
	return failures.size()==before

func _frame(stage: String,tick: int) -> bool:
	if case_capture and (sticky_focus_lost or not DisplayServer.window_is_focused()):sticky_focus_lost=true;_check(false,"Focus lost before SE full-cycle frame");return false
	caption.text="R2 SE FULL CYCLE - starter0 - "+probe_condition+"\n"+stage+" - own K0..K4 - contact FX in review"
	main._process(0);main.queue_redraw()
	if case_capture:await process_frame;await RenderingServer.frame_post_draw
	var display: Dictionary=main.se_cycle_snapshot()
	var pixel: Dictionary=main.se_cycle_pixel_observation(_resource(ore_id))
	var motion: Dictionary=main.motion_snapshot()
	var reference: Dictionary={"actually_displayed":not display.enabled,"scope":"Official mining source is reference only throughout authored SE action; native normal idle renders after completion."}
	if display.enabled:
		var normal: Dictionary=main.semantic_action_pose("hero",main.hero,Vector2(motion.vector),"pickaxe",float(motion.phase),47,0,false)
		_check(normal.get("valid",false),"Official family remains available as explicit reference, not displayed graft")
		if normal.get("valid",false):reference.merge({"valid":true,"frame":normal.sample.frame,"equipment_path":normal.equipment.path,"working_edge":normal.prepared.working_edge},true)
		_check(display.pose.get("valid",false) and display.actual_key==display.source_key,"Actual whole-frame source display uses own matching key")
	var row: Dictionary={"case":current_pair[0],"stage":stage,"rate":rate,"navigation_rate":60,"action_tick":tick,"feet":main.hero,"camera":main.camera.position,"canvas_transform":main.get_global_transform_with_canvas(),"display":display,"motion":motion,"normal_family_reference":reference,"pixel_diagnostic":pixel,"R2":main.r2_snapshot(),"indicator":main.mining_target_cell_snapshot(),"native_intent":main.active_work_intent.duplicate(true),"pending":main.pending_tool_action.duplicate(true),"native_contact":main.active_mining_contact.duplicate(true),"presentation_FX":main.contact_marks.duplicate(true),"FX_snapshot":main.contact_fx_snapshot(),"resource":_resource(ore_id).duplicate(true),"mineral_pose":main.tile_resource_pose(_resource(ore_id)),"hp":game.get_resource_hp(ore_id,2),"energy":game.energy,"capture":case_capture,"wall_tick_usec":Time.get_ticks_usec(),"scope":"Full authored SE starter source overlay; R2 admission/native damage remain separate from optical witness and FX."}
	_check(display.last_error.is_empty(),"No authored draw/partition source error")
	if display.enabled and display.actual_key==2:
		_check(pixel.get("observer_context_valid",false),"Fresh source-metal/rock observer context valid at K2")
		if probe_condition!="center":_check(pixel.closed_pixel_source_witness.get("witness",false) and float(pixel.nearest_closed_source_pixel_gap)==0.0,"Natural eligible K2 retains closed source contact with zero gap")
	if case_capture:
		_check(not sticky_focus_lost and DisplayServer.window_is_focused(),"Focused full original readback")
		var image: Image=root.get_texture().get_image();var path: String=output_root+"/cycle_%03d.png"%observations.size()
		_check(image.get_size()==Vector2i(960,540) and image.save_png(path)==OK,"Save whole unmodified960x540 cycle frame")
		var reopened:=Image.new();var okay: bool=reopened.load(path)==OK
		if okay:reopened.convert(image.get_format())
		_check(okay and reopened.get_data()==image.get_data(),"Original PNG exact pixel roundtrip")
		_check(not sticky_focus_lost and DisplayServer.window_is_focused(),"Focus remains clean after readback")
		row.merge({"path":path,"file_sha256":FileAccess.get_sha256(path),"pixel_sha256":_bytes_sha(image.get_data()),"dimensions":image.get_size(),"format":image.get_format()},true)
	observations.append(row)
	return failures.is_empty()

func _pin_graph(path: String,pins: Dictionary,seen: Dictionary) -> void:
	if seen.has(path):return
	seen[path]=true
	_check(FileAccess.file_exists(path),"Transitive source exists:"+path)
	if not FileAccess.file_exists(path):return
	pins[path]=FileAccess.get_sha256(path)
	var regex:=RegEx.new();regex.compile('res://[^"\r\n]+\\.(gd|tscn|tres)')
	for matched: RegExMatch in regex.search_all(FileAccess.get_file_as_string(path)):_pin_graph(matched.get_string(),pins,seen)

func _hashes() -> Dictionary:
	var pins: Dictionary=super._hashes();var seen: Dictionary={}
	for path: String in [SE_MAIN,"res://tests/test_r2_se_cycle_main01.gd","res://scenes/main.tscn"]:_pin_graph(path,pins,seen)
	for path: String in [MANIFEST,SECache.FIXTURE,SECache.ACCEPTANCE,"res://scripts/review/cell_reach_r8.gd","res://tests/review_main_cell_reach_r8.gd","res://tests/review_main_se02_contact_still01.gd","res://tests/test_se02_contact_main_still01.gd"]:pins[path]=FileAccess.get_sha256(path)
	var raw: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(SECache.FIXTURE))
	for group: String in ["source_authority","source_pins"]:
		for path: String in raw[group]:pins[path]=FileAccess.get_sha256(path)
	var profile: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(PUBLISHED_PROFILE))
	for path: String in profile.source_hashes:pins[path]=FileAccess.get_sha256(path)
	return pins

func _finish_se() -> void:
	await _destroy_main()
	if owns_override:
		pack_restored=game.unpack(old_pack)
		_check(pack_restored,"Restore initial autoload pack without personal file access")
		game.save_override=old_override
	var after: Dictionary=_hashes()
	if not source_before.is_empty():_check(after==source_before,"All normal/source/accepted S4/code/image bytes stable through diagnostic")
	var expected: int=3 if only60 else 9
	_check(contexts.size()==expected and hits==expected*2/3 and denials==expected/3,"All declared natural stance/rate cases complete with two allowed and one denied each")
	_check(observations.size()>expected*8,"All five authored keys and idle bookends retained for every case")
	var png_count:=0
	for row: Dictionary in observations:
		if row.has("path"):png_count+=1
	_check(png_count==(observations.size() if capture else 0),"Every declared fixed-step cycle sample has its own original PNG when capture; no real-time FPS claim")
	_check(not capture or not sticky_focus_lost,"Focused diagnostic captures")
	var report: Dictionary={"schema":"lv_R2_SE_cycle_Main_diagnostic01","publication":false,"art_accepted":false,"cycle_accepted":false,"range_accepted":false,"FX_accepted":false,"completed":failures.is_empty(),"checks":checks,"failures":failures,"only60":only60,"capture":capture,"contexts":contexts,"binding_guards":guard_rows,"setup_completed":setup_completed,"observations":observations,"strikes":strike_rows,"sources_before":source_before,"sources_after":after,"owned_progress_root":owned_root,"save_override_restored":not owns_override or str(game.save_override)==old_override,"personal_save_accessed":false,"autoload_pack_restored":not owns_override or pack_restored,"driver_sessions":driver_sessions,"teardowns":teardown_rows,"scope":"Native isolated R2 partial-step Main, starter0, canonical copperHP2 take02/all actors. All five own SE keys and normal idle bookends captured through real input; other views/tiers remain normal. Navigation60Hz, fixed gesture delta30/60/144, every active sample retained. Contact effect uses freshly prepared K2 source metal/rock witness at native event, without changing damage/cost/range. Twelve fast-dash corner cases from earlier World study remain open. No normal publication or global range/family approval; fixed steps are not measured real-time FPS."}
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file==null:push_error("Cannot write diagnostic report");quit(2);return
	file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("R2 SE CYCLE MAIN DIAGNOSTIC | cases="+str(contexts.size())+" | cyclePNGs="+str(png_count)+" | checks="+str(checks)+" | failures="+str(failures.size()))
	quit(0 if failures.is_empty() else 1)

func _pure_range_guards() -> void:
	var rows: Array[Dictionary]=[]
	for offset: float in [-0.01,0.01]:
		var origin: Vector2=Vector2(309+offset,336)
		var native: Dictionary=Intent.capture(origin,Vector2.RIGHT,"mine","pickaxe",0,1)
		var before: Dictionary=native.duplicate(true)
		var result: Dictionary=ReachR2.assess(native)
		_check(result.eligible==(offset>0) and native==before,"Pure R2 cardinal boundary±.01 without native rewrite")
		rows.append({"offset":offset,"native":native,"R2":result})
	var native: Dictionary=Intent.capture(Vector2(309,336),Vector2.RIGHT,"mine","pickaxe",0,1)
	var binding: Dictionary=ReachR2.capture(native)
	_check(ReachR2.matches(binding,native,native.origin,"mine"),"Own R2 schema validates exact closed2px bound")
	var altered: Dictionary=binding.duplicate(true);altered.schema="review_only_cell_reach_R8_binding01"
	_check(not ReachR2.matches(altered,native,native.origin,"mine"),"R8 sidecar identity cannot bind R2")
	altered=binding.duplicate(true);altered.decision.eligible=false
	_check(not ReachR2.matches(altered,native,native.origin,"mine"),"Cached range decision cannot be forged")
	for field: String in ["sequence","tier"]:
		var changed: Dictionary=native.duplicate(true);changed[field]=int(changed[field])+1
		_check(not ReachR2.matches(binding,changed,changed.origin,"mine"),"Changed canonical "+field+" cannot reuse old binding")
	_check(not ReachR2.matches(binding,native,native.origin,"stone"),"Map changed rejects old native binding")
	guard_rows.append({"case":"pure_R2_binding_boundaries","rows":rows,"native_world_claim":false})

func _pointer_motion(point: Vector2) -> void:
	var event: InputEventMouseMotion=InputEventMouseMotion.new();event.position=driver.world_to_screen(point)
	Input.parse_input_event(event);Input.flush_buffered_events()
	await driver.settle(2)

func _binding_guards() -> bool:
	# Separate bounded lifecycle checks after the nine/three fresh HP2 cases.
	var before: int=failures.size();var feet: Vector2=main.hero
	var hp: int=game.get_resource_hp(ore_id,2);var copper: int=game.count("copper")
	var cell: Vector2i=main.work_intent("pickaxe").cell
	await _pointer_motion(Grid.center(cell))
	await driver.tap_key(KEY_SPACE)
	var native: Dictionary=main.active_work_intent.duplicate(true)
	var binding: Dictionary=main.r2_binding_snapshot().committed.duplicate(true)
	if not _check(Intent.validate(native) and bool(main.r2_snapshot().eligible) and ReachR2.matches(binding,native,feet,main.world.region),"Guard starts one actual eligible frozen gesture"):return false
	var pending: Dictionary=main.pending_tool_action.duplicate(true)
	var rejected: bool=main.begin_tool_action("hero_pickaxe",pending)
	_check(not rejected and main.active_work_intent==native and main.pending_tool_action==pending and main.r2_binding_snapshot().committed==binding and not bool(main.r2_binding_snapshot().admitting),"False begin during active action preserves committed intent/binding/pending and clears admission")
	# Actual input changes hover, selected tool and requested facing. No actor/tier assignment.
	var far: Vector2=Grid.center(Grid.cell_at(feet)+Vector2i(4,4))
	await _pointer_motion(far);await driver.tap_key(KEY_1)
	driver.steer(Vector2.UP);driver.step();driver.release_all()
	_check(main.hero==feet and main.active_work_intent==native and main.action_equipment_tier==0 and main.tool==0 and main.r2_binding_snapshot().committed==binding and bool(main.r2_snapshot().eligible),"Changed pointer/slot/direction input cannot rewrite captured feet, heading, tier or R2 binding")
	await driver.tap_key(KEY_ESCAPE)
	var paused_timer: float=main.tool_action_timer
	var paused_pending: Dictionary=main.pending_tool_action.duplicate(true)
	var paused_binding: Dictionary=main.r2_binding_snapshot().committed.duplicate(true)
	for tick: int in range(4):driver.step()
	_check(main.ui.modal and main.tool_action_timer==paused_timer and main.pending_tool_action==paused_pending and main.r2_binding_snapshot().committed==paused_binding and main.active_work_intent==native,"Actual pause retains frozen timeline/context without contact")
	await driver.tap_key(KEY_ESCAPE)
	_check(not main.ui.modal and main.tool_action_timer==paused_timer,"Actual resume keeps paused action time")
	main.cancel_tool_action()
	_check(main.active_work_intent.is_empty() and main.pending_tool_action.is_empty() and not bool(main.r2_snapshot().binding_active),"Public cancel deactivates binding and pending contact")
	var invalid: Dictionary=pending.duplicate(true);invalid.intent=invalid.intent.duplicate(true);invalid.intent.sequence=int(invalid.intent.sequence)+3
	var cancelled_binding: Dictionary=main.r2_binding_snapshot().committed.duplicate(true)
	var invalid_begin: bool=main.begin_tool_action("hero_pickaxe",invalid)
	_check(not invalid_begin and main.active_work_intent.is_empty() and main.pending_tool_action.is_empty() and main.r2_binding_snapshot().committed==cancelled_binding and not bool(main.r2_binding_snapshot().admitting),"False begin with invalid next sequence leaves no active action and preserves prior binding")
	var returned: Dictionary=main.r2_binding_snapshot();returned.committed.clear()
	_check(main.r2_binding_snapshot().committed==cancelled_binding,"Diagnostic binding accessor returns independent deep copy")
	for tick: int in range(ceili(.55/driver.dt)):driver.step()
	_check(game.get_resource_hp(ore_id,2)==hp,"Cancelled gesture has no delayed damage")
	await driver.tap_key(KEY_4);await _pointer_motion(far)
	var preview: Dictionary=main.work_intent("pickaxe")
	await driver.mouse_click_world(far)
	var far_native: Dictionary=main.active_work_intent.duplicate(true)
	var far_range: Dictionary=main.r2_snapshot()
	_check(Intent.validate(far_native) and not far_native.has("pointer_point") and far_native.cell==preview.cell and far_range.cell==Grid.cell_at(far) and not bool(far_range.eligible) and far_range.reason_code=="pointer_fallback_blocked","Far real click keeps rejected pointer metadata in own binding while canonical fallback has none")
	_check(main.active_mining_contact.is_empty() and main.mining_target_cell_snapshot().cell==Grid.cell_at(far) and not bool(main.mining_target_cell_snapshot().eligible),"Far request has no initial fallback geometry or false eligible indicator")
	var debit_count:=0;var spent:=0.0
	for tick: int in range(ceili(.6/driver.dt)):
		var expected_energy: float=_expected_energy_after_tick(driver.dt);driver.step()
		var cost: float=expected_energy-float(game.energy)
		if absf(cost)>.0001:debit_count+=1;spent+=cost
	_check(main.active_work_intent.is_empty() and game.get_resource_hp(ore_id,2)==hp and debit_count==0 and absf(spent)<.0001 and main.contact_marks.is_empty(),"Far fallback gesture completes with no HP/energy/FX effects")
	await _pointer_motion(Grid.center(cell));await driver.tap_key(KEY_SPACE)
	var fresh: Dictionary=main.active_work_intent.duplicate(true)
	_check(Intent.validate(fresh) and fresh.sequence>native.sequence and not ReachR2.matches(binding,fresh,feet,main.world.region),"New actual sequence never reuses old R2 binding")
	var floor_state: Dictionary=game.dungeon_state.duplicate(true)
	main.set_region("stone",Vector2(1184,312),false)
	_check(main.active_work_intent.is_empty() and main.pending_tool_action.is_empty() and not bool(main.r2_snapshot().binding_active) and not ReachR2.matches(binding,native,main.hero,main.world.region),"Public map transition cancels and invalidates old context")
	for tick: int in range(ceili(.55/driver.dt)):driver.step()
	_check(game.dungeon_state==floor_state and game.count("copper")==copper,"Map-cancelled action never affects old floor/rewards")
	# Title/new-game lifecycle without copying _ready or swapping configured World.
	main.show_title()
	_check(main.active_work_intent.is_empty() and main.pending_tool_action.is_empty() and not bool(main.r2_snapshot().binding_active),"Public title clears action context")
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Iniciar nova jornada") or not await driver.activate_button("Abrir a porta"):return false
	await driver.tap_key(KEY_4);await driver.tap_key(KEY_SPACE)
	var new_game_native: Dictionary=main.active_work_intent.duplicate(true)
	var new_game_binding: Dictionary=main.r2_binding_snapshot()
	_check(Intent.validate(new_game_native) and not bool(new_game_binding.admitting) and new_game_binding.admission.is_empty() and ReachR2.matches(new_game_binding.committed,new_game_native,main.hero,main.world.region) and not ReachR2.matches(binding,new_game_native,main.hero,main.world.region),"Actual new game begins fresh binding without reviving old region/native context")
	main.cancel_tool_action()
	guard_rows.append({"case":"actual_binding_lifecycle","native":native,"binding":binding,"far_native":far_native,"far_range":far_range,"fresh_native":fresh,"new_game_native":new_game_native,"false_begin_return":rejected,"tier_mutation_scope":"No equipment progression mutation. Native tier0 frozen under input; altered-tier binding refusal is pure separate control.","pending_floor_unchanged_before_new_game":true})
	return failures.size()==before
