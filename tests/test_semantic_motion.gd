extends SceneTree
## Contract/timing/geometry verification, never an animation quality approval.
const Motion=preload("res://scripts/semantic_motion.gd")
const Actions=preload("res://scripts/action_definitions.gd")
const Renderer=preload("res://scripts/semantic_renderer.gd")
const AUTHORING_FIXTURE="res://assets/art/action_v5/hoe_east/skeleton_02/sequence/fixture.json"
var checks:=0
var failures: Array[String]=[]
var observations: Dictionary={}

func _initialize() -> void: _run.call_deferred()
func _check(ok: bool, message: String) -> void:
	checks+=1
	if not ok: failures.append(message)

func _fixture() -> Dictionary:
	var starts: Array[float]=[0,0.09,0.23,0.40,0.50,0.60,0.76,0.90,0.99]
	var frames: Array[Dictionary]=[]
	for start: float in starts:
		frames.append({"start_phase":start,"layers":[{"path":"res://fixture/body.png","rect":[0,0,96,112],"depth":0}],"sockets":{"primary_hand":[57.9661346456,41.0302725440],"secondary_hand":[67.7959591771,47.9131897802],"secondary_active":true},"tool":{"view_id":"east","visible":true,"origin":[57.9661346456,41.0302725440],"rotation":deg_to_rad(125),"depth":10}})
	var clip: Dictionary={"revision":1,"dataset_id":"fixture","review_status":"fixture","contact_phase":0.5,"contact_frame":4,"canvas":[96,112],"pivot":[48,72],"scale_height":56,"contact_native":[77.7872340426,72],"frames":frames}
	var gear: Dictionary={"id":"hoe_starter","dataset_id":"fixture","path":"res://fixture/tool.png","rect":[17,29,40,64],"grip_primary":[14,42],"grip_secondary":[14,30],"working_edge":[28,8],"working_polygon":[[23,8],[27,8],[28,8],[27,9],[25,10],[23,10]],"scale_height":56}
	gear.segments=[{"rect":[0,43,40,21],"depth_offset":-20},{"rect":[0,0,40,43],"depth_offset":0}]
	return {"schema_version":1,"actors":{"hero":{"families":{"hoe":{"directions":{"right":clip}}}}},"equipment":{"hoe":{"starter":{"east":gear}}}}

