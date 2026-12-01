extends SceneTree
## Synthetic geometry fixture only. The borrowed hoe pixels are NOT a pickaxe
## art candidate; no draw/input/pose-quality approval is made by this test.
const Motion=preload("res://scripts/semantic_motion.gd")
const Geometry=preload("res://scripts/resource_geometry.gd")
const SOURCE="res://assets/art/action_v5/hoe_east/skeleton_02/sequence/fixture.json"
var checks:=0
var failures: Array[String]=[]

func _initialize() -> void: _run.call_deferred()
func _check(value: bool,message: String) -> void:
	checks+=1
	if not value: failures.append(message)

func _run() -> void:
	var raw: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(SOURCE))
	var clip: Dictionary=raw.actors.hero.families.hoe.directions.right.duplicate(true)
	var equipment: Dictionary=raw.equipment.hoe.starter.east.duplicate(true)
	var contact:=Vector2(32,60)+(Vector2.DOWN*25-Vector2(0,Geometry.FACE_HEIGHT))*56.0/47.0
	var primary:=contact-Vector2(14,-34).rotated(PI)
	var secondary:=primary+Vector2(0,-12).rotated(PI)
	var frame: Dictionary=clip.frames[7].duplicate(true)
	frame.start_phase=0
	frame.sockets={"primary_hand":[primary.x,primary.y],"secondary_hand":[secondary.x,secondary.y],"secondary_active":true}
	frame.tool={"view_id":"synthetic","visible":true,"origin":[primary.x,primary.y],"rotation":PI,"depth":10}
	clip.frames=[frame]; clip.contact_frame=0; clip.contact_native=[contact.x,contact.y]
	clip.review_status="synthetic_geometry_fixture"
	Motion._manifest={"schema_version":1,"actors":{"hero":{"families":{"pickaxe":{"directions":{"down":clip}}}}},"equipment":{"pickaxe":{"starter":{"synthetic":equipment}}}}
	Motion._loaded=true
	var original:=Motion._manifest.duplicate(true)
	var game:=root.get_node("Game")
	var removed: Dictionary=game.removed.duplicate()
	var main: Node=load("res://scripts/main.gd").new()
	var world: Node=load("res://scripts/world.gd").new()
	main.world=world
	main.art=ArtLibrary.new()
	main.hero=Vector2(500,200)
	var ore: Dictionary={"id":"synthetic:world-order:ore","kind":"stone","pos":Vector2(500,230),"hp":3}
	world.resources=[ore]
	main.active_mining_contact={"allowed":true,"resource_id":ore.id,"resource_position":ore.pos}
	var motion: Dictionary={"equipment_kind":"pickaxe","direction":"down","phase":0.5,"equipment_tier":0}
	_check(main.semantic_mining_layers(motion).is_empty(),"Unapproved dataset never enters the world packet without authoring opt-in")
	main.semantic_motion_preview=true
	var plan: Dictionary=main.semantic_mining_layers(motion)
	_check(Motion._manifest==original,"Building world packets leaves the synthetic pose and metadata unchanged")
	_check(not plan.is_empty(),"Committed mineral behind the body creates a split plan for an explicit synthetic fixture")
	if not plan.is_empty():
		_check(plan.sort_y==Geometry.sort_position(ore).y,"Foreground uses the exact captured mineral sort plane")
		_check(plan.behind.map(func(command: Dictionary): return command.depth)==[-10,0],"Body and rear shaft stay at the hero foot plane")
		_check(plan.foreground.map(func(command: Dictionary): return command.depth)==[10,20],"Front portion and declared forearm retain their authored local order")
		_check((plan.behind+plan.foreground).all(func(command: Dictionary): return command.texture is Texture2D),"Every command is resolved before any world pass")
		var rear: Dictionary=plan.behind[0]
		var front: Dictionary=plan.foreground[0]
		_check(rear.origin==front.origin and rear.rotation==front.rotation and rear.factor==front.factor,"World ordering cannot change the shared rigid tool transform")
	main.hero.y=240
	_check(main.semantic_mining_layers(motion).is_empty(),"Actor already in front keeps the complete ordinary stack")
	main.hero.y=200
	ore.pos+=Vector2(1,0)
	_check(main.semantic_mining_layers(motion).is_empty(),"A moved captured target cannot receive an outdated world packet")
	ore.pos-=Vector2(1,0)
	game.removed[ore.id]=true
	_check(main.semantic_mining_layers(motion).is_empty(),"Depleted ore cannot keep a deferred plane alive")
	game.removed=removed.duplicate()
	main.active_mining_contact.resource_id="missing"
	_check(main.semantic_mining_layers(motion).is_empty(),"Missing target never redirects to a nearby ore")
	main.active_mining_contact.resource_id=ore.id
	motion.equipment_tier=1
	_check(main.semantic_mining_layers(motion).is_empty(),"Missing tier cannot borrow another tool to publish a split pose")
	motion.equipment_tier=0
	motion.equipment_kind="hoe"
	_check(main.semantic_mining_layers(motion).is_empty(),"Soil work cannot borrow a mineral's draw plane")
	motion.equipment_kind="pickaxe"
	frame.tool.depth=-10
	clip.frames=[frame]
	Motion._manifest.actors.hero.families.pickaxe.directions.down=clip
	_check(main.semantic_mining_layers(motion).is_empty(),"Tool anticipation behind the body retains all layers at the foot plane")
	Motion._manifest=original
	main.active_mining_contact.clear()
	_check(main.semantic_mining_layers(motion).is_empty(),"Cancellation removes the world packet")
	main.world=null
	world.free(); main.free(); Motion.reload()
	game.removed=removed
	for failure: String in failures: push_error(failure)
	print(("PASS" if failures.is_empty() else "FAIL")+": %d semantic world-order checks; synthetic geometry only, no artwork approval"%checks)
	quit(0 if failures.is_empty() else 1)
