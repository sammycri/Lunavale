extends "res://scripts/main.gd"
## Loaded after autoload registration by render_motion_review.gd.
var review_time := 0.0
var review_strip := false
var rony_strip := false
var clovis_strip := false
var equipment_matrix := false
var equipment_contact := false
var villager_idles := false
var review_npc := "rony"
var field_tools := false
var canvas_size := Vector2(1440,900)
var directions: Array[Vector2] = [Vector2.DOWN,Vector2(1,1).normalized(),Vector2.RIGHT,Vector2(1,-1).normalized(),Vector2.UP,Vector2(-1,-1).normalized(),Vector2.LEFT,Vector2(-1,1).normalized()]
var captions := ["S", "SE", "E", "NE", "N", "NO", "O", "SO"]
var accents := [Color("cbd9d6"),Color("cf9a62"),Color("a6d0df"),Color("c7abe9")]

func _ready() -> void:
	art = ArtLibrary.new()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	set_process_input(false)
	set_process_unhandled_input(false)
	set_process(false)

func _process(_delta: float) -> void:
	pass

func pose() -> Dictionary:
	if review_time<0.8: return {"state":"idle","phase":review_time,"label":"REPOUSO · pés apoiados"}
	if review_time<3.2: return {"state":"walk","phase":(review_time-0.8)*WALK_SPEED/WALK_CYCLE_DISTANCE,"label":"CAMINHADA · ciclo completo dos dois apoios"}
	if review_time<3.2+DASH_DURATION+0.06: return {"state":"dash","phase":(review_time-3.2)/(DASH_DURATION+0.06),"label":"DASH · impulso, alongamento e recuperação"}
	if review_time<4.2: return {"state":"idle","phase":review_time-3.2-DASH_DURATION-0.06,"label":"VOLTA AO REPOUSO · nenhuma passada congelada"}
	if review_time<4.54:
		var sample := action_preview("sword",review_time-4.2)
		return {"state":"swing","phase":sample.phase,"label":"AÇÃO · a arma é uma camada separada"}
	return {"state":"idle","phase":review_time-4.54,"label":"REPOUSO · direção preservada após a ação"}

func rule(at: Vector2, width: float=100.0) -> void:
	draw_line(at-Vector2(width/2,0),at+Vector2(width/2,0),Color("52685e"),1)
	draw_line(at-Vector2(0,5),at+Vector2(0,5),Color("c3ab75"),1)

