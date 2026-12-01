extends "res://scripts/main.gd"
## Disposable visual calibration: neutral body is ONLY a scale reference. This
## deliberately does not impersonate the missing authored near-contact arms.
var review_label:=""
var review_samples: Array[Dictionary]=[]

func draw_character(id: String, at: Vector2, direction: Vector2, state: String, phase: float, height: float = 47.0, tint: Color = Color.WHITE, equipment_kind: String = "", tier: int = 0, action_target: Vector2 = Vector2.INF) -> void:
	if id!="hero" or equipment_kind!="pickaxe" or active_mining_stroke.is_empty():
		super.draw_character(id,at,direction,state,phase,height,tint,equipment_kind,tier,action_target);return
	super.draw_character(id,at,direction,"idle",0,height,Color(0.6,0.6,0.6,0.7),"",tier)

func _draw_stroke_guide() -> void:
	var clock:=Actions.duration(tool_action)-tool_action_timer
	var visual:=MiningStrokeScript.visual_time(active_mining_stroke,clock,mining_stroke_contact_elapsed)
	var pose:=MiningStrokeScript.sample(active_mining_stroke,visual)
	var definition: Dictionary=active_mining_stroke.tool
	var texture:=art.motion_texture(str(definition.path))
	if texture==null: return
	# Same rigid transform and native edge as collision. Rounding is display only.
	draw_set_transform(Vector2(pose.origin).round(),float(pose.rotation),Vector2.ONE*float(pose.scale))
	draw_texture(texture,-Vector2(definition.grip_primary))
	draw_set_transform(Vector2.ZERO)
	var head:=ResourceGeometry._head_at(pose.tip,active_mining_stroke.heading)
	var active:=clock>=float(active_mining_stroke.active_from)*float(active_mining_stroke.duration) and clock<=MiningStrokeScript.end_time(active_mining_stroke) and not pending_tool_action.is_empty()
	var color:=Color("eac45f") if active else Color("8ebbd0")
	for index: int in range(head.size()): draw_line(head[index],head[(index+1)%head.size()],color,0.5)
	draw_circle(pose.tip,0.7,color)
	draw_circle(pose.origin,1,Color("d59769"));draw_circle(pose.secondary,1,Color("d59769"))
	var rendered_tip: Vector2=Vector2(pose.origin).round()+(Vector2(definition.working_edge)-Vector2(definition.grip_primary)).rotated(float(pose.rotation))*float(pose.scale)
	review_samples.append({"clock":clock,"visual_time":visual,"tip":str(pose.tip),"rendered_tip":str(rendered_tip),"rounding_error":rendered_tip.distance_to(pose.tip),"contact_time":mining_stroke_contact_elapsed,"active":active})

func _draw() -> void:
	super._draw()
	if not active_mining_stroke.is_empty(): _draw_stroke_guide()
	var transform:=get_viewport().get_canvas_transform().affine_inverse()
	draw_set_transform_matrix(transform)
	draw_rect(Rect2(8,150,944,48),Color(0.08,0.12,0.1,0.94))
	draw_string(ThemeDB.fallback_font,Vector2(18,169),"Guia E / "+review_label,HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("e7d4a0"))
	draw_string(ThemeDB.fallback_font,Vector2(18,188),"Guia sobreposta; corpo cinza = escala. Braços/oclusão pendentes. Amarelo = ativo; azul = preparo/recuperação.",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("d8d9c7"))
	draw_set_transform(Vector2.ZERO)
