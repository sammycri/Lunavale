extends SceneTree
## Regression for the original run-as-dash defect. Reads the normal production
## merge, not a candidate injected by a test, and verifies immutable provenance.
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

func _initialize() -> void:
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(Motion.PRODUCTION_PATH))
	_check(raw is Dictionary,"Normal production overlay is saved JSON")
	if not raw is Dictionary:quit(1);return
	var manifest: Dictionary=raw
	_check(manifest.get("schema_version",0)==1,"Production schema is explicit")
	var published: Array=manifest.actors.hero.states.keys();published.sort()
	_check(published==["dash","run"],"Only complete dash and approved run clothing are published; partial stops/tools remain absent")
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
		_check(not actor.states.has("run_stop6"),"Unfinished stop coverage stays out of normal production")
	for path: String in manifest.source_hashes:
		_check(FileAccess.get_sha256(path)==str(manifest.source_hashes[path]),"Source pixels match approved provenance: "+path)
	for path: String in manifest.review_evidence:
		_check(FileAccess.file_exists(path),"Independent acceptance is linked: "+path)
	print("%s: %d approved dash publication checks; normal merge, eight views, distinct run/dash and unchanged pixels"%["PASS" if failures.is_empty() else "FAIL",checks])
	quit(0 if failures.is_empty() else 1)
