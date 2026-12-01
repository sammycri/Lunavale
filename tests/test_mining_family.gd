extends SceneTree
## Structural/clock/snapshot checks with an explicitly synthetic8x4 fixture.
const Family=preload("res://scripts/review/mining_family.gd")
const Fixture=preload("res://tests/mining_family_fixture.gd")
const Work=preload("res://scripts/work_intent.gd")
const Actions=preload("res://scripts/action_definitions.gd")
var textures: Dictionary={}
var failures: Array[String]=[]
var checks:=0
var samples: Array[Dictionary]=[]
var output_root:="res://test-results/mining_family_logic"
func _initialize() -> void: _run.call_deferred()
func _check(ok: bool, message: String) -> void:
	checks+=1
	if not ok: failures.append(message);push_error(message)
func _texture(path: String) -> Texture2D:
	if not textures.has(path): textures[path]=load(path)
	return textures[path] as Texture2D
func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--evidence-root="): output_root=argument.trim_prefix("--evidence-root=")
	var raw:=Fixture.build()
	_check(Family.validate_profile(raw,Callable(self,"_texture")).valid,"Complete synthetic8x4 family passes structural validation only")
	var decoded: Variant=JSON.parse_string(JSON.stringify(raw))
	_check(decoded is Dictionary and Family.validate_profile(decoded,Callable(self,"_texture")).valid,"Real JSON numeric/phase roundtrip accepts integral values without truncation")
	_check(not Family.publication_gate(raw,Callable(self,"_texture")).valid,"Pending family cannot pass publication gate")
	var approved:=_declared_approved(raw)
	_check(Family.publication_gate(approved,Callable(self,"_texture")).valid,"All32 declared-approved fixture entries satisfy structure, not artistic approval")
	approved.equipment.lunar.up_canonical_east.review_status="pending"
	_check(not Family.publication_gate(approved,Callable(self,"_texture")).valid,"One pending tier/view blocks the entire publication declaration")
	var catalog:=Family.new()
	_check(catalog.configure_family(raw,Callable(self,"_texture")).valid,"Configure retained complete family once")
	_check(not catalog.configure_family(raw,Callable(self,"_texture")).valid,"Configured family token cannot be replaced")
	var snapshot:=catalog.family_snapshot();snapshot.directions.clear()
	_check(catalog.family_snapshot().directions.size()==8,"Outward family snapshot has no mutable alias")
	_check(catalog.family_snapshot().source_pixel_hashes.size()==raw.source_hashes.size(),"Every retained source has its mandatory canonical RGBA8 index")
	for direction_index: int in range(8):
		for tier: int in range(4): _capture_and_clock(catalog,direction_index,tier)
	_rejections()
	var hidden:=Fixture.build()
	hidden.directions.up.clip.frames[4].tool.visible=false
	hidden.directions.up.clip.frames[4].tool.visibility_reason="authored_occluded"
	_check(Family.validate_profile(hidden,Callable(self,"_texture")).valid,"Fixed authored occlusion retains source/metadata and is permitted")
	_check(Actions.duration("pickaxe")==0.42 and Actions.contact_time("pickaxe")==0.21,"Normal420/210 clock is unchanged by a review family")
	DirAccess.make_dir_recursive_absolute(output_root)
	var file:=FileAccess.open(output_root+"/report.json",FileAccess.WRITE)
	if file: file.store_string(JSON.stringify({"checks":checks,"failures":failures,"samples":samples,"scope":"Synthetic logical8views/4tiers, repeated idle bodies/shared starter PNG. Declared-approved local copies test structural gate only and never approve or publish artwork. Expected clock is literal policy/tick over rate; no engine run of real art is implied."},"\t"));file.close()
	else: _check(false,"Write family logical report")
	print("%s: %d mining-family logical checks; %d failures; artistic acceptance excluded"%["PASS" if failures.is_empty() else "FAIL",checks,failures.size()])
	quit(0 if failures.is_empty() else 1)

