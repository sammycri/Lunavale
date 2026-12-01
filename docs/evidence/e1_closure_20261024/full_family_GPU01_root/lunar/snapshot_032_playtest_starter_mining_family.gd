extends SceneTree
## Eight pinned starter candidates together; no Main, catalog or progress API.
const Source=preload("res://tests/mining_direction_review_source.gd")
const Renderer=preload("res://scripts/semantic_renderer.gd")
const ORDER: Array[String]=["right","down_right","down","down_left","left","up_left","up","up_right"]
const NAMES: Array[String]=["E · Leste","SE · Sudeste","S · Sul","SW · Sudoeste","W · Oeste","NW · Noroeste","N · Norte","NE · Nordeste"]
const DURATION:=0.475
var frozen: Dictionary={}
var manifest_path:=""
var manifest_sha:=""
var failure:=""

class Actor extends Node2D:
	var board: Node2D
	var entry: Dictionary
	func _draw() -> void:
		var index: int=board.key(entry)
		if index<0:draw_texture_rect(entry.textures[entry.idle_path],Rect2(-27,-50,54,54),false)
		elif not Renderer.draw(self,entry.samples[index],entry.equipment_by_key[index],Vector2.ZERO,47.0,Color.WHITE,resolve):
			push_error("Family review could not compose pinned candidate.");get_tree().quit(1)
	func resolve(path: String) -> Texture2D:return entry.textures.get(path)

class Board extends Node2D:
	var entries: Array[Dictionary]=[]
	var actors: Array[Actor]=[]
	var elapsed:=0.0
	var active:=false
	var paused:=false
	var repeating:=true
	var gap:=0.55
	var speeds: Array[float]=[1.0,0.5,0.25]
	var speed_index:=0
	var buttons: Dictionary={}
	var verify_sources: Callable
	func key(entry: Dictionary) -> int:
		if not active:return -1
		var index:=0
		for i: int in range(1,5):
			if elapsed+0.000000001>=float(entry.key_starts[i]):index=i
		return index
	func refresh() -> void:
		if not buttons.is_empty():
			buttons.pause.text="Continuar P" if paused else "Pausar P"
			buttons.repeat.text="Repetir: sim R" if repeating else "Repetir: não R"
			buttons.speed.text="Velocidade %s×"%str(speeds[speed_index])
		queue_redraw()
		for actor: Actor in actors:actor.queue_redraw()
	func strike() -> void:
		if not verify_sources.call():return
		active=true;elapsed=0.0;paused=false;refresh()
	func pause() -> void:paused=not paused;refresh()
	func repeat() -> void:repeating=not repeating;gap=0.55;refresh()
	func speed() -> void:speed_index=(speed_index+1)%speeds.size();refresh()
	func step(direction: int) -> void:
		if not verify_sources.call():return
		paused=true
		elapsed=clampf((elapsed if active else (0.0 if direction>0 else DURATION))+float(direction)/60.0,0.0,DURATION)
		active=elapsed<DURATION;refresh()
	func _process(delta: float) -> void:
		if paused:return
		var scaled:=delta*speeds[speed_index]
		if active:
			elapsed=minf(elapsed+scaled,DURATION)
			if elapsed>=DURATION:active=false;gap=0.65
		elif repeating:
			gap-=scaled
			if gap<=0:strike()
		refresh()
	func _input(event: InputEvent) -> void:
		if not event is InputEventKey or not event.pressed or event.echo:return
		match event.keycode:
			KEY_SPACE:strike()
			KEY_P:pause()
			KEY_R:repeat()
			KEY_V:speed()
			KEY_LEFT:step(-1)
			KEY_RIGHT:step(1)
			KEY_ESCAPE:get_tree().quit()
			_:return
		get_viewport().set_input_as_handled()
	func label(value: String,at: Vector2,size: int=14) -> void:
		draw_string(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("e5dfc9"))
	func _draw() -> void:
		draw_rect(Rect2(0,0,960,540),Color("1a2d28"))
		for i: int in range(entries.size()):
			var origin:=Vector2((i%4)*240,floori(i/4.0)*245)
			draw_rect(Rect2(origin+Vector2(2,2),Vector2(236,241)),Color("475a50"),false)
			label(NAMES[i]+" · inicial",origin+Vector2(10,23),16)
			var k:=key(entries[i])
			label(("K%d · %dms"%[k,roundi(elapsed*1000)]) if k>=0 else "Repouso",origin+Vector2(10,44))
			label("contato %dms"%roundi(float(entries[i].contact_seconds)*1000),origin+Vector2(10,64),12)
			label("1×",origin+Vector2(10,229));label("2×",origin+Vector2(210,229))
			for x: int in [54,164]:draw_line(origin+Vector2(x-23,206),origin+Vector2(x+23,206),Color("65796d"))
		label("← / →: 1/60s · V: velocidade · Esc: sair · Somente bancada visual, sem aceite de família",Vector2(10,534),12)
	func button(id: String,text: String,x: int,width: int,action: Callable) -> void:
		var b:=Button.new();b.text=text;b.position=Vector2(x,493);b.size=Vector2(width,28)
		b.focus_mode=Control.FOCUS_NONE;b.pressed.connect(action);add_child(b);buttons[id]=b
	func _ready() -> void:
		texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		for i: int in range(entries.size()):
			for zoom: int in [1,2]:
				var actor:=Actor.new();actor.board=self;actor.entry=entries[i]
				actor.position=Vector2((i%4)*240+(54 if zoom==1 else 164),floori(i/4.0)*245+206)
				actor.scale=Vector2.ONE*zoom;add_child(actor);actors.append(actor)
		button("strike","Golpear Espaço",10,182,strike);button("pause","Pausar P",202,150,pause)
		button("repeat","Repetir: sim R",362,180,repeat);button("speed","Velocidade 1×",552,180,speed)
		button("step","Quadro →",742,208,step.bind(1));refresh()

