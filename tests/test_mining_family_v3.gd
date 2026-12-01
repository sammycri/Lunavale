extends SceneTree
## CPU contract/capture matrix from real explicit pairs. No Main or art output.
const V3=preload("res://scripts/review/mining_family_v3.gd")
const Semantic=preload("res://scripts/semantic_motion.gd")
const Renderer=preload("res://scripts/semantic_renderer.gd")
const Work=preload("res://scripts/work_intent.gd")
const ClockMutant=preload("res://tests/fixtures/mining_family_v3_clock_mutant.gd")
var checks:=0
var failures: Array[String]=[]
var textures: Dictionary={}
var output:=""
var path:=""
var digest:=""
var unavailable:=""
var changed:=""
var mutation_index:=0
var require_complete:=false

func _initialize() -> void:_run.call_deferred()
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:failures.append(label);push_error(label)
func texture(source: String) -> Texture2D:
	if source==unavailable:return null
	if not textures.has(source):
		var image:=Image.new()
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(source))!=OK:return null
		textures[source]=ImageTexture.create_from_image(image)
	if source==changed:
		var image: Image=textures[source].get_image().duplicate()as Image;image.set_pixel(0,0,Color.RED);return ImageTexture.create_from_image(image)
	return textures[source]
func read(source: String) -> Dictionary:
	var value: Variant=JSON.parse_string(FileAccess.get_file_as_string(source));return value if value is Dictionary else {}
func reauthority(raw: Dictionary) -> Dictionary:
	# Explicit artificial JSON mutation, not an artistic source or new gate.
	var payload:=raw.duplicate(true);payload.erase("authority");payload.erase("family_gate")
	var target:=output+"/mutation_%02d.json"%mutation_index;mutation_index+=1
	var file:=FileAccess.open(target,FileAccess.WRITE);file.store_string(JSON.stringify(payload,"",true,true));file.close()
	raw.authority={"path":target,"sha256":FileAccess.get_sha256(target)};return raw
func reject(raw: Dictionary,label: String) -> void:
	check(not V3.validate_collection_v3(reauthority(raw),Callable(self,"texture")).valid,label)
