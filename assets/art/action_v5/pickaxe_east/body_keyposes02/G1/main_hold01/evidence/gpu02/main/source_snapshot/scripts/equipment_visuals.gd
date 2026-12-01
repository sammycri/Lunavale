class_name EquipmentVisuals
extends RefCounted
## Body motion never depends on the item or material. All equipment uses a grip.
const KINDS := ["sword","hoe","pickaxe","watering"]
const TIERS := ["starter","copper","iron","lunar"]
var definitions: Dictionary = {}
var textures: Dictionary = {}

func _init() -> void:
	var path := "res://assets/art/equipment_v3/equipment.json"
	if FileAccess.file_exists(path):
		var data = JSON.parse_string(FileAccess.get_file_as_string(path))
		if data is Dictionary: definitions = data

func item(kind: String, tier: int) -> Dictionary:
	return definitions.get("%s_%s" % [kind,TIERS[clampi(tier,0,3)]],{})

func texture(kind: String, tier: int) -> Texture2D:
	var key := "%s:%d" % [kind,clampi(tier,0,3)]
	if textures.has(key): return textures[key]
	var data := item(kind,tier)
	if data.is_empty(): return null
	var atlas_path: String = data.path
	if not textures.has(atlas_path): textures[atlas_path] = load(atlas_path)
	var rect: Array = data.rect
	var frame := AtlasTexture.new()
	frame.atlas = textures[atlas_path]
	frame.region = Rect2(rect[0],rect[1],rect[2],rect[3])
	frame.filter_clip = true
	textures[key] = frame
	return frame

static func tool_kind(slot: int) -> String:
	return {0:"hoe",2:"watering",3:"pickaxe",4:"sword"}.get(slot,"")

static func grip_pose(direction: Vector2, phase: float, kind: String) -> Dictionary:
	# A local hand socket and one reusable motion curve; only item shape changes.
	var aim := direction.normalized() if direction.length_squared()>0.01 else Vector2.DOWN
	var t := clampf(phase,0,1)
	var strike := smoothstep(0.18,0.62,t)
	var recover := smoothstep(0.68,1.0,t)
	var ready := Vector2(aim.x*10,-23+aim.y*3)
	var raised := Vector2(-aim.x*8,-40)
	var contact := Vector2(aim.x*15,-22+aim.y*11)
	var hand := ready.lerp(raised,smoothstep(0,0.22,t))
	hand = hand.lerp(contact,strike).lerp(ready,recover)
	var angle := lerpf(-0.6,aim.angle()+PI/2,strike)
	if kind=="watering":
		hand = ready.lerp(contact,sin(t*PI))
		angle = sin(t*PI)*0.65*(1 if aim.x>=0 else -1)
	return {"hand":hand,"angle":angle,"behind":aim.y< -0.25 and t<0.65}