func _run() -> void:
	_test_phase_boundary_roundoff()
	Motion.reload()
	var production: Dictionary=Motion._manifest.duplicate(true)
	if "--candidate" in OS.get_cmdline_user_args():
		production=JSON.parse_string(FileAccess.get_file_as_string(AUTHORING_FIXTURE))
		observations.in_memory_authoring_fixture=AUTHORING_FIXTURE
		observations.fixture_sha256=FileAccess.get_sha256(AUTHORING_FIXTURE)
	Motion._manifest=_fixture()
	Motion._loaded=true
	_check(Motion.has_clip("hero","hoe","right"),"Explicit fixture clip exists")
	_check(not Motion.is_selected("hero","hoe","right"),"Pending art does not replace normal equipment")
	_check(Motion.is_selected("hero","hoe","right",true),"Explicit preview selects the pending dataset")
	_check(not Motion.is_selected("hero","hoe","down",true),"Absent direction keeps its ordinary compatibility path")
	Motion._manifest.actors.hero.families.hoe.directions.right.review_status="rejected"
	_check(not Motion.is_selected("hero","hoe","right",true),"Rejected art is not selected even in preview")
	Motion._manifest.actors.hero.families.hoe.directions.right.review_status="approved"
	Motion._manifest.actors.hero.families.hoe.directions.right.registration_offset=[0,"bad"]
	_check(Motion.is_selected("hero","hoe","right") and Motion.sample("hero","hoe","right",.5).is_empty(),"Invalid geometry retains dataset selection so Main can report it")
	Motion._manifest.actors.hero.families.hoe.directions.right.frames=[]
	_check(Motion.is_selected("hero","hoe","right") and not Motion.has_clip("hero","hoe","right"),"Missing approved frames cannot silently select another rig")
	Motion._manifest=_fixture()
	for direction: String in ["down","up","RIGHT","", "unknown"]:
		_check(Motion.sample("hero","hoe",direction,0.5).is_empty(),"No direction fallback: "+direction)
	for family: String in ["pickaxe","sword","watering","rod","net","dash", "unknown"]:
		_check(Motion.sample("hero",family,"right",0.5).is_empty(),"No gesture-family fallback: "+family)
	_check(Motion.sample("unknown","hoe","right",0.5).is_empty(),"No actor fallback")
	_check(Motion.sample("hero","hoe","right",NAN).is_empty(),"Reject nonfinite phase")
	_check(Motion.sample("hero","hoe","right",INF).is_empty(),"Reject infinite phase")
	_check(Motion.sample("hero","hoe","right",-1).frame==0,"Clamp before start")
	_check(Motion.sample("hero","hoe","right",1).frame==8,"One-shot ends on last pose")
	_check(Motion.sample("hero","hoe","right",2).frame==8,"No wrap after end")
	_check(Motion.sample("hero","hoe","right",0.49999).frame==3,"No early contact pose")
	_check(Motion.sample("hero","hoe","right",0.5).frame==4,"Exact contact chooses authored contact pose")
	_check(Motion.sample("hero","hoe","right",0.59999).frame==4,"Contact interval retained")
	_check(Motion.sample("hero","hoe","right",0.6).frame==5,"Recovery starts at its own boundary")
	var sample:=Motion.sample("hero","hoe","right",0.5)
	_check(sample.registration_offset==Vector2.ZERO,"Legacy clips default to zero native registration")
	Motion._manifest.actors.hero.families.hoe.directions.right.registration_offset=[0,2]
	_check(Motion.sample("hero","hoe","right",0.5).registration_offset==Vector2(0,2),"Sampler preserves explicit clip-level native registration")
	for invalid_registration: Variant in [[],[0],[0,2,3],[0,"two"],[0,NAN]]:
		Motion._manifest.actors.hero.families.hoe.directions.right.registration_offset=invalid_registration
		_check(Motion.sample("hero","hoe","right",0.5).is_empty(),"Malformed registration refuses the semantic sample")
	Motion._manifest.actors.hero.families.hoe.directions.right.erase("registration_offset")
	var gear:=Motion.equipment("hoe",0,"east")
	_validate_pair(sample,gear,"fixture contact")
	_check(gear.grip_primary==Vector2(14,42),"Gear anchor is local to rect, not atlas offset17/29")
	_check(gear.segments.size()==2 and gear.segments[0].rect==Rect2(0,43,40,21) and gear.segments[0].depth_offset==-20,"Rigid segments retain local view coordinates and authored relative depth")
	_check(Motion.equipment("hoe",-1,"east").is_empty(),"Reject negative tier")
	_check(Motion.equipment("hoe",4,"east").is_empty(),"Reject unavailable tier")
	_check(Motion.equipment("hoe",0,"north").is_empty(),"No view fallback")
	sample.layers[0].path="res://mutated.png"
	sample.sockets.primary_hand=Vector2.INF
	gear.working_polygon[0]=Vector2.INF
	gear.segments[0].rect=Rect2(0,0,1,1)
	_check(Motion.sample("hero","hoe","right",0.5).layers[0].path=="res://fixture/body.png","Sample mutation cannot poison layers")
	_check(Motion.sample("hero","hoe","right",0.5).sockets.primary_hand.is_finite(),"Sample mutation cannot poison sockets")
	_check(Motion.equipment("hoe",0,"east").working_polygon[0].is_finite(),"Gear polygon copy is independent")
	_check(Motion.equipment("hoe",0,"east").segments[0].rect==Rect2(0,43,40,21),"Segment value copies cannot mutate the authored view")
	_check(Motion.paths("hero")==PackedStringArray(["res://fixture/body.png","res://fixture/tool.png"]),"Preload paths are unique and sorted")
	_check(Motion.paths("unknown").is_empty(),"Unknown actor has no cached paths")
	for hz: int in [30,60,144]:
		var elapsed:=0.0
		var contacts:=0
		while elapsed<Actions.duration("hoe"):
			var previous:=elapsed
			elapsed=minf(elapsed+1.0/hz,Actions.duration("hoe"))
			var phase:=Actions.body_phase("hoe",elapsed)
			var pose:=Motion.sample("hero","hoe","right",phase)
			_check(pose.canvas==Vector2(96,112) and pose.pivot==Vector2(48,72) and pose.scale_height==56,"No per-frame canvas/pivot/scale at%dHz"%hz)
			if Actions.crossed_contact("hoe",previous,elapsed):
				contacts+=1
				_check(pose.frame==4,"Contact update displays contact pose at%dHz"%hz)
		_check(contacts==1,"One semantic contact at%dHz"%hz)
	Motion._manifest=production
	_test_real_assets()
	_check(load("res://tests/hoe_pilot_gallery.gd")!=null,"Authoring gallery compiles against production Main renderer; no image approval implied")
	for failure: String in failures: push_error(failure)
	observations.merge({"checks":checks,"failures":failures,"scope":"Pure fixture contracts plus available authored source checks. Does not approve pose quality, motion, production renderer or player input.","sources":{"module":FileAccess.get_sha256("res://scripts/semantic_motion.gd"),"manifest":FileAccess.get_sha256(Motion.MANIFEST_PATH),"test":FileAccess.get_sha256("res://tests/test_semantic_motion.gd")}})
	var output:=FileAccess.open("res://test-results/semantic_motion.json",FileAccess.WRITE)
	output.store_string(JSON.stringify(observations,"\t"))
	output.close()
	print(("PASS" if failures.is_empty() else "FAIL")+": %d semantic-motion checks; %d failures; authored E available=%s."%[checks,failures.size(),str(observations.get("authored_east",false))])
	quit(0 if failures.is_empty() else 1)


