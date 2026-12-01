extends SceneTree
## Regression for the original run-as-dash defect. Reads the normal production
## merge, not a candidate injected by a test, and verifies immutable provenance.
## Explicit successor: complete64 run-stop publication replaces absence checks.
const Transitions=preload("res://scripts/actor_transitions.gd")
const STOP_PREFIXES={"right":"run_stop","down":"run_stop_s","up":"run_stop_n","up_right":"run_stop_ne","up_left":"run_stop_nw","left":"run_stop_w","down_right":"run_stop_se","down_left":"run_stop_sw"}
const Motion=preload("res://scripts/actor_motion_catalog.gd")
var checks:=0
var failures: Array[String]=[]

func _check(value: bool,message: String) -> void:
	checks+=1
	if not value:failures.append(message);push_error(message)

func _same_neutral(a: Dictionary,b: Dictionary,actor: Dictionary) -> bool:
	# The reviewed neutral may be a lossless copy in another PNG/atlas cell.
	# Compare actual visible pixels and registration, rather than file names.
	for key: String in ["pivot","registration_offset"]:
		var fallback: Array=actor.get("pivot",[32,60]) if key=="pivot" else [0,0]
		if a.get(key,fallback)!=b.get(key,fallback):return false
	var ar: Array=a.rect;var br: Array=b.rect
	var at: Texture2D=load(str(a.path));var bt: Texture2D=load(str(b.path))
	if at==null or bt==null:return false
	var ai:=at.get_image().get_region(Rect2i(ar[0],ar[1],ar[2],ar[3]))
	var bi:=bt.get_image().get_region(Rect2i(br[0],br[1],br[2],br[3]))
	if ai.get_size()!=bi.get_size():return false
	for y: int in ai.get_height():
		for x: int in ai.get_width():
			var ap:=ai.get_pixel(x,y);var bp:=bi.get_pixel(x,y)
			if ap.a!=bp.a or (ap.a>0 and ap!=bp):return false
	return true

func _single_frame_coverage(raw: Variant,expected: int) -> bool:
	# JSON numbers can decode as float: compare type/domain/cardinality/value,
	# not Array equality against a constructed Array[int]. Bool is excluded.
	if expected<0 or expected>7 or not raw is Array or raw.size()!=1:return false
	var item: Variant=raw[0]
	if typeof(item) not in [TYPE_INT,TYPE_FLOAT]:return false
	var number: float=float(item)
	return is_finite(number) and number==floorf(number) and number==float(expected)

func _initialize() -> void:
	_check(_single_frame_coverage([0],0) and _single_frame_coverage([0.0],0) and _single_frame_coverage([7],7) and _single_frame_coverage([7.0],7),"Integer and JSON float numeric coverage preserve exact legal indices")
	for malformed: Variant in [[],[0,0],[0.5],[-1],[8],[NAN],[INF],[true],["0"],"0",{"0":0},null]:
		_check(not _single_frame_coverage(malformed,0),"Malformed/nonfinite/nonintegral/boolean coverage refuses explicitly: "+str(malformed))
	_check(not _single_frame_coverage([8],8),"Coverage outside the eight-frame domain refuses")
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(Motion.PRODUCTION_PATH))
	_check(raw is Dictionary,"Normal production overlay is saved JSON")
	if not raw is Dictionary:quit(1);return
	var manifest: Dictionary=raw
	_check(manifest.get("schema_version",0)==1,"Production schema is explicit")
	var published: Array=manifest.actors.hero.states.keys();published.sort()
	var expected: Array=["dash","run"]
	for direction: String in Motion.DIRECTIONS:
		for frame: int in range(8):expected.append(str(STOP_PREFIXES[direction])+str(frame))
	expected.sort()
	_check(published==expected and published.size()==66,"Exactly complete dash/run clothing plus64 named stops are published; partial tools/extra states remain absent")
	_check(manifest.actors.hero.states.run.keys()==["down"] and manifest.actors.hero.states.run.down.frames.size()==8,"Clothing patch contains all eight approved south run frames")
	Motion.reload()
	var actor:=Motion.visual("hero")
	for direction: String in Motion.DIRECTIONS:
		var clip: Dictionary=actor.states.dash.get(direction,{})
		_check(not clip.is_empty() and clip.get("review_status","")=="approved","Approved directional dash: "+direction)
		if clip.is_empty():continue
		_check(FileAccess.get_sha256(str(clip.source_candidate))==str(clip.source_candidate_sha256),"Candidate bytes match the reviewed source: "+direction)
		var running: Dictionary={}
		for frame: Dictionary in actor.states.run[direction].frames:
			running[str(frame.path)+str(frame.rect)]=true
		for frame: Dictionary in clip.frames:
			_check(not running.has(str(frame.path)+str(frame.rect)),"Dash uses its own body poses, not run aliases: "+direction)
		for phase: float in [0.0,0.2,0.6,0.81,0.99]:
			var sample:=Motion.sample("hero","dash",direction,phase)
			var index:=Motion.phase_index(clip,phase)
			_check(index>=0 and sample.get("state","")=="dash" and sample.get("path","")==str(clip.frames[index].path),"Normal sampler selects authored impulse/recovery: "+direction)
		var idle: Dictionary=actor.states.idle[direction].frames[0]
		var end: Dictionary=clip.frames.back()
		_check(_same_neutral(end,idle,actor),"Dash returns to the exact registered neutral pixels: "+direction)
		for frame: int in range(8):
			var state: String=str(STOP_PREFIXES[direction])+str(frame)
			var stop_views: Dictionary=manifest.actors.hero.states.get(state,{})
			_check(stop_views.keys()==[direction],"Each published stop has exactly its authored direction: "+state)
			var stop: Dictionary=stop_views.get(direction,{})
			_check(stop.get("review_status","")=="approved" and stop.get("transition_from",{}).get("state","")=="run" and _single_frame_coverage(stop.get("transition_from",{}).get("frames",null),frame),"Every clip explicitly approves only its own outgoing run frame: "+state)
			var choice:=Transitions.choose(actor,"run",direction,frame)
			_check(choice.available and choice.get("state","")==state,"Normal default selector chooses each of64 approved stops without pending opt-in: "+state)
	for path: String in manifest.source_hashes:
		_check(FileAccess.get_sha256(path)==str(manifest.source_hashes[path]),"Source pixels match approved provenance: "+path)
	for path: String in manifest.review_evidence:
		_check(FileAccess.file_exists(path),"Independent acceptance is linked: "+path)
	print("%s: %d dash/run/64-stop publication checks; normal merge, eight views, distinct run/dash and unchanged pixels"%["PASS" if failures.is_empty() else "FAIL",checks])
	quit(0 if failures.is_empty() else 1)
