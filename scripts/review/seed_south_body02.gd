extends RefCounted
## Opt-in presentation only. No Game, input, inventory, target fitting or gear.
const Renderer=preload("res://scripts/semantic_renderer.gd")
const FIXTURE="res://assets/art/action_v6/seed_south_pose01/rig_cycle01/fixture.json"
const START_MS=[0,20,50,80,120,160,190,220,250,280,300]
var clip: Dictionary={}
var resolver: Callable
var error:="unconfigured"

func configure(texture_resolver: Callable) -> bool:
	clip={};resolver=texture_resolver;error="invalid_source"
	if not resolver.is_valid():return false
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	if not raw is Dictionary or raw.has("equipment"):return false
	var value: Variant=raw.get("actors",{}).get("hero",{}).get("families",{}).get("seed",{}).get("directions",{}).get("down")
	if not value is Dictionary:return false
	if value.get("equipment_mode")!="none" or int(value.get("duration_ms",0))!=320 or int(value.get("contact_ms",0))!=160:return false
	if _v(value.get("canvas"))!=Vector2(64,64) or _v(value.get("pivot"))!=Vector2(32,60) or _v(value.get("registration_offset"))!=Vector2.ZERO or float(value.get("scale_height",0))!=56.0:return false
	if _v(value.get("contact_native")).distance_squared_to(Vector2(32,60+25.0*56.0/47.0))>0.000001:return false
	if not value.get("frames") is Array or value.frames.size()!=11:return false
	for i: int in range(11):
		var row: Variant=value.frames[i]
		if not row is Dictionary or int(row.get("start_ms",-1))!=START_MS[i] or absf(float(row.get("start_phase",-1))-START_MS[i]/320.0)>1e-14:return false
		if not row.get("layers") is Array or row.layers.size()!=3:return false
		for depth: int in range(3):
			var layer: Variant=row.layers[depth]
			if not layer is Dictionary or int(layer.get("depth",-1))!=depth or not _source(layer,i):return false
		if not row.get("held_grain_visible") is bool or bool(row.held_grain_visible)!=(i in[3,4]):return false
		if not row.get("held_grain_layer") is Dictionary or not _source(row.held_grain_layer,i):return false
		if not _v(row.get("primary_hand")).is_finite():return false
	var grain: Variant=resolver.call("res://assets/art/action_v6/seed_south_pose01/grain01/full.png")
	if not grain is Texture2D or grain.get_size()!=Vector2(8,8):return false
	clip=value.duplicate(true);error="";return true

func _source(layer: Dictionary,index: int) -> bool:
	if not layer.get("path") is String or not str(layer.path).begins_with("res://assets/art/action_v6/seed_south_pose01/rig_cycle01/"):return false
	var rect:=_rect(layer.get("rect"))
	if rect!=Rect2(64*index,0,64,64):return false
	var texture: Variant=resolver.call(str(layer.path))
	return texture is Texture2D and Rect2(Vector2.ZERO,texture.get_size()).encloses(rect)

static func _v(value: Variant) -> Vector2:
	if not value is Array or value.size()!=2:return Vector2.INF
	for n: Variant in value:
		if not(n is float or n is int) or not is_finite(float(n)):return Vector2.INF
	return Vector2(float(value[0]),float(value[1]))
static func _rect(value: Variant) -> Rect2:
	if not value is Array or value.size()!=4:return Rect2()
	for n: Variant in value:
		if not(n is float or n is int) or not is_finite(float(n)):return Rect2()
	return Rect2(float(value[0]),float(value[1]),float(value[2]),float(value[3]))

func prepare(phase: float,feet: Vector2,height: float=47.0,grains_available: bool=false) -> Dictionary:
	if clip.is_empty() or not is_finite(phase) or not feet.is_finite() or not is_finite(height) or height<=0:return {"valid":false,"reason":"invalid_body_only_request"}
	var p:=clampf(phase,0,1)
	var key:=0
	for i: int in range(1,11):
		if p+1e-14>=START_MS[i]/320.0:key=i
		else:break
	var row: Dictionary=clip.frames[key]
	var factor:=height/56.0
	var size: Vector2=(Vector2(64,64)*factor).round()
	var origin: Vector2=(feet-Vector2(32,60)*factor+Vector2.ZERO*factor).round()
	var commands: Array[Dictionary]=[]
	for layer: Dictionary in row.layers:commands.append({"kind":"body","path":str(layer.path),"source":_rect(layer.rect),"destination":Rect2(origin,size),"depth":int(layer.depth)})
	if grains_available and bool(row.held_grain_visible):
		var held: Dictionary=row.held_grain_layer
		commands.append({"kind":"body","path":str(held.path),"source":_rect(held.rect),"destination":Rect2(origin,size),"depth":3})
	var grain: Dictionary={"visible":false}
	var milliseconds:=p*320.0
	if grains_available and milliseconds>=160.0 and milliseconds<250.0:
		var t:=clampf((milliseconds-160.0)/90.0,0,1)
		var hand: Vector2=origin+Vector2(34,49)*size/Vector2(64,64)
		var landing: Vector2=feet+Vector2(0,25)*height/47.0
		var at:=hand.lerp(landing,t)+Vector2(0,-4.0*sin(t*PI)*height/47.0)
		grain={"visible":true,"progress":t,"from":hand,"landing":landing,"at":at}
		commands.append({"kind":"body","path":"res://assets/art/action_v6/seed_south_pose01/grain01/full.png","source":Rect2(0,0,8,8),"destination":Rect2((at-Vector2(3,2)*factor).round(),(Vector2(8,8)*factor).round()),"depth":4})
	return {"valid":true,"equipment_mode":"none","frame":key,"phase":p,"body_origin":origin,"body_size":size,"primary_hand":origin+_v(row.primary_hand)*size/Vector2(64,64),"commands":commands,"grain":grain,"grains_available":grains_available,"held_grain_visible":grains_available and bool(row.held_grain_visible)}

func draw(canvas: CanvasItem,phase: float,feet: Vector2,height: float,tint: Color,grains_available: bool=false) -> bool:
	var pose:=prepare(phase,feet,height,grains_available)
	if not pose.valid:return false
	return Renderer.draw_commands(canvas,Renderer.resolve_commands(pose.commands,resolver),tint)