func _test_phase_boundary_roundoff() -> void:
	# A15-key420ms gesture has literal30ms intervals. Expected keys below
	# come from integer elapsed-time inequalities, not the production decoder.
	var clip: Dictionary=_fixture().actors.hero.families.hoe.directions.right.duplicate(true)
	var template: Dictionary=clip.frames[0].duplicate(true)
	clip.frames=[];clip.contact_frame=7
	for key: int in range(15):
		var frame: Dictionary=template.duplicate(true)
		frame.start_phase=float(key)/14.0;clip.frames.append(frame)
	for key: int in range(1,15):
		var boundary_usec: int=key*30000
		for delta_usec: int in [-1,0,1]:
			var elapsed: float=float(boundary_usec+delta_usec)/1000000.0
			var expected: int=key-1 if delta_usec<0 else key
			for phase: float in [elapsed/0.420,1.0-(0.420-elapsed)/0.420]:
				_check(int(Motion.decode_sample("hero","hoe","right",phase,clip).frame)==expected,"Literal30ms interval preserves1us-before/exact/after under equivalent clock algebra: key%d delta%d"%[key,delta_usec])
	for rate: int in [30,60,144]:
		var timer:=0.420
		for tick: int in range(ceili(0.420*rate)+1):
			if tick>0: timer=maxf(0.0,timer-1.0/rate)
			var expected:=0
			while expected<14 and (expected+1)*rate*30<=tick*1000: expected+=1
			var decoded: Dictionary=Motion.decode_sample("hero","hoe","right",1.0-timer/0.420,clip)
			_check(int(decoded.frame)==expected,"Subtractive clock never delays an exact authored frame boundary: rate%d tick%d"%[rate,tick])

