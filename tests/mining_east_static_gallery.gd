extends Node2D
## Fixed presentation layout using production SemanticRenderer. No Main/world
## origin, target or action timing is altered by this static source inspection.
const Renderer=preload("res://scripts/semantic_renderer.gd")
const Pilot=preload("res://scripts/review/mining_east_pilot.gd")
var pilot: RefCounted
var samples: Array[Dictionary]=[]
var failures: Array[String]=[]
var observations: Array[Dictionary]=[]

func configure(captured: RefCounted) -> void:
	pilot=captured
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	for index: int in range(5):
		var resolved: Dictionary=pilot.resolve(float(Pilot.KEY_STARTS[index])/0.475,Vector2.ZERO,47,"right",0,"stone")
		if not resolved.get("valid",false): failures.append("Unavailable static key "+str(index))
		samples.append(resolved)

func _text(value: String, at: Vector2, size: int=15) -> void:
	draw_string(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("e8e0c7"))

func _draw() -> void:
	observations.clear()
	draw_rect(Rect2(0,0,1100,600),Color("142b28"))
	_text("MINERAÇÃO LESTE · CINCO ESTÁTICAS EM REVISÃO",Vector2(24,31),22)
	_text("Fontes reais e ferramenta separada · não certifica animação, peso ou palmas",Vector2(24,56),14)
	_text("Referência56px · fonte64×64 sem redimensionar",Vector2(24,88),15)
	_text("Jogo47px · redução47/56 pelo compositor real",Vector2(24,352),15)
	for row: int in range(2):
		var height: float=56.0 if row==0 else 47.0
		for index: int in range(5):
			var x: float=110.0+float(index)*220.0
			var feet:=Vector2(x,225 if row==0 else 489)
			var cell:=Rect2(Vector2(x-100,104 if row==0 else 368),Vector2(200,205))
			draw_rect(cell,Color("1c3932") if index%2==0 else Color("203e37"))
			draw_line(feet-Vector2(60,0),feet+Vector2(60,0),Color("416556"),1)
			draw_line(feet-Vector2(0,4),feet+Vector2(0,4),Color("8a9668"),1)
			var source: Dictionary=samples[index] if index<samples.size() else {}
			if not source.get("valid",false): continue
			var prepared:=Renderer.prepare(source.sample,source.equipment,feet,height)
			if not prepared.valid:
				_fail("Renderer rejected row%d key%d: %s"%[row,index,str(prepared.reason_code)])
				_text("INVÁLIDO",feet-Vector2(32,20),14);continue
			var commands:=Renderer.resolve_commands(prepared.commands,Callable(pilot,"texture"))
			if not Renderer.draw_commands(self,commands,Color.WHITE): _fail("Unavailable source while drawing row%d key%d"%[row,index])
			var bounds:=Rect2()
			var first:=true
			for command: Dictionary in prepared.commands:
				var destination: Rect2=command.destination
				var points: Array[Vector2]=[destination.position,Vector2(destination.end.x,destination.position.y),destination.end,Vector2(destination.position.x,destination.end.y)]
				for point: Vector2 in points:
					var world_point: Vector2=Vector2(command.origin)+point.rotated(float(command.rotation))*float(command.factor) if command.kind=="equipment" else point
					if first: bounds=Rect2(world_point,Vector2.ZERO);first=false
					else: bounds=bounds.expand(world_point)
			if not Rect2(0,0,1100,600).encloses(bounds): _fail("Tool/body clipped by gallery viewport row%d key%d"%[row,index])
			observations.append({"row":row,"key_index":index,"height":height,"scale":height/56.0,"fixed_feet":[feet.x,feet.y],"raster_bounds":[bounds.position.x,bounds.position.y,bounds.size.x,bounds.size.y],"primary_grip_error":prepared.primary_error,"secondary_grip_error":prepared.secondary_error,"secondary_hand_active":bool(source.sample.sockets.secondary_active)})
			_text("%d · %d–%dms"%[index,roundi(float(Pilot.KEY_STARTS[index])*1000),roundi((float(Pilot.KEY_STARTS[index])+float(Pilot.KEY_DURATIONS[index]))*1000)],Vector2(x-65,294 if row==0 else 558),14)
	_text("Galeria estática: posições de apresentação fixas, nenhuma correção por alvo ou posição mundial.",Vector2(24,584),14)

func _fail(message: String) -> void:
	if message not in failures: failures.append(message)
