extends RefCounted
## Shared trim between a visiting craft, its stall and the take-home receipt.
const INK:=Color("#472d22")
const ACCENTS := {
	&"post":Color("#844332"), &"linen":Color("#536936"),
	&"boats":Color("#365b60"), &"stones":Color("#69536b"), &"broth":Color("#903e29")
}


static func tone(style: StringName) -> Color:
	return ACCENTS.get(style, INK)


static func paint(canvas:Control, style:StringName, accent:Color, inside:Rect2) -> void:
	var size:=canvas.size
	var paper:=Rect2(Vector2.ZERO,size)
	var stock:=Color("#ededd3")
	match style:
		&"boats":stock=Color("#e4ecda")
		&"stones":stock=Color("#ede6df")
		&"broth":stock=Color("#f8e6ca")
	canvas.draw_rect(paper,INK)
	canvas.draw_rect(paper.grow(-2),stock)
	canvas.draw_rect(paper.grow(-6),accent.lerp(stock,.6),false,1)
	var st:=PackedVector2Array()
	for x in range(10,int(size.x)-18,18):
		var n:=Vector2(float(x),4.0)
		match style:
			&"linen":
				st.append_array(PackedVector2Array([n,n+Vector2(4,0),n+Vector2(7,0),n+Vector2(11,0)]))
			&"boats":
				st.append_array(PackedVector2Array([n,n+Vector2(8,2),n+Vector2(8,2),n+Vector2(12,-1)]))
			&"stones":
				for i in 3:
					st.append(n+Vector2(4*i,2));st.append(n+Vector2(4*i,-i))
			&"broth":
				st.append_array(PackedVector2Array([n,n+Vector2(4,2),n+Vector2(4,2),n+Vector2(8,0)]))
	if not st.is_empty():
		canvas.draw_multiline(st,accent,1.5)
	if inside.size.x>0:
		canvas.draw_rect(inside.grow(2),accent.darkened(.45))
		canvas.draw_rect(inside.grow(4),accent,false,1)
