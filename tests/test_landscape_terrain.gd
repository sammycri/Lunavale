extends SceneTree
## Equivalent navigation and water queries on the seven outdoor paintings.
## Only the authored limestone face is an intentional change to traversal.
## Set LUNAVALE_E8_PROFILE to the enclosing disposable data directory.


const Ridge:=preload("res://scripts/landscape/terrain/quarry.gd")
const AREAS:=["farm","town","forest","grove","lake","marsh","stone"]
const DAYS:=[1,15,29,43]
var failures:=0
var cases:=0
var comparisons:=0
var blocked:=0
var recovered:=0
var water_queries:=0
var game:Node
var report:Dictionary={}

func _initialize()->void:
	run.call_deferred()

func expect(value:bool,label:String)->void:
	cases+=1
	if value:return
	failures+=1
	if failures<12:printerr(label)

func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/"):
		printerr("A disposable user data directory is required.")
		quit(2)
		return
	game=root.get_node("Game")
	game.new_game()
	game.world_seed=31057
	var last:Node2D=load("res://scripts/festivals/world.gd").new()
	var source:=load("res://scripts/landscape/terrain/world.gd") as GDScript
	var current:Node2D=source.new()
	var nav:Node2D=source.new()
	nav.navigation_only=true
	for node:Node2D in [last,current,nav]:
		node.hide()
		root.add_child(node)
	for day:int in DAYS:
		game.day=day
		var completed:bool=day>=29
		game.flags["talk_rony"]=completed
		game.flags["home"]=completed
		game.flags["boss8"]=completed
		game.flags["deepest"]=12 if completed else 0
		for region:String in AREAS:
			for w:Node2D in [last,current,nav]:
				w.configure(region)
			var tag:="%s/d%d"%[region,day]
			expect(not nav.has_painted_terrain(),tag+" navigation world allocates no painting")
			expect(current.has_painted_terrain(),tag+" painting is mounted")
			for name:String in ["portals","exits","bounds","interactions","resources","bugs","water_polygon","decks","layout","woodland_sites"]:
				expect(last.get(name)==current.get(name),tag+" same "+name)
			var surface:Node2D=current._painted
			if not current.has_painted_terrain():continue
			var data=surface.colors
			expect(surface.painter.get_shader_parameter("season")==game.season_index(),tag+" calendar")
			expect(data.traces!=null and Vector2i(data.traces.get_size())==Vector2i(248,184),tag+" traces")
			expect(data.climate!=null and Vector2i(data.climate.get_size())==Vector2i(496,368),tag+" climate")
			expect(data.field!=null and Vector2i(data.field.get_size())==Vector2i(1984,1472),tag+" field")
			expect(data.water==(region in ["lake","marsh"]),tag+" wet")
			var difference:Array[Rect2]=[]
			if region=="stone":Ridge.append_bases(difference)
			var old:Array[Rect2]=last.obstacles.duplicate()
			old.append_array(difference)
			var actual:Array[Rect2]=current.obstacles.duplicate()
			# Some portals append their threshold when the facade is installed.
			for o:Rect2 in old:actual.erase(o)
			expect(actual.is_empty() and current.obstacles.size()==old.size(),tag+" obstacles")
			for added:Rect2 in difference:
				expect(added in nav.obstacles,tag+" nav cliff")
			if day==1 or (day==29 and region=="stone"):
				query(last,current,difference,tag)
			if day==1 and not current.water_polygon.is_empty():
				shoreline(last,current,tag)
			if region=="stone":
				for x:float in [1184.,1408.]:
					var p:Vector2=current.nearest_walkable(Vector2(x,75))
					expect(current.walkable(p) and p.y>280 and absf(x-p.x)<24,tag+" portal recovery")
					for d:Dictionary in current.portals:
						expect(not (d.trigger as Rect2).has_point(p),tag+" recovery outside trigger")
					var entries:=0
					while p.y>246:
						var q:Vector2=current.move_actor(p,Vector2.UP*1.75)
						if p.is_equal_approx(q):break
						p=q
						for d:Dictionary in current.portals:
							if d.target=="mine" and (d.trigger as Rect2).has_point(p):entries+=1
					expect(entries>0,tag+" usable approach %d"%int(x))
		await process_frame
	for s:int in [0,1,2,53,981,13521,44203,711880,13792467,1000000003]:
		game.world_seed=s
		current.configure("stone")
		last.configure("stone")
		expect(current.resources==last.resources,"res generation seed %d"%s)
		expect(current.bugs==last.bugs,"insect generation seed %d"%s)
		var rocks:Array[Rect2]=[]
		Ridge.append_bases(rocks)
		for pool:Array in [current.resources,current.bugs,current.interactions,current.woodland_sites.values()]:
			for placement:Dictionary in pool:
				var pt:Vector2=placement.get("pos",Vector2.INF)
				expect(not inside(pt,rocks),"inaccessible %s at %s"%[placement.get("id",placement.get("kind","")),pt])
	for inner:String in ["farm_house","leaves_shrine","echo_shrine","water_shrine","mine"]:
		current.configure(inner)
		expect(not current.has_painted_terrain() and current._painted.colors==null,inner+" no exterior texture")
		expect(not current._painted.is_processing(),inner+" suspended")
	for node:Node2D in [last,current,nav]:node.queue_free()
	await process_frame
	report.merge({"cases":cases,"failures":failures,"walkable_comparisons":comparisons,
		"newly_solid":blocked,"recovered":recovered,"shoreline_tests":water_queries})
	print(JSON.stringify(report))
	var output:=OS.get_environment("LUNAVALE_E8_OUTPUT")
	if not output.is_empty():
		var file:=FileAccess.open(output.path_join("physics.json"),FileAccess.WRITE)
		if file:file.store_string(JSON.stringify(report,"  ")+"\n")
	quit(1 if failures else 0)

