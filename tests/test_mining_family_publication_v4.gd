extends SceneTree
## V4 successor; both original publication tests remain immutable.
## V4 is an assembled bundle, not a legacy capture(intent) profile.
## All old pointer negatives retained; no pending profile is promoted by this test.
const Catalog=preload("res://scripts/mining_family_catalog.gd")
const Family=preload("res://scripts/review/mining_family.gd")
const FamilyV3=preload("res://scripts/review/mining_family_v3.gd")
const Work=preload("res://scripts/work_intent.gd")
const FrameBundle=preload("res://scripts/mining_frame_bundle.gd")
const FrameFamily=preload("res://scripts/mining_frame_family.gd")
const Grid=preload("res://scripts/world_grid.gd")
const LEGACY_FIXTURES := [
	["res://assets/art/action_v6/mining_family01/profile_approved04.json", "ee822a15d54cf01e30424a75c871c98a262233eed058a566d5e9289af9732b55"],
	["res://assets/art/action_v6/mining_lunavale_family02/full_approved01/profile_approved01.json", "fca2d75ca6387a7f968bec3388907cdaf00d1b24a3a83be9cc3dcb16c85682ae"]
]
var report: Dictionary={"schema_version":1,"branches":[],"profiles":[],"limitations":["Publication/capture contract only; no claim of visual quality, mining surface hit, or live input coverage."]}
var images: Dictionary={}
var checks:=0
var failures: Array[String]=[]
func _initialize() -> void: _run.call_deferred()
func _check(ok: bool, message: String) -> void:
	checks+=1
	if not ok: failures.append(message);push_error(message)
func _texture(path: String) -> Texture2D:
	# Literal development PNG reader; no import/editor side effects.
	var image:=Image.new()
	if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK: return null
	return ImageTexture.create_from_image(image)
func _disabled() -> Dictionary:
	return {"schema_version":1,"enabled":false,"family_id":"","profile_path":"","profile_sha256":""}
func _run() -> void:
	var game := root.get_node_or_null("Game")
	if game != null:
		game.set("save_override","user://publication_v4_isolated_never_written.json")
		game.set_process(false)
	var disabled:=Catalog.read_pointer(_disabled(),_texture)
	_check(disabled.valid and not disabled.enabled and disabled.family==null,"Disabled pointer publishes no direction/tier")
	for invalid: Variant in [null,true,false,1.5,"1",{},[]]:
		var bad:=_disabled();bad.schema_version=invalid
		_check(not Catalog.read_pointer(bad,_texture).valid,"Schema version must be the numeric version1")
	for field: String in ["family_id","profile_path","profile_sha256"]:
		var partial:=_disabled();partial[field]="unexpected"
		_check(Catalog.read_pointer(partial,_texture).reason_code=="partial_disabled_pointer","Disabled pointer refuses partial "+field)
	for invalid: Variant in [null,0,1,"true",{},[]]:
		var bad:=_disabled();bad.enabled=invalid
		_check(not Catalog.read_pointer(bad,_texture).valid,"Enabled field must be boolean")
	var wrong:=_disabled();wrong.enabled=true;wrong.family_id="wrong-family"
	wrong.profile_path="res://assets/art/action_v6/../action_v6/mining_publication.json";wrong.profile_sha256="0".repeat(64)
	_check(Catalog.read_pointer(wrong,_texture).reason_code=="invalid_publication_reference","Traversal cannot select a profile")
	wrong.profile_path="res://assets/art/action_v6/missing-family.json"
	_check(Catalog.read_pointer(wrong,_texture).reason_code=="missing_publication_profile","Missing selected profile fails closed")
	wrong.profile_path=Catalog.PATH
	_check(Catalog.read_pointer(wrong,_texture).reason_code=="publication_profile_hash_mismatch","Selected profile hash is mandatory")
	wrong.profile_sha256=FileAccess.get_sha256(Catalog.PATH)
	_check(Catalog.read_pointer(wrong,_texture).reason_code=="publication_family_mismatch","A JSON with a different identity cannot publish")
	var loaded:=Catalog.load_production(_texture)
	_check(loaded.valid,"Actual production pointer passes its whole-family gate: "+str(loaded.reason_code))
	if loaded.valid and loaded.enabled:
		_validate_enabled(loaded)
	else:
		_check(loaded.family==null,"Unpublished candidate never leaks a partial family")
	# Exact optional pointer preflight, identity read from the pinned profile.
	var options: Dictionary={}
	for argument: String in OS.get_cmdline_user_args():
		var key: String=argument.get_slice("=",0)
		if not "=" in argument or key not in ["--candidate-profile","--candidate-profile-sha"] or options.has(key):_check(false,"Only one exact optional candidate profile/SHA pair allowed");continue
		options[key]=argument.substr(key.length()+1)
	if not options.is_empty():
		_check(options.size()==2,"Both optional candidate path and SHA required")
		if options.size()==2:
			var path: String=options["--candidate-profile"]
			var digest: String=options["--candidate-profile-sha"]
			var candidate_raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
			_check(candidate_raw is Dictionary and FileAccess.get_sha256(path)==digest,"Optional candidate bytes must match explicit pin")
			if candidate_raw is Dictionary and FileAccess.get_sha256(path)==digest:
				var candidate: Dictionary=Catalog.read_pointer({"schema_version":1,"enabled":true,"family_id":candidate_raw.get("family_id",""),"profile_path":path,"profile_sha256":digest},_texture)
				_check(candidate.valid and candidate.enabled,"Exact candidate pointer passes publication gate:"+str(candidate.reason_code))
				if candidate.valid and candidate.enabled:_validate_enabled(candidate)
	_validate_legacy_fixtures()
	report.merge({"checks":checks,"failures":failures,"production_enabled":loaded.get("enabled",false),"production_profile":loaded.get("profile_path",""),"production_sha256":loaded.get("profile_sha256","")})
	print("MINING_PUBLICATION_V4_REPORT="+JSON.stringify(report))
	print("%s: %d atomic-publication checks; %d failures; production enabled=%s"%["PASS" if failures.is_empty() else "FAIL",checks,failures.size(),str(loaded.get("enabled",false))])
	quit(0 if failures.is_empty() else 1)