func _initialize() -> void:call_deferred("run")
func refuse(reason: String) -> Dictionary:
	failure=reason;push_error(reason);quit(1);return {}
func bounded(path: String,suffix: String) -> bool:
	return path.begins_with("res://") and path.ends_with(suffix) and not ".." in path and not "\\" in path
func pin(path: String,digest: String) -> bool:
	if not bounded(path,".json") or digest.length()!=64 or FileAccess.get_sha256(path)!=digest:return false
	frozen[path]=digest;return true
func sources_unchanged() -> bool:
	for path: String in frozen:
		if FileAccess.get_sha256(path)!=frozen[path]:refuse("Pinned source/gate changed: "+path);return false
	return true
func read_manifest() -> Array[Dictionary]:
	var entries: Array[Dictionary]=[]
	if not pin(manifest_path,manifest_sha):refuse("Manifest path/hash mismatch.");return entries
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(manifest_path))
	if not raw is Dictionary or raw.get("schema")!="starter_mining_family_review01" or not raw.get("entries") is Array or raw.entries.size()!=8:refuse("Exactly eight manifest entries required.");return entries
	for i: int in range(8):
		var row: Variant=raw.entries[i]
		if not row is Dictionary or row.get("direction")!=ORDER[i] or row.get("tier")!="starter":refuse("Unique ordered starter directions required.");return []
		if not pin(str(row.get("fixture","")),str(row.get("fixture_sha256",""))) or not pin(str(row.get("Main_gate","")),str(row.get("Main_gate_sha256",""))):refuse("Fixture/Main gate pending, absent or changed: "+ORDER[i]);return []
		var gate: Variant=JSON.parse_string(FileAccess.get_file_as_string(row.Main_gate))
		if not gate is Dictionary or gate.get("approved_focal_Main")!=true or gate.get("direction")!=ORDER[i] or gate.get("tier")!="starter" or gate.get("fixture_path")!=str(row.fixture).trim_prefix("res://") or gate.get("fixture_sha256")!=row.fixture_sha256:refuse("Main gate identity/approval mismatch: "+ORDER[i]);return []
		var loaded: Dictionary=Source.read(row.fixture,row.fixture_sha256)
		if not loaded.get("valid",false) or loaded.direction!=ORDER[i]:refuse("Invalid pinned starter source: "+ORDER[i]);return []
		for path: String in loaded.source_hashes:frozen[path]=loaded.source_hashes[path]
		entries.append(loaded)
	return entries
func run() -> void:
	var options: Dictionary={};var capture:=false
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture-cycle" and not capture:capture=true
		elif "=" in arg:
			var name:=arg.get_slice("=",0)
			if name not in ["--manifest","--manifest-sha","--evidence-root"] or options.has(name):refuse("Unknown/duplicate option.");return
			options[name]=arg.substr(name.length()+1)
		else:refuse("Unknown option.");return
	if not options.has_all(["--manifest","--manifest-sha"]) or options.has("--evidence-root")!=capture:refuse("Explicit manifest/pin required; fresh output only with capture.");return
	manifest_path=options["--manifest"];manifest_sha=options["--manifest-sha"]
	var entries:=read_manifest()
	if entries.size()!=8:return
	for path: String in ["res://tests/playtest_starter_mining_family.gd","res://tests/mining_direction_review_source.gd","res://scripts/semantic_renderer.gd","res://scripts/semantic_motion.gd","res://scripts/work_intent.gd","res://scripts/world_grid.gd","res://scripts/resource_geometry.gd","res://scripts/visual_space.gd"]:frozen[path]=FileAccess.get_sha256(path)
	if DisplayServer.get_name()=="headless":refuse("Graphical renderer required after pinned gate validation.");return
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540);root.title="Lunavale · oito picaretas iniciais · revisão sem publicação"
	var board:=Board.new();board.entries=entries;board.verify_sources=sources_unchanged
	if capture:
		# Freeze the initial idle before the first tree frame or settling waits.
		board.set_process(false);board.set_process_input(false);board.repeating=false
		board.active=false;board.elapsed=0.0;board.paused=false
	root.add_child(board)
	if capture:
		board.set_process(false);board.set_process_input(false)
		for tick: int in range(5):await process_frame
		await capture_cycle(board,str(options["--evidence-root"]))
