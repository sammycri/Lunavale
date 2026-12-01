extends SceneTree
## Real pinned starters only; no Main/save, engine rendering or fabricated tier.
const V2=preload("res://scripts/review/mining_family_v2.gd")
const V1=preload("res://scripts/review/mining_family.gd")
const Semantic=preload("res://scripts/semantic_motion.gd")
const Renderer=preload("res://scripts/semantic_renderer.gd")
const Work=preload("res://scripts/work_intent.gd")
var checks:=0
var failures: Array[String]=[]
var textures: Dictionary={}
var output_root:=""
var collection_path:=""
var collection_sha:=""
var bad_texture_path:=""
var null_texture_path:=""
var raw: Dictionary={}
var samples: Array[Dictionary]=[]

func _initialize() -> void: _run.call_deferred()
func _check(ok: bool, label: String) -> void:
	checks+=1
	if not ok: failures.append(label);push_error(label)
func _read(path: String) -> Dictionary:
	var value: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
	return value if value is Dictionary else {}
func _texture(path: String) -> Texture2D:
	if path==null_texture_path: return null
	if not textures.has(path):
		var image:=Image.new()
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK: return null
		textures[path]=ImageTexture.create_from_image(image)
	if path==bad_texture_path:
		var changed: Image=(textures[path] as Texture2D).get_image().duplicate() as Image
		changed.set_pixel(0,0,Color(1,0,0,1))
		return ImageTexture.create_from_image(changed)
	return textures[path] as Texture2D
func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--collection="): collection_path=arg.trim_prefix("--collection=")
		elif arg.begins_with("--collection-sha="): collection_sha=arg.trim_prefix("--collection-sha=")
		elif arg.begins_with("--evidence-root="): output_root=arg.trim_prefix("--evidence-root=")
		else: printerr("Unknown argument: "+arg);quit(2);return
	if not output_root.begins_with("res://test-results/") or output_root.length()<=19 or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root): printerr("New bounded evidence-root required");quit(2);return
	var resolver:=Callable(self,"_texture")
	var status:=V2.load_starter_collection(collection_path,collection_sha,resolver)
	_check(status.valid,"Explicit pinned real starter collection accepts")
	if not status.valid: printerr(str(status));quit(1);return
	raw=_read(collection_path)
	_check(status.directions==8 and status.tiers==1 and not status.complete_four_tiers and not status.publication,"Partial result never advertises8x4 or publication")
	_check(not V2.load_starter_collection(collection_path,"0".repeat(64),resolver).valid,"Collection byte pin mismatch refuses")
	_check(V2.validate_starter_collection(JSON.parse_string(JSON.stringify(raw,"",true,true)),resolver).valid,"Full precision JSON float arrays accepted by exact numeric semantics")
	_check(not V2.validate_starter_collection(JSON.parse_string(JSON.stringify(raw)),resolver).valid,"Default JSON rounding cannot change pinned body or clock metadata")
	_check(V2._json_equal([3.0,4.0],[3,4]) and not V2._json_equal([3.25,4.0],[3,4]) and not V2._json_equal(false,0),"Numeric values exact; fractional geometry and bool coercion forbidden")
	_check(not V1.validate_profile(raw,resolver).valid,"V1 does not accept collection schema2")
	_check(not V2.validate_profile_v2(raw,resolver).valid and not V2.publication_gate_v2(raw,resolver).valid,"Partial collection cannot enter complete or publication API")
	var catalog:=V2.new()
	_check(catalog.configure_starter_collection(raw,resolver).valid,"Partial starter review configures")
	var snapshot: Dictionary=catalog.family_snapshot();snapshot.directions.clear()
	_check(catalog.family_snapshot().directions.size()==8,"Collection snapshot cannot mutate retained state")
	for index: int in range(8): _direction(catalog,index)
	for tier: int in [-1,1,2,3,4]:
		_check(not catalog.capture(Work.capture(Vector2(800.47,688.47),Vector2.RIGHT,"stone","pickaxe",tier,1)).valid,"No tier clamp/fallback: "+str(tier))
	_check(not catalog.capture(Work.capture(Vector2.ZERO,Vector2.DOWN,"stone","hoe",0,1)).valid,"Other tool cannot capture starter collection")
	var malformed:=Work.capture(Vector2.ZERO,Vector2.RIGHT,"stone","pickaxe",0,1);malformed.heading=Vector2(.9,.1)
	_check(not catalog.capture(malformed).valid,"Noncanonical heading cannot enter inherited capture")
	_rejections(resolver)
	_invalidation(resolver)
	var inputs: Dictionary={collection_path:FileAccess.get_sha256(collection_path)}
	for path: String in raw.source_hashes: inputs[path]=FileAccess.get_sha256(path)
	_check(inputs[collection_path]==collection_sha,"Collection pin remains unchanged")
	for path: String in raw.source_hashes: _check(inputs[path]==raw.source_hashes[path],"Real source remains pinned: "+path)
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK: printerr("Cannot create output");quit(2);return
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if not file: printerr("Cannot write output");quit(2);return
	file.store_string(JSON.stringify({"schema":"mining_family_v2_partial_starter_tests01","checks":checks,"failures":failures,"collection":collection_path,"collection_sha256":collection_sha,"source_hashes_after":inputs,"samples":samples,"directions":8,"tiers":1,"complete_four_tiers":false,"publication":false,"scope":"Pinned real starter CPU contract/capture/renderer preparation tests only. No Main/save/GPU art gate, template/platform certification, upgrade or complete-family support."},"\t")+"\n");file.close()
	print("%s: v2 partial starter %d checks / %d failures; complete4tiers=false; publication=false"%["PASS"if failures.is_empty()else"FAIL",checks,failures.size()])
	quit(0 if failures.is_empty() else 1)