func _capture_and_clock(catalog: RefCounted, direction_index: int, tier: int) -> void:
	var direction: String=Family.DIRECTIONS[direction_index]
	var southern: bool=direction in ["down_right","down","down_left"]
	var start1: float=0.150 if southern else 0.100
	var contact: float=0.190 if southern else 0.140
	var start3: float=0.230 if southern else 0.180
	var origin:=Vector2(800.47,688.75)
	var intent:=Work.capture(origin,Work.DIRECTIONS[direction_index],"stone","pickaxe",tier,1)
	var captured: Dictionary=catalog.capture(intent)
	_check(captured.valid,"Capture immutable direction/tier: "+direction+str(tier))
	if not captured.valid: return
	var gesture: RefCounted=captured.capture
	var before: Dictionary=gesture.snapshot()
	var outward: Dictionary=gesture.snapshot();outward.clip.frames[0].tool.origin=[0,0];outward.intent.origin=Vector2.ZERO
	outward.source_pixel_hashes.clear()
	_check(gesture.snapshot()==before,"Outward action capture has no mutable alias")
	_check(before.source_pixel_hashes.size()==before.source_hashes.size(),"Action retains pixel identities for exactly its captured body/tool sources")
	_check(gesture.contact_seconds()==contact and gesture.duration_seconds()==0.475,"Direction clock is explicit, including southern190ms")
	for rate: int in [30,60,144]:
		for tick: int in range(ceili(0.5*float(rate))+1):
			var elapsed: float=float(tick)/float(rate)
			var expected: int=0 if elapsed<start1 else 1 if elapsed<contact else 2 if elapsed<start3 else 3 if elapsed<0.400 else 4
			_check(gesture.key_for_elapsed(elapsed)==expected,"Independent integer-rate key policy: "+direction+" "+str(rate))
	for boundary: float in [start1,contact,start3,0.400,0.475]:
		_check(gesture.snap_elapsed(boundary-0.0000000005)==boundary and gesture.snap_elapsed(boundary+0.0000000005)==boundary,"At most1ns boundary normalization")
		_check(gesture.snap_elapsed(boundary-0.000001)==boundary-0.000001,"1us-before cannot be advanced")
	for index: int in range(5):
		var elapsed: float=[0.0,start1,contact,start3,0.400][index]
		var resolved: Dictionary=gesture.resolve(gesture.phase_for_elapsed(elapsed),origin,47,direction,tier,"stone")
		_check(resolved.get("valid",false) and int(resolved.sample.frame)==index,"Captured renderer sample follows each exact literal key")
		if resolved.get("valid",false): samples.append({"direction":direction,"tier":tier,"key":index,"contact_seconds":contact,"primary_error":resolved.prepared.primary_error,"secondary_error":resolved.prepared.secondary_error,"secondary_hand_active":resolved.sample.sockets.secondary_active})
	_check(not gesture.resolve(0,origin,47,direction,(tier+1)%4,"stone").valid,"Tier swap cannot replace active source")
	_check(not gesture.resolve(0,origin+Vector2(1,0),47,direction,tier,"stone").valid,"Actor movement invalidates frozen work origin")
	_check(not gesture.resolve(0,origin,47,direction,tier,"town").valid,"Region change invalidates frozen work context")
	_check(not gesture.resolve(0,origin,56,direction,tier,"stone").valid,"Gameplay capture stays47px")
	_check(gesture.snapshot()==before,"Clock/resolution does not mutate the captured values")

func _declared_approved(raw: Dictionary) -> Dictionary:
	var copy:=raw.duplicate(true);copy.review_status="approved"
	for direction: String in copy.directions: copy.directions[direction].clip.review_status="approved"
	for tier: String in copy.equipment:
		for view: Dictionary in copy.equipment[tier].values(): view.review_status="approved"
	return copy
func _rejections() -> void:
	var cases: Array[Dictionary]=[]
	var bad:=Fixture.build();bad.directions.erase("up");cases.append(bad)
	bad=Fixture.build();bad.directions.extra=bad.directions.up.duplicate(true);cases.append(bad)
	bad=Fixture.build();bad.equipment.erase("lunar");cases.append(bad)
	bad=Fixture.build();bad.equipment.lunar.erase("up_canonical_east");cases.append(bad)
	bad=Fixture.build();bad.directions.down.contact_seconds=0.140;cases.append(bad)
	bad=Fixture.build();bad.directions.down_right.contact_seconds=0.140;cases.append(bad)
	bad=Fixture.build();bad.directions.up_right.contact_seconds=0.190;cases.append(bad)
	bad=Fixture.build();bad.directions.up.clip.frames[1].start_phase=0.1;cases.append(bad)
	bad=Fixture.build();bad.directions.up.clip.frames[2].tool.view_id="right_canonical_east";cases.append(bad)
	bad=Fixture.build();bad.directions.up.clip.frames[4].tool.visible=false;cases.append(bad)
	bad=Fixture.build();bad.directions.up.clip.frames[4].tool.visible=false;bad.directions.up.clip.frames[4].tool.visibility_reason="dynamic_target";cases.append(bad)
	bad=Fixture.build();bad.directions.up.clip.frames[4].tool.visible=0;cases.append(bad)
	bad=Fixture.build();bad.equipment.iron.up_canonical_east.grip_primary=[14,33];cases.append(bad)
	bad=Fixture.build();bad.equipment.copper.up_canonical_east.dataset_id="other";cases.append(bad)
	bad=Fixture.build();bad.equipment.lunar.up_canonical_east.rect[2]=41;cases.append(bad)
	bad=Fixture.build();bad.source_hashes[Fixture.TOOL]="0".repeat(64);cases.append(bad)
	bad=Fixture.build();bad.source_hashes.erase(Fixture.TOOL);cases.append(bad)
	bad=Fixture.build();bad.source_hashes["res://assets/art/unused.png"]="0".repeat(64);cases.append(bad)
	bad=Fixture.build();bad.erase("source_pixel_hashes");cases.append(bad)
	bad=Fixture.build();bad.source_pixel_hashes.erase(Fixture.TOOL);cases.append(bad)
	bad=Fixture.build();bad.source_pixel_hashes["res://assets/art/unused.png"]="0".repeat(64);cases.append(bad)
	bad=Fixture.build();bad.source_pixel_hashes[Fixture.TOOL]="0".repeat(64);cases.append(bad)
	bad=Fixture.build();bad.source_pixel_hashes[Fixture.TOOL]="x".repeat(64);cases.append(bad)
	bad=Fixture.build();bad.source_pixel_hashes["res://assets/art/replaced.png"]=bad.source_pixel_hashes[Fixture.TOOL];bad.source_pixel_hashes.erase(Fixture.TOOL);cases.append(bad)
	bad=Fixture.build();bad.directions.right.clip.frames[0].sockets.primary_hand=[0,0];cases.append(bad)
	bad=Fixture.build();bad.directions.right.clip.frames[0].tool.rotation=NAN;cases.append(bad)
	bad=Fixture.build();bad.payload=Callable(self,"_texture");cases.append(bad)
	for index: int in range(cases.size()): _check(not Family.validate_profile(cases[index],Callable(self,"_texture")).valid,"Invalid/incomplete family fails closed: "+str(index))
