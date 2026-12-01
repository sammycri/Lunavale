extends "res://scripts/vertical_slice_interiors.gd"

const IaraShop := preload("res://scripts/e3_iara_shop.gd")
const SistersHome := preload("res://scripts/e3_lake_sisters_home.gd")
const NiloShop := preload("res://scripts/e3_nilo_shop.gd")
const FloraShop := preload("res://scripts/e3_flora_conservatory.gd")
const OtavioStation := preload("res://scripts/e3_otavio_station.gd")
const RonyShelter := preload("res://scripts/e3_rony_shelter.gd")
const TidalCottage := preload("res://scripts/e3_tidal_cottage.gd")
const EmaHome := preload("res://scripts/e3_ema_home.gd")
const DoraKitchen := preload("res://scripts/e3_dora_kitchen.gd")
const MaraWorkshop := preload("res://scripts/e3_mara_workshop.gd")
const AmeliaArchive := preload("res://scripts/e3_amelia_archive.gd")
const AmeliaHome := preload("res://scripts/e3_amelia_home.gd")
const LiaFieldRoom := preload("res://scripts/e3_lia_field_room.gd")
const BoatWorkshop := preload("res://scripts/e3_lake_boat_workshop.gd")
const Tavern := preload("res://scripts/e3_lake_tavern.gd")
const SoraObservatory := preload("res://scripts/e3_sora_observatory.gd")
const DaviWorkshop := preload("res://scripts/e3_davi_workshop.gd")
const JoanaPost := preload("res://scripts/e3_joana_post.gd")
const RuiDepot := preload("res://scripts/e3_rui_depot.gd")
const BoardingHouse := preload("res://scripts/e3_quarry_boarding_house.gd")
const InesHome := preload("res://scripts/e3_ines_home.gd")
const Apiary := preload("res://scripts/e3_verdelume_apiary.gd")
const School := preload("res://scripts/e3_community_school.gd")
const SolShelter := preload("res://scripts/e3_sol_shelter.gd")
const PostOffice := preload("res://scripts/e3_lunavale_post.gd")
const Waters := preload("res://scripts/e4_water_shrine.gd")
const Echoes := preload("res://scripts/e4_echo_shrine.gd")
const Leaves := preload("res://scripts/e4_leaves_shrine.gd")
const ClovisWorkshop := preload("res://scripts/e3_clovis_workshop.gd")
const PROFILES := {
	IaraShop.AREA: IaraShop, NiloShop.AREA: NiloShop, SistersHome.AREA: SistersHome,
	FloraShop.AREA: FloraShop, OtavioStation.AREA: OtavioStation,
	RonyShelter.AREA: RonyShelter, TidalCottage.AREA: TidalCottage, EmaHome.AREA: EmaHome, DoraKitchen.AREA: DoraKitchen,
	MaraWorkshop.AREA: MaraWorkshop, AmeliaArchive.AREA: AmeliaArchive, AmeliaHome.AREA: AmeliaHome,
	LiaFieldRoom.AREA: LiaFieldRoom, BoatWorkshop.AREA: BoatWorkshop, SoraObservatory.AREA: SoraObservatory, Tavern.AREA: Tavern,
	DaviWorkshop.AREA: DaviWorkshop, JoanaPost.AREA: JoanaPost, RuiDepot.AREA: RuiDepot,
	BoardingHouse.AREA: BoardingHouse, Apiary.AREA: Apiary, InesHome.AREA: InesHome, School.AREA: School,
	SolShelter.AREA: SolShelter, PostOffice.AREA: PostOffice, ClovisWorkshop.AREA: ClovisWorkshop,
}
const RESIDENTS := {
	IaraShop.OWNER: IaraShop, NiloShop.OWNER: NiloShop,
	FloraShop.OWNER: FloraShop, OtavioStation.OWNER: OtavioStation,
	RonyShelter.OWNER: RonyShelter, TidalCottage.OWNER: TidalCottage, DoraKitchen.OWNER: DoraKitchen,
	MaraWorkshop.OWNER: MaraWorkshop, AmeliaArchive.OWNER: AmeliaArchive,
	LiaFieldRoom.OWNER: LiaFieldRoom,
	BoatWorkshop.NARA: BoatWorkshop, BoatWorkshop.GASPAR: BoatWorkshop,
	SoraObservatory.OWNER: SoraObservatory, DaviWorkshop.OWNER: DaviWorkshop,
	JoanaPost.OWNER: JoanaPost, RuiDepot.OWNER: RuiDepot,
	Apiary.CAIO: Apiary, Apiary.INES: Apiary, School.OWNER: School,
	SolShelter.OWNER: SolShelter, PostOffice.OWNER: PostOffice, ClovisWorkshop.OWNER: ClovisWorkshop,
}

