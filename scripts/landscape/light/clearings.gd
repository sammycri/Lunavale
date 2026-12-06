extends RefCounted
## Slits of morning sun at the transitions from a high canopy to a clearing.
## Each tuple anchors the start of the opening, length, width and its density.
## Directions follow the canopy shadows. Open fields need no shafts.
const RIBBON := preload("res://assets/art/landscape/light/through_leaves.res")
const OPENINGS := {
	"farm":[[73,252,333,78,.70],[168,64,312,64,.50],[308,381,207,45,.47]],
	"town":[[44,187,310,67,.78],[363,72,174,42,.40]],
	"forest":[[94,275,397,112,.72],[346,117,275,89,.68],[588,314,300,90,.88],[677,120,292,66,.54],[1186,756,302,53,.53]],
	"grove":[[115,195,361,107,.80],[378,59,256,64,.68],[485,590,279,65,.49]],
	"marsh":[[167,267,355,112,.69],[364,61,284,80,.46],[1040,118,217,61,.38]],
	"lake":[[120,230,325,75,.72],[235,475,244,59,.55]],
	"stone":[[85,242,330,86,.64],[90,111,168,42,.52]]
}

static func apertures(canvas: CanvasItem, region:String,direction:Vector2)->void:
	var orient:=atan2(direction.y,maxf(.24,direction.x))
	for v:Array in OPENINGS.get(region,[]):
		var root:=Vector2(v[0],v[1])
		var dimensions:=Vector2(v[2],v[3])
		canvas.draw_set_transform(root,orient)
		canvas.draw_texture_rect(RIBBON,Rect2(0,-dimensions.y*.5,dimensions.x,dimensions.y),false,Color(0,0,0,v[4]))
	canvas.draw_set_transform(Vector2.ZERO)
