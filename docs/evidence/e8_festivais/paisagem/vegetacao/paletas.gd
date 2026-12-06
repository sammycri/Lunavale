extends RefCounted

const WINTER={
	"bare_oak":["oak","maple","elder_linden","wide_linden","shelter_oak"],
	"bare_beech":["lean_beech","willow","tall_beech","lean_willow"],
	"snow_chestnut":["deep_oak","chestnut","alder"],
	"bare_hollow":["hollow_oak","whispering_fig","bent_cherry"],
	"snow_broadleaf":["swamp_cypress","linden"],
	"bare_hazel":["hazel","hazel_nut","rowan","red_apple","orchard_apple","orchard_empty"],
	"snow_fir":["fir","dark_fir"],
	"snow_old_fir":["old_fir","young_fir"],
	"snow_pine":["lean_pine","sparse_fir","yew"],
	"bare_poplar":["poplar"],
	"bare_almond":["pale_pear","young_cherry","almond","blush_tree"],
	"bare_birch":["birch","silver_birch"],
	"bare_rose":["rose","elder","dog_rose"],"snow_juniper":["spruce_bank","juniper","broom"],
	"snow_laurel":["laurel","medicinal"],"snow_reed":["reeds","cattail","iris","loosestrife"],
	"snow_bracken":["fern","lupine","horsetail","hart_fern","lavender","bee_balm"],"snowdrop":["daisy","marigold","buttercup","bluebell"],
	"snow_bank":["hydrangea","fern_bank"],"bare_bank":["phlox","daisy_bank"],
	"snow_spike":["grass","star_moss","poppy","saxifrage","thyme","chanterelle"],
}
const ORIGINAL=["coleta","geada","neve","sereno"]
const WOOD=["pomar","brejo","copas","dossel","agulhas","vultos"]
const EVERGREEN=["agulhas","yew","swamp_cypress","laurel","spruce_bank"]
const BLOOM=["bent_cherry","young_cherry","pale_pear","almond","blush_tree"]
const CARMINE=["maple","red_apple","swamp_cypress","bent_cherry","rowan","young_cherry"]
const GOLD=["willow","lean_willow","poplar","birch","silver_birch","alder","linden","wide_linden","hazel","elder_linden"]
const OLIVE=["shelter_oak","deep_oak","whispering_fig","chestnut","laurel","reeds","medicinal","spruce_bank"]

var swatches:Dictionary


func variants(source:Image,name:String,profile:Dictionary) -> void:
	profile["winter"]=name
	for k:String in WINTER:
		if name in WINTER[k]:profile.winter=k
	var board:=str(profile.source)
	if board in ORIGINAL or board in EVERGREEN or name in EVERGREEN:return
	var base: String = profile.path
	for season:int in [1,2]:
		var label: String = ["","summer","autumn"][season]
		var path: String = base.trim_suffix(".png")+"_"+label+".png"
		profile[label]=path
		var copy:=Image.create_empty(source.get_width(),source.get_height(),false,Image.FORMAT_RGBA8)
		swatches.clear()
		for y in range(source.get_height()):
			for x in range(source.get_width()):
				var c:=source.get_pixel(x,y)
				if c.a<.5:continue
				if not swatches.has(c):
					swatches[c]=_color(c,board in WOOD,name,season)
				copy.set_pixel(x,y,swatches[c])
		copy.save_png(path)


func empty_fruit(source:Image)->Image:
	var result:=Image.create_from_data(source.get_width(),source.get_height(),false,Image.FORMAT_RGBA8,source.get_data())
	for y in range(roundi(source.get_height()*.79)):
		for x in range(source.get_width()):
			var c:=source.get_pixel(x,y)
			if c.r<.26 or c.a<.5:continue
			if c.r>=1.24*c.g and c.r>=1.15*c.b:
				var light:=c.get_luminance()
				result.set_pixel(x,y,_ramp(light,Color("142b38"),Color("5a7f43"),Color("ead770")))
	return result


func _color(c:Color,tree:bool,name:String,season:int)->Color:
	var petals:=tree and name in BLOOM and ((c.r>1.14*c.g and c.b>c.g*.83) or (c.r>.76 and c.g>.66 and c.b>.54))
	if not petals and not (c.g>c.r*.88 and c.g>=c.b*.84):return c
	var v:=c.get_luminance()
	var tint:Color
	if season==1:
		tint=_ramp(v,Color("102735"),Color("408657"),Color("dfec80"))
	elif name in CARMINE:
		tint=_ramp(v,Color("30283a"),Color("b94a48"),Color("ffbb61"))
	elif name in GOLD:
		tint=_ramp(v,Color("282d3e"),Color("ac7a39"),Color("ffda65"))
	elif name in OLIVE or not tree:
		tint=_ramp(v,Color("1c3236"),Color("828a40"),Color("f2c776"))
	else:
		tint=_ramp(v,Color("312437"),Color("aa5b39"),Color("ffcb6b"))
	return tint if petals else c.lerp(tint,.72 if season==1 else .96)


func _ramp(v:float,shadow:Color,middle:Color,sun:Color)->Color:
	if v<=.47:return shadow.lerp(middle,smoothstep(.08,.50,v))
	return middle.lerp(sun,smoothstep(.43,.91,v))

