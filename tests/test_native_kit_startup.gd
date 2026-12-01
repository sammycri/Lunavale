extends SceneTree
## Normal Main startup must publish its reviewed mineral set without the test
## installing metadata. Uses only an isolated slot and actual title/prologue UI.
const Geometry=preload("res://scripts/resource_geometry.gd")
const Catalog=preload("res://scripts/production_kit_catalog.gd")
const Driver=preload("res://tests/real_input_driver.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
var checks:=0
var failures: Array[String]=[]
var observations: Array[Dictionary]=[]

func _initialize() -> void: _run.call_deferred()
func _check(value: bool, message: String) -> void:
	checks+=1
	if not value: failures.append(message); push_error(message)

func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in ["res://scripts/main.gd","res://scripts/art_library.gd","res://scripts/resource_geometry.gd","res://scripts/production_kit_catalog.gd",Catalog.PATH,"res://tests/test_native_kit_startup.gd"]: result[path]=FileAccess.get_sha256(path)
	for kind: String in Catalog.MINERAL_IDS:
		var entry:=Catalog.mineral_result(kind)
		if entry.success:
			result[str(entry.path)]=FileAccess.get_sha256(str(entry.path))
			result[str(entry.definition.path)]=FileAccess.get_sha256(str(entry.definition.path))
	return result

func _run() -> void:
	Geometry.use_legacy_fixture()
	Catalog.reload()
	_check(Geometry.revision("stone")==Geometry.REVISION,"Process starts with legacy profile, proving startup performs publication")
	var before:=_hashes()
	var game:=root.get_node("Game")
	var directory: String="user://native_kit_startup_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory)
	game.save_override=directory+"/state.json"
	var main: Node=load("res://scenes/main.tscn").instantiate()
	_check(not main.mineral_profile_fixture,"Normal startup leaves authoring fixture override disabled")
	root.add_child(main)
	main.set_process(false)
	var driver:=Driver.new(main)
	await driver.settle()
	for kind: String in Catalog.MINERAL_IDS:
		var entry:=Catalog.mineral_result(kind)
		var active:=Geometry.profile(kind)
		_check(entry.success,"Startup has a real catalog material: "+kind)
		if not entry.success: continue
		_check(active.get("revision","")==entry.definition.geometry_revision,"Normal Main installed the real revision without test injection: "+kind)
		_check(active.get("source","")==entry.definition.path,"Normal Main uses the exact reviewed PNG: "+kind)
		_check(bool(active.get("art_approved",false)) and not bool(active.get("provisional",true)),"Normal Main publishes only approved material: "+kind)
		observations.append({"id":kind,"source":active.get("source",""),"revision":active.get("revision",""),"approved":active.get("art_approved",false)})
	_check(await driver.activate_button("Nova história"),"New story opens through normal title input")
	_check(await driver.activate_button("Abrir a porta"),"Prologue closes through normal input")
	_check(main.started and not main.ui.modal,"Normal startup reaches farm gameplay")
	_check(main.world.walkable(main.hero),"Native mineral publication preserves initial farm arrival")
	for kind: String in Catalog.MINERAL_IDS:
		var active:=Geometry.profile(kind)
		_check(main.art.textures.has(str(active.source)),"Normal region setup preloads the actual material texture: "+kind)
	var after:=_hashes()
	_check(before==after,"Startup sources remain stable")
	for failure: String in driver.failures: _check(false,"Input driver: "+failure)
	var events:=driver.event_count
	driver.release_all()
	driver.main=null
	driver.tree=null
	driver=null
	var teardown: Dictionary=await Shutdown.shutdown(self,main)
	main=null
	_check(teardown.released,"Startup scene/audio releases")
	var report: Dictionary={"scope":"Real Main initialization, no configure_profiles in this test; legacy fixture reset BEFORE Main instantiation and normal title/prologue keyboard input; isolated slot, no personal save, no dungeon human-discovery or artistic approval claim","checks":checks,"failures":failures,"events":events,"materials":observations,"sources_before":before,"sources_after":after,"hashes_stable":before==after,"teardown":teardown}
	DirAccess.make_dir_recursive_absolute("res://test-results")
	var output:=FileAccess.open("res://test-results/native_kit_startup.json",FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t"))
	output.close()
	game.save_override=""
	for filename: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)
	print("%s: %d normal native-kit startup checks; %d events; %d failures"%["PASS" if failures.is_empty() else "FAIL",checks,events,failures.size()])
	quit(0 if failures.is_empty() else 1)
