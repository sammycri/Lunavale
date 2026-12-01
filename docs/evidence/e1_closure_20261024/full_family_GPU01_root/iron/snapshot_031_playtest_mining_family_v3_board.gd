extends "res://tests/playtest_starter_mining_family.gd"
## Full real32-pair runtime-reader presentation; one eight-view tier per run.
## No Main/progress/catalog mutation. Output remains diagnostic until reviewed.
const V3=preload("res://scripts/review/mining_family_v3.gd")
const Work=preload("res://scripts/work_intent.gd")
var textures: Dictionary={}
var tier_name:=""
var tier_index:=-1
var profile: Dictionary={}
var focus_lost:=false
var focus_armed:=false
var focus_acquisition: Dictionary={}

class RuntimeActor extends Actor:
	func _draw() -> void:
		if not board.active:
			draw_texture_rect(entry.textures[entry.idle_path],Rect2(-27,-50,54,54),false)
			return
		var token: RefCounted=entry.token
		var resolved: Dictionary=token.resolve(token.phase_for_elapsed(board.elapsed),Vector2.ZERO,47.0,entry.direction,entry.tier_index,"stone")
		if not resolved.get("valid",false) or not Renderer.draw(self,resolved.sample,resolved.equipment,Vector2.ZERO,47.0,Color.WHITE,resolve):
			push_error("Runtime family board composition refused.");get_tree().quit(1)

class RuntimeBoard extends Board:
	var tier_label:=""
	func _draw() -> void:
		super._draw()
		for i: int in range(entries.size()):
			var origin:=Vector2((i%4)*240,floori(i/4.0)*245)
			draw_rect(Rect2(origin+Vector2(5,5),Vector2(228,24)),Color("1a2d28"))
			label(NAMES[i]+" · "+tier_label,origin+Vector2(10,23),16)
		draw_rect(Rect2(0,522,960,18),Color("1a2d28"))
		label("Família8×4 · "+tier_label+" · reader real · revisão, sem publicação",Vector2(10,535),12)
	func _ready() -> void:
		texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		for i: int in range(entries.size()):
			for zoom: int in [1,2]:
				var actor:=RuntimeActor.new();actor.board=self;actor.entry=entries[i]
				actor.position=Vector2((i%4)*240+(54 if zoom==1 else 164),floori(i/4.0)*245+206)
				actor.scale=Vector2.ONE*zoom;add_child(actor);actors.append(actor)
		button("strike","Golpear Espaço",10,182,strike);button("pause","Pausar P",202,150,pause)
		button("repeat","Repetir: sim R",362,180,repeat);button("speed","Velocidade1×",552,180,speed)
		button("step","Quadro →",742,208,step.bind(1));refresh()

func texture(path: String) -> Texture2D:
	if not textures.has(path):
		var image:=Image.new()
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:return null
		textures[path]=ImageTexture.create_from_image(image)
	return textures[path]

