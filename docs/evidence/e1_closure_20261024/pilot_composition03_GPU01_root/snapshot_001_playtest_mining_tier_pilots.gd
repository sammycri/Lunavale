extends "res://tests/playtest_starter_mining_family.gd"
## Diagnostic twelve-panel material composition; no Main or normal catalog writes.
const Family=preload("res://tests/playtest_starter_mining_family.gd")
const PilotSource=preload("res://tests/mining_tier_pilot_review_source.gd")
const VIEWPORT_SIZE=Vector2i(960,800)
var initial_focus_acquisition: Dictionary={}

class PilotBoard extends Family.Board:
	func _draw() -> void:
		draw_rect(Rect2(0,0,960,800),Color("1a2d28"))
		for i: int in range(entries.size()):
			var entry: Dictionary=entries[i]
			var origin:=Vector2((i%4)*240,floori(float(i)/4.0)*245)
			draw_rect(Rect2(origin+Vector2(2,2),Vector2(236,241)),Color("475a50"),false)
			label(str(entry.view_name)+" · "+str(entry.tier),origin+Vector2(10,23),16)
			var k:=key(entry)
			label(("K%d · %dms"%[k,roundi(elapsed*1000)]) if k>=0 else "Repouso",origin+Vector2(10,44))
			label("contato %dms"%roundi(float(entry.contact_seconds)*1000),origin+Vector2(10,64),12)
			label("1×",origin+Vector2(10,229));label("2×",origin+Vector2(210,229))
			for x: int in [54,164]:draw_line(origin+Vector2(x-23,206),origin+Vector2(x+23,206),Color("65796d"))
		label("Pilotos de material EM REVISÃO · identidade final/expansão retidas · Sem Main ou publicação",Vector2(10,780),12)
		label("← / →: 1/60s · V: velocidade · Esc: sair · composição SemanticRenderer",Vector2(10,794),11)
	func button(id: String,text: String,x: int,width: int,action: Callable) -> void:
		var b:=Button.new();b.text=text;b.position=Vector2(x,738);b.size=Vector2(width,28)
		b.focus_mode=Control.FOCUS_NONE;b.pressed.connect(action);add_child(b);buttons[id]=b
	func _ready() -> void:
		texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		for i: int in range(entries.size()):
			for zoom: int in [1,2]:
				var actor:=Family.Actor.new();actor.board=self;actor.entry=entries[i]
				actor.position=Vector2((i%4)*240+(54 if zoom==1 else 164),floori(float(i)/4.0)*245+206)
				actor.scale=Vector2.ONE*zoom;add_child(actor);actors.append(actor)
		button("strike","Golpear Espaço",10,182,strike);button("pause","Pausar P",202,150,pause)
		button("repeat","Repetir: sim R",362,180,repeat);button("speed","Velocidade 1×",552,180,speed)
		button("step","Quadro →",742,208,step.bind(1));refresh()

