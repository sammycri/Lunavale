extends SceneTree
## Fixed authored C1, varied world origins. Endpoint compatibility only: the
## temporary five-frame selector is not a complete, approved animation clip.
const Semantic=preload("res://scripts/semantic_motion.gd")
const Visual=preload("res://scripts/mining_visual.gd")
const Stroke=preload("res://scripts/mining_stroke.gd")
const Work=preload("res://scripts/work_intent.gd")
const Pose=preload("res://scripts/mining_pose.gd")
const Renderer=preload("res://scripts/semantic_renderer.gd")
const Profile=preload("res://assets/art/action_v5/pickaxe_east/body_keyposes02/trajectory_proposal02/profile.gd")
const FIXTURE="res://assets/art/action_v5/pickaxe_east/body_keyposes02/main_holds01/fixture.json"
var textures: Dictionary={}

func _initialize() -> void: _run.call_deferred()
func _resolve(path: String) -> Texture2D:
	if not textures.has(path):
		var image:=Image.new()
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK: return null
		textures[path]=ImageTexture.create_from_image(image)
	return textures[path]

func _run() -> void:
	var fixture: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	var clip: Dictionary=fixture.actors.hero.families.pickaxe.directions.right.duplicate(true)
	clip.review_status="pending";clip.authored_inert_preparation=true;clip.rigid_trajectory=Profile.profile().revision
	clip.frames[0].start_phase=0.0;clip.frames[1].start_phase=.2
	clip.frames[2].start_phase=.4;clip.frames[3].start_phase=.7
	var bridge: Dictionary=clip.frames[2].duplicate(true);bridge.start_phase=.3
	clip.frames.insert(2,bridge);clip.contact_phase=.4;clip.contact_frame=3
	var sources: Dictionary={"valid":true,"enabled":true,"actor":"hero","family":"pickaxe","direction":"right","tier":0,"clip":clip,"views":fixture.equipment.pickaxe.starter}
	var rows: Array[Dictionary]=[]
	var origins: Array[Vector2]=[]
	for base: Vector2 in [Vector2.ZERO,Vector2(200,200),Vector2(-52,-18),Vector2(1000,900)]:
		for ix: int in range(8):
			for iy: int in range(8):
				origins.append(base+Vector2(ix,iy)/8.0)
	var primary_offset: Vector2=(Vector2(clip.frames[3].tool.origin[0],clip.frames[3].tool.origin[1])-Vector2(32,60))*Stroke.SCALE
	for base: Vector2 in [Vector2.ZERO,Vector2(200,200),Vector2(1000,900)]:
		for dx: float in [-.0001,-.00003,-.00001,0.0,.00001,.00003,.0001]:
			for dy: float in [-.0001,-.00003,-.00001,0.0,.00001,.00003,.0001]:
				origins.append(base+Vector2(.5,.5)-primary_offset+Vector2(dx,dy))
	for feet: Vector2 in origins:
		var stroke:=Stroke.capture(Profile.profile(),Work.capture(feet,Vector2.RIGHT,"probe","pickaxe",0,1))
		var result:=Visual.new().configure(sources,stroke,feet,_resolve)
		var body:=Semantic.decode_sample("hero","pickaxe","right",.4,clip)
		var gear:=Semantic.decode_equipment(sources.views.low_split)
		var bound:=Pose.bind(body,gear,stroke,.4,feet)
		var authored_draw:=Renderer.prepare(body,gear,feet)
		var bound_draw:=Renderer.prepare(bound.sample,gear,feet)
		var row: Dictionary={"feet":[feet.x,feet.y],"valid":result.valid,"reason_code":result.reason_code,"authored_valid":authored_draw.valid,"bound_valid":bound_draw.valid,"tool_rotation_authored":body.tool.rotation,"tool_rotation_bound":bound.sample.tool.rotation}
		if authored_draw.valid and bound_draw.valid:
			row.commands_equal=authored_draw.commands==bound_draw.commands
			for command: Dictionary in authored_draw.commands:
				if command.kind=="equipment":
					row.authored_origin=[command.origin.x,command.origin.y]
					break
			for command: Dictionary in bound_draw.commands:
				if command.kind=="equipment":
					row.bound_origin=[command.origin.x,command.origin.y]
					break
		rows.append(row)
	var failures: Array=rows.filter(func(row: Dictionary):return not row.valid)
	var out: String=OS.get_environment("LUNAVALE_SEAM_PROBE_OUT")
	if out.is_empty(): out="res://test-results/mining_visual_fixed_seam.json"
	var file:=FileAccess.open(out,FileAccess.WRITE)
	file.store_string(JSON.stringify({"scope":"Fixed real E C1 seam:256 grid origins plus147 near half-pixel rounding; no full-cycle/art acceptance","cases":rows.size(),"refusals":failures.size(),"rows":rows},"\t"));file.close()
	print("Fixed authored E seam: %d/%d configure, %d refusals"%[rows.size()-failures.size(),rows.size(),failures.size()])
	quit(0)
