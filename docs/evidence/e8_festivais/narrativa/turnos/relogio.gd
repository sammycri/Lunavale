extends "res://scripts/festivals/campaign.gd"
const Plans = preload("res://docs/evidence/e8_festivais/narrativa/turnos/planos.gd")
var save_directory:="user://turnos"
var rehearsal:Dictionary={}
var model_id:=""

func _draw()->void:
	if model_id.is_empty():
		super._draw()
		return
	draw_set_transform_matrix(get_global_transform_with_canvas().affine_inverse())
	draw_rect(Rect2(0,0,960,540),Color("675b62"))
	var directions:Array[Vector2]=[Vector2(1,1),Vector2.DOWN,Vector2(-1,1)]
	for index:int in range(3):
		draw_character(model_id,Vector2(160+320*index,468),directions[index],"idle",.05,310.0)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _ready()->void:
	DirAccess.make_dir_recursive_absolute(save_directory)
	Game.save_override=save_directory.path_join("state.json")
	expanded_exteriors=true
	super._ready()

func allowed(id:String)->bool:
	match id:
		"rony": return Game.flag("boss4") and not RonyEscort.active(Game)
		"dora": return not Game.community_meal_pending()
		"clovis": return Game.clovis
	return true

func _resident_goal(npc:Dictionary,raining:bool)->Dictionary:
	if not rehearsal.is_empty() and allowed(npc.id):
		var plan:=Plans.goal(rehearsal,npc.id,Game.minutes)
		if not plan.is_empty():return plan
	return super._resident_goal(npc,raining)