func run() -> void:
	# The engine already owns the main Window; validate before populating the board.
	var options: Dictionary={};var capture:=false;var validate_only:=false
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture-cycle" and not capture:capture=true
		elif arg=="--validate-only" and not validate_only:validate_only=true
		elif "=" in arg:
			var name:=arg.get_slice("=",0)
			if name not in ["--manifest","--manifest-sha","--evidence-root"] or options.has(name):refuse("Unknown/duplicate pilot option.");return
			options[name]=arg.substr(name.length()+1)
		else:refuse("Unknown/duplicate pilot option.");return
	if not options.has_all(["--manifest","--manifest-sha"]) or options.has("--evidence-root")!=capture or (capture and validate_only):refuse("Explicit pilot manifest/pin required; capture and validate-only are exclusive.");return
	if capture and not _fresh_output(str(options["--evidence-root"])):refuse("Fresh bounded pilot output required before window.");return
	manifest_path=str(options["--manifest"]);manifest_sha=str(options["--manifest-sha"])
	var loaded:=PilotSource.read(manifest_path,manifest_sha)
	if not loaded.get("valid",false):refuse("Pilot preflight: "+str(loaded.get("reason_code","unknown")));return
	frozen=loaded.frozen
	if validate_only:
		print("PILOT VALIDATE | panels=12 | equipment_keys=60 | source_pins="+str(frozen.size())+" | diagnostic_only=true | publication=false")
		quit();return
	if DisplayServer.get_name()=="headless":refuse("Graphical pilot capture required after source validation.");return
	root.size=VIEWPORT_SIZE;root.content_scale_size=VIEWPORT_SIZE
	root.title="Lunavale · 9 materiais pilotos e starter · composição diagnóstica"
	var board:=PilotBoard.new();board.entries=loaded.entries;board.verify_sources=sources_unchanged
	if capture:
		board.set_process(false);board.set_process_input(false);board.repeating=false
		board.active=false;board.elapsed=0.0;board.paused=false
	root.add_child(board)
	if not capture:DisplayServer.window_move_to_foreground()
	if capture:
		board.set_process(false);board.set_process_input(false)
		for tick: int in range(5):await process_frame
		await capture_cycle(board,str(options["--evidence-root"]))

func _fresh_output(folder: String) -> bool:
	return folder.begins_with("res://test-results/") and not folder.trim_prefix("res://test-results/").is_empty() and not ".." in folder and not "\\" in folder and not DirAccess.dir_exists_absolute(folder) and not FileAccess.file_exists(folder)

func capture_cycle(board: Family.Board,folder: String) -> void:
	if not _fresh_output(folder):refuse("Fresh bounded pilot output required.");return
	if DirAccess.make_dir_recursive_absolute(folder)!=OK:refuse("Pilot output creation failed.");return
	board.set_process(false);board.set_process_input(false);board.repeating=false;board.paused=false
	board.active=false;board.elapsed=0.0;board.refresh()
	var frames: Array[Dictionary]=[]
	if not await _await_initial_focus(board):_focus_abort(folder,frames,-1,-1,"initial_focus_timeout");return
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
	if frozen!=after:refuse("Pilot sources changed during capture; do not accept cohort.");return
	var snapshots: Array[Dictionary]=[]
	for path: String in frozen:
		if not path.ends_with(".gd") and not path.ends_with(".json"):continue
		var destination:=folder+"/snapshot_%03d_%s"%[snapshots.size(),path.get_file()]
		var copy:=FileAccess.open(destination,FileAccess.WRITE)
		if copy==null:refuse("Pilot snapshot failed.");return
		copy.store_buffer(FileAccess.get_file_as_bytes(path));copy.close()
		if FileAccess.get_sha256(destination)!=frozen[path]:refuse("Pilot snapshot pin mismatch.");return
		snapshots.append({"source":path,"path":destination,"sha256":frozen[path]})
	var report: Dictionary={"schema":"tier_pilot_composition_cycle01","completed":true,"manifest":manifest_path,"manifest_sha256":manifest_sha,"sources_before":frozen,"sources_after":after,"hashes_stable":true,"snapshots":snapshots,"frames":frames,"initial_focus_acquisition":initial_focus_acquisition,"native_GPU_rate":60,"duration_seconds":DURATION,"viewport":[960,800],"layout":"4 materials by3directions, each literal47/56 body composition at1x and2x","panel_count":12,"equipment_keys":60,"material_identity_final":false,"tier_expansion":false,"publication":false,"Main_or_progress_calls":false,"focus_abort_branch_executed":false,"recursive_gate_evidence_validation":false,"limits":"Diagnostic composition only. Native integrity/source bytes reused exactly, not new material, Main, mineral-contact, hidden-grip, matrix, device, human-playback or family approval. Material dataset is metadata; compositor dataset remains body literal. Focus is sampled before/after each frame, not a sticky focus_exited latch."}
	var file:=FileAccess.open(folder+"/report01.json",FileAccess.WRITE)
	if file==null:refuse("Pilot report failed.");return
	file.store_string(JSON.stringify(report,"\t")+"\n");file.close()
	print("TIER PILOT COMPOSITION | panels=12 | frames="+str(frames.size())+" | diagnostic_only=true | publication=false");quit()

