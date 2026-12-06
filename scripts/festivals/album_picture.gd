extends Control
## Illustration mounted on the left leaf. The card turns around its vertical
## centre so the stamp seen on the back belongs to the actual shown edition.
const PostTable = preload("res://scripts/festivals/post_table.gd")
const Art = preload("res://scripts/festivals/illustrations.gd")
const Boats = preload("res://scripts/festivals/album_boats.gd")
const Stones = preload("res://scripts/festivals/album_stones.gd")
const Broth = preload("res://scripts/festivals/album_broth.gd")
const Linen = preload("res://scripts/festivals/album_linen.gd")
const Words = preload("res://scripts/festivals/album_words.gd")

var event_id := ""
var piece := false
var work: Dictionary
var mounted := false
var song_time:float=-1
var still:bool=false
var back := false
var progress := 1.0
var _paper: StyleBoxTexture


func prepare(id: String, is_piece:bool, authored: Dictionary, with_piece:bool) -> void:
	event_id=id
	piece=is_piece
	work=authored
	song_time=-1
	mounted=with_piece
	mouse_filter=MOUSE_FILTER_IGNORE
	progress=1.0

	back=false
	queue_redraw()


func animate(is_reverse: bool, tick: float) -> void:
	back=is_reverse
	progress=clampf(tick,0,1)
	queue_redraw()


func _fit(key:String, bounds:Vector2, limit:float) -> Rect2:
	var img := Art.texture(key)
	if not img: return Rect2()
	var original := img.get_size()
	var area := (original*minf(limit,minf(bounds.x/original.x,bounds.y/original.y))).round()
	return Rect2(((size-area)*.5).round(),area)


func _place(key:String, rect:Rect2, tint := Color.WHITE) -> void:
	var img := Art.texture(key)
	if img and rect.size.x>=1 and rect.size.y>=1:
		draw_texture_rect(img,Rect2(rect.position.round(),rect.size.round()),false,tint)


func _draw() -> void:
	if event_id.is_empty() or minf(size.x,size.y)<8:
		return
	if event_id=="boats" and not piece:
		Boats.paint(self,size,work,back,progress,mounted)
		return
	if event_id=="stones" and not piece:
		Stones.paint(self,size,work,back,song_time,mounted,still)
		return
	if event_id=="broth" and not piece:
		Broth.paint(self,size,work,back,progress,mounted)
		return
	if event_id=="linen" and not piece:
		Linen.paint(self,size,work,back,progress,mounted)
		return
	if event_id=="post" and not piece:
		_card()
		return
	var key := event_id+("_piece" if piece else "_keepsake")
	var r := _fit(key, size-Vector2(9,8),2.0)
	_place(key,Rect2(r.position+Vector2(2,3),r.size),Color(.21,.11,.10,.31))
	_place(key,r)


func _card() -> void:
	var sheet := _fit("post_keepsake",size-Vector2(30,30) if mounted and size.y>95 else size-Vector2(8,8),1.17)
	if mounted:
		# A larger sheet of Amélia's paper sits under the card. The swallow
		# motif remains visible below its lower edge on both sides of the card.
		var border := 9 if size.y>95 else 3
		var paper := sheet.grow(border)
		paper.position.y += 2
		draw_rect(Rect2(paper.position+Vector2(2,2),paper.size),Color(.25,.12,.08,.23))
		if not _paper:
			_paper=StyleBoxTexture.new()
			_paper.texture=Art.texture("memory_mount")
			for side in [SIDE_TOP,SIDE_BOTTOM,SIDE_LEFT,SIDE_RIGHT]:
				_paper.set_texture_margin(side,5)
		draw_style_box(_paper,paper)
		if size.y>95:
			_place("memory_swallow",Rect2(paper.end-Vector2(25,11),Vector2(17,14)))
	var reverse := back if progress>=.5 else not back
	var turn := maxf(.018,absf(cos(smoothstep(0.0,1.0,progress)*PI)))
	var rect := sheet
	rect.size.x=maxf(1,roundf(sheet.size.x*turn))
	rect.position.x=roundf(sheet.get_center().x-rect.size.x*.5)
	var tone := lerpf(.78,1,turn)
	var tint := Color(tone,tone,tone)
	var image_key := "post_letter" if reverse else "post_keepsake"
	_place(image_key,Rect2(rect.position+Vector2(2,3),rect.size),Color(.24,.09,.05,.26))
	if not reverse:
		draw_set_transform(Vector2(rect.position.x,0),0,Vector2(turn,1.0))
		PostTable.draw_keepsake(self,Rect2(Vector2(0,rect.position.y),sheet.size),str(work.get("stamp","")))
		draw_set_transform(Vector2.ZERO)
	else:
		_place(image_key,rect,tint)
	if reverse:
		var mark := maxi(0,Words.MARKS.find(str(work.get("stamp","roof"))))
		var r := Rect2(rect.position+rect.size*Vector2(.63,.28),rect.size*Vector2(.20,.41))
		_place("post_mark_"+str(mark),r,tint)
		var emblem := Rect2(rect.position+rect.size*Vector2(.13,.30),rect.size*Vector2(.27,.38))
		_place("post_roof",emblem,Color(.61,.42,.34,.72)*tint)
