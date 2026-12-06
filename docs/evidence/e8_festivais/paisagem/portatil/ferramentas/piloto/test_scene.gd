extends Node
## Draw every authored pose at fixed transforms with ordinary sampling.
const Rod=preload("res://scripts/rod_motion_family.gd")
const Compact=preload("res://scripts/packing_trial/compact.gd")
const FILE:="res://scripts/packing_trial/rod.res"
var bank:Resource
var play:Rod
var compact:Dictionary
var original:Dictionary
var draw:Node2D
var view:SubViewport
var poses:Array[Dictionary]=[]
var count:=0
var failure:Array[String]
var summary:Dictionary={}
var shots:=""
var example:=0
const zoom:=[
	Vector3(1,0,0),Vector3(1,.5,.3),Vector3(1.17,.29,.35),Vector3(1.25,0,0),
	Vector3(1.5,.25,.25),Vector3(1.77,-.03,.33),Vector3(2,0,0),Vector3(2,.5,.5),
]
func prep()->void:
	bank=load(FILE)
	play=Rod.load_selected(func(p:String)->Texture2D:return load(p)).family
	if not bank or not play:
		failure.append("No family")
		return
	original=play._textures.duplicate()
	compact=original.duplicate()
	for path:String in bank.sources:
		var tex:=Compact.new()
		tex.setup(bank,path)
		compact[path]=tex
	view=SubViewport.new()
	view.disable_3d=true
	view.transparent_bg=true
	view.world_2d=World2D.new()
	view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	add_child(view)
	draw=Node2D.new()
	draw.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	draw.draw.connect(paint)
	view.add_child(draw)

func build(dir:String)->void:
	poses.clear()
	var keys:Array=play._views[dir].poses.keys()
	keys.sort()
	for i in keys.size():
		var center:=Vector2((i%5)*108.+53,(i/5)*100.+73)
		var raw:Dictionary=play._views[dir].poses[keys[i]]
		poses.append(play._prepare_active(raw,center,47.))

func paint()->void:
	var i:=0
	for pose in poses:
		var tint:=Color(1.,1.,1.,.83) if i%2 else Color.WHITE
		play.draw_pose(draw,pose,tint)
		i+=1

func image(active:bool)->Image:
	play._textures=compact if active else original
	draw.queue_redraw()
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	return view.get_texture().get_image()

func go()->Dictionary:
	prep()
	if failure.is_empty():
		for dir:String in Rod.DIRECTIONS:
			build(dir)
			for z:Vector3 in zoom:
				var offset:=Vector2(z.y,z.z)
				view.size=Vector2i(Vector2(540,400)*z.x+Vector2(3,3))
				view.canvas_transform=Transform2D.IDENTITY.scaled(Vector2.ONE*z.x).translated(offset)
				var old:Image=await image(false)
				var neo:Image=await image(true)
				var match_=old.get_data()==neo.get_data()
				var key:=dir+"-"+str(z)
				if not match_:
					failure.append(key)
					if shots and example<12:
						old.save_png(shots.path_join("%02d-raw.png"%example))
						neo.save_png(shots.path_join("%02d-pack.png"%example))
						example+=1
				summary[key]={"poses":poses.size(),"matches":match_,"drawn":Compact.drawn}
				count+=poses.size()
	return {"summary":summary,"count":count,"mismatches":failure.size(),"cases":failure,
		"gpu":RenderingServer.get_video_adapter_name(),"irregular":Compact.irregular,
		"fallback":Compact.full_reads,"drawn":Compact.drawn}