func _direction(catalog: RefCounted, index: int) -> void:
	var direction: String=V1.DIRECTIONS[index]
	var fixture:=_read(raw.fixture_refs[index].fixture)
	var origin:=Vector2(800.47,688.47)
	var result: Dictionary=catalog.capture(Work.capture(origin,Work.DIRECTIONS[index],"stone","pickaxe",0,3))
	_check(result.valid,"Inherited capture: "+direction)
	if not result.valid: return
	var gesture: RefCounted=result.capture
	_check(gesture.get_script()==V2,"Capture keeps versioned subtype: "+direction)
	var before: Dictionary=gesture.snapshot()
	var outward: Dictionary=gesture.snapshot();outward.clip.frames[0].tool.origin=[0,0];outward.views.clear()
	_check(gesture.snapshot()==before,"Outward capture has no mutable alias")
	_check(gesture.duration_seconds()==float(fixture.duration_seconds) and gesture.contact_seconds()==float(fixture.contact_seconds),"Clock uses approved directional fixture")
	for key: int in range(5):
		var frame: Dictionary=fixture.clip.frames[key]
		var phase: float=frame.start_phase
		var actual: Dictionary=gesture.resolve(phase,origin,47,direction,0,"stone")
		var sample:=Semantic.decode_sample("hero","pickaxe",direction,phase,fixture.clip)
		var equipment:=Semantic.decode_equipment(fixture.equipment[frame.tool.view_id])
		var expected:=Renderer.prepare(sample,equipment,origin,47)
		_check(actual.valid and expected.valid,"Both direct and captured prepare valid "+direction+str(key))
		if not actual.valid or not expected.valid: continue
		_check(actual.sample==sample and actual.equipment==equipment and actual.prepared==expected,"Captured composition equals direct pinned fixture, no second renderer")
		_check(not Renderer.resolve_commands(actual.prepared.commands,Callable(self,"_texture")).is_empty(),"Prepared sources all resolve before drawing")
		_check(actual.sample.sockets.secondary_active==frame.sockets.secondary_active,"Secondary flag literal")
		if direction=="up":
			_check(actual.equipment.rect.size==Vector2(48,64) and actual.equipment.grip_primary==Vector2(23,58) and not actual.equipment.has("segments"),"N48x64/primary/absent segments preserved")
		var partition:=Renderer.world_partition(actual.prepared.commands,origin.y,origin.y+3)
		var direct:=Renderer.world_partition(expected.commands,origin.y,origin.y+3)
		_check(partition==direct,"Partition remains the single shared renderer contract")
		samples.append({"direction":direction,"key":key,"view_id":frame.tool.view_id,"rect_size":str(actual.equipment.rect.size),"secondary_active":actual.sample.sockets.secondary_active,"prepared_equals_direct":true})
	for rate: int in [30,60,144]:
		for tick: int in range(ceili(.5*rate)+1):
			var elapsed: float=float(tick)/rate
			var key:=0
			for next: int in range(1,5):
				if elapsed>=float(fixture.clip.frames[next].start_phase)*float(fixture.duration_seconds): key=next
			_check(gesture.key_for_elapsed(elapsed)==key,"Literal fixture cadence at rate "+str(rate))
	for key: int in range(1,5):
		var boundary: float=float(fixture.clip.frames[key].start_phase)*float(fixture.duration_seconds)
		_check(gesture.key_for_elapsed(boundary-.000001)==key-1 and gesture.key_for_elapsed(boundary+.000001)==key,"1us boundary remains half-open")
	_check(not gesture.resolve(0,origin,47,direction,1,"stone").valid,"Active starter cannot switch tier")
	_check(not gesture.resolve(0,origin+Vector2(1,0),47,direction,0,"stone").valid and not gesture.resolve(0,origin,47,direction,0,"town").valid,"Captured origin and region immutable")
	_check(gesture.snapshot()==before,"Read/clock/resolve preserve capture")