const POOL_SIZE := Vector2(166, 146)
const GLASS_PANES := [
	[Vector2(0.325, 0.190), Vector2(0.477, 0.190), Vector2(0.477, 0.435), Vector2(0.289, 0.435)],
	[Vector2(0.522, 0.190), Vector2(0.648, 0.190), Vector2(0.708, 0.435), Vector2(0.522, 0.435)],
	[Vector2(0.287, 0.489), Vector2(0.477, 0.489), Vector2(0.477, 0.746), Vector2(0.273, 0.746)],
	[Vector2(0.522, 0.489), Vector2(0.714, 0.489), Vector2(0.721, 0.746), Vector2(0.522, 0.746)],
]

var _clock_frame := -1
var _darkness_step := 0
var _floor_darkness_step := -1
var _lamp_pool: GradientTexture2D


func texture(asset: String) -> Texture2D:
	if textures.has(asset):
		return textures[asset]
	if asset in [Echoes.ALTAR_ID, Echoes.RESONATOR_ID]:
		var path := Echoes.ALTAR_TEXTURE if asset == Echoes.ALTAR_ID else Echoes.RESONATOR_TEXTURE
		if ResourceLoader.exists(path):
			textures[asset] = load(path)
			return textures[asset]
	if asset == Waters.ALTAR_ID:
		textures[asset] = load(Waters.NURSERY_TEXTURE)
		return textures[asset]
	if asset == Leaves.ALTAR_ID:
		textures[asset] = load(Leaves.ALTAR_TEXTURE)
		return textures[asset]
	for profile: GDScript in PROFILES.values():
		if profile.ROOM_ART.has(asset):
			textures[asset] = load(profile.ROOM_ART[asset])
			return textures[asset]
	return super.texture(asset)

func draw_floor(owner: CanvasItem, data: Dictionary) -> void:
	super.draw_floor(owner, data)
	if data.region == DaviWorkshop.AREA:
		DaviWorkshop.draw_details(owner, data.sketch_recorded)
	elif data.region == School.AREA:
		School.draw_details(owner, data.notes_recorded)
	elif data.region == ClovisWorkshop.AREA:
		ClovisWorkshop.draw_details(owner, data.awakened)
	elif PROFILES.has(data.region):
		PROFILES[data.region].draw_details(owner)
	if data.has("lamp_pools"):
		_floor_darkness_step = _room_darkness(owner)
		if _floor_darkness_step > 0:
			_draw_room_light(owner, data, float(_floor_darkness_step) / 16.0)

func draw_prop(owner: CanvasItem, prop: Dictionary, art: Variant = null) -> void:
	var world := owner.get("world") as Node2D
	var data: Dictionary = world.interior_data if world != null else {}
	if not data.has("lamp_pools"):
		super.draw_prop(owner, prop, art)
		return
	var step := _room_darkness(owner)
	var night := float(step) / 16.0
	if prop.asset == "window" and step != _floor_darkness_step:
		world.queue_redraw()
		_floor_darkness_step = step
	var shaded := prop
	if step > 0:
		var lamp_share := 0.0
		for lamp: Vector2 in data.lamp_pools:
			lamp_share = maxf(lamp_share, 1.0 - lamp.distance_to(prop.pos) / 115.0)
		var ambient := Color("a9bdd6").lerp(Color("ffe4c0"), lamp_share * 0.86)
		shaded = prop.duplicate()
		shaded.tint = Color(prop.tint) * Color.WHITE.lerp(ambient, night)
	super.draw_prop(owner, shaded, art)
	if prop.asset == "window" and step > 0:
		_draw_night_glass(owner, prop, night)
	if prop.id == data.get("work_lamp", ""):
		_draw_sewing_lamp(owner, Vector2(prop.pos) + Vector2(-26, -43), night)

