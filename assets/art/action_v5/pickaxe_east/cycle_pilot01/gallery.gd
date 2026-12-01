extends "res://assets/art/action_v5/pickaxe_east/prefix_plan01/gallery.gd"
## Opt-in authored forward/return clip. Runtime, production manifests and saves
## are untouched. Time is MiningStroke.visual_time, never a substitute pose clock.
var presentation_elapsed:=0.0
var presentation_hit:=-1.0
var presentation_case:="vazio"
var context_contact: Dictionary={}
var context_offset:=Vector2(20.8006,4)

func _ready() -> void:
	super._ready()
	world=WorldScript.new()
	semantic_motion_preview=true

func set_clock(value: float, hit: float=-1.0) -> void:
	presentation_elapsed=value;presentation_hit=hit
	var stroke:=Stroke.capture(Profile.profile(),Work.capture(Vector2.ZERO,Vector2.RIGHT,"authored_cycle_clock","pickaxe",0))
	exact_phase=Stroke.visual_time(stroke,value,hit)/float(stroke.duration)

func context_resource(at: Vector2) -> Dictionary:
	return {"id":"cycle_e_copper_fixture","kind":"copper","pos":at+context_offset,"hp":5}

func first_contact(at: Vector2) -> Dictionary:
	var stroke:=Stroke.capture(Profile.profile(),Work.capture(at,Vector2.RIGHT,"authored_contact_fixture","pickaxe",0))
	var resource:=context_resource(at)
	for interval: Dictionary in Stroke.intervals(stroke,-.001,float(stroke.duration)):
		var touch:=ResourceGeometry.swept_head_contact(resource,at,Vector2.RIGHT,interval.head_from,interval.head_to)
		if touch.get("allowed",false):
			var length: float=Vector2(interval.head_from).distance_to(interval.head_to)
			var fraction: float=Vector2(interval.head_from).distance_to(touch.head_center)/length if length>0 else 0.0
			touch["elapsed"]=lerpf(float(interval.from_time),float(interval.to_time),fraction)
			return touch
	return {}

func ore_layers(at: Vector2) -> Dictionary:
	hero=at;main_pose(at)
	var resource:=context_resource(at)
	world.resources=[resource]
	active_mining_contact={}
	if presentation_hit>=0:
		active_mining_contact={"allowed":true,"resource_id":resource.id,"resource_position":resource.pos}
	return semantic_mining_layers({"equipment_kind":"pickaxe","direction":"right","phase":exact_phase,"equipment_tier":0})

func _draw() -> void:
	draw_rect(Rect2(0,0,960,540),Color("20362b"))
	label("Picareta E h3 / ciclo corporal candidato / "+presentation_case,Vector2(22,30),19)
	label("Relógio real %.4fs / visual %.4fs / fase %.5f / frame %d"%[presentation_elapsed,exact_phase*.42,exact_phase,int(SemanticMotionScript.sample("hero","pickaxe","right",exact_phase).get("frame",-1))],Vector2(22,57),14)
	label("29 poses fixas; mãos/pixels autorados. Mesma ponta e rotação h3; sem autoaim/offset do ator.",Vector2(22,84),14)
	var original_at:=Vector2(85.25,350.25)
	draw_texture_rect_region(art.motion_texture(ORIGINAL),Rect2((original_at-Vector2(32,60)*47/56).round(),Vector2(54,54)),Rect2(0,0,64,64))
	floor_mark(original_at);label("E11 original",Vector2(35,233),14)
	var body_at:=Vector2(225.25,350.25);var body:=main_pose(body_at)
	if body.is_empty():errors.append("Main body unavailable: "+str(exact_phase))
	else:
		var body_only: Dictionary=body.sample.duplicate(true);body_only.tool.visible=false
		if not SemanticRendererScript.draw(self,body_only,body.equipment,body_at,47,Color.WHITE,Callable(art,"motion_texture")):errors.append("body-only failed")
	floor_mark(body_at);label("Corpo da fase",Vector2(175,233),14)
	var at:=Vector2(365.25,350.25);main_pose(at)
	if not draw_semantic_action("hero",at,Vector2.RIGHT,"pickaxe",exact_phase,47,Color.WHITE,0,true):errors.append("Main full draw failed: "+str(exact_phase))
	floor_mark(at);label("Main + binder",Vector2(310,233),14)
	var context_at:=Vector2(515.25,350.25);var layers:=ore_layers(context_at)
	if layers.is_empty():
		main_pose(context_at)
		if not draw_semantic_action("hero",context_at,Vector2.RIGHT,"pickaxe",exact_phase,47,Color.WHITE,0,true):errors.append("Main context failed")
		draw_mineral(context_resource(context_at))
	else:
		SemanticRendererScript.draw_commands(self,layers.behind,Color.WHITE)
		draw_mineral(context_resource(context_at))
		SemanticRendererScript.draw_commands(self,layers.foreground,Color.WHITE)
	floor_mark(context_at);label("Fila real/minério",Vector2(455,233),14)
	label("Primeiro contato físico %.5f; retorno pelo trecho percorrido, sem dano na recuperação."%[presentation_hit/.42 if presentation_hit>=0 else -1],Vector2(22,414),14)
	label("Bancada autoral opt-in: não comprova input, dano ou produção da família.",Vector2(22,444),14)
	label("0 gerações incluídas / US$ 0. Cabeça, pés, pivô e PNG rígido preservados.",Vector2(22,474),14)
	if zoom_texture:
		draw_texture_rect(zoom_texture,Rect2(620,126,320,320),false)
		label("4× nearest do mesmo ator 1×",Vector2(620,496),13)

func _exit_tree() -> void:
	if is_instance_valid(world):world.free()