func _validate_legacy(loaded: Dictionary) -> void:
	var raw: Dictionary=loaded.family.family_snapshot()
	var expected_reader: Script
	var approved: Dictionary={"valid":false}
	if raw.get("schema_version")==1 and not raw.has("reader_id"):
		expected_reader=Family;approved=Family.publication_gate(raw,_texture)
	elif raw.get("schema_version")==3 and raw.get("schema")=="mining_family_sources_v3" and raw.get("reader_id")=="mining_family_v3":
		expected_reader=FamilyV3;approved=FamilyV3.publication_gate_v3(raw,_texture)
	else:
		_check(false,"Selected profile uses an explicit supported schema/reader");return
	_check(loaded.family.get_script()==expected_reader,"Catalog dispatch selects exact v1/v3 reader")
	_check(approved.get("valid",false),"Selected schema profile and real sources have complete publication approval")
	var independently_configured: RefCounted=expected_reader.new()
	var verified: Dictionary=independently_configured.configure_family(raw,_texture,true)
	_check(verified.get("valid",false),"Selected reader independently configures approved=true")
	for direction: int in range(8):
		for tier: int in range(4):
			var intent:=Work.capture(Vector2(800.25,688.25),Work.DIRECTIONS[direction],"mine","pickaxe",tier,1)
			var captured: Dictionary=loaded.family.capture(intent)
			_check(captured.valid,"Complete family captures "+Family.DIRECTIONS[direction]+" tier "+str(tier))
			if captured.valid:
				_check(captured.capture.snapshot().intent.tier==tier,"Complete family retains captured tier")


func _validate_enabled(loaded: Dictionary) -> void:
	# Read the selected, already pinned manifest. V4 family_snapshot() exposes
	# its base profile and cannot distinguish the whole assembled publication.
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(loaded.profile_path))
	_check(raw is Dictionary,"Selected publication remains a JSON object")
	if not raw is Dictionary: return
	report.profiles.append({"path":loaded.profile_path,"sha256":loaded.profile_sha256,
		"schema_version":raw.get("schema_version"),"family_id":loaded.family_id})
	if raw.get("schema_version")==4 and raw.get("schema")=="mining_frame_bundle":
		_validate_v4(loaded,raw)
	else:
		_validate_legacy(loaded)

func _validate_legacy_fixtures() -> void:
	for fixture: Array in LEGACY_FIXTURES:
		var path: String=fixture[0]
		var digest: String=fixture[1]
		_check(FileAccess.get_sha256(path)==digest,"Immutable legacy fixture pin: "+path)
		if FileAccess.get_sha256(path)!=digest: continue
		var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
		_check(raw is Dictionary,"Legacy compatibility fixture parses")
		if not raw is Dictionary: continue
		var legacy: Dictionary=Catalog.read_pointer({"schema_version":1,"enabled":true,"family_id":raw.family_id,
			"profile_path":path,"profile_sha256":digest},_texture)
		_check(legacy.valid and legacy.enabled,"Legacy approved profile still publishes: "+path)
		if legacy.valid and legacy.enabled: _validate_enabled(legacy)

