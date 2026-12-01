extends "res://tests/test_mining_head_cell_se01.gd"
## Real generated 1x1. Sample its geometry before changing selection or art.
const SMALL_SHA := "08a10229373f9d9c94dd103dcbda6834c536ac7a162ffc0a7cc66f06e75f53c2"
const SMALL_SURFACE := {
	"source": SMALL_SOURCE, "source_sha256": SMALL_SHA,
	"variant_id": "copper_1x1_small02_take01", "native_canvas": Vector2(40,40),
	"shadow_policy": "authored_source_has_no_shadow_layer", "excluded_native_rects": [],
}
var small_rows: Array[Dictionary]=[]
var small_images: Array[Dictionary]=[]

func _case8(row: Dictionary) -> bool:
	if not await _create_main():return false
	if case_capture and not await _acquire_focus():return false
	if not await _start_private_story("small_"+str(current_case)):return false
	if not _check(game.select_dungeon_generation(2,CAPABILITIES,SIZES,false).get("valid",false),"Generated V2 copper footprints"):return false
	canonical=Dispatch.generate(2,"82424",1,false,CAPABILITIES,SIZES)
	main.set_region("mine",Vector2.ZERO,false,1,false)
	if not _check(_in_floor() and main.world.data==canonical.data,"Unedited native floor"):return false
	var small: Dictionary={}
	var approach: Dictionary={}
	for candidate: Dictionary in main.world.resources:
		if candidate.kind!="copper" or Grid.footprint(candidate).size!=Vector2i.ONE:
			continue
		var route: Dictionary=_pair_approach(candidate,PAIRS[8])
		if route.get("valid",false) and main.world.has_line_of_sight(Grid.center(route.outside),Grid.center(route.cell),str(candidate.id)):
			small=candidate
			approach=route
			break
	if not _check(not small.is_empty(),"First ordinal native small copper with valid SE route"):return false
	ore_id=small.id
	ore_origin=small.tile_origin
	neighbors_before=_neighbors()
	if not _check(_footprint_count(ore_id)==1 and game.get_resource_hp(ore_id,2)==2,"Original single-cell footprint and HP2"):return false
	if not _check(await _walk_pair(approach),"Native approach preserves hero and ore registration"):return false
	await driver.tap_key(KEY_4)
	if not _check(main.tool==3 and FileAccess.get_sha256(SMALL_SOURCE)==SMALL_SHA,"Exact small copper source and actual pickaxe slot"):return false
	main.diagnostic8.pins[SMALL_SOURCE]=SMALL_SHA
	var samples: Array[Dictionary]=[_probe_small(small)]
	if probe_condition!="center":
		driver.steer(Vector2(1,1).normalized())
		var still:=0
		for step: int in range(1,21):
			var before: Vector2=main.hero
			driver.step()
			var sample: Dictionary=_probe_small(small)
			samples.append(sample)
			still=still+1 if before.distance_to(main.hero)<.01 else 0
			if (probe_condition=="first_R2_eligible" and sample.selection.get("reached")==ore_origin) or still==2:
				break
		driver.release_all()
		driver.step()
	var chosen: Dictionary=_probe_small(small)
	var should_hit: bool=chosen.preview_matches
	var hp_before: int=game.get_resource_hp(ore_id,2)
	var debit:=0.0
	var consume:=0
	await driver.tap_key(KEY_SPACE)
	var initial_intent: Dictionary=main.active_work_intent.duplicate(true)
	if not _check(Intent.validate(initial_intent) and main.active_mining_family!=null,"Real key begins complete gesture with or without ore"):return false
	driver.dt=1.0/rate
	var actual_contact: Dictionary={}
	for tick: int in range(1,ceili(.475*rate)+2):
		var energy_expected: float=_expected_energy_after_tick(driver.dt)
		var pending: bool=not main.pending_tool_action.is_empty()
		driver.step()
		debit+=energy_expected-float(game.energy)
		if pending and main.pending_tool_action.is_empty():
			consume+=1
			actual_contact=_probe_small(small)
			if case_capture and not await _small_capture(row.case):return false
	if not _check(consume==1 and is_equal_approx(debit,4.0 if should_hit else 0.0) and game.get_resource_hp(ore_id,2)==hp_before-(1 if should_hit else 0),"Native selection charges and changes HP at most once"):return false
	if not _check(_footprint_count(ore_id)==1 and _neighbors()==neighbors_before and main.world.data==canonical.data,"Original tile and neighbors remain intact"):return false
	if not _check(not actual_contact.is_empty() and actual_contact.optical.get("valid",false),"Real K2 and authored small silhouette measured"):return false
	row.status="executed"
	small_rows.append({"case":row.case,"rate":rate,"condition":probe_condition,"resource":small.id,"tile":ore_origin,
		"approach":approach,"samples":samples,"chosen":chosen,"K2":actual_contact,"hits":int(should_hit),"debit":debit,
		"HP_after":game.get_resource_hp(ore_id,2),"outline":chosen.selection.requested})
	return true

