extends SceneTree
## Geometry/furniture contracts plus optional real GPU review. No saves are read
## or written. Run --render to record every house level with a47px protagonist.
const Catalog := preload("res://scripts/interior_catalog.gd")
const Renderer := preload("res://scripts/interior_renderer.gd")
const Motion := preload("res://scripts/actor_motion_catalog.gd")
const STEP := 8
const DIRECTIONS := [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]
var checks := 0
var failures: Array[String]=[]

class ReviewScene extends Node2D:
	var data: Dictionary
	var renderer := Renderer.new()
	var contact_review := false
	var actor: Dictionary
	var actor_texture: Texture2D
	func _ready() -> void:
		texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		actor=Motion.sample("hero","idle","down",0)
		actor_texture=load(actor.path)
	func _draw() -> void:
		if data.is_empty(): return
		renderer.draw_floor(self,data)
		var objects: Array=data.props.duplicate()
		objects.append({"hero":true,"pos":data.spawn,"sort_y":data.spawn.y})
		if contact_review:
			for prop: Dictionary in data.props:
				if prop.id=="bed":
					var contact: Rect2=prop.footprints[0]
					objects.append({"hero":true,"pos":Vector2(prop.pos.x,contact.position.y-8),"sort_y":contact.position.y-8})
		objects.sort_custom(func(a: Dictionary,b: Dictionary): return float(a.sort_y)<float(b.sort_y))
		for object: Dictionary in objects:
			if object.has("hero"):
				var scale_factor: float=47.0/float(actor.scale_height)
				var extent: Vector2=actor.rect.size*scale_factor
				draw_texture_rect_region(actor_texture,Rect2((object.pos-actor.pivot*scale_factor+actor.registration_offset*scale_factor).round(),extent.round()),actor.rect)
			else: renderer.draw_prop(self,object)
		if contact_review:
			for object: Dictionary in data.props:
				for rect: Rect2 in object.footprints: draw_rect(rect,Color(0.95,0.35,0.23,0.75),false,2)
			for marker: Dictionary in data.markers:
				draw_circle(marker.pos,4,Color("f1cd88"))
				draw_string(ThemeDB.fallback_font,marker.pos+Vector2(7,4),marker.id,HORIZONTAL_ALIGNMENT_LEFT,130,12,Color("f1ecd8"))
			for portal: Dictionary in data.portals: draw_rect(portal.trigger,Color("75d7bb"),false,2)

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	_check(Catalog.is_interior("farm_house") and Catalog.is_interior("marsh_house"),"Both houses are recognized")
	_check(not Catalog.is_interior("farm") and Catalog.build("unknown").is_empty(),"Exterior/invalid names do not become rooms")
	var plans: Array[Dictionary]=[]
	for level: int in range(3):
		var plan := Catalog.build("farm_house",level)
		_test_plan(plan)
		plans.append(plan)
	var marsh := Catalog.build("marsh_house")
	_test_plan(marsh)
	plans.append(marsh)
	for level: int in range(1,3):
		_check(plans[level].spawn==plans[level-1].spawn,"Upgrade keeps entry and exit stable")
		for marker: Dictionary in plans[level-1].markers:
			var match_marker := false
			for next_marker: Dictionary in plans[level].markers:
				if marker.id==next_marker.id and marker.pos==next_marker.pos: match_marker=true
			_check(match_marker,"Upgrade preserves service "+str(marker.id))
		_check(plans[level].rooms.size()>plans[level-1].rooms.size(),"Upgrade opens a real new floor wing")
	_check(bool(marsh.exterior.requires_pet),"Secondary house declares adoption requirement")
	_check(not bool(plans[0].exterior.requires_pet),"First home has no adoption gate")
	_test_world_integration(plans)
	if "--render" in OS.get_cmdline_user_args(): await _render(plans)
	if failures.is_empty(): print("PASS: %d interior checks: four plans, connected floor, every service, automatic doors, base collisions,47px depth and original furniture assets. No saves touched."%checks)
	else:
		for failure: String in failures: push_error(failure)
	quit(0 if failures.is_empty() else 1)

