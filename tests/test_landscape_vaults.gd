extends SceneTree
## Pure resource/transition regression. Does not launch or save a campaign.
const Vault:=preload("res://scripts/landscape/depths/vault.gd")
const L:=preload("res://scripts/e4_leaves_shrine.gd")
const W:=preload("res://scripts/e4_water_shrine.gd")
const E:=preload("res://scripts/e4_echo_shrine.gd")
var total:=0
var failed:=0

func _initialize()->void:
	run.call_deferred()

func expect(condition:bool,hint:String)->void:
	total+=1
	if not condition:
		printerr("FAIL ",hint)
		failed+=1

func run()->void:
	var parent:=Node2D.new()
	root.add_child(parent)
	var vault:=Vault.new()
	parent.add_child(vault)
	for index in range(3):
		var area:String=Vault.Palette.PLACES[index]
		var room:Dictionary
		if index==0:room=W.build_room(0,false)
		if index==1:room=L.build_room(0,false)
		if index==2:room=E.build_room(0,0,false)
		var mounted:=vault.setup(room,area,room.bounds)
		expect(mounted,area+" mural")
		if not mounted:continue
		expect(vault.phase==Vector4.ZERO,area+" dormant")
		expect(not vault.pieces.is_empty(),area+" props")
		var sheet:=Rect2(Vector2.ZERO,vault.stage.sprites.get_size())
		var visited:Array[Rect2]
		for label:String in vault.stage.cuts:
			var box:Rect2=vault.stage.cuts[label]
			expect(box.has_area() and sheet.encloses(box),area+" bounds "+label)
			for prior in visited:
				expect(not prior.intersects(box),area+" overlap "+label)
			visited.append(box)
		if area==W.AREA:room.state=W.RETURN
		elif area==L.AREA:room.state=L.ALL
		else:room.progress=3
		var goal:=vault.targets()
		expect(goal.w==1.,area+" passage")
		vault.tick(.045,false)
		expect(vault.phase.w>0. and vault.phase.w<1.,area+" interpolated")
		room.restored=true
		vault.tick(.5,false)
		expect(vault.phase==goal and vault.recovered==1.,area+" restored")
		vault.tick(.9,true)
		expect(vault.age==0.,area+" quiet")
		var previous:WeakRef=weakref(vault.stage)
		vault.clear()
		expect(not vault.visible and not vault.is_processing() and vault.stage==null,area+" off")
		expect(previous.get_ref()==null,area+" release")
	parent.free()
	print("Landscape shrine regression ",total," checks, ",failed," errors")
	quit(1 if failed>0 else 0)