func run() -> void:
	var options: Dictionary={};var capture:=false;var validate:=false
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture-cycle" and not capture:capture=true
		elif arg=="--validate-only" and not validate:validate=true
		elif "=" in arg:
			var key:=arg.get_slice("=",0)
			if key not in ["--family-profile","--family-profile-sha","--tier","--evidence-root"] or options.has(key):refuse("Unknown/duplicate family board option.");return
			options[key]=arg.substr(key.length()+1)
		else:refuse("Unknown family board argument.");return
	if not options.has_all(["--family-profile","--family-profile-sha","--tier"]) or capture==validate or options.has("--evidence-root")!=capture:refuse("Pinned full family, explicit tier and exclusive capture/validate mode required.");return
	manifest_path=str(options["--family-profile"]);manifest_sha=str(options["--family-profile-sha"])
	tier_name=str(options["--tier"]);tier_index=V3.TIERS.find(tier_name)
	if tier_index<0 or not pin(manifest_path,manifest_sha):refuse("Family profile/tier unavailable.");return
	profile=JSON.parse_string(FileAccess.get_file_as_string(manifest_path))
	var family:=V3.new();var checked:=family.configure_family(profile,texture)
	if not checked.get("valid",false):refuse("Full family reader refused: "+str(checked.get("reason_code","unknown")));return
	for path: String in profile.source_hashes:frozen[path]=profile.source_hashes[path]
	for binding: Dictionary in profile.starter_pins.values():
		if not pin(binding.path,binding.sha256):refuse("Starter evidence pin changed.");return
	for binding: Dictionary in [profile.authority,profile.family_gate]:
		if not pin(binding.path,binding.sha256):refuse("Family authority/gate changed.");return
	for record: Dictionary in profile.materials.values():
		for key: String in ["bytes_gate","native_contract"]:
			if not pin(record[key].path,record[key].sha256):refuse("Material evidence changed.");return
	var entries: Array[Dictionary]=[]
	for i: int in range(8):
		var binding: Dictionary=profile.fixture_refs[i]
		if not pin(binding.fixture,binding.fixture_sha256) or not pin(binding.Main_gate,binding.Main_gate_sha256):refuse("Fixture/Main evidence changed.");return
		var loaded:=Source.read(binding.fixture,binding.fixture_sha256)
		if not loaded.get("valid",false):refuse("Starter idle/body source unavailable.");return
		var captured: Dictionary=family.capture(Work.capture(Vector2.ZERO,Work.DIRECTIONS[i],"stone","pickaxe",tier_index,1))
		if not captured.get("valid",false):refuse("Real direction/tier capture refused.");return
		loaded.token=captured.capture;loaded.tier_index=tier_index
		for path: String in loaded.source_hashes:frozen[path]=loaded.source_hashes[path]
		for path: String in textures:loaded.textures[path]=textures[path]
		entries.append(loaded)
	for path: String in ["res://tests/playtest_mining_family_v3_board.gd","res://tests/playtest_starter_mining_family.gd","res://tests/mining_direction_review_source.gd","res://scripts/review/mining_family_v3.gd","res://scripts/review/mining_family_v2.gd","res://scripts/review/mining_family.gd","res://scripts/semantic_renderer.gd","res://scripts/semantic_motion.gd","res://scripts/work_intent.gd"]:frozen[path]=FileAccess.get_sha256(path)
	if validate:
		print("V3 FAMILY BOARD VALIDATE | pairs=32 | tier="+tier_name+" | views=8 | publication=false");quit();return
	if DisplayServer.get_name()=="headless" or not _fresh(str(options["--evidence-root"])):refuse("Graphical capture and fresh bounded folder required.");return
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540);root.title="Lunavale · família8×4 · "+tier_name+" · diagnóstico"
	root.focus_exited.connect(func() -> void:
		if focus_armed:focus_lost=true)
	var board:=RuntimeBoard.new();board.entries=entries;board.tier_label=tier_name;board.verify_sources=sources_unchanged
	board.set_process(false);board.set_process_input(false);board.repeating=false
	root.add_child(board);board.set_process(false);board.set_process_input(false)
	await capture_cycle(board,str(options["--evidence-root"]))

func _fresh(folder: String) -> bool:
	return folder.begins_with("res://test-results/") and folder.length()>19 and not ".." in folder and not "\\" in folder and not DirAccess.dir_exists_absolute(folder) and not FileAccess.file_exists(folder)

