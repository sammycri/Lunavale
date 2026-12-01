extends Node2D
## Rigid visual guide. The grey E11 body is a silhouette reference, not new poses.
const Stroke=preload("res://scripts/mining_stroke.gd")
const Work=preload("res://scripts/work_intent.gd")
const Renderer=preload("res://scripts/semantic_renderer.gd")
const Profile=preload("res://assets/art/action_v5/pickaxe_east/trajectory_feasibility/candidate_profile.gd")
const BODY="res://assets/art/action_v5/pickaxe_east/grip_revision_02/contact_body/contact_body.png"
const TOOL="res://assets/art/action_v5/pickaxe_east/static_01/pickaxe_starter_east.png"
const ORE="res://assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/source_original.png"
const GEOMETRY="res://assets/art/action_v5/pickaxe_east/grip_revision_02/geometry_analysis.json"
const PILOT="res://docs/evidence/e1_mining_stroke_candidate_20261021/pilot05/headless_result.json"
const SCALE=47.0/56.0
var seconds:=0.0
var explicit_phase:=-1.0
var zooms: Array[Texture2D]=[]
var textures: Dictionary={}
var near_contact:=0.0
var ore_offset:=Vector2.ZERO
var chains: Dictionary={}
var draw_records: Array[Dictionary]=[]
var errors: Array[String]=[]

func _ready() -> void:
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	for path: String in [BODY,TOOL,ORE]:textures[path]=load(path)
	var geometry: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(GEOMETRY))
	chains=geometry.arm_chain_lengths_native
	var pilot: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(PILOT))
	for item: Dictionary in pilot.observations:
		if item.get("event")=="natural_contact" and item.get("rate")==60:
			near_contact=float(item.contact.contact_elapsed)
			# Exact recorded fixture values at its declared precision; no target search.
			var origin:=str(item.contact.origin).trim_prefix("(").trim_suffix(")").split(",")
			ore_offset=Vector2(800,700)-Vector2(float(origin[0]),float(origin[1]))
	if near_contact<=0:errors.append("Missing frozen pilot05 near contact")

func _texture(path: String) -> Texture2D:return textures.get(path)

func _stroke(feet: Vector2) -> Dictionary:
	return Stroke.capture(Profile.profile(),Work.capture(feet,Vector2.RIGHT,"guide","pickaxe",0))

func _clock() -> float:
	return clampf(fposmod(seconds,1.5)-.25,0,.42)

func _pose(feet: Vector2,near: bool) -> Dictionary:
	var stroke:=_stroke(feet)
	var clock:=_clock()
	var visual:=explicit_phase*.42 if explicit_phase>=0 else Stroke.visual_time(stroke,clock,near_contact if near else -1)
	var result:=Stroke.sample(stroke,visual)
	result["visual_phase"]=visual/.42
	result["clock"]=clock
	result["secondary_active"]=float(result.visual_phase)>=.2-0.0000001
	return result

func _parts(phase: float) -> Array[Dictionary]:
	# All source pixels retained. Depth changes occur only after the relevant
	# section has emerged from the head silhouette; boundary stills verify this.
	var front_rows:=0 if phase<.2 else 14 if phase<.3 else 24 if phase<.35 else 33
	if front_rows==0:return [{"rect":Rect2(0,0,40,56),"depth_offset":-10}]
	return [{"rect":Rect2(0,0,40,front_rows),"depth_offset":10},
		{"rect":Rect2(0,front_rows,40,56-front_rows),"depth_offset":-10}]

func _body_commands(feet: Vector2,core: bool) -> Array[Dictionary]:
	var origin: Vector2=(feet-Vector2(32,60)*SCALE).round()
	var rectangles: Array[Rect2]=[Rect2(0,0,64,64)]
	if core:rectangles=[Rect2(0,0,64,28),Rect2(24,28,14,17),Rect2(0,45,64,19)]
	var result: Array[Dictionary]=[]
	for rect: Rect2 in rectangles:
		result.append({"kind":"body","path":BODY,"source":rect,
			"destination":Rect2(origin+rect.position*54.0/64.0,rect.size*54.0/64.0),"depth":0})
	return result

func _tool_commands(pose: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary]=[]
	for part: Dictionary in _parts(float(pose.visual_phase)):
		var rect: Rect2=part.rect
		result.append({"kind":"equipment","path":TOOL,"source":rect,
			"destination":Rect2(rect.position-Vector2(14,32),rect.size),
			"origin":Vector2(pose.origin).round(),"rotation":float(pose.rotation),
			"factor":SCALE,"depth":part.depth_offset})
	return result

func _render(commands: Array,tint: Color=Color.WHITE) -> void:
	if commands.is_empty():return
	var resolved:=Renderer.resolve_commands(commands,Callable(self,"_texture"))
	if not Renderer.draw_commands(self,resolved,tint):errors.append("Unresolved guide source")

func _elbow(shoulder: Vector2,hand: Vector2,side: String) -> Vector2:
	var a: float=chains[side].upper
	var b: float=chains[side].forearm
	var d:=shoulder.distance_to(hand)
	if d<absf(a-b) or d>a+b or d<.0001:errors.append("Unreachable guide chain "+side);return shoulder
	var along:=(a*a-b*b+d*d)/(2*d)
	var height:=sqrt(maxf(0,a*a-along*along))
	var axis: Vector2=(hand-shoulder)/d
	# Same continuous branch as the accepted M25 elbow, not a per-frame branch fit.
	return shoulder+axis*along+Vector2(-axis.y,axis.x)*height

