extends Node2D
## Full source occlusion columns plus explicitly separate line-rig diagnosis.
const Stroke=preload("res://scripts/mining_stroke.gd")
const Work=preload("res://scripts/work_intent.gd")
const Profile=preload("res://assets/art/action_v5/pickaxe_north/rig_guide02/candidate_profile.gd")
const BODY="res://assets/art/motion_v3/hero/idle/up/00.png"
const TOOL="res://assets/art/action_v5/pickaxe_north/static_01/pickaxe_starter_north.png"
const ORE="res://assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/source_original.png"
const PROPOSAL="res://assets/art/action_v5/pickaxe_north/static_01/view_proposal.json"
const SCALE=47.0/56.0
const PIVOT=Vector2(32,60)
const REGISTRATION=Vector2(0,2)
const FOOT_CENTERS=[Vector2(120.25,236.25),Vector2(360.25,236.25),Vector2(600.25,236.25),Vector2(840.25,236.25)]
var textures: Dictionary={}
var seconds:=0.0
var explicit_phase:=-1.0
var explicit_clock:=-1.0
var chains: Dictionary={}
var zooms: Array[Texture2D]=[]
var records: Array[Dictionary]=[]
var errors: Array[String]=[]

func _ready() -> void:
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	for path: String in [BODY,TOOL,ORE]:
		var pixels:=Image.load_from_file(ProjectSettings.globalize_path(path))
		if pixels==null or pixels.is_empty():errors.append("Missing original source "+path)
		else:textures[path]=ImageTexture.create_from_image(pixels)
	var data: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(PROPOSAL))
	chains=data.body_hypothesis_only.chain_lengths_reference_native

func _stroke(feet: Vector2) -> Dictionary:
	return Stroke.capture(Profile.profile(),Work.capture(feet,Vector2.UP,"north_rigid_guide","pickaxe",0))

func _clock() -> float:
	if explicit_clock>=0:return explicit_clock
	return clampf(fposmod(seconds,1.5)-.25,0,.42)

func pose_for(feet: Vector2,index: int) -> Dictionary:
	var stroke:=_stroke(feet)
	# Preset impact clocks demonstrate shared prefix extraction, NOT contacts.
	# No resource/face data enters this choice or any pose transform.
	var impact: float=.5*.42 if index==1 else .2*.42 if index==2 else -1.0
	var visual:=explicit_phase*.42 if explicit_phase>=0 else Stroke.visual_time(stroke,_clock(),impact)
	var pose:=Stroke.sample(stroke,visual)
	pose["visual_phase"]=visual/.42
	pose["clock"]=_clock()
	pose["preset_impact_clock_not_contact"]=impact
	return pose

func _body_origin(feet: Vector2) -> Vector2:
	return feet-PIVOT*SCALE+REGISTRATION*SCALE

func _body(feet: Vector2) -> void:
	# Entire opaque idle source retained; no clipping, new pose or torso shift.
	# Exact 47/56 density and original N registration. A reference for occlusion,
	# not the unimplemented body art that would match the proposed shoulder lean.
	draw_texture_rect_region(textures[BODY],Rect2(_body_origin(feet),Vector2(64,64)*SCALE),Rect2(0,0,64,64))

func _tool(pose: Dictionary) -> void:
	# ONE complete source transform. No partition, stretching, overlay or rounding
	# of a separate tip: rendered anchor and Stroke.sample().tip coincide.
	draw_set_transform(Vector2(pose.origin),float(pose.rotation),Vector2.ONE*SCALE)
	draw_texture(textures[TOOL],-Vector2(14,22))
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)

func _elbow(shoulder: Vector2,wrist: Vector2,side: String) -> Vector2:
	var chain: Dictionary=chains[side]
	var a: float=chain.upper
	var b: float=chain.forearm
	var distance:=shoulder.distance_to(wrist)
	if distance<absf(a-b) or distance>a+b or distance<.00001:
		errors.append("Length-unreachable N guide arm "+side)
		return shoulder
	var axis: Vector2=(wrist-shoulder)/distance
	var along: float=(a*a-b*b+distance*distance)/(2*distance)
	var height: float=sqrt(maxf(0,a*a-along*along))
	var branch:=1.0 if side=="left" else -1.0
	return shoulder+axis*along+Vector2(-axis.y,axis.x)*height*branch

