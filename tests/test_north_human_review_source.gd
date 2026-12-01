extends SceneTree
## Boundary checks for an isolated source adapter, not an art acceptance test.
const Source=preload("res://tests/north_human_review_source.gd")
const Renderer=preload("res://scripts/semantic_renderer.gd")
const FIXTURE="res://assets/art/action_v6/mining_north_human_pilot02/fixture_pending01.json"
const SHA="8cd00919eb4ecde850a3d6587af11ca6d65dc33735cfef9c1e7cbeadb2d67df2"
var failures: Array[String]=[]
var checks:=0
func _initialize() -> void:call_deferred("run")
func check(value: bool,message: String) -> void:
	checks+=1
	if not value:failures.append(message);push_error(message)
func refused(raw: Dictionary,reason: String) -> void:
	var result: Dictionary=Source.validate_fixture(raw)
	check(not result.get("valid",false) and str(result.get("reason_code","")).begins_with(reason),reason+":"+str(result.get("reason_code","")))
func run() -> void:
	var actual: Dictionary=Source.read(FIXTURE,SHA)
	check(actual.get("valid",false),"Current serialized JSON, including numeric-array registration, must load")
	if not actual.get("valid",false):quit(1);return
	check(actual.samples.size()==5 and actual.equipment_by_key.size()==5 and actual.textures.size()==7,"Five real poses, five used starter bindings, seven PNGs")
	check(not Source.read(FIXTURE,"0".repeat(64)).get("valid",false),"Incorrect fixture bytes refused")
	var raw: Dictionary=actual.fixture.duplicate(true)
	var changed: Dictionary=raw.duplicate(true);changed.direction="right";refused(changed,"only_north_starter")
	changed=raw.duplicate(true);changed.tier="iron";refused(changed,"only_north_starter")
	changed=raw.duplicate(true);changed.duration_seconds=0.42;refused(changed,"invalid_pilot_clock")
	changed=raw.duplicate(true);changed.clip.frames.pop_back();refused(changed,"five_authored_keys_required")
	changed=raw.duplicate(true);changed.clip.frames[1].start_phase=0.11/0.475;refused(changed,"invalid_key_clock")
	changed=raw.duplicate(true);changed.clip.frames[0].palm_provenance.erase("basis");refused(changed,"explicit_palm_evidence_required")
	changed=raw.duplicate(true);changed.source_hashes[changed.clip.frames[0].layers[0].path]="0".repeat(64);refused(changed,"source_hash_mismatch")
	changed=raw.duplicate(true);changed.clip.contact_native=[32,16];refused(changed,"invalid_native_composition:noncanonical_contact")
	changed=raw.duplicate(true);changed.equipment.north_load.rect=[240,0,48,64];refused(changed,"tool_rect_outside_png")
	changed=raw.duplicate(true);changed.equipment.north_load.dataset_id="other_tool";refused(changed,"invalid_projection")
	changed=raw.duplicate(true);changed.clip.frames[0].sockets.secondary_active=true;changed.clip.frames[0].sockets.secondary_hand=[10,10];refused(changed,"invalid_native_composition:detached_grip")
	# Measure both inferred anchors without making an observed-palm/art claim.
	var anchor_observations: Array[Dictionary]=[]
	for index: int in 5:
		var sample: Dictionary=actual.samples[index].duplicate(true);sample.sockets.secondary_active=true
		for feet: Vector2 in [Vector2.ZERO,Vector2(800.47,688.47)]:
			var prepared: Dictionary=Renderer.prepare(sample,actual.equipment_by_key[index],feet,47)
			check(prepared.get("valid",false),"Both inferred anchors remain coupled without scaling/deforming tool: key"+str(index)+" at"+str(feet))
			anchor_observations.append({"key":index,"feet":[feet.x,feet.y],"valid":prepared.get("valid",false),"primary_error":prepared.get("primary_error",-1),"secondary_error":prepared.get("secondary_error",-1),"observed_palms":false})
	var report: Dictionary={"scope":"Source/registration/scope/timing/hash and inferred-anchor boundary checks. Not artistic, anatomical or Main acceptance.","fixture_sha256":SHA,"checks":checks,"failures":failures,"anchors":anchor_observations,"publication":false}
	var path:="res://test-results/north_human_source01.json"
	if FileAccess.file_exists(path):push_error("Fresh source test output required");quit(1);return
	var file:=FileAccess.open(path,FileAccess.WRITE);file.store_string(JSON.stringify(report,"  ")+"\n");file.close()
	print(JSON.stringify({"checks":checks,"failures":failures,"publication":false}));quit(0 if failures.is_empty() else 1)