func _free_secondary(phase: float,feet: Vector2) -> Vector2:
	if phase>=.2:return Vector2(_pose_for_phase(feet,phase).secondary)
	var times: Array[float]=[0,.08,.16,.18,.2]
	var hands: Array[Vector2]=[Vector2(43,38),Vector2(41,28)]
	for i: int in [2,3,4]:
		var grip: Vector2=Vector2(32,60)+(Vector2(_pose_for_phase(feet,times[i]).secondary)-feet)/SCALE
		hands.append(grip+(Vector2(2,2) if i==2 else Vector2(1,0) if i==3 else Vector2.ZERO))
	for i: int in range(times.size()-1):
		if phase<=times[i+1]:
			var u:=clampf((phase-times[i])/(times[i+1]-times[i]),0,1)
			return feet+(hands[i].lerp(hands[i+1],u)-Vector2(32,60))*SCALE
	return feet

func _pose_for_phase(feet: Vector2,phase: float) -> Dictionary:
	return Stroke.sample(_stroke(feet),phase*.42)

func _rig(feet: Vector2,pose: Dictionary) -> void:
	var phase: float=pose.visual_phase
	var advance:=0.0 if phase<=.2 else clampf((phase-.2)/.15,0,1) if phase<=.35 else clampf((.5-phase)/.15,0,1)
	var near_shoulder:=Vector2(34+3.5*advance,31-.5*advance)
	var far_shoulder:=Vector2(35+3.5*advance,32-.5*advance)
	var primary:=Vector2(32,60)+(Vector2(pose.origin)-feet)/SCALE
	var free_world:=_free_secondary(phase,feet)
	var secondary:=Vector2(32,60)+(free_world-feet)/SCALE
	var primary_elbow:=_elbow(near_shoulder,primary,"LEFT")
	var secondary_elbow:=_elbow(far_shoulder,secondary,"RIGHT")
	var body_origin: Vector2=(feet-Vector2(32,60)*SCALE).round()
	for chain: Array in [[near_shoulder,primary_elbow,primary,Color("f6c36f")],
		[far_shoulder,secondary_elbow,secondary,Color("e5a9ca") if pose.secondary_active else Color("8ed5e8")]]:
		for i: int in range(2):draw_line(body_origin+Vector2(chain[i])*54/64,body_origin+Vector2(chain[i+1])*54/64,chain[3],.8)
		for i: int in range(3):draw_circle(body_origin+Vector2(chain[i])*54/64,.7,chain[3])
	# Diagnostic only. Actual composition columns never paint palms or draw this
	# x-ray over the reference head. These marks are joints, not hand artwork.

func label(text: String,at: Vector2,size: int=14) -> void:
	draw_string(ThemeDB.fallback_font,at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("dfd4b4"))

func _scene(feet: Vector2,near: bool,diagnostic: bool) -> Dictionary:
	var pose:=_pose(feet,near)
	draw_line(feet-Vector2(46,0),feet+Vector2(46,0),Color("889a6f"),1)
	draw_line(feet-Vector2(0,3),feet+Vector2(0,3),Color("d5c584"),1)
	var back: Array[Dictionary]=[]
	var front: Array[Dictionary]=[]
	for command: Dictionary in _tool_commands(pose):
		if int(command.depth)<0:back.append(command)
		else:front.append(command)
	_render(back)
	_render(_body_commands(feet,diagnostic),Color(.58,.60,.58,.38 if diagnostic else 1))
	if near:
		var at:=feet+ore_offset
		draw_texture_rect_region(textures[ORE],Rect2((at-Vector2(20,33)*SCALE).round(),Vector2(34,34)),Rect2(0,0,40,40))
	_render(front)
	if diagnostic:_rig(feet,pose)
	var actual_tip: Vector2=Vector2(pose.origin).round()+(Vector2(24,9)-Vector2(14,32)).rotated(float(pose.rotation))*SCALE
	return {"phase":pose.visual_phase,"clock":pose.clock,"primary":str(pose.origin),
		"secondary_grip":str(pose.secondary),"free_secondary":str(_free_secondary(pose.visual_phase,feet)),
		"secondary_active":pose.secondary_active,"tip":str(pose.tip),"rendered_tip":str(actual_tip),
		"tip_rounding_error":actual_tip.distance_to(pose.tip),"parts":str(_parts(pose.visual_phase)),
		"feet":str(feet),"mineral":str(feet+ore_offset) if near else "absent"}

func _draw() -> void:
	draw_records.clear()
	draw_rect(Rect2(0,0,960,540),Color("1e2d29"))
	label("Picareta E / guia rígida03 / fonte47 e corpo de referência",Vector2(18,26),20)
	label("Sem poses novas: braços cinza não são pegadas. Rig colorido só na vista diagnóstica.",Vector2(18,51),14)
	label("Preparo atrás; aço/haste emergem por partições exatas. Nenhum pixel da ferramenta é omitido.",Vector2(18,74),13)
	label("Relógio%.4fs / fase estática%s / contato próximo congelado%.6fs"%[_clock(),str(explicit_phase),near_contact],Vector2(18,99),13)
	label("Vazio / corpo inteiro1×",Vector2(55,140),14)
	label("Contato próximo / fila ator-minério1×",Vector2(325,140),14)
	label("Diagnóstico / torso+rig1×",Vector2(650,140),14)
	for i: int in range(3):
		var feet:=Vector2(160.25+320*i,235.25)
		draw_records.append(_scene(feet,i>0,i==2))
	if zooms.size()==3:
		for i: int in range(3):draw_texture_rect(zooms[i],Rect2(16+320*i,280,288,240),false)
	label("3× nearest dos mesmos pixels acima; linhas de pés e fonte permanecem fixas.",Vector2(18,258),12)
