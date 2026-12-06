extends "res://docs/evidence/e8_festivais/paisagem/interiores/luz/capturar.gd"
## Actual room paintings. Preserve source pixels in a common plate.
const SIZE:=Vector2i(784,596)
const Takes:=[
	["no_vitral","celia_house",1,423.,754.,111,""],
	["chuva_na_vidraca","flora_conservatory",4,604.,609.,96,""],
	["acesas","sora_observatory",1,1054.,1252.,118,""],
	["oficina","bento_workshop",1,1124.,1185.,96,""],
	["tarde_em_casa","farm_house",1,978.,985.,84,"move_up"],
	["arquivo","amelia_archive",43,637.,638.,92,""],
]
func run()->void:
	if not start():quit(2);return
	await resize_to(Vector2(1080,738))
	var frames:=output.path_join("frames")
	if DirAccess.make_dir_recursive_absolute(frames)!=OK:quit(2);return
	for shot in Takes:
		var first:=iterations
		select(shot[1],shot[2])
		await settle(shot[3])
		var before:Vector2=scene.hero
		var movement:String=shot[6]
		if not movement.is_empty():Input.action_press(movement)
		for i in int(shot[5]):
			await settle(lerpf(shot[3],shot[4],smoothstep(0.,shot[5]-1.,i)),1)
			var room:=capture()
			var frame:=Image.create_empty(SIZE.x,SIZE.y,false,room.get_format())
			frame.fill(Color("142320"))
			frame.blit_rect(room,Rect2i(Vector2i.ZERO,room.get_size()),(SIZE-room.get_size())/2)
			if frame.save_png(frames.path_join("%04d.png"%iterations))!=OK:errors.append("Film writing failed")
			iterations+=1
		var progress:=before.distance_to(scene.hero)
		if movement:
			Input.action_release(movement)
			if progress<14.:errors.append("No movement in "+str(shot[1]))
		report[shot[0]]={"frames":[first,iterations-1],"room":shot[1],"day":shot[2],"minute":[shot[3],shot[4]],"action":movement,"travel":progress}
	finish()

