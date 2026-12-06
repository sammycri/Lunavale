extends "res://scripts/landscape/light/campaign.gd"

const Footmarks:=preload("res://scripts/landscape/terrain/steps/walk.gd")
const Thresholds:=preload("res://scripts/landscape/settlement/threshold/controller.gd")
const Approach:=preload("res://scripts/landscape/streaming/approach.gd")
const NearbyResidents:=preload("res://scripts/landscape/streaming/neighbors.gd")
var step_trail:=Footmarks.new()
var doors:=Thresholds.new()
var approach:=Approach.new()
var neighbor_archive:=NearbyResidents.new()

func show_title() -> void:
	approach.clear()
	neighbor_archive.clear()
	super()

func _exit_tree()->void:
	approach.clear()
	neighbor_archive.clear()
	super()

func _process(delta:float)->void:
	var previous:=gait_phase
	super(delta)
	if not permits_lighting():
		step_trail.clear()
		return
	doors.tick(self,delta,preferences.values.reduced_effects)
	step_trail.follow(self,previous,Game.day,Game.season_index()==3,delta)
	if DisplayServer.get_name()!="headless":
		approach.anticipate(world,hero,Game.season_index(),delta,Game.house_level)
		neighbor_archive.look(approach.to if approach.enabled else "",world.region,npc_states,Game.day)

func draw_visual_prop(object:Dictionary)->void:
	super(object)
	if object.has("door_sill"):doors.draw(self,object)