func _room_darkness(owner: CanvasItem) -> int:
	var frame := Engine.get_process_frames()
	if frame != _clock_frame:
		_clock_frame = frame
		var game := owner.get_node_or_null("/root/Game")
		var minutes := float(game.get("minutes")) if game != null else 720.0
		var night := maxf(smoothstep(1065.0, 1195.0, minutes), 1.0 - smoothstep(315.0, 420.0, minutes))
		_darkness_step = roundi(night * 16.0)
	return _darkness_step

func _draw_room_light(owner: CanvasItem, data: Dictionary, night: float) -> void:
	var shade := Color(0.09, 0.14, 0.25, night * 0.40)
	var outline: PackedVector2Array = data.outline
	for index: int in outline.size():
		var a := outline[index]
		var b := outline[(index + 1) % outline.size()]
		if is_equal_approx(a.y, b.y) and b.x > a.x:
			owner.draw_rect(Rect2(a - Vector2(0, data.wall_height),
				Vector2(b.x - a.x, data.wall_height)), shade)
	for room: Rect2 in data.rooms:
		owner.draw_rect(room, shade)
		for lamp: Vector2 in data.lamp_pools:
			var spread := Rect2(lamp - POOL_SIZE * 0.5, POOL_SIZE)
			var area := room.intersection(spread)
			if area.has_area():
				owner.draw_texture_rect_region(_pool_texture(), area,
					Rect2(area.position - spread.position, area.size), Color(1, 1, 1, night))

func _pool_texture() -> Texture2D:
	if _lamp_pool == null:
		var colors := Gradient.new()
		colors.offsets = PackedFloat32Array([0.0, 0.27, 0.72, 1.0])
		colors.colors = PackedColorArray([
			Color(1.0, 0.80, 0.49, 0.39), Color(0.96, 0.67, 0.39, 0.25),
			Color(0.89, 0.57, 0.37, 0.10), Color(0.83, 0.48, 0.31, 0.0),
		])
		_lamp_pool = GradientTexture2D.new()
		_lamp_pool.gradient = colors
		_lamp_pool.width = int(POOL_SIZE.x)
		_lamp_pool.height = int(POOL_SIZE.y)
		_lamp_pool.fill = GradientTexture2D.FILL_RADIAL
		_lamp_pool.fill_from = Vector2(0.5, 0.5)
		_lamp_pool.fill_to = Vector2(1.0, 0.5)
	return _lamp_pool

static func _draw_night_glass(owner: CanvasItem, prop: Dictionary, night: float) -> void:
	var size: Vector2 = prop.size
	var top_left := Vector2(prop.pos) - Vector2(size.x * 0.5, size.y)
	for index: int in GLASS_PANES.size():
		var pane := PackedVector2Array(GLASS_PANES[index])
		var screen := Transform2D(Vector2(size.x, 0), Vector2(0, size.y), top_left) * pane
		var color := Color(0.09, 0.17, 0.30, night * 0.88) if index < 2 else Color(0.11, 0.25, 0.30, night * 0.83)
		owner.draw_colored_polygon(screen, color)
	var moon := (top_left + size * Vector2(0.579, 0.270)).round()
	owner.draw_rect(Rect2(moon, Vector2(2, 2)), Color(0.72, 0.82, 0.88, night * 0.8))
	owner.draw_rect(Rect2(moon - Vector2(12, -3), Vector2.ONE), Color(0.64, 0.74, 0.80, night * 0.7))

static func _draw_sewing_lamp(owner: CanvasItem, at: Vector2, night: float) -> void:
	owner.draw_rect(Rect2(at + Vector2(-6, 5), Vector2(13, 3)), Color("493832"))
	owner.draw_rect(Rect2(at + Vector2(-4, -5), Vector2(9, 11)), Color("614839"))
	owner.draw_rect(Rect2(at + Vector2(-5, -8), Vector2(11, 3)), Color("a47b50"))
	owner.draw_rect(Rect2(at + Vector2(-3, -4), Vector2(7, 8)), Color("72827d").lerp(Color("ffcc7b"), night))
	owner.draw_rect(Rect2(at + Vector2(0, -4), Vector2(1, 8)), Color("9d744a"))
