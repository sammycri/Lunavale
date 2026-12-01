extends SceneTree
## Reject broken isolated candidates; not a family or art acceptance test.
const Source=preload("res://tests/mining_direction_review_source.gd")
const SOUTH="res://assets/art/action_v6/mining_south_projection01/fixture_pending01.json"
const SHA="f18c4dfdbd7d302f9507e5b08367f5b71565f57bada4d54b4e85400eacfa8734"
var checks:=0
var failures: Array[String]=[]
func _initialize() -> void:call_deferred("run")
func check(ok: bool,message: String) -> void:
	checks+=1
	if not ok:failures.append(message);push_error(message)
func refused(raw: Dictionary,reason: String) -> void:
	var result: Dictionary=Source.validate_fixture(raw)
	check(not result.get("valid",false) and str(result.get("reason_code","")).begins_with(reason),reason+":"+str(result.get("reason_code","")))
func run() -> void:
	var result: Dictionary=Source.read(SOUTH,SHA)
	check(result.get("valid",false),"Literal serialized S must load")
	if not result.get("valid",false):quit(1);return
	check(result.key_starts==[0.0,0.15,0.19,0.23,0.4] and result.contact_seconds==0.19,"S timing must not inherit N")
	check(result.samples.size()==5 and result.textures.size()==8,"Five S poses and eight unique source PNGs")
	check(not Source.read(SOUTH,"0".repeat(64)).get("valid",false),"Wrong fixture bytes refused")
	var raw: Dictionary=result.fixture
	var changed: Dictionary=raw.duplicate(true);changed.tier="iron";refused(changed,"one_starter_direction_required")
	changed=raw.duplicate(true);changed.duration_seconds=0.42;refused(changed,"invalid_pilot_identity_or_clock")
	changed=raw.duplicate(true);changed.contact_seconds=0.14;refused(changed,"invalid_pilot_identity_or_clock")
	changed=raw.duplicate(true);changed.clip.frames.pop_back();refused(changed,"five_authored_keys_required")
	changed=raw.duplicate(true);changed.clip.frames[1].start_phase=0.1/0.475;refused(changed,"invalid_key_clock")
	changed=raw.duplicate(true);changed.clip.frames[0].palm_provenance={};refused(changed,"explicit_palm_evidence_required")
	changed=raw.duplicate(true);changed.clip.frames[0].sockets.secondary_hand=[0,0];refused(changed,"invalid_native_composition:detached_grip")
	changed=raw.duplicate(true);changed.clip.contact_native=[32,16];refused(changed,"invalid_native_composition:noncanonical_contact")
	changed=raw.duplicate(true);changed.equipment.south_load.rect=[200,0,40,56];refused(changed,"tool_rect_outside_png")
	changed=raw.duplicate(true);changed.source_hashes[changed.idle_path]="0".repeat(64);refused(changed,"source_hash_mismatch")
	var north: Dictionary=Source.read("res://assets/art/action_v6/mining_north_human_pilot02/fixture_pending01.json","8cd00919eb4ecde850a3d6587af11ca6d65dc33735cfef9c1e7cbeadb2d67df2")
	check(north.get("valid",false) and north.contact_seconds==0.14 and north.key_starts==[0.0,0.1,0.14,0.18,0.4],"N literal source preserves its own timing")
	var report: Dictionary={"checks":checks,"failures":failures,"fixture_sha256":SHA,"reader_sha256":FileAccess.get_sha256("res://tests/mining_direction_review_source.gd"),"scope":"Source reader runtime boundaries for isolated N and S; no art or family approval","publication":false}
	var path:="res://test-results/mining_direction_source01.json"
	if FileAccess.file_exists(path):push_error("Fresh output required");quit(1);return
	var file:=FileAccess.open(path,FileAccess.WRITE);file.store_string(JSON.stringify(report,"  ")+"\n");file.close()
	print(JSON.stringify(report));quit(0 if failures.is_empty() else 1)