func _test_plan(plan: Dictionary) -> void:
	var name: String="%s_%d"%[plan.region,plan.level]
	_check(plan.bounds.x>=960 and plan.bounds.y>=540,name+" supports viewport camera limits")
	_check(Catalog.walkable(plan,plan.spawn),name+" safe spawn")
	_check(Catalog.portal_at(plan,plan.spawn).is_empty(),name+" arrival cannot bounce through exit")
	_check(not Catalog.walkable(plan,Vector2(50,50)),name+" void is never walkable")
	var reachable := _flood(plan)
	var supported_count := 0
	var reachable_count := 0
	for y: int in range(0,int(plan.bounds.y),STEP):
		for x: int in range(0,int(plan.bounds.x),STEP):
			var point := Vector2(x,y)
			if Catalog.walkable(plan,point):
				supported_count+=1
				if reachable.has(Vector2i(x/STEP,y/STEP)): reachable_count+=1
	_check(supported_count==reachable_count,name+" entire usable floor is one connected component")
	var ids: Dictionary={}
	for marker: Dictionary in plan.markers:
		_check(not ids.has(marker.id),name+" unique service "+str(marker.id))
		ids[marker.id]=true
		_check(Catalog.walkable(plan,marker.pos),name+" standing room at "+str(marker.id))
		_check(_near_reachable(reachable,marker.pos),name+" route to "+str(marker.id))
	for required: String in ["bed","kitchen","storage"]: _check(ids.has(required),name+" real household service "+required)
	for portal: Dictionary in plan.portals:
		var trigger: Rect2=portal.trigger
		_check(_near_reachable(reachable,trigger.get_center()),name+" route to automatic exit")
		_check(Catalog.portal_at(plan,trigger.get_center())==portal,name+" exit fires by position alone")
		_check(trigger.size.x>=Catalog.BODY_HALF.x*4,name+" doorway has generous body clearance")
		_check(portal.target==plan.exterior.region,name+" correct exterior destination")
		_check(portal.arrival==plan.exterior.arrival,name+" exterior arrival consistent")
		_check(not plan.exterior.trigger.has_point(portal.arrival),name+" exterior cannot instantly reenter")
	var renderer := Renderer.new()
	for object: Dictionary in plan.props:
		var asset: Texture2D=renderer.texture(object.asset)
		_check(asset!=null,name+" original sprite exists: "+str(object.asset))
		if asset!=null:
			_check(absf(object.size.x/object.size.y-float(asset.get_width())/asset.get_height())<0.025,name+" source proportion preserved: "+str(object.asset))
			_check(object.size.x<=168 and object.size.y<=110,name+" furniture scale suits47px hero: "+str(object.asset))
		if bool(object.ground):
			_check(object.footprints.is_empty() and object.sort_y<0,name+" floor/wall decoration cannot collide or occlude")
			continue
		_check(is_equal_approx(object.sort_y,object.pos.y),name+" furniture sorts at feet: "+str(object.id))
		for contact: Rect2 in object.footprints:
			_check(not Catalog.walkable(plan,contact.get_center()),name+" solid physical base: "+str(object.id))
			_check(contact.size.y<object.size.y*0.7,name+" collision excludes upper volume: "+str(object.id))
			_check(is_equal_approx(contact.end.y,object.sort_y),name+" collision and depth share ground anchor: "+str(object.id))
			var behind := Vector2(contact.get_center().x,contact.position.y-8)
			_check(Catalog.walkable(plan,behind),name+" can pass behind upper furniture volume: "+str(object.id))
			_check(Catalog.walkable(plan,Vector2(contact.get_center().x,contact.end.y+10)),name+" can stand in front: "+str(object.id))

func _flood(plan: Dictionary) -> Dictionary:
	var start := Vector2i(roundi(plan.spawn.x/STEP),roundi(plan.spawn.y/STEP))
	var visited := {start:true}
	var queue: Array[Vector2i]=[start]
	var cursor := 0
	while cursor<queue.size():
		var cell := queue[cursor]
		cursor+=1
		for direction: Vector2i in DIRECTIONS:
			var next := cell+direction
			if visited.has(next) or not Catalog.walkable(plan,Vector2(next)*STEP): continue
			visited[next]=true
			queue.append(next)
	return visited