func _reject(bad: Dictionary, label: String, resolver: Callable) -> void:
	_check(not V2.validate_starter_collection(bad,resolver).valid,label)
func _rejections(resolver: Callable) -> void:
	var east: String=raw.directions.right.clip.frames[0].tool.view_id
	var north: String=raw.directions.up.clip.frames[0].tool.view_id
	var source: String=raw.equipment.starter[east].path
	var bad:=raw.duplicate(true);bad.schema_version=1;_reject(bad,"Schema1 refused by v2",resolver)
	bad=raw.duplicate(true);bad.reader_id="other";_reject(bad,"Unknown reader refused",resolver)
	bad=raw.duplicate(true);bad.available_tiers.append("copper");_reject(bad,"Tier claim cannot expand collection",resolver)
	bad=raw.duplicate(true);bad.equipment.copper=bad.equipment.starter.duplicate(true);_reject(bad,"Starter alias cannot fabricate copper",resolver)
	bad=raw.duplicate(true);bad.schema="mining_family_profile_v2"
	for tier: String in ["copper","iron","lunar"]: bad.equipment[tier]=bad.equipment.starter.duplicate(true)
	_check(V2.validate_profile_v2(bad,resolver).reason_code=="complete_family_review_contract_unavailable","Four synthetic aliases still cannot configure complete family")
	bad=raw.duplicate(true);bad.publication=true;_reject(bad,"No promotion boolean",resolver)
	bad=raw.duplicate(true);bad.evidence_pins.master_gate.sha256="0".repeat(64);_reject(bad,"Master gate pin changed",resolver)
	bad=raw.duplicate(true);bad.fixture_refs[6].fixture_sha256="0".repeat(64);_reject(bad,"N fixture pin changed",resolver)
	bad=raw.duplicate(true);bad.fixture_refs[0].Main_gate_sha256="0".repeat(64);_reject(bad,"Main gate pin changed",resolver)
	bad=raw.duplicate(true);bad.directions.erase("up");_reject(bad,"Missing direction",resolver)
	bad=raw.duplicate(true);bad.view_contract.erase(north);_reject(bad,"Missing one of40 explicit IDs",resolver)
	bad=raw.duplicate(true);bad.view_contract[north].direction="right";_reject(bad,"View cannot infer or borrow different direction",resolver)
	bad=raw.duplicate(true);bad.equipment.starter.erase(north);bad.equipment.starter["unknown_view"]=raw.equipment.starter[north].duplicate(true);_reject(bad,"40 count alone does not authorize unknown view",resolver)
	bad=raw.duplicate(true);bad.directions.up.clip.frames[1].tool.view_id=north;_reject(bad,"Duplicated ID across keys",resolver)
	bad=raw.duplicate(true);bad.directions.up.clip.frames[0].sockets.secondary_active=0;_reject(bad,"Boolean false cannot become numeric0",resolver)
	bad=raw.duplicate(true);bad.directions.right.clip.frames[0].tool.rotation+=.01;_reject(bad,"Body rotation remains literal",resolver)
	bad=raw.duplicate(true);bad.directions.right.clip.frames[0].tool.origin[0]+=.25;_reject(bad,"Fractional origin cannot be rounded to pass",resolver)
	bad=raw.duplicate(true);bad.directions.right.clip.frames[0].tool.depth=INF;_reject(bad,"Infinite geometry refused",resolver)
	bad=raw.duplicate(true);bad.directions.right.clip.frames[0].tool.rotation=NAN;_reject(bad,"NaN refused",resolver)
	bad=raw.duplicate(true);bad.payload=Callable(self,"_texture");_reject(bad,"Non JSON callable refused",resolver)
	bad=raw.duplicate(true);bad.equipment.starter[north].rect[2]=40;bad.equipment.starter[north].rect[3]=56;_reject(bad,"N cannot be reduced to legacy40x56",resolver)
	bad=raw.duplicate(true);bad.equipment.starter[north].segments=[];_reject(bad,"N absent segments cannot become empty array",resolver)
	bad=raw.duplicate(true);bad.equipment.starter[east].grip_primary[0]+=.01;_reject(bad,"Grip fractional drift refused exactly",resolver)
	bad=raw.duplicate(true);bad.equipment.starter[east].grip_secondary[0]+=1;_reject(bad,"Secondary grip literal",resolver)
	bad=raw.duplicate(true);bad.equipment.starter[east].working_edge[1]+=1;_reject(bad,"Working edge literal",resolver)
	bad=raw.duplicate(true);bad.equipment.starter[east].rect[0]=9999;_reject(bad,"Crop cannot move out of PNG or another slot",resolver)
	bad=raw.duplicate(true);bad.equipment.starter[east].segments[0].rect[3]+=1;_reject(bad,"Overlapping segments cannot alter contract",resolver)
	bad=raw.duplicate(true);bad.equipment.starter[east].segments[0].rect[3]-=1;_reject(bad,"Segment gap cannot alter contract",resolver)
	bad=raw.duplicate(true);bad.equipment.starter[east].dataset_id="copper";_reject(bad,"Equipment dataset remains the body dataset",resolver)
	bad=raw.duplicate(true);bad.source_hashes[source]="0".repeat(64);_reject(bad,"Wrong source byte pin",resolver)
	bad=raw.duplicate(true);bad.source_hashes.erase(source);_reject(bad,"Missing source index",resolver)
	bad=raw.duplicate(true);bad.source_pixel_hashes[source]="0".repeat(64);_reject(bad,"Wrong actual RGBA pin",resolver)
	bad=raw.duplicate(true);bad.source_pixel_hashes.erase(source);_reject(bad,"Missing pixel index",resolver)
	bad_texture_path=source;_reject(raw,"Changed visible imported pixel cannot pass",resolver)
	bad=raw.duplicate(true);bad.source_pixel_hashes[source]=V1.canonical_texture_hash(_texture(source)).sha256
	_reject(bad,"Changed texture plus forged expected pixel hash still refuses",resolver);bad_texture_path=""
	null_texture_path=source;_reject(raw,"Missing resolved texture refuses whole collection",resolver);null_texture_path=""

