extends RefCounted
## Replenished fish, a growing spring and the two crystals of the archive
## are physical tokens of the actual offerings made in the campaign.
const Art:=preload("chamber.gd")

static func overlay(on:CanvasItem,art:Art,at:Vector2,t:float,amount:float)->void:
	if amount<=0.:return
	var ink:=Color(1.,1.,1.,amount)
	match art.place:
		"water_shrine":
			var basin:=at+Vector2(-8,-29)
			for n in 2:
				var phase:=t*.82+n*PI+.34
				var pos:=basin+Vector2(cos(phase)*17.5,sin(phase)*3.1)
				var title:="fish%d_%d"%[n,posmod(roundi(atan2(cos(phase)*.52,-sin(phase))*16./TAU),16)]
				var box:Rect2=art.cuts[title]
				art.stamp(on,title,pos+Vector2(0,box.size.y*.5),Color(.95,1.,.94,.82*amount))
			art.stamp(on,"lirio",basin+Vector2(27,1),ink)
		"leaves_shrine":
			var foot:=at-Vector2(0,38)
			var h:=roundf(16.+24.*amount)
			var drift:=roundf(sin(t*.83)*.76)
			art.rectangle(on,"flower",Rect2(foot-Vector2(19-drift,h),Vector2(38,h)),ink)
			art.glow(on,foot-Vector2(0,23),Vector2(72,62),Color(.89,1.,.61,.20*amount))
		"echo_shrine":
			art.stamp(on,"rotor",at-Vector2(0,27),ink)
			for offset in [-39,39]:
				var foot:=at+Vector2(offset,-38)
				art.stamp(on,"gem",foot,ink)
				var glow:=.25+.12*cos(t*1.9+offset)
				art.glow(on,foot-Vector2(0,10),Vector2(40,34),Color(.96,.72,1.,glow*amount))