func _run() -> void:
	var options: Dictionary={}
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--require-complete" and not require_complete:require_complete=true;continue
		var key:=arg.get_slice("=",0)
		if not "="in arg or key not in ["--profile","--profile-sha","--evidence-root"] or options.has(key):printerr("Unknown/duplicate test option");quit(2);return
		options[key]=arg.substr(key.length()+1)
	if options.size()!=3:printerr("Pinned profile and fresh evidence output required");quit(2);return
	path=options["--profile"];digest=options["--profile-sha"];output=options["--evidence-root"]
	if not output.begins_with("res://test-results/") or output.trim_prefix("res://test-results/").is_empty() or ".."in output or "\\"in output or DirAccess.dir_exists_absolute(output)or FileAccess.file_exists(output):printerr("Fresh bounded output required");quit(2);return
	if DirAccess.make_dir_recursive_absolute(output)!=OK:quit(2);return
	var raw:=read(path);var resolver:=Callable(self,"texture");var loaded:=V3.load_collection(path,digest,resolver,require_complete)
	check(loaded.valid,"Pinned real collection accepts in explicit partial/full mode")
	if not loaded.valid:printerr(str(loaded));quit(1);return
	check(not V3.load_collection(path,"0".repeat(64),resolver).valid,"Profile byte pin cannot be replaced by caller")
	var catalog:=V3.new();check(catalog.configure_collection(raw,resolver).valid,"Versioned collection configures")
	check(catalog.available_pairs().size()==raw.available_pairs.size(),"Only explicitly present pairs are exposed")
	if not raw.complete_four_tiers:
		check(not V3.validate_profile_v3(raw,resolver).valid and not V3.publication_gate_v3(raw,resolver).valid,"Partial cannot enter complete/publication APIs")
	for pair: String in raw.available_pairs:_pair(catalog,raw,pair)
	_clock_mutations(raw,resolver)
	var origin:=Vector2(800.47,688.47)
	for tier: int in [-1,4]:check(not catalog.capture(Work.capture(origin,Vector2.RIGHT,"stone","pickaxe",tier,1)).valid,"No tier clamp:"+str(tier))
	if not raw.available_pairs.has("right/copper"):check(not catalog.capture(Work.capture(origin,Vector2.RIGHT,"stone","pickaxe",1,1)).valid,"Missing copper refuses, never starter fallback")
	check(not catalog.capture(Work.capture(origin,Vector2.RIGHT,"stone","axe",0,1)).valid,"Other tools cannot select family")
	var bad:=raw.duplicate(true);bad.available_pairs.append(bad.available_pairs[0]);reject(bad,"Duplicate pair refuses")
	bad=raw.duplicate(true);bad.directions.right.clip.frames[0].start_phase=.001;reject(bad,"Changed phase refuses against independent fixture")
	bad=raw.duplicate(true);bad.directions.right.clip.frames[0].sockets.secondary_active=0;reject(bad,"Integer cannot replace literal hand boolean")
	var id: String=raw.directions.right.clip.frames[0].tool.view_id
	for field: String in ["rect","grip_primary","grip_secondary","working_edge"]:
		bad=raw.duplicate(true);bad.equipment.starter[id][field][0]+=1;reject(bad,"Changed "+field+" refuses")
	bad=raw.duplicate(true);bad.equipment.starter[id].segments[0].depth_offset+=1;reject(bad,"Changed segments/depth refuses")
	bad=raw.duplicate(true);bad.equipment.starter[id].id=bad.equipment.starter[raw.directions.right.clip.frames[1].tool.view_id].id;reject(bad,"Equipment identity collision refuses")
	bad=raw.duplicate(true);bad.fixture_refs[0].fixture_sha256="0".repeat(64);reject(bad,"Fixture/gate byte binding cannot be replaced")
	bad=raw.duplicate(true);bad.complete_four_tiers=not raw.complete_four_tiers;reject(bad,"Completeness is measured, not caller-declared")
	var sample_path: String=raw.equipment.starter[id].path
	unavailable=sample_path;check(not V3.validate_collection_v3(raw,resolver).valid,"Unavailable/unimported texture resolver cannot configure half a family");unavailable=""
	changed=sample_path;check(not V3.validate_collection_v3(raw,resolver).valid,"Wrong visible imported pixels refuse despite same native PNG");changed=""
	bad=raw.duplicate(true);bad.source_pixel_hashes[sample_path]="0".repeat(64);reject(bad,"Caller cannot replace canonical pixel index alongside authority")
	var result: Dictionary=catalog.capture(Work.capture(origin,Vector2.RIGHT,"stone","pickaxe",0,4));check(result.valid,"Capture retained for invalidation test")
	if result.valid:
		var token: RefCounted=result.capture;var before: Dictionary=token.snapshot();var outward: Dictionary=token.snapshot();outward.clip.frames[0].tool.origin=[0,0]
		check(token.snapshot()==before,"Snapshot cannot mutate captured geometry")
		catalog.invalidate_review();check(token.resolve(0,origin,47,"right",0,"stone").valid,"Existing capture owns values after catalog invalidation")
		token.invalidate_review();check(not token.resolve(0,origin,47,"right",0,"stone").valid,"Explicit token invalidation revokes resolve")
	check(FileAccess.get_sha256(path)==digest,"Profile remains byte-pinned")
	var file:=FileAccess.open(output+"/report01.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"scope":"Real pair CPU contract/capture/Renderer preparation only, not GPU/Main/art/template certification","checks":checks,"failures":failures,"profile":path,"profile_sha256":digest,"pairs":raw.available_pairs,"rates":[30,60,144],"full_required":require_complete,"publication":false},"\t"));file.close()
	print("V3 CPU | pairs="+str(raw.available_pairs.size())+" | checks="+str(checks)+" | failures="+str(failures.size()));quit(0 if failures.is_empty()else 1)

func _pair(catalog: RefCounted,raw: Dictionary,pair: String) -> void:
	var bits:=pair.split("/");var direction: String=bits[0];var tier: int=V3.TIERS.find(bits[1]);var origin:=Vector2(800.47,688.47)
	var fixture_ref: Dictionary=raw.fixture_refs[V3.DIRECTIONS.find(direction)]
	check(FileAccess.get_sha256(fixture_ref.fixture)==fixture_ref.fixture_sha256,"Independent fixture pin:"+pair)
	var fixture:=read(fixture_ref.fixture)
	var duration:=float(fixture.duration_seconds)
	var result: Dictionary=catalog.capture(Work.capture(origin,Work.DIRECTIONS[V3.DIRECTIONS.find(direction)],"stone","pickaxe",tier,3))
	check(result.valid,"Capture actual pair:"+pair)
	if not result.valid:return
	var token: RefCounted=result.capture;check(token.get_script()==V3,"Capture keeps runtime subtype:"+pair)
	check(token.duration_seconds()==duration and token.contact_seconds()==float(fixture.contact_seconds),"Clock getters equal independent fixture:"+pair)
	for rate: int in [30,60,144]:
		for tick: int in range(ceili(duration*rate)+1):
			var elapsed:=minf(float(tick)/rate,duration)
			var expected_phase:=clampf(elapsed/duration,0,1)
			var phase: float=token.phase_for_elapsed(elapsed)
			check(_clock_agrees(token,fixture,elapsed),"Independent fixture clock/key/contact:"+pair+"/"+str(rate)+"/"+str(tick))
			var actual: Dictionary=token.resolve(phase,origin,47,direction,tier,"stone")
			var sample:=Semantic.decode_sample("hero","pickaxe",direction,expected_phase,fixture.clip)
			var equipment:=Semantic.decode_equipment(raw.equipment[bits[1]][sample.tool.view_id]);var direct:=Renderer.prepare(sample,equipment,origin,47)
			check(actual.valid and direct.valid and actual.sample.frame==_fixture_key(fixture,elapsed) and actual.prepared.commands==direct.commands,"Independent fixture + same Renderer commands:"+pair+"/"+str(rate)+"/"+str(tick))
	for frame: Dictionary in fixture.clip.frames:
		var boundary:=float(frame.start_phase)*duration
		for offset: float in [-0.000001,0.0,0.000001]:
			var elapsed:=clampf(boundary+offset,0.0,duration);var phase: float=token.phase_for_elapsed(elapsed)
			var actual: Dictionary=token.resolve(phase,origin,47,direction,tier,"stone")
			check(_clock_agrees(token,fixture,elapsed) and actual.valid and actual.sample.frame==_fixture_key(fixture,elapsed),"Independent fixture boundary ±1us:"+pair+"/"+str(elapsed))
	check(_clock_agrees(token,fixture,float(fixture.contact_seconds)-.000001) and _clock_agrees(token,fixture,float(fixture.contact_seconds)) and _clock_agrees(token,fixture,float(fixture.contact_seconds)+.000001),"Independent contact ±1us:"+pair)
	check(token.phase_for_elapsed(duration+.01)==1.0 and token.phase_for_elapsed(-.01)==0.0,"Duration endpoint clamp against fixture:"+pair)
	check(not token.resolve(NAN,origin,47,direction,tier,"stone").valid,"Nonfinite phase refuses:"+pair)
	check(not token.resolve(0,origin+Vector2.ONE,47,direction,tier,"stone").valid,"Captured origin revalidation:"+pair)
	check(not token.resolve(0,origin,47,direction,tier,"other").valid,"Captured region revalidation:"+pair)

func _fixture_key(fixture: Dictionary,elapsed: float) -> int:
	# Independent raw-fixture schedule, not V3.timing/key/phase helpers. Epsilon
	# only handles numeric representation and is1000x smaller than ±1us probes.
	var result:=0
	for key: int in range(1,5):
		if elapsed+0.000000000001>=float(fixture.clip.frames[key].start_phase)*float(fixture.duration_seconds):result=key
	return result

func _clock_agrees(token: RefCounted,fixture: Dictionary,elapsed: float) -> bool:
	var duration:=float(fixture.duration_seconds);var contact:=float(fixture.contact_seconds)
	var expected_phase:=clampf(elapsed/duration,0,1)
	var actual_phase: float=token.phase_for_elapsed(elapsed)
	var actual_contact: bool=actual_phase+0.000000000001>=float(fixture.clip.contact_phase)
	var expected_contact: bool=elapsed+0.000000000001>=contact
	return token.duration_seconds()==duration and token.contact_seconds()==contact and absf(actual_phase-expected_phase)<=0.000000000001 and token.key_for_elapsed(elapsed)==_fixture_key(fixture,elapsed) and actual_contact==expected_contact

func _clock_mutations(raw: Dictionary,resolver: Callable) -> void:
	var factory:=ClockMutant.new()
	check(factory.configure_collection(raw,resolver).valid,"Clock mutation factory uses real source collection")
	var result: Dictionary=factory.capture(Work.capture(Vector2(800.47,688.47),Vector2.RIGHT,"stone","pickaxe",0,8))
	check(result.valid,"Clock mutation token captures actual starter source")
	if not result.valid:return
	var fixture:=read(raw.fixture_refs[0].fixture);var token: RefCounted=result.capture
	check(_clock_agrees(token,fixture,.15),"Independent clock oracle accepts unmodified inherited token")
	for fault: String in ["phase","key","contact","duration"]:
		token.test_fault=fault
		check(not _clock_agrees(token,fixture,.15),"Independent fixture oracle detects injected "+fault+" defect")
