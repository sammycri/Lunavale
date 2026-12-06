extends SceneTree
## A contact sheet of the live portrait component used by encounters. All
## gestures play through _process. Read pixels only after a change and keep
## the recorded seconds from the canonical clip for playback at normal speed.
const Session=preload("res://docs/evidence/e9_interface/escrita/sessao.gd")
const Photo=preload("res://scripts/interface/escrita/photograph.gd")
const I=preload("res://scripts/interface/escrita/ink.gd")
const W=I.W
const Cues={
	"awakening":"Despertar","chart":"A carta","comb":"O favo",
	"facet":"A faceta","flower":"A flor","fray":"O fio",
	"freight":"O frete","greet":"Saudação","herbs":"Ervas",
	"joinery":"O encaixe","knot":"O nó","knots":"Os nós",
	"ladle":"A concha","lend":"Empréstimo","linen":"Linho",
	"listen":"Escuta","net":"A rede","notebook":"O caderno",
	"observation":"Um detalhe","records":"Anotações","seal":"O selo",
	"seeds":"Sementes","sorting":"A escolha","survey":"Exame",
	"warning":"Um aviso","waves":"As ondas","berry":"A fruta","seedling":"A muda"
}
var entries:Array[Dictionary]
var result:Dictionary
var defects:=PackedStringArray()
var out:=OS.get_environment(Session.OUTPUT)
var app:Node
func _initialize()->void:
	main.call_deferred()

func main()->void:
	app=Session.attach(self)
	if not app:return
	root.size=Vector2i(960,540)
	root.content_scale_size=root.size
	for npc:Dictionary in Photo.Markers.NPCS:
		var poses:Dictionary=app._portrait_clips.get(npc.id,{})
		if npc.id=="celia":poses={"berry":true,"seedling":true}
		for cue:String in poses:
			entries.append({"speaker":npc.id,"name":npc.name,"cue":cue,"key":npc.id+"-"+cue})
	for chunk:int in range(0,entries.size(),12):
		await live(entries.slice(chunk,chunk+12))
		print("Folha ",chunk/12+1)
	var f:=FileAccess.open(out.path_join("poses.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify({"trial":"--study" in OS.get_cmdline_user_args(),"rate":.25,
		"entries":entries,"shots":result,"defects":defects}))
	f.close()
	var released:=await Session.Shutdown.shutdown(self,app)
	for issue:String in defects:printerr(issue)
	print("PASS quadro" if defects.is_empty() else "FAIL quadro")
	quit(0 if defects.is_empty() and released.released else 1)

func live(actors:Array[Dictionary])->void:
	var deck:=Control.new()
	deck.position=Vector2.ZERO
	deck.size=Vector2(960,540)
	var cards:Dictionary
	app.ui.add_child(deck)
	var tick:=0
	Engine.time_scale=.001
	for who:Dictionary in actors:
		var sheet:=I.surface(deck)
		sheet.position=Vector2(8+157*(tick%6),30+216*(tick/6))
		sheet.size=Vector2(155,204)
		var words:=W.vertical(sheet,4)
		var sequence:Array[Dictionary]=app.village_portrait_frames(who.speaker,who.cue)
		var frame:=Photo.frame(words,who.speaker,null,sequence,"Face",96)
		frame.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
		I.title(words,who.name,18).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		I.body(words,Cues[who.cue],15,I.FADED).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		var key:String=who.key
		cards[key]={"node":sheet,"face":frame.get_node("Face"),"frames":sequence}
		result[key]={}
		tick+=1
	for i:int in 5:await process_frame
	Engine.time_scale=.25
	var at:=Time.get_ticks_msec()
	var done:=false
	while not done and Time.get_ticks_msec()-at<35000:
		await RenderingServer.frame_post_draw
		var screen:Image
		done=true
		for key:String in cards:
			var actor:Dictionary=cards[key]
			var n:int=actor.face.frame_index
			done=done and n==actor.frames.size()-1
			if result[key].has(n):continue
			if screen==null:screen=root.get_texture().get_image()
			var box:=Rect2i(actor.node.get_global_rect())
			var bounds:=Rect2i(actor.face.get_global_rect())
			var photo:=screen.get_region(box)
			var name_:="%s-%02d.png"%[key,n]
			if photo.save_png(out.path_join(name_))!=OK:defects.append(name_)
			result[key][n]={"time_ms":Time.get_ticks_msec()-at,"seconds":actor.frames[n].seconds,
				"box":[bounds.position.x-box.position.x,bounds.position.y-box.position.y,bounds.size.x,bounds.size.y],
				"photo":name_}
	Engine.time_scale=1.0
	for key:String in cards:
		if result[key].size()!=cards[key].frames.size():defects.append("Quadro ausente em "+key)
	if not done:defects.append("Um gesto ficou parado")
	deck.queue_free()
	await process_frame
	await process_frame
