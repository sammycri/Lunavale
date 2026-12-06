extends SceneTree
const A:=preload("res://scripts/interface/atelier.gd")
func _initialize():
	for base:FontFile in [A.TITLE_FACE,A.READING_FACE]:
		print(base.get_supported_variation_list())
		for tag:Variant in ["wght","weight",0x77676874]:
			for w:int in [300,700]:
				var font:=FontVariation.new()
				font.base_font=base
				font.variation_opentype={tag:float(w)}
				print(tag," ",w," ",font.get_string_size("Lunavale",HORIZONTAL_ALIGNMENT_LEFT,-1,27))
	quit()
