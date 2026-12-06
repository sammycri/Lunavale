extends "res://scripts/landscape/depths/world.gd"

const Strata:=preload("strata.gd")
var gallery:Strata

func configure(next_region:String,next_floor:int=1,is_endless:bool=false)->void:
	if gallery:gallery.suspend(next_region=="mine")
	super.configure(next_region,next_floor,is_endless)
	if gallery and not gallery.visible and next_region=="mine":
		gallery.suspend(false)

func _draw_playfield_margin()->void:
	if not gallery or not gallery.visible:
		super._draw_playfield_margin()

func _mount_geology(id:String)->bool:
	if navigation_only:
		return set_visual_terrain(func(_canvas:Node2D)->void:pass,func(_p:Vector2)->bool:return false)
	if gallery==null:
		gallery=Strata.new()
		add_child(gallery)
	if not gallery.install(self,id):return false
	return set_visual_terrain(gallery.floor_fittings,func(_p:Vector2)->bool:return false)

func _install_aurora_terrain()->bool:
	if _mount_geology(MineTerrain.surface_for(floor_index)):return true
	return MineTerrain.install(self)

func _install_abyss_terrain()->bool:
	if _mount_geology(data.biome):return true
	return AbyssVisuals.install(self,data.biome)

const Mechanisms:=preload("stations.gd")

func _draw_mine_platform(canvas:Node2D)->void:
	if gallery and gallery.visible:
		if not guardian_arena.is_empty():Mechanisms.arena(canvas,gallery.gear,guardian_arena)
		if not blue_chamber.is_empty():Mechanisms.guides(canvas,gallery.gear,blue_chamber.trail,Color(.95,.88,.73))
		elif not core_layout.is_empty():Mechanisms.conduits(canvas,gallery.gear,core_layout,Game.core_channels())
	else:
		if not guardian_arena.is_empty():AuroraArena.draw_room(canvas,guardian_arena)
		if not blue_chamber.is_empty():BlueChamber.draw_trail(canvas,blue_chamber.trail)
		elif not core_layout.is_empty():AuroraCore.draw_approach(canvas,core_layout,Game.core_channels())

func draw_furnishing(canvas:CanvasItem,kind:String,at:Vector2)->void:
	if gallery and gallery.visible:
		if kind==BlueChamber.CRADLE:
			var phase:=BlueChamber.phase(Game.flags)
			var lift:=0.
			if phase==BlueChamber.Phase.SENT:
				lift=clampf((float(canvas.elapsed)-blue_chamber_hoist_start)/BlueChamber.HOIST_SECONDS,0.,1.)
			Mechanisms.cradle(canvas,gallery.gear,at,Game.flag("boss8"),phase,lift)
			return
		if kind==BlueChamber.CONTROL:
			Mechanisms.crank(canvas,gallery.gear,at,Game.flag("boss8"),BlueChamber.phase(Game.flags))
			return
		if kind in AuroraCore.CHANNEL_IDS:
			var i:=AuroraCore.CHANNEL_IDS.find(kind)
			Mechanisms.socket(canvas,gallery.gear,at,i,bool(Game.core_channels()&(1<<i)),Game.core_can_connect())
			return
	super(canvas,kind,at)