func _probe_small(resource: Dictionary) -> Dictionary:
	var geometry: Dictionary=main.tile_resource_pose(resource)
	var prepared: Dictionary=main.contact_source06.pose(main.hero)
	var observer: RefCounted=main.diagnostic8.raster
	var head: Dictionary=main.contact_source06.head()
	var gear_command: Dictionary={}
	for command: Dictionary in prepared.commands:
		if command.kind=="equipment" and command.source==head.command_source:
			gear_command=command
			break
	var selection: Dictionary=main.mining_head_cell_snapshot()
	var preview: Dictionary=main.mining_preview()
	if gear_command.is_empty() or not geometry.get("valid",false):
		return {"selection":selection,"preview_matches":false,"optical":{"valid":false}}
	var metal: Image=main.diagnostic8.source_image(head.source)
	var stone: Image=main.diagnostic8.source_image(SMALL_SOURCE)
	var raster_mask: Dictionary=observer._head_mask(gear_command,head,metal)
	var stone_mask: Dictionary=observer._surface_mask(geometry.draw_rect,SMALL_SURFACE,stone)
	var optical: Dictionary=main.diagnostic8._measure(raster_mask,stone_mask,gear_command,prepared.commands,
		geometry.draw_rect,prepared.working_edge,false)
	return {"feet":main.hero,"selection":selection,"preview_matches":preview.get("resource_id")==resource.id,
		"optical":optical,"rect":geometry.draw_rect,"edge":prepared.working_edge}

func _small_capture(label: String) -> bool:
	caption.text="Cobre 1x1 | "+label+" | contato nativo"
	main.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	if not _check(DisplayServer.window_is_focused() and not sticky_focus_lost,"Focused native K2"):return false
	var path:=output_root+"/"+label+".png"
	var image: Image=root.get_texture().get_image()
	if not _check(image.get_size()==Vector2i(960,540) and image.save_png(path)==OK,"Original K2 viewport"):return false
	small_images.append({"path":path,"sha256":FileAccess.get_sha256(path),"feet_screen":driver.world_to_screen(main.hero)})
	return true

func _finish8() -> void:
	await _destroy_main()
	var restored:=false
	if owns_override:
		restored=game.unpack(old_pack)
		game.save_override=old_override
		_check(restored and str(game.save_override)==old_override,"Private game state restored")
	if not source_before.is_empty():
		_check(_hashes()==source_before,"Pinned native inputs preserved")
	var count: int=3 if only60 else 9
	_check(small_rows.size()==count and small_images.size()==(count if capture else 0) and not sticky_focus_lost,"Complete native matrix and focus")
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file==null:quit(2);return
	file.store_string(JSON.stringify({"passed":failures.is_empty(),"checks":checks,"failures":failures,
		"cases":small_rows,"images":small_images,"scope":"Actual native hit and diagnosis of source gap only. Old private impact observer remains copper2x2. No small effect or family acceptance.",
		"normal_publication":false,"restored":restored}, "	",true,true))
	file.close()
	print("SMALL HEAD CELL | checks=%d failures=%d samples=%d"%[checks,failures.size(),small_rows.size()])
	quit(0 if failures.is_empty() else 1)