func _validate_v4(loaded: Dictionary, raw: Dictionary) -> void:
	_check(loaded.family.get_script()==FrameFamily,"V4 dispatch uses the exact frame-family reader")
	_check(loaded.get("frame_bundle") is Dictionary,"V4 exposes its atomic geometry/contact bundle")
	if not loaded.get("frame_bundle") is Dictionary: return
	_check(loaded.frame_bundle.get("contact") is RefCounted,"Published V4 has a contact resolver")
	for key: String in ["copper/1x1","copper/2x2"]:
		_check(loaded.frame_bundle.get("variants",{}).has(key),"V4 has mandatory surface "+key)
	# Fresh independent construction verifies the reader contract; the loop below
	# independently inspects public captures instead of trusting _complete_family.
	var rebuilt: Dictionary=FrameBundle.load_manifest(raw.duplicate(true),_texture)
	_check(rebuilt.get("valid",false),"V4 manifest independently assembles as approved: "+str(rebuilt.get("reason_code")))
	if not rebuilt.get("valid",false): return
	_check(rebuilt.family!=loaded.family,"Independent V4 assembly owns another family instance")
	_check(rebuilt.family.family_snapshot()==loaded.family.family_snapshot(),"Independent/selected V4 base profile agrees")
	_validate_v4_rejections(raw)
	var coverage: Dictionary={}
	for index: int in range(8):
		var direction: String=Family.DIRECTIONS[index]
		# Fractional world origin differs from the bundle's internal coverage gate.
		# E also covers all three authored bands within the same tile row.
		var rows: Array=[680.25,688.25,696.25] if direction=="right" else [688.25]
		for y: float in rows:
			for tier: int in range(4):
				var intent:=Work.capture(Vector2(800.25,y),Work.DIRECTIONS[index],"mine","pickaxe",tier,71)
				_check(not intent.is_empty() and Work.validate(intent),"Explicit valid fixture intent")
				_check(loaded.family.capture(intent).get("reason_code")=="frame_branch_required","V4 refuses ambiguous legacy capture")
				var cell: Vector2i=intent.cell
				var target: Dictionary={"resource_id":"publication-v4-probe","resource_position":Grid.center(cell),
					"footprint":Rect2i(cell,Vector2i.ONE),"cell":cell}
				for admitted: bool in [false,true]:
					var key: String="%s/%d/%s"%[direction,tier,"admitted" if admitted else "free"]
					coverage[key]=true
					_check_branch(loaded.family,rebuilt.family,intent,direction,admitted,target)
	_check(coverage.size()==64,"Independent V4 coverage is eight directions x four tiers x two branches")
	report["v4_unique_direction_tier_branches"]=coverage.size()

func _validate_v4_rejections(raw: Dictionary) -> void:
	# These are in-memory copies; no pointer/profile/source is rewritten.
	var bad: Dictionary=raw.duplicate(true)
	bad.review_status="pending"
	_expect_v4_rejected(bad,"Pending whole bundle cannot publish")
	bad=raw.duplicate(true);bad.schema_version=3
	_expect_v4_rejected(bad,"V4 shape cannot masquerade as another schema")
	bad=raw.duplicate(true);bad.family_id="unrelated-family"
	_expect_v4_rejected(bad,"Bundle identity must match its signed base profile")
	for direction: String in ["right","left","up_left","up_right"]:
		bad=raw.duplicate(true);bad.directions.erase(direction)
		_expect_v4_rejected(bad,"Missing direction extension refuses whole publication: "+direction)
		bad=raw.duplicate(true);bad.directions[direction].sha256="0".repeat(64)
		_expect_v4_rejected(bad,"Changed extension hash refuses whole publication: "+direction)
	for key: String in ["profile","heads","surfaces"]:
		bad=raw.duplicate(true);bad[key].sha256="0".repeat(64)
		_expect_v4_rejected(bad,"Changed dependency hash refuses whole publication: "+key)

func _expect_v4_rejected(raw: Dictionary, label: String) -> void:
	var result: Dictionary=FrameBundle.load_manifest(raw,_texture)
	_check(not result.get("valid",false) and result.get("family")==null,label)