func capture_cycle(board: Board,folder: String) -> void:
	if not folder.begins_with("res://test-results/") or folder.trim_prefix("res://test-results/").is_empty() or ".." in folder or "\\" in folder or DirAccess.dir_exists_absolute(folder) or FileAccess.file_exists(folder):refuse("Fresh bounded output required.");return
	if DirAccess.make_dir_recursive_absolute(folder)!=OK:refuse("Output creation failed.");return
	board.set_process(false);board.set_process_input(false);board.repeating=false;board.paused=false
	board.active=false;board.elapsed=0.0;board.refresh()
	var frames: Array[Dictionary]=[]
	if not await capture_frame(board,folder,frames,-1,-1):return
	for cycle: int in range(2):
		board.strike()
		if not await capture_frame(board,folder,frames,cycle,0):return
		for tick: int in range(1,30):
			board._process(1.0/60.0)
			if not await capture_frame(board,folder,frames,cycle,tick):return
		for tick: int in range(6):
			board._process(1.0/60.0)
			if not await capture_frame(board,folder,frames,cycle,30+tick):return
	var after: Dictionary={}
	for path: String in frozen:after[path]=FileAccess.get_sha256(path)
	if frozen!=after:refuse("Pinned sources changed during capture; cohort retained without acceptance.");return
	var snapshots: Dictionary={}
	for path: String in ["res://tests/playtest_starter_mining_family.gd","res://tests/mining_direction_review_source.gd","res://scripts/semantic_renderer.gd","res://scripts/semantic_motion.gd",manifest_path]:
		var destination:=folder+"/snapshot_"+path.get_file()
		var copy:=FileAccess.open(destination,FileAccess.WRITE)
		if copy==null:refuse("Snapshot failed.");return
		copy.store_buffer(FileAccess.get_file_as_bytes(path));copy.close();snapshots[destination]=FileAccess.get_sha256(destination)
	var report: Dictionary={"schema":"starter_family_visual_cycle01","manifest":manifest_path,"manifest_sha256":manifest_sha,"sources_before":frozen,"sources_after":after,"hashes_stable":frozen==after,"snapshots":snapshots,"frames":frames,"native_GPU_rate":60,"duration_seconds":DURATION,"viewport":[960,540],"layout":"4x2; each cell literal47/56 composition at1x and2x","approved_complete_family":false,"publication":false,"Main_or_progress_calls":false,"gate_evidence_refs_transitively_validated":false,"limits":"Pure visual bench: validates pinned Main gate/fixture identity and own source PNGs, not recursive Main evidence_refs. No arena/mineral contact, HP, rewards, save/catalog integration, device validation, human playback acceptance or family approval."}
	var file:=FileAccess.open(folder+"/report01.json",FileAccess.WRITE)
	if file==null:refuse("Report failed.");return
	file.store_string(JSON.stringify(report,"\t")+"\n");file.close();print("STARTER FAMILY BENCH | directions=8 | frames="+str(frames.size())+" | publication=false");quit()
func capture_frame(board: Board,folder: String,frames: Array[Dictionary],cycle: int,tick: int) -> bool:
	board.refresh();await process_frame;await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	if image.is_empty() or image.get_size()!=Vector2i(960,540):refuse("Native viewport unavailable.");return false
	var path:=folder+"/frame_%03d.png"%frames.size()
	if FileAccess.file_exists(path) or image.save_png(path)!=OK:refuse("New PNG failed.");return false
	var decoded:=Image.new()
	if decoded.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:refuse("PNG readback failed.");return false
	decoded.convert(image.get_format())
	if decoded.get_data()!=image.get_data():refuse("Preencoder mismatch.");return false
	var views: Array[Dictionary]=[]
	for entry: Dictionary in board.entries:views.append({"direction":entry.direction,"key":board.key(entry),"contact_seconds":entry.contact_seconds,"contact_reached":board.active and board.elapsed>=float(entry.contact_seconds),"dataset_id":entry.clip.dataset_id})
	var context:=HashingContext.new();context.start(HashingContext.HASH_SHA256);context.update(image.get_data())
	frames.append({"path":path,"sha256":FileAccess.get_sha256(path),"cycle":cycle,"tick":tick,"elapsed":board.elapsed,"active":board.active,"views":views,"readback_format":image.get_format(),"readback_pixel_sha256":context.finish().hex_encode(),"PNG_decoded_matches_readback":true,"window_focused":DisplayServer.window_is_focused()})
	return true
