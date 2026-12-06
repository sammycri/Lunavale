extends "estacoes.gd"
const TAKES := [
	["forja","town",Vector2(443,451),1,494.,494.,112,""],
	["rajada","town",Vector2(443,451),9,615.,615.,84,""],
	["janela","town",Vector2(775,419),1,1050.,1222.,109,""],
	["passeio","town",Vector2(460,555),1,1212.,1212.,104,"move_right"],
	["amanhecer","forest",Vector2(758,519),1,348.,566.,100,""],
	["cais","lake",Vector2(1147,680),1,1240.,1240.,95,""],
	["brejo","marsh",Vector2(1105,716),1,1220.,1220.,93,""],
	["primeira_neve","farm",Vector2(770,498),43,527.,527.,106,""],
]

func run()->void:
	if not start():quit(2);return
	var frames:=output.path_join("frames")
	if DirAccess.make_dir_recursive_absolute(frames)!=OK:quit(1);return
	var count:=0
	var duration:=1./24.
	for shot_data:Array in TAKES:
		var label:String=shot_data[0]
		var first:=float(shot_data[4])
		var end:=float(shot_data[5])
		await set_scene(shot_data[1],shot_data[2],shot_data[3],int(first))
		var here:Vector2=scene.hero
		for tick in 7:
			scene._process(duration)
			await process_frame
			await RenderingServer.frame_post_draw
		var action:String=shot_data[7]
		var nearest:=1000.
		var from:=count
		var number:=int(shot_data[6])
		for i in number:
			if i==10 and action:Input.action_press(action)
			if i==73 and action:Input.action_release(action)
			game.minutes=lerpf(first,end,i/float(number-1))
			scene._process(duration)
			await process_frame
			await RenderingServer.frame_post_draw
			var img:=root.get_texture().get_image()
			if action:nearest=minf(nearest,scene.hero.distance_to(Vector2(566,521)))
			img.save_png(frames.path_join("%04d.png"%count))
			count+=1
		shots[label]={"region":shot_data[1],"day":shot_data[3],"action":action,"minute":[first,end],"frames":[from,count-1],"travel":here.distance_to(scene.hero),"near_lamp":nearest}
		if action and (here.distance_to(scene.hero)<155. or nearest>54.):
			errors.append("A caminhada não cruzou o lampião")
	await result()