func _rig(feet: Vector2,pose: Dictionary) -> Dictionary:
	var output: Dictionary={}
	var definition: Array=[
		["left",Vector2(24,31),Vector2(pose.origin),Color("f6c36f")],
		["right",Vector2(40,31),Vector2(pose.secondary),Color("e5a9ca")]]
	for item: Array in definition:
		var side: String=item[0]
		var shoulder: Vector2=Vector2(item[1])+Vector2(5/SCALE,0)
		var wrist: Vector2=PIVOT-REGISTRATION+(Vector2(item[2])-feet)/SCALE
		var elbow:=_elbow(shoulder,wrist,side)
		var points: Array[Vector2]=[shoulder,elbow,wrist]
		for i: int in range(2):draw_line(_body_origin(feet)+points[i]*SCALE,_body_origin(feet)+points[i+1]*SCALE,item[3],.8)
		for point: Vector2 in points:draw_circle(_body_origin(feet)+point*SCALE,.7,item[3])
		output[side]={"shoulder_native_hypothesis":str(shoulder),"elbow_native_fixed_branch":str(elbow),"wrist_native":str(wrist)}
	return output

func _ore_offset(index: int) -> Vector2:
	# Canonical SOUTH side of the copper base: its maximum y is0 at x=-2native.
	# Actor half-height5 + explicit gap.25 puts ore origin5.25 north of feet.
	# The distant display adds15 world pixels. Neither placement changes pose.
	return Vector2(0,-5.25) if index==1 else Vector2(0,-20.25)

func _scene(feet: Vector2,index: int) -> Dictionary:
	var pose:=pose_for(feet,index)
	draw_line(feet-Vector2(45,0),feet+Vector2(45,0),Color("889a6f"),1)
	draw_line(feet-Vector2(0,3),feet+Vector2(0,3),Color("d5c584"),1)
	# North resource's support sorts above actor feet: resource -> whole tool
	# behind actor -> whole opaque body. No late tool overlay over the world.
	if index in [1,2]:
		var at:=feet+_ore_offset(index)
		draw_texture_rect_region(textures[ORE],Rect2(at-Vector2(20,33)*SCALE,Vector2(40,40)*SCALE),Rect2(0,0,40,40))
	_tool(pose)
	_body(feet)
	var joints: Dictionary=_rig(feet,pose) if index==3 else {}
	var rendered_tip:=Vector2(pose.origin)+(Vector2(13,11)-Vector2(14,22)).rotated(float(pose.rotation))*SCALE
	return {"clock":pose.clock,"visual_phase":pose.visual_phase,"active_pose_flag_not_a_query":pose.active,
		"tip":str(pose.tip),"primary":str(pose.origin),"secondary":str(pose.secondary),"rotation":pose.rotation,
		"rendered_tip":str(rendered_tip),"tip_transform_error":rendered_tip.distance_to(pose.tip),
		"feet":str(feet),"body_registration":str(REGISTRATION),"source_scale":SCALE,
		"preset_impact_clock_not_contact":pose.preset_impact_clock_not_contact,
		"resource_position":str(feet+_ore_offset(index)) if index in [1,2] else "absent",
		"draw_queue":"resource_then_full_tool_then_full_body" if index in [1,2] else "full_tool_then_full_body",
		"diagnostic_joints_not_palms":joints}

func label(text: String,at: Vector2,size: int=13) -> void:
	draw_string(ThemeDB.fallback_font,at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("dfd4b4"))

func _draw() -> void:
	records.clear()
	draw_rect(Rect2(0,0,960,540),Color("1e2d29"))
	label("Picareta N / guia rígida02 / 0,42s / original47:56",Vector2(16,25),20)
	label("Corpo idle inteiro de costas/registro(0,2). Nenhuma pose corporal nova; rig não é palma.",Vector2(16,49),14)
	label("Ativo.20.. .50: r25 ->16,5 ->8(estudo). Preparo/retorno inertes. Retirada=prefixo reverso compartilhado.",Vector2(16,72),13)
	label("Relógio %.4fs | fase estática %s | holds são PRESETS de estudo, sem resolver contato."%[_clock(),str(explicit_phase)],Vector2(16,95),13)
	label("Vazio1×",Vector2(65,139))
	label("Junto à base1×",Vector2(292,139))
	label("Distante legal1×",Vector2(529,139))
	label("Diagnóstico+5X1×",Vector2(758,139))
	for i: int in range(4):records.append(_scene(FOOT_CENTERS[i],i))
	label("Abaixo: 2× nearest dos mesmos pixels. Esquerda→direita: arco inteiro, holdr8, holdr25, rig sem alvo.",Vector2(16,276),12)
	if zooms.size()==4:
		for i: int in range(4):draw_texture_rect(zooms[i],Rect2(24+240*i,294,192,192),false)
	label("O tronco+5 existe só nos ombros propostos do rig. Idle antigo não demonstra anatomia/pegadas aceitas.",Vector2(16,514),13)