func _validate_pair(pose: Dictionary, gear: Dictionary, label: String) -> void:
	_check(pose.dataset_id==gear.dataset_id,label+": shared dataset")
	_check(pose.scale_height==gear.scale_height and pose.scale_height==56,label+": same fixed density")
	_check(Vector2(pose.tool.origin).is_equal_approx(pose.sockets.primary_hand),label+": primary grip is at visible hand")
	var secondary:=Vector2(pose.tool.origin)+(Vector2(gear.grip_secondary)-Vector2(gear.grip_primary)).rotated(float(pose.tool.rotation))
	if pose.sockets.secondary_active: _check(secondary.distance_to(pose.sockets.secondary_hand)*47.0/56.0<=2.0,label+": secondary hand remains on shaft within declared2px budget")
	var edge:=Vector2(pose.tool.origin)+(Vector2(gear.working_edge)-Vector2(gear.grip_primary)).rotated(float(pose.tool.rotation))
	_check(edge.distance_to(pose.contact_native)*47.0/56.0<=2.0,label+": useful edge reaches predeclared point")
	_check(Vector2(pose.contact_native).is_equal_approx(Vector2(pose.pivot)+Vector2.RIGHT*(25.0*56.0/47.0)),label+": canonical Q is independent of edge")

func _test_real_assets() -> void:
	var available:=Motion.has_clip("hero","hoe","right")
	observations.authored_east=available
	if not available:
		observations.art_status="Pending generation/review; fixture checks cannot release pilot."
		return
	var pose:=Motion.sample("hero","hoe","right",0.5)
	var gear:=Motion.equipment("hoe",0,str(pose.tool.view_id))
	_check(not gear.is_empty(),"Authored starter gear exists")
	if gear.is_empty(): return
	_validate_pair(pose,gear,"authored E contact")
	var image:=Image.new()
	var error:=image.load_png_from_buffer(FileAccess.get_file_as_bytes(gear.path))
	_check(error==OK,"Tool source is readable")
	if error==OK:
		var point: Vector2=gear.rect.position+gear.working_edge
		_check(image.get_pixel(int(point.x),int(point.y)).a>0.5,"Useful edge belongs to actual opaque blade pixels")
		_check(Geometry2D.is_point_in_polygon(gear.working_edge,gear.working_polygon),"Useful edge belongs to working blade polygon")
		for key: String in ["grip_primary","grip_secondary"]:
			point=gear.rect.position+Vector2(gear[key])
			_check(image.get_pixel(int(point.x),int(point.y)).a>0.5,"Authored grip occupies the actual rigid shaft: "+key)
		for vertex: Vector2 in gear.working_polygon:
			point=gear.rect.position+vertex
			_check(image.get_pixel(int(point.x),int(point.y)).a>0.5,"Working polygon vertex occupies the actual blade: "+str(vertex))
	for path: String in Motion.paths("hero"): _check(FileAccess.file_exists(path),"Preload path exists: "+path)
	var clip:=Motion._clip("hero","hoe","right")
	for frame: Dictionary in clip.frames:
		var current:=Motion.sample("hero","hoe","right",float(frame.start_phase))
		var composition:=Renderer.prepare(current,gear,Vector2(225,310))
		_check(composition.valid,"Every authored pose composes rigidly: "+str(current.frame))
		_check(current.canvas==pose.canvas and current.pivot==pose.pivot and current.scale_height==pose.scale_height,"Native canvas, pivot and scale remain fixed: "+str(current.frame))
		if not current.tool.visible: continue
		# The front-hand raster must actually contain each grip. Metadata alone
		# cannot prove two hands exist; artistic anatomy still needs visual review.
		var foreground: Dictionary=current.layers.back()
		var palm_image:=Image.new()
		var read_error:=palm_image.load_png_from_buffer(FileAccess.get_file_as_bytes(foreground.path))
		_check(read_error==OK,"Front-hand source is readable: "+str(current.frame))
		if read_error!=OK: continue
		for key: String in ["primary_hand","secondary_hand"]:
			var pixel: Vector2=foreground.rect.position+Vector2(current.sockets[key]).round()
			_check(palm_image.get_pixel(int(pixel.x),int(pixel.y)).a>0.5,"Actual foreground hand occupies the declared grip: %s/%s"%[str(current.frame),key])
	observations.art_status=pose.review_status