func inside(point:Vector2,rocks:Array[Rect2])->bool:
	for r:Rect2 in rocks:
		if r.has_point(point):return true
	return false

func query(last:Node2D,current:Node2D,extension:Array[Rect2],tag:String)->void:
	var expanded:Array[Rect2]=[]
	for rect:Rect2 in extension:expanded.append(current.expanded_body_obstacle(rect))
	var mismatch:=0
	var recover_failed:=0
	var now_solid:=0
	for y in range(4,1088,8):
		for x in range(4,1600,8):
			var p:=Vector2(x,y)
			var before:bool=last.walkable(p)
			var active:bool=current.walkable(p)
			var covered:=inside(p,expanded)
			if active!=(before and not covered) or last.water_at(p)!=current.water_at(p):
				if mismatch<2:printerr(tag," at ",p)
				mismatch+=1
			comparisons+=1
			if before and covered:
				now_solid+=1
				var safe:Vector2=current.nearest_walkable(p)
				if not safe.is_finite() or not current.walkable(safe) or absf(safe.x-p.x)>120:recover_failed+=1
				for d:Dictionary in current.portals:
					if (d.trigger as Rect2).has_point(safe):recover_failed+=1
				recovered+=1
	expect(mismatch==0,"%s movement %d"%[tag,mismatch])
	expect(recover_failed==0,"%s recoverable %d"%[tag,recover_failed])
	blocked+=now_solid
	report[tag]={"mismatch":mismatch,"now_solid":now_solid,"recovery_errors":recover_failed}

func shoreline(last:Node2D,current:Node2D,tag:String)->void:
	var shore:PackedVector2Array=current.water_polygon
	var delta:=0
	for i:int in shore.size():
		var a:=shore[i]
		var b:=shore[(i+1)%shore.size()]
		var normal:=a.direction_to(b).orthogonal()
		var steps:=maxi(1,ceili(a.distance_to(b)))
		for j in range(steps):
			var center:=a.lerp(b,float(j)/steps)
			for shift:float in [-7.0,-0.5,0.0,0.5,7.0]:
				var at:=center+normal*shift
				water_queries+=1
				if current.water_at(at)!=last.water_at(at):delta+=1
	expect(delta==0,tag+" exact water boundary")