func _check_branch(selected: RefCounted, independent: RefCounted, intent: Dictionary,
	direction: String, admitted: bool, target: Dictionary) -> void:
	var label: String="%s tier %d %s y%.2f"%[direction,intent.tier,"admitted" if admitted else "free",intent.origin.y]
	var footprint: Vector2i=Vector2i.ONE if admitted else Vector2i.ZERO
	var argument: Dictionary=target.duplicate(true) if admitted else {}
	var captured: Dictionary=selected.capture_branch(intent,admitted,footprint,argument)
	var second: Dictionary=independent.capture_branch(intent,admitted,footprint,argument)
	_check(captured.get("valid",false) and second.get("valid",false),label+" captures both assemblies")
	if not captured.get("valid",false) or not second.get("valid",false): return
	var action: RefCounted=captured.capture
	var other: RefCounted=second.capture
	var snapshot: Dictionary=action.snapshot()
	_check(snapshot.get("intent")==intent and snapshot.get("direction")==direction,label+" preserves immutable intent and heading")
	_check(snapshot.get("family_id")==independent.family_snapshot().family_id,label+" retains family identity")
	var at_contact: float=action.contact_seconds()
	_check(at_contact>0.0 and at_contact<action.duration_seconds(),label+" has bounded contact time")
	var times: Array=[0.0,at_contact-0.001,at_contact,at_contact+0.001,action.duration_seconds()]
	var contact_frame: Dictionary={}
	var command_count:=0
	for age: float in times:
		var phase: float=action.phase_for_elapsed(age)
		var rendered: Dictionary=action.resolve(phase,intent.origin,47.0,direction,intent.tier,intent.region)
		var again: Dictionary=other.resolve(other.phase_for_elapsed(age),intent.origin,47.0,direction,intent.tier,intent.region)
		_check(rendered.get("valid",false) and again.get("valid",false),label+" resolves age "+str(age))
		if not rendered.get("valid",false) or not again.get("valid",false): continue
		_check(rendered.prepared==again.prepared,label+" independently assembled commands match at "+str(age))
		var commands: Array=rendered.prepared.get("commands",[])
		_check(not commands.is_empty(),label+" has drawable commands at "+str(age))
		if age==at_contact:
			contact_frame=rendered.prepared
			command_count=commands.size()
	if contact_frame.is_empty(): return
	_check(contact_frame.start_ms==roundi(at_contact*1000.0),label+" selects exact contact frame")
	var head: Dictionary=contact_frame.get("contact_head",action.contact_head())
	_check(head.is_empty()!=admitted,label+" attaches a contact head only to admitted branch")
	var metal_pixels:=0
	if admitted and not head.is_empty():
		var def: Dictionary=head.definition
		var matched:=false
		for row: Dictionary in contact_frame.commands:
			if row.kind=="equipment" and row.depth==head.expected_depth and row.path==def.source \
				and row.source==def.command_source and row.destination==def.command_destination \
				and row.rotation==def.rotation and row.factor==def.factor:
				matched=true
		_check(matched,label+" contact definition is an actually drawn equipment command")
		metal_pixels=_count_visible_metal(def)
		_check(metal_pixels>0,label+" contact head contains actual opaque metal pixels")
	# Public snapshots and caller-owned target dictionaries must not retarget or
	# change the tier after admission. This verifies values, not private members.
	var before: Dictionary=action.resolve(action.phase_for_elapsed(at_contact),intent.origin,47.0,direction,intent.tier,intent.region)
	snapshot.intent.tier=99
	argument["cell"]=Vector2i(-999,-999)
	var after: Dictionary=action.resolve(action.phase_for_elapsed(at_contact),intent.origin,47.0,direction,intent.tier,intent.region)
	_check(before==after,label+" snapshots/target mutations cannot alter admitted action")
	_check(not action.resolve(0.5,intent.origin,47.0,direction,(int(intent.tier)+1)%4,intent.region).get("valid",false),label+" rejects changed tier")
	_check(not action.resolve(0.5,intent.origin+Vector2(1,0),47.0,direction,intent.tier,intent.region).get("valid",false),label+" rejects moved actor")
	_check(not action.resolve(0.5,intent.origin,47.0,direction,intent.tier,"other-region").get("valid",false),label+" rejects changed region")
	report.branches.append({"direction":direction,"tier":intent.tier,"admitted":admitted,
		"origin":[intent.origin.x,intent.origin.y],"contact_ms":roundi(at_contact*1000.0),
		"commands":command_count,"head_metal_pixels":metal_pixels,"sampled_times":times})

func _count_visible_metal(definition: Dictionary) -> int:
	var path: String=definition.get("source","")
	if not images.has(path):
		var image:=Image.new()
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK: return 0
		image.convert(Image.FORMAT_RGBA8)
		images[path]=image
	var image: Image=images[path]
	var region:=Rect2i(definition.head_region)
	if not Rect2i(Vector2i.ZERO,image.get_size()).encloses(region): return 0
	var result:=0
	for y: int in range(region.position.y,region.end.y):
		for x: int in range(region.position.x,region.end.x):
			var pixel:=image.get_pixel(x,y)
			if pixel.a>0.0 and int(pixel.to_rgba32()) in definition.metal_rgba32: result+=1
	return result
