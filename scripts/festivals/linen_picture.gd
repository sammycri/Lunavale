extends RefCounted
## Coordinates of every impression are relative to the SAME cut of linen.
## Only the two matrix indices and two locations are saved. Display on the
## press, the village line or a page of the album reconstructs the motif.
const Art = preload("res://scripts/festivals/illustrations.gd")
const SHEET := Vector2(336,168)
const HALF := Vector2(168,168)
const FIRST := Vector2(38,36)
const STEP := Vector2(52,48)
const MARK_AREA := Vector2(48,46)
const NAMES := ["samambaia", "capuchinha", "salgueiro", "trevo"]
const MOTIFS := ["linen_print_0","linen_print_1","linen_print_2","linen_print_3"]


static func cell_center(rect: Rect2, cell: int) -> Vector2:
	@warning_ignore("integer_division")
	var grid := Vector2(cell % 3,cell / 3)
	return rect.position+(FIRST+STEP*grid)*rect.size/SHEET


static func impression_rect(rect: Rect2, cell: int) -> Rect2:
	var size := rect.size/SHEET*MARK_AREA
	return Rect2(cell_center(rect,cell)-size*.5,size)


static func motif_rect(rect: Rect2, cell: int, motif: int) -> Rect2:
	if motif<0 or motif>=MOTIFS.size():
		return Rect2()
	var native := Art.natural_rect(MOTIFS[motif],Vector2.ZERO).size
	# Prints use the exact outline of the leaf matrix. This computation
	# belongs to both sides of the crease, including the odd-width fronds.
	var size := (native*rect.size/SHEET).round().max(Vector2.ONE)
	return Rect2((cell_center(rect,cell)-size*.5).round(),size)


static func _stamp(canvas: CanvasItem, r: Rect2, work: Dictionary, tint: Color) -> void:
	var src: Variant=work.get("motifs",[])
	var cells: Variant=work.get("cells",[])
	if not (src is Array or src is PackedInt32Array) or not (cells is Array or cells is PackedInt32Array):
		return
	var count:=mini(2,mini(src.size(),cells.size()))
	for n in count:
		var leaf:=int(src[n])
		var cell:=int(cells[n])
		if cell<0 or cell>=9 or leaf<0 or leaf>=MOTIFS.size():continue
		var tex:=Art.texture(MOTIFS[leaf])
		if tex:
			canvas.draw_texture_rect(tex,motif_rect(r,cell,leaf),false,tint)


static func draw_cloth(canvas: CanvasItem, rect: Rect2, work: Dictionary, unfold := 1.0,
		tint := Color.WHITE, mount := Transform2D.IDENTITY) -> void:
	var fabric := Art.texture("linen_cloth")
	if not fabric or not rect.has_area():return
	# Quantize in pairs of pixels about the crease to preserve symmetry.
	# A rotation of the right half from edge-on to flat produces a receding
	# shadow at the fold and raises the far edge just before it settles.
	var w := maxf(1,roundf(.5*rect.size.x))
	var h := maxf(1,roundf(rect.size.y))
	var left := rect.position.round()
	var half := Vector2(w,h)
	var r := Rect2(Vector2.ZERO,Vector2(w*2,h))
	var b := Rect2(Vector2.ZERO,half)
	var ready := mount*Transform2D(0.0,left)
	canvas.draw_set_transform_matrix(ready)
	canvas.draw_texture_rect_region(fabric,b,Rect2(Vector2.ZERO,HALF),tint)
	_stamp(canvas,r,work,tint)
	var u:=clampf(unfold,0.0,1.0)
	if u>0.0:
		var flat:=sin(u*PI*.5)
		var upper:=Vector2(flat,-.10*sin(PI*u))
		var edge:=ready*Transform2D(upper,Vector2.DOWN,Vector2(w,0))
		var lit:=tint.darkened(.25*(1.0-flat))
		canvas.draw_set_transform_matrix(edge)
		canvas.draw_texture_rect_region(fabric,b,Rect2(Vector2(168,0),HALF),lit)
		var mirror:=Transform2D(Vector2.LEFT,Vector2.DOWN,Vector2(w,0))
		canvas.draw_set_transform_matrix(edge*mirror)
		_stamp(canvas,r,work,lit)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


static func breeze(point: Vector2, width: float, tilt: float, gust: float) -> Transform2D:
	var slope:=tilt/maxf(width,1)
	# The complete top edge (including both pins) remains fixed. Wind
	# lifts the hem, without moving either pin sideways on the line.
	var swing:=clampf(gust,-.50,.50)
	var v:=Vector2(swing,sqrt(1.0-swing*swing))
	return Transform2D(Vector2(1,slope),v,point)
