extends SceneTree
## Regression for the frozen approach to town. No player state needed.
## The graphic stress test lives in docs/evidence/e9_interface/estabilidade.
const Approach := preload("res://scripts/landscape/streaming/approach.gd")
const Palettes := Approach.Pigments
const Routes := Approach.Paths
const ROOT := "res://assets/art/landscape/terrain/"

class Zone extends Node:
	var region := "lake"
	var exits := [{"target":"town", "contact":Vector2(31,90)}]
	var portals: Array[Dictionary] = []

var checks := 0
var errors := 0


func _initialize() -> void:
	run.call_deferred()


func check(condition: bool, name: String) -> void:
	checks += 1
	if not condition:
		errors += 1
		printerr(name)


func test_planes(region: String) -> void:
	var path := ROOT + region + ".res"
	var terrain := load(path) as Palettes
	check(terrain != null and terrain.packets.size() == Palettes.PARTS.size(), "Arquivo de " + region)
	if not terrain:
		return
	for step in 3:
		check(terrain.prepare_plane(), "Etapa %d" % step)
		check(not terrain.is_decoded() and terrain.field == null and terrain.traces == null,
			"Nenhuma imagem parcial disponível")
		check(terrain.packets.size() == Palettes.PARTS.size(), "Dados preservados")
	# A regular visitor always receives the same instance, even midway.
	check(load(path) == terrain and ResourceLoader.get_cached_ref(path) == terrain, "Titularidade")
	check(terrain.supports(region, Palettes.AREA), "Completar ao visitar")
	check(terrain.packets.is_empty() and terrain.is_decoded(), "Memória liberada")
	var first := terrain.field
	check(terrain.prepare_plane() and terrain.decode() and terrain.field == first, "Imagens estáveis")


func test_repair() -> void:
	var terrain := load(ROOT + "farm.res") as Palettes
	var palette: PackedByteArray = terrain.packets.paints
	terrain.packets.erase("paints")
	check(terrain.prepare_plane(), "Iniciar pacote")
	check(not terrain.prepare_plane() and not terrain.is_decoded(), "Recusar plano ausente")
	check(terrain.field == null and terrain._building.is_empty(), "Desfazer montagem parcial")
	terrain.packets.paints = palette
	check(terrain.supports("farm", Palettes.AREA), "Recomeçar após falha")


func test_redirect() -> void:
	var index := Routes.PATHS.find(ROOT + "town.res")
	var hint := Approach.new()
	hint.queued = PackedInt32Array([index])
	hint._start()
	var stage: WeakRef = weakref(hint.staged)
	check(stage.get_ref() != null and not hint.ready.has(index), "Iniciar por partes")
	hint._select("town", 1)
	check(hint.staged == stage.get_ref() and hint.queued.has(index), "Reaproveitar piso entre estações")
	hint._select("sora_observatory", 0)
	check(hint.staged == null and not hint.queued.has(index), "Cancelar ao mudar de direção")
	check(stage.get_ref() == null, "Soltar piso descartado")
	hint.clear()
	hint.queued = PackedInt32Array([index])
	hint._start()
	var arrival := load(Routes.PATHS[index]) as Palettes
	check(arrival == hint.staged and arrival.supports("town", Palettes.AREA), "Montar no consumidor")
	hint._start()
	check(hint.ready.get(index) == arrival and hint.staged == null, "Concluir a reserva")
	check(hint.borrowed == int(Routes.BYTES[index]), "Contar apenas uma vez")
	hint.clear()
	check(hint.ready.is_empty() and hint.borrowed == 0 and hint.read == 0, "Limpar reserva")


func test_schedule() -> void:
	var hint := Approach.new()
	var zone := Zone.new()
	hint.anticipate(zone, Vector2(700, 700), 0, 1.0 / 60.0)
	check(hint.to.is_empty() and hint.requests == 0, "Permanecer inativo longe da divisa")
	hint.clear()
	var ticks := 0
	while ticks < 120:
		var count := hint.requests
		hint.anticipate(zone, Vector2(55, 107), 0, 1.0 / 60.0)
		check(hint.to == "town", "Selecionar a vizinha")
		check(hint.requests - count <= Approach.STEPS, "Limite de solicitações")
		var reserve := hint.borrowed
		if hint.staged:
			reserve += int(Routes.BYTES[hint.staged_index])
		check(reserve <= Approach.BUDGET, "Limite de bytes com os planos parciais")
		var pos := hint.read
		hint.anticipate(zone, Vector2(55, 107), 0, 1.0 / 60.0)
		check(pos == hint.read, "Uma preparação por quadro")
		ticks += 1
		if pos == hint.queued.size() and not hint.staged:
			break
		await process_frame
	check(ticks > 1 and ticks < 120 and not hint.ready.is_empty() and hint.failed == 0, "Destino pronto")
	for idx: int in hint.ready:
		check(ResourceLoader.get_cached_ref(Routes.PATHS[idx]) == hint.ready[idx], "Uso imediato")
	zone.free()
	hint.clear()


func run() -> void:
	for region: String in Palettes.REGIONS:
		test_planes(region)
	test_repair()
	test_redirect()
	await test_schedule()
	print(checks, " verificações, ", errors, " falhas.")
	quit(1 if errors else 0)
