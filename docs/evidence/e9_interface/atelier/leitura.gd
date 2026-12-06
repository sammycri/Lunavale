extends SceneTree
const A:=preload("res://scripts/interface/atelier.gd")
const W:="AaBbCcDdEeFfGgHhIiJjKkLlMmNnOoPpQqRrSsTtUuVvWwXxYyZz0123456789áàãâéêíóôõúçüÁÀÃÂÉÊÍÓÔÕÚÇÜ…·—“”«»×←↑→↓"
func _initialize()->void:
	var styles:={}
	var misses:=0
	for pair in [["título",A.heading_font()],["texto",A.body_font()],["comando",A.button_font()]]:
		var font:Font=pair[1]
		var absent:=""
		for c in W:
			if not font.has_char(c.unicode_at(0)):absent+=c
		misses+=absent.length()
		var spans:={}
		for points:int in [13,16,20,24]:
			spans[points]=str(font.get_string_size("Célia · Estações",HORIZONTAL_ALIGNMENT_LEFT,-1,points))
		styles[pair[0]]={"name":font.get_font_name(),"missing":absent,"spans":spans,"glyphs":len(W)}
	var out:=FileAccess.open(OS.get_environment("LUNAVALE_E8_OUTPUT").path_join("fontes.json"),FileAccess.WRITE)
	out.store_string(JSON.stringify(styles))
	out.close()
	print("Missing ",misses," ",styles)
	quit(0 if misses==0 else 1)