func capture_cycle(board: Board,folder: String) -> void:
	if not _fresh(folder) or DirAccess.make_dir_recursive_absolute(folder)!=OK:refuse("New evidence folder required.");return
	DisplayServer.window_move_to_foreground()
	var started:=Time.get_ticks_msec()
	while not DisplayServer.window_is_focused() and Time.get_ticks_msec()-started<3000:await process_frame
	focus_acquisition={"focused":DisplayServer.window_is_focused(),"wait_ms":Time.get_ticks_msec()-started}
	if not DisplayServer.window_is_focused():refuse("Initial focus unavailable.");return
	focus_armed=true
	var frames: Array[Dictionary]=[]
	if not await capture_frame(board,folder,frames,-1,-1):return
	for cycle: int in range(2):
		board.strike()
		if not await capture_frame(board,folder,frames,cycle,0):return
		for tick: int in range(1,36):
			board._process(1.0/60.0)
			if not await capture_frame(board,folder,frames,cycle,tick):return
	if not sources_unchanged():return
	var snapshots: Array[Dictionary]=[]
	for path: String in frozen:
		if not path.ends_with(".json") and not path.ends_with(".gd"):continue
		var target:=folder+"/snapshot_%03d_%s"%[snapshots.size(),path.get_file()]
		var file:=FileAccess.open(target,FileAccess.WRITE)
		if file==null:refuse("Snapshot creation failed.");return
		file.store_buffer(FileAccess.get_file_as_bytes(path));file.close()
		if FileAccess.get_sha256(target)!=frozen[path]:refuse("Snapshot mismatch.");return
		snapshots.append({"source":path,"path":target,"sha256":frozen[path]})
	var report:={"schema":"mining_full_family_tier_board03","completed":true,"profile":manifest_path,"profile_sha256":manifest_sha,"authority":profile.authority,"family_gate":profile.family_gate,"tier":tier_name,"pairs_required":32,"views":8,"frames":frames,"source_hashes_before":frozen,"source_hashes_after":frozen.duplicate(true),"snapshots":snapshots,"focus_acquisition":focus_acquisition,"sticky_focus_exited":true,"focus_lost":focus_lost,"GPU_rate":60,"runtime_reader":true,"body_height":47,"zooms":[1,2],"viewport":[960,540],"publication":false,"Main_or_progress_calls":false,"limits":"New material/rig presentation through actual runtime captures. No effect, world contact, device or final publication approval. Hidden palms/tips not optically certified."}
	var result:=FileAccess.open(folder+"/report01.json",FileAccess.WRITE);result.store_string(JSON.stringify(report,"\t",true,true)+"\n");result.close()
	print("V3 FAMILY BOARD | tier="+tier_name+" | frames="+str(frames.size())+" | publication=false");quit()

func capture_frame(board: Board,folder: String,frames: Array[Dictionary],cycle: int,tick: int) -> bool:
	if focus_lost or not DisplayServer.window_is_focused():refuse("Sticky focus lost; retain incomplete run without acceptance.");return false
	board.refresh();await process_frame;await RenderingServer.frame_post_draw
	if focus_lost or not DisplayServer.window_is_focused():refuse("Focus lost before readback.");return false
	var image:=root.get_texture().get_image()
	if image.is_empty() or image.get_size()!=Vector2i(960,540):refuse("Native viewport unavailable.");return false
	var target:=folder+"/frame_%03d.png"%frames.size()
	if FileAccess.file_exists(target) or image.save_png(target)!=OK:refuse("PNG creation failed.");return false
	var decoded:=Image.new()
	if decoded.load_png_from_buffer(FileAccess.get_file_as_bytes(target))!=OK:refuse("PNG readback failed.");return false
	decoded.convert(image.get_format())
	if decoded.get_data()!=image.get_data():refuse("PNG differs from preencoder.");return false
	var views: Array[Dictionary]=[]
	for entry: Dictionary in board.entries:
		var token: RefCounted=entry.token
		var snapshot: Dictionary=token.snapshot();var actual_ids: Array=[]
		for equipment: Dictionary in snapshot.views.values():actual_ids.append(equipment.id)
		var current: Dictionary={}
		if board.active:
			var resolved: Dictionary=token.resolve(token.phase_for_elapsed(board.elapsed),Vector2.ZERO,47.0,entry.direction,entry.tier_index,"stone")
			var rect: Rect2=resolved.equipment.rect
			current={"id":resolved.equipment.id,"path":resolved.equipment.path,"rect":[rect.position.x,rect.position.y,rect.size.x,rect.size.y]}
		views.append({"direction":entry.direction,"tier":tier_name,"key":token.key_for_elapsed(board.elapsed) if board.active else -1,"active":board.active,"contact_seconds":token.contact_seconds(),"equipment_ids":actual_ids,"current_equipment":current})
	var context:=HashingContext.new();context.start(HashingContext.HASH_SHA256);context.update(image.get_data())
	frames.append({"path":target,"sha256":FileAccess.get_sha256(target),"readback_pixel_sha256":context.finish().hex_encode(),"PNG_decoded_matches_readback":true,"cycle":cycle,"tick":tick,"elapsed":board.elapsed,"views":views,"focused":true,"sticky_focus_lost":false})
	return true