func _near_reachable(reachable: Dictionary, at: Vector2) -> bool:
	var center := Vector2i(roundi(at.x/STEP),roundi(at.y/STEP))
	for y: int in range(-1,2):
		for x: int in range(-1,2):
			if reachable.has(center+Vector2i(x,y)): return true
	return false

func _test_world_integration(plans: Array[Dictionary]) -> void:
	var game: Node=root.get_node("Game")
	var old_level: int=game.house_level
	var old_pet: bool=game.pet
	var world: Node2D=load("res://scripts/world.gd").new()
	root.add_child(world)
	for plan: Dictionary in plans:
		game.house_level=int(plan.level)
		game.pet=true
		world.configure(plan.region)
		_check(world.walkable(plan.spawn),"World accepts interior spawn "+str(plan.region))
		for marker: Dictionary in plan.markers: _check(world.walkable(marker.pos),"World reaches service "+str(marker.id))
		for room: Rect2 in plan.rooms:
			for point: Vector2 in [room.position+Vector2(8,6),room.position+Vector2(10,6),room.end-Vector2(8,6),room.end-Vector2(10,6),Vector2(room.position.x-1,room.get_center().y),Vector2(room.position.x+10,room.get_center().y),Vector2(room.end.x-8,room.get_center().y),Vector2(room.end.x-10,room.get_center().y)]:
				_check(world.walkable(point)==Catalog.walkable(plan,point),"World checks all body corners at room edge "+str(point))
		if plan.region=="farm_house":
			_check(world.walkable(Vector2(640,400))==(int(plan.level)>=1),"East wing seam opens only after first upgrade")
			if int(plan.level)>=2:
				_check(world.walkable(Vector2(600,224)),"North wing seam supports corners in both rooms")
				_check(not world.walkable(Vector2(446,225)),"Concave north corner cannot clip a foot through void")
		var portal: Dictionary=plan.portals[0]
		var at: Vector2=world.move_actor(plan.spawn,(portal.trigger as Rect2).get_center()-plan.spawn)
		_check(world.boundary_transition(at).get("target","")==plan.exterior.region,"Interior door transitions automatically through real movement")
		world.configure(plan.exterior.region)
		var arrival: Vector2=plan.exterior.arrival
		_check(world.walkable(arrival),"Exterior return position is safe after level%d"%int(plan.level))
		_check(world.boundary_transition(arrival).is_empty(),"Exterior return is outside every portal")
		var entry: Vector2=(plan.exterior.trigger as Rect2).get_center()
		at=world.move_actor(arrival,entry-arrival)
		_check(at.distance_to(entry)<0.1,"Walk from exterior arrival to actual front door after level%d"%int(plan.level))
		_check(world.boundary_transition(at).get("target","")==plan.region,"Exterior door opens correct interior after level%d"%int(plan.level))
	game.pet=false
	world.configure("marsh")
	_check(world.portals.is_empty(),"Marsh home remains locked before adoption")
	game.house_level=old_level
	game.pet=old_pet
	world.free()

func _render(plans: Array[Dictionary]) -> void:
	if DisplayServer.get_name()=="headless": _check(false,"--render requires actual graphics driver"); return
	root.size=Vector2i(1024,704)
	root.content_scale_size=Vector2i(1024,704)
	DirAccess.make_dir_recursive_absolute("res://test-results/interiors")
	var stage := ReviewScene.new()
	root.add_child(stage)
	for plan: Dictionary in plans:
		stage.data=plan
		for review: bool in [false,true]:
			stage.contact_review=review
			stage.queue_redraw()
			for frame: int in range(3):
				await process_frame
				await RenderingServer.frame_post_draw
			var filename: String="%s_%d%s.png"%[plan.region,plan.level,"_contacts" if review else ""]
			_check(root.get_texture().get_image().save_png("res://test-results/interiors/"+filename)==OK,"Capture "+filename)
	stage.free()

func _check(condition: bool, message: String) -> void:
	checks+=1
	if not condition: failures.append(message)