func label(text: String, at: Vector2, size: int=18, color: Color=Color("becfc6")) -> void:
	draw_string(ThemeDB.fallback_font,at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func _draw() -> void:
	if field_tools:
		draw_field_tools()
		return
	if villager_idles:
		draw_villager_idles()
		return
	if equipment_matrix:
		draw_equipment_matrix()
		return
	if review_strip:
		draw_motion_strip()
		return
	draw_rect(Rect2(Vector2.ZERO,canvas_size),Color("122720"))
	var current := pose()
	label("LUNAVALE / REVISÃO DE MOVIMENTO",Vector2(28,39),26,Color("f1ddb0"))
	label(str(current.label),Vector2(28,69),18)
	label("Renderizador real · 30 fps · escala 2× e 1× · cruz = âncora no chão",Vector2(28,95),15)
	label("%.2f s" % review_time,Vector2(1320,40),19)
	for column in range(8):
		var x := 102.0+column*177.0
		draw_rect(Rect2(x-76,115,153,370),Color("1d352a"))
		label(captions[column],Vector2(x-10,143),22,Color("f1ddb0"))
		var position := Vector2(x,282)
		rule(position)
		call("draw_character","hero",position,directions[column],str(current.state),float(current.phase),94.0,Color.WHITE,"sword" if current.state=="swing" else "",0)
		call("draw_character","hero",position+Vector2(0,71),directions[column],str(current.state),float(current.phase),47.0,Color.WHITE,"sword" if current.state=="swing" else "",0)
		var npc_state: String = "walk" if current.state=="walk" else "idle"
		var npc_phase: float = (review_time-0.8)*26.0/30.0 if npc_state=="walk" else 0.0
		position=Vector2(x,476)
		rule(position)
		call("draw_character",review_npc,position,directions[column],npc_state,npc_phase,104.0,Color.WHITE,"",0)
	label("HERÓI · em cima ampliado / embaixo tamanho de jogo",Vector2(28,518),16)
	label(("CLÓVIS" if review_npc=="clovis" else "RONY")+" · mesma orientação, passo mais lento de morador",Vector2(735,518),16)
	label("MESMA ANIMAÇÃO / QUATRO EQUIPAMENTOS",Vector2(28,559),21,Color("f1ddb0"))
	var action_time := fposmod(maxf(0.0,review_time-0.8),1.25)
	var action_pose := action_preview("sword",action_time)
	var equipment_state: String=action_pose.state
	var equipment_phase: float=action_pose.phase
	for tier in range(4):
		var x := 183.0+tier*355.0
		draw_rect(Rect2(x-157,580,325,267),Color("1d352a"))
		label(["Inicial","Cobre","Ferro","Cristal"][tier],Vector2(x-45,615),21,accents[tier])
		var at := Vector2(x-50,752)
		rule(at,120)
		call("draw_character","hero",at,Vector2.DOWN,equipment_state,equipment_phase,94.0,Color.WHITE,"sword",tier)
		at=Vector2(x+77,748)
		rule(at,75)
		call("draw_character","hero",at,Vector2.RIGHT,equipment_state,equipment_phase,47.0,Color.WHITE,"sword",tier)
		label("corpo, contato e duração iguais",Vector2(x-134,811),15)
	label("Esta filmagem permite avaliar cadência e continuidade. Uma captura isolada não comprova animação fluida.",Vector2(28,880),15)

func action_preview(kind: String, action_time: float) -> Dictionary:
	# Use the production timing mapper, including the sword's earlier contact.
	# The separate controller film triggers these same states with actual input.
	dash_visual_timer=0.0
	walking=false
	sword_active=kind=="sword" and action_time<0.34
	attack_timer=maxf(0.0,0.34-action_time) if kind=="sword" else 0.0
	tool_action="hero_"+kind if kind!="sword" else ""
	tool_action_timer=maxf(0.0,0.42-action_time) if kind!="sword" else 0.0
	motion_idle_time=0.0
	return motion_snapshot()

func draw_equipment_matrix() -> void:
	draw_rect(Rect2(Vector2.ZERO,canvas_size),Color("122720"))
	var tier:=2 if equipment_contact else mini(3,int(review_time/1.5))
	label("LUNAVALE / ENCAIXE DAS FERRAMENTAS",Vector2(28,38),25,Color("f1ddb0"))
	label("Oito direções · "+["Inicial","Cobre","Ferro","Cristal"][tier]+" · corpo e contato compartilhados entre níveis",Vector2(28,67),18)
	var kinds: Array[String]=["sword","hoe","pickaxe","watering"]
	for row in range(4):
		var y:=92+row*195
		label(["ESPADA","ENXADA","PICARETA","REGADOR"][row],Vector2(28,y+18),18,Color("f1ddb0"))
		var action_time: float=(0.12 if kinds[row]=="sword" else 0.21) if equipment_contact else fposmod(review_time,0.75)
		var snapshot:=action_preview(kinds[row],action_time)
		for column in range(8):
			var x:=102.0+column*177.0
			var at:=Vector2(x,y+171)
			draw_rect(Rect2(x-75,y+29,150,147),Color("1d352a"))
			rule(at,135)
			call("draw_character","hero",at,directions[column],str(snapshot.state),float(snapshot.phase),80.0,Color.WHITE,kinds[row] if snapshot.state in ["swing","pour"] else "",tier)
			var sample: Dictionary=art.motion_sample("hero",str(snapshot.state),actor_direction(directions[column]),float(snapshot.phase))
			var ready: bool=not sample.is_empty() and sample.get("state","")==snapshot.state
			label(captions[column] if ready else captions[column]+" · clipe pendente",Vector2(x-8 if ready else x-56,y+192),15 if ready else 11,Color("becfc6") if ready else Color("ec907d"))

func draw_motion_strip() -> void:
	draw_rect(Rect2(Vector2.ZERO,canvas_size),Color("122720"))
	label("LUNAVALE / APOIO, PASSAGEM E CONTINUIDADE",Vector2(28,38),25,Color("f1ddb0"))
	label("Renderer real · mesma escala e pivô · oito instantes de cada ciclo",Vector2(28,67),17)
	label("Aviso vermelho = clipe ainda ausente, com pose de fallback",Vector2(1000,66),11,Color("d49a86"))
	var rows := [{"id":"hero","state":"idle","label":"HERÓI / REPOUSO EM OITO DIREÇÕES"},{"id":"hero","state":"walk","label":"HERÓI / CICLO LESTE"},{"id":"hero","state":"dash","label":"HERÓI / DASH LESTE"},{"id":"rony","state":"idle","label":"RONY / REPOUSO EM OITO DIREÇÕES"}]
	if rony_strip:
		rows=[{"id":"rony","state":"idle","label":"RONY / REPOUSO EM OITO DIREÇÕES"},{"id":"rony","state":"walk","label":"RONY / CICLO LESTE"},{"id":"rony","state":"walk","direction":Vector2.DOWN,"label":"RONY / CICLO FRONTAL"},{"id":"hero","state":"idle","label":"HERÓI / REPOUSO EM OITO DIREÇÕES"}]
	if clovis_strip:
		rows=[{"id":"clovis","state":"idle","label":"CLÓVIS / REPOUSO EM OITO DIREÇÕES"},{"id":"clovis","state":"walk","label":"CLÓVIS / CICLO LESTE"},{"id":"clovis","state":"walk","direction":Vector2.DOWN,"label":"CLÓVIS / CICLO FRONTAL"},{"id":"clovis","state":"walk","all_directions":true,"label":"CLÓVIS / CAMINHADA EM OITO DIREÇÕES"}]
	for row in range(rows.size()):
		var description: Dictionary=rows[row]
		var y := 92+row*195
		label(str(description.label),Vector2(28,y+20),18,Color("f1ddb0"))
		for column in range(8):
			var x:=102.0+column*177.0
			var at:=Vector2(x,y+170)
			draw_rect(Rect2(x-75,y+28,150,148),Color("1d352a"))
			rule(at,135)
			var all_directions: bool=description.state=="idle" or bool(description.get("all_directions",false))
			var direction: Vector2=directions[column] if all_directions else description.get("direction",Vector2.RIGHT)
			var phase: float=0.0 if description.state=="idle" else 0.25 if all_directions else column/8.0
			call("draw_character",str(description.id),at,direction,str(description.state),phase,120.0,Color.WHITE,"",0)
			var sample: Dictionary=art.motion_sample(str(description.id),str(description.state),actor_direction(direction),phase)
			var complete: bool=not sample.is_empty() and sample.get("state","")==description.state
			var caption: String=captions[column] if all_directions else str(column+1)
			label(caption if complete else caption+" · pendente",Vector2(x-8 if complete else x-47,y+191),15 if complete else 12,Color("becfc6") if complete else Color("ec907d"))

func draw_villager_idles() -> void:
	draw_rect(Rect2(Vector2.ZERO,canvas_size),Color("122720"))
	label("LUNAVALE / REPOUSO REAL DOS 24 MORADORES",Vector2(22,36),24,Color("f1ddb0"))
	label("Cima: S, E, N, O. Baixo: SE, NE, NO, SO. O renderer usa o idle efetivo, inclusive os fallbacks existentes.",Vector2(22,63),15)
	var cardinals: Array[Vector2]=[Vector2.DOWN,Vector2.RIGHT,Vector2.UP,Vector2.LEFT]
	var diagonals: Array[Vector2]=[Vector2(1,1).normalized(),Vector2(1,-1).normalized(),Vector2(-1,-1).normalized(),Vector2(-1,1).normalized()]
	for index in range(Content.NPCS.size()):
		var npc: Dictionary=Content.NPCS[index]
		var x:=12.0+(index%6)*238.0
		var y:=86.0+int(index/6)*201.0
		draw_rect(Rect2(x,y,226,191),Color("1d352a"))
		label(str(npc.name),Vector2(x+12,y+23),17,Color("f1ddb0"))
		var sample: Dictionary=art.motion_sample(str(npc.id),"idle","down",0.0)
		label("8 direções" if not sample.is_empty() else "4 direções / fallback diagonal",Vector2(x+12,y+42),11)
		for column in range(4):
			var at:=Vector2(x+29+column*55,y+109)
			rule(at,43)
			call("draw_character",str(npc.id),at,cardinals[column],"idle",0.0,47.0,Color.WHITE,"",0)
			at.y=y+175
			rule(at,43)
			call("draw_character",str(npc.id),at,diagonals[column],"idle",0.0,47.0,Color.WHITE,"",0)

func draw_field_tools() -> void:
	draw_rect(Rect2(Vector2.ZERO,canvas_size),Color("122720"))
	label("LUNAVALE / VARA E REDE",Vector2(25,34),25,Color("f1ddb0"))
	label("Renderer real · oito orientações · tamanho de jogo · haste presa à mão e oclusão corporal",Vector2(25,61),16)
	var cycle_time:=fposmod(review_time,1.8)
	for row in range(4):
		var rod:=row<2
		for column in range(4):
			var direction_index: int=(row%2)*4+column
			var panel:=Vector2(15+column*355,78+row*202)
			draw_rect(Rect2(panel,Vector2(340,193)),Color("1d352a"))
			label(("VARA / " if rod else "REDE / ")+captions[direction_index],panel+Vector2(10,19),15,Color("f1ddb0"))
			hero=panel+Vector2(171,99)
			facing=directions[direction_index]
			if rod: hero.y-=facing.y*26
			walking=false
			sword_active=false
			tool_action_timer=0.0
			dash_visual_timer=0.0
			net_timer=0.0
			fishing=null
			if rod and cycle_time<0.9:
				fishing=FishingScript.new()
				fishing.start(2409,0,1)
				fishing.tick(cycle_time)
				bobber=hero+facing*96
			elif not rod:
				net_timer=maxf(0,0.32-fposmod(cycle_time,0.9))
			var snapshot:=motion_snapshot()
			var behind: bool=held_hand_pose(hero,snapshot).behind
			rule(hero,65)
			if behind:
				draw_net(hero)
				draw_fishing()
			draw_character("hero",hero,snapshot.vector,str(snapshot.state),float(snapshot.phase),47.0)
			if not behind:
				draw_net(hero)
				draw_fishing()
			label(str(fishing.state) if fishing!=null else str(snapshot.state),panel+Vector2(10,182),12)
			fishing=null
	label("Vara: lançar, sustentar e recolher. Rede: captura direta, golpe curto e retorno ao repouso.",Vector2(25,891),15)

