extends Node2D
## Fixed layout for original sources + rigid equipment. No target/world fit.
const Renderer=preload("res://scripts/semantic_renderer.gd")
var gesture: RefCounted
var direction:=""
var tier:=""
var samples: Array[Dictionary]=[]
var failures: Array[String]=[]
var observations: Array[Dictionary]=[]
func configure(capture: RefCounted, view: String, material: String) -> void:
	gesture=capture;direction=view;tier=material;samples.clear();failures.clear();observations.clear()
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	var snapshot: Dictionary=gesture.snapshot()
	for key: int in range(5):
		var elapsed: float=float(snapshot.timing.key_starts_seconds[key])
		samples.append(gesture.resolve(gesture.phase_for_elapsed(elapsed),Vector2.ZERO,47,direction,int(snapshot.intent.tier),"stone"))
	queue_redraw()
func _text(value: String, at: Vector2, size: int=15) -> void:
	draw_string(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("e8e0c7"))
func _draw() -> void:
	observations.clear()
	draw_rect(Rect2(0,0,1100,600),Color("142b28"))
	_text("MINERAÇÃO · %s · %s · ESTÁTICAS EM REVISÃO"%[direction,tier],Vector2(24,31),21)
	_text("Fontes literais e ferramenta separada · composição fixa não certifica animação ou palmas",Vector2(24,56),14)
	_text("Referência56px · raster fonte64×64 sem redimensionar",Vector2(24,88),15)
	_text("Jogo47px · redução47/56 pelo SemanticRenderer",Vector2(24,352),15)
	var captured: Dictionary=gesture.snapshot()
	for row: int in range(2):
		var height: float=56.0 if row==0 else 47.0
		for key: int in range(5):
			var x: float=110.0+float(key)*220.0
			var feet:=Vector2(x,225 if row==0 else 489)
			draw_rect(Rect2(Vector2(x-100,104 if row==0 else 368),Vector2(200,205)),Color("1c3932") if key%2==0 else Color("203e37"))
			draw_line(feet-Vector2(60,0),feet+Vector2(60,0),Color("416556"),1)
			var source: Dictionary=samples[key]
			if not source.get("valid",false): _fail("Unavailable key "+str(key));continue
			var prepared:=Renderer.prepare(source.sample,source.equipment,feet,height)
			if not prepared.valid: _fail("Invalid row%d key%d:%s"%[row,key,str(prepared.reason_code)]);continue
			var commands:=Renderer.resolve_commands(prepared.commands,Callable(gesture,"texture"))
			if not Renderer.draw_commands(self,commands,Color.WHITE): _fail("Missing literal raster row%d key%d"%[row,key])
			var bounds:=Rect2();var first:=true
			for command: Dictionary in prepared.commands:
				var destination: Rect2=command.destination
				for point: Vector2 in [destination.position,Vector2(destination.end.x,destination.position.y),destination.end,Vector2(destination.position.x,destination.end.y)]:
					var world_point: Vector2=Vector2(command.origin)+point.rotated(float(command.rotation))*float(command.factor) if command.kind=="equipment" else point
					if first: bounds=Rect2(world_point,Vector2.ZERO);first=false
					else: bounds=bounds.expand(world_point)
			if not Rect2(0,0,1100,600).encloses(bounds): _fail("Viewport clipped row%d key%d"%[row,key])
			observations.append({"row":row,"key":key,"height":height,"fixed_presentation_feet":[feet.x,feet.y],"raster_bounds":[bounds.position.x,bounds.position.y,bounds.size.x,bounds.size.y],"primary_error":prepared.primary_error,"secondary_error":prepared.secondary_error,"secondary_hand_active":source.sample.sockets.secondary_active,"tool_visible":source.sample.tool.visible,"tool_depth":source.sample.tool.depth,"visibility_reason":captured.clip.frames[key].tool.get("visibility_reason",""),"body_layers":captured.clip.frames[key].layers.duplicate(true),"equipment_path":source.equipment.path})
			var start: float=float(captured.timing.key_starts_seconds[key])
			var duration: float=float(captured.timing.key_durations_seconds[key])
			_text("%d · %d–%dms"%[key,roundi(start*1000),roundi((start+duration)*1000)],Vector2(x-65,294 if row==0 else 558),14)
	_text("Pés de apresentação fixos. Visibilidade e profundidade são dados autorais, nunca ajustados ao alvo.",Vector2(24,584),14)
func _fail(message: String) -> void:
	if message not in failures: failures.append(message)