func capture_frame(board: Family.Board,folder: String,frames: Array[Dictionary],cycle: int,tick: int) -> bool:
	if not DisplayServer.window_is_focused():_focus_abort(folder,frames,cycle,tick);return false
	board.refresh();await process_frame;await RenderingServer.frame_post_draw
	if not DisplayServer.window_is_focused():_focus_abort(folder,frames,cycle,tick);return false
	var image:=root.get_texture().get_image()
	if image.is_empty() or image.get_size()!=VIEWPORT_SIZE:refuse("Native pilot viewport unavailable.");return false
	var path:=folder+"/frame_%03d.png"%frames.size()
	if FileAccess.file_exists(path) or image.save_png(path)!=OK:refuse("New pilot PNG failed.");return false
	var decoded:=Image.new()
	if decoded.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:refuse("Pilot PNG readback failed.");return false
	decoded.convert(image.get_format())
	if decoded.get_data()!=image.get_data():refuse("Pilot preencoder mismatch.");return false
	var panels: Array[Dictionary]=[]
	for entry: Dictionary in board.entries:
		panels.append({"panel_index":entry.panel_index,"direction":entry.direction,"tier":entry.tier,"tier_index":entry.tier_index,"key":board.key(entry),"contact_seconds":entry.contact_seconds,"contact_reached":board.active and board.elapsed>=float(entry.contact_seconds),"body_dataset_id":entry.body_dataset_id,"material_dataset_id":entry.material_dataset_id,"compositor_dataset_id":entry.clip.dataset_id})
	var context:=HashingContext.new();context.start(HashingContext.HASH_SHA256);context.update(image.get_data())
	frames.append({"path":path,"sha256":FileAccess.get_sha256(path),"cycle":cycle,"tick":tick,"elapsed":board.elapsed,"active":board.active,"panels":panels,"readback_format":image.get_format(),"readback_pixel_sha256":context.finish().hex_encode(),"PNG_decoded_matches_readback":true,"window_focused":true})
	return true

func _await_initial_focus(board: Family.Board) -> bool:
	DisplayServer.window_move_to_foreground()
	var started:=Time.get_ticks_msec()
	var deadline:=started+5000
	var stable_samples:=0
	initial_focus_acquisition={"timeout_ms":5000,"sample_interval_ms":50,"required_consecutive_samples":5,"samples":[],"acquired":false}
	while Time.get_ticks_msec()<deadline:
		await create_timer(0.05).timeout
		if not is_instance_valid(board):return false
		var focused:=DisplayServer.window_is_focused()
		stable_samples=stable_samples+1 if focused else 0
		initial_focus_acquisition.samples.append({"elapsed_ms":Time.get_ticks_msec()-started,"focused":focused,"consecutive":stable_samples})
		if stable_samples>=5:
			initial_focus_acquisition.acquired=true
			return true
	return false

func _focus_abort(folder: String,frames: Array[Dictionary],cycle: int,tick: int,reason: String="window_focus_lost") -> void:
	var path:=folder+"/report_aborted01.json"
	if not FileAccess.file_exists(path):
		var file:=FileAccess.open(path,FileAccess.WRITE)
		if file!=null:
			file.store_string(JSON.stringify({"schema":"tier_pilot_composition_aborted01","completed":false,"reason":reason,"cycle":cycle,"tick":tick,"frames_preserved":frames,"initial_focus_acquisition":initial_focus_acquisition,"manifest":manifest_path,"manifest_sha256":manifest_sha,"sources_before":frozen,"material_identity_final":false,"tier_expansion":false,"publication":false},"\t")+"\n");file.close()
	refuse("Pilot focus unavailable ("+reason+"); cohort aborted and retained without acceptance.")
