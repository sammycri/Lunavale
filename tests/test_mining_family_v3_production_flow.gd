extends "res://tests/test_mining_family_v3_flow.gd"
## Post-publication successor: actual Main scene and normal pointer only.
## No configure_mining_family_review, no review Main adapter, no profile injection.
## Parent case/frame oracles and natural input approach remain literal.
func _hashes() -> Dictionary:
	var result: Dictionary=super._hashes()
	for source: String in ["res://tests/test_mining_family_v3_production_flow.gd","res://scenes/main.tscn"]:result[source]=FileAccess.get_sha256(source)
	return result

func _run() -> void:
	conditions=["empty","ore"];rates=[60]
	var options: Dictionary={}
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture" and not capture:capture=true;continue
		var key:=arg.get_slice("=",0)
		if not "=" in arg or key not in ["--family-profile","--family-profile-sha","--evidence-root","--directions","--tiers","--rates","--conditions","--mineral-kind","--tile-resource-profile"] or options.has(key):push_error("Unknown/duplicate v3 flow option.");quit(2);return
		options[key]=arg.substr(key.length()+1)
	if not options.has_all(["--family-profile","--family-profile-sha","--evidence-root"]) or (options.has("--mineral-kind") and options.has("--tile-resource-profile")):push_error("Pinned family, fresh output and one mineral selector required.");quit(2);return
	profile_path=options["--family-profile"];profile_digest=options["--family-profile-sha"];output_root=options["--evidence-root"]
	if not profile_path.begins_with("res://") or ".." in profile_path or "\\" in profile_path or FileAccess.get_sha256(profile_path)!=profile_digest or not output_root.begins_with("res://test-results/") or output_root.length()<=19 or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):push_error("Changed profile or unsafe/existing evidence output.");quit(2);return
	if options.has("--directions"):directions=Array(str(options["--directions"]).split(",",false))
	if options.has("--tiers"):tiers=Array(str(options["--tiers"]).split(",",false))
	if options.has("--conditions"):conditions=Array(str(options["--conditions"]).split(",",false))
	if options.has("--rates"):
		rates=[]
		for value: String in str(options["--rates"]).split(",",false):rates.append(int(value) if value.is_valid_int() else -1)
	if not _valid_subset() or (capture and DisplayServer.get_name()=="headless"):push_error("Valid matrix subset/graphical capture required.");quit(2);return
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(profile_path))
	if not raw is Dictionary or raw.get("complete_four_tiers")!=true:push_error("Actual32pair profile required.");quit(2);return
	profile=raw
	if options.has("--tile-resource-profile"):
		tile_resource_profile_path=options["--tile-resource-profile"]
		var definition: Variant=JSON.parse_string(FileAccess.get_file_as_string(tile_resource_profile_path))
		if not definition is Dictionary or definition.get("kind") not in Catalog.MINERAL_IDS or not _one_cell(definition.get("tile_size")) or (capture and definition.get("fixture",true)!=false):push_error("Actual registered1x1 mineral required.");quit(2);return
		tile_resource_definition=definition;mineral_kind=definition.kind
		mineral_selection={"mode":"registered_review","kind":mineral_kind,"profile_path":tile_resource_profile_path,"profile_sha256":FileAccess.get_sha256(tile_resource_profile_path),"variant_id":definition.get("variant_id",""),"source":definition.path,"source_sha256":definition.source_sha256}
	else:
		mineral_kind_explicit=options.has("--mineral-kind");mineral_kind=str(options.get("--mineral-kind","stone"))
		if mineral_kind not in Catalog.MINERAL_IDS or not _normal_catalog_selection():quit(2);return
	game=root.get_node("Game");original_save_override=str(game.save_override)
	if not original_save_override.is_empty():push_error("Another session owns progress override.");quit(2);return
	var before:=_hashes();DirAccess.make_dir_recursive_absolute(output_root)
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	directory="user://mining_v3_production_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if DirAccess.dir_exists_absolute(directory) or DirAccess.make_dir_recursive_absolute(directory)!=OK:push_error("Fresh progress directory required.");quit(2);return
	game.save_override=directory+"/state.json"
	var production_scene: PackedScene=load("res://scenes/main.tscn")
	main=production_scene.instantiate();root.add_child(main);main.set_process(false)
	driver=Driver.new(main)
	_check(await driver.activate_button("Nova história"),"V3 isolated real title input")
	_check(await driver.activate_button("Abrir a porta"),"V3 prologue keyboard input")
	main.music.set_volume(0)
	var configured: Dictionary=main.mining_family_production_snapshot()
	_check(configured.get("valid",false) and configured.get("enabled",false) and configured.get("family_id")==profile.family_id and configured.get("profile_path")==profile_path and configured.get("profile_sha256")==profile_digest,"Normal Main consumes exact requested published family/id/path/SHA:"+str(configured.get("reason_code","")))
	_check(main._mining_family_review==null and main.mining_family_review_snapshot().is_empty() and main._mining_family_production!=null and main._mining_family_production.get_script()==V3,"Real scene uses production V3 without review adapter/injection")
	if not tile_resource_definition.is_empty():_check(main.configure_tile_resource_review([tile_resource_definition]).get("valid",false),"Actual registered mineral configures")
	if capture:
		DisplayServer.window_move_to_foreground()
		var start:=Time.get_ticks_msec()
		while not DisplayServer.window_is_focused() and Time.get_ticks_msec()-start<3000:await process_frame
		_check(DisplayServer.window_is_focused(),"Initial actual Main focus acquisition")
		focus_armed=true
		root.focus_exited.connect(func() -> void:
			if focus_armed:sticky_focus_lost=true)
	if configured.get("valid",false) and failures.is_empty():
		for direction: String in directions:
			for tier: String in tiers:
				for rate: int in rates:
					for condition: String in conditions:
						if condition in ["ore_minus4","ore_plus4","ore_plus8"] and direction not in ["right","left"]:
							not_applicable.append({"direction":direction,"tier":tier,"rate":rate,"condition":condition,"reason":"Opposite sort plane counterfactual unavailable on this fixed natural approach."});continue
						if sticky_focus_lost:continue
						await _case(direction,tier,rate,condition)
	while not png_tasks.is_empty():_finish_png()
	for message: String in driver.failures:_check(false,"Input driver:"+message)
	_check(not sticky_focus_lost,"Sticky focus never exited during GPU capture")
	_check(FileAccess.get_sha256(profile_path)==profile_digest,"Full profile remains pinned")
	var after:=_hashes();_check(before==after,"V3 matrix code/profile/material/mineral/normal pointer stable")
	var report:={"schema":"mining_v3_production_flow01","profile":profile_path,"profile_sha256":profile_digest,"authority":profile.authority,"family_gate":profile.family_gate,"normal_production_status":configured,"review_injection":false,"subset":{"directions":directions,"tiers":tiers,"rates":rates,"conditions":conditions},"capture":capture,"mineral_selection":mineral_selection,"cases":cases,"frames":frames,"contacts":contacts,"not_applicable":not_applicable,"branch_counts":branch_counts,"checks":checks,"failures":failures,"sources_before":before,"sources_after":after,"sticky_focus_exited":capture,"sticky_focus_lost":sticky_focus_lost,"publication":false,"scope":"Real scenes/main.tscn consumes already-published normal pointer; no review factory, adapter or family injection. Inherited natural input approach/two cycles/literal clock and HP/energy/partition oracles. Default64 cases at60Hz; explicit GPU subset may be chosen. Not a new artistic approval or full deployment certification."}
	driver.release_all();driver.main=null;driver.tree=null;driver=null
	var teardown: Dictionary=await Shutdown.shutdown(self,main);main=null
	_check(teardown.released,"V3 Main/audio teardown releases")
	game.save_override=original_save_override
	for filename: String in DirAccess.get_files_at(directory):DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)
	report.teardown=teardown;report.progress_override_restored=game.save_override==original_save_override;report.checks=checks
	var file:=FileAccess.open(output_root+"/timeline.json",FileAccess.WRITE);file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("V3 NORMAL PRODUCTION FLOW | checks="+str(checks)+" | cases="+str(cases.size())+" | frames="+str(frames.size())+" | failures="+str(failures.size()));quit(0 if failures.is_empty() else 1)