func _invalidation(resolver: Callable) -> void:
	var catalog:=V2.new()
	var intent:=Work.capture(Vector2(800.47,688.47),Vector2.RIGHT,"stone","pickaxe",0,1)
	_check(catalog.configure_starter_collection(raw,resolver).valid,"Configure before invalidation")
	var captured: Dictionary=catalog.capture(intent)
	_check(captured.valid,"Capture private token before catalog invalidation")
	var bad:=raw.duplicate(true);bad.view_contract.clear()
	_check(not catalog.configure_starter_collection(bad,resolver).valid,"Failed reconfiguration refuses and invalidates")
	_check(catalog.family_snapshot().is_empty() and not catalog.capture(intent).valid and not catalog.resolve(0,intent.origin,47,"right",0,"stone").valid,"Invalid catalog cannot use prior collection")
	if captured.valid:
		var gesture: RefCounted=captured.capture
		_check(gesture.resolve(0,intent.origin,47,"right",0,"stone").valid,"Existing capture remains private, not silently retargeted")
		_check(not gesture.configure_starter_collection(bad,resolver).valid,"Failed reconfiguration of captured token invalidates itself")
		_check(gesture.snapshot().is_empty() and not gesture.resolve(0,intent.origin,47,"right",0,"stone").valid,"Invalidated capture cannot resolve stale source")
	var next:=V2.new()
	_check(next.configure_starter_collection(raw,resolver).valid,"Separate catalog before complete-API refusal")
	_check(not next.configure_family(raw,resolver).valid and not next.capture(intent).valid and next.family_snapshot().is_empty(),"Complete API refusal also clears previous partial state")
