extends "res://scripts/festivals/craft_game.gd"
const Round=preload("res://scripts/festivals/stones_round.gd")
const Desk=preload("res://scripts/festivals/stones_surface.gd")
var r:Round

func _create() -> void:
	r=Round.new()
	clock=r
	surface=Desk.new()
	title="Cantoria da Pedreira"
	host="PEDRA CLARA    /    MARA"
	season="OUTONO"
	_style=&"stones"
	accent=Color("#78485b")

func _words() -> Dictionary:
	var beat_:="Tempo %d de 4"%(r.beat+1)
	var listen:="Mara toca a sua frase." if r.listening==&"mine" else "Escute a frase de Mara."
	var make:=hint("Toque em uma laje.","tocar")
	match r.phase:
		&"welcome":
			var call_ :="Sua frase do ano passado abre a roda." if r.familiar else ("Lembra como o Rui chamava a roda?" if r.year>1 else "Minha mãe me chamava assim, lá do corte.")
			return words("Chamada e eco",call_,"Ouça quatro tempos. Depois, responda nas lajes.")
		&"practice":return words("Timbres","O descanso da baqueta vale uma pausa.",make)
		&"lift":return words("Vai começar",listen,"Cada marca indica um tempo.")
		&"listening":return words(beat_,listen,Round.NAMES[r.note])
		&"tap":
			return words(beat_ if r.beat>=0 else "Timbres","A roda escuta você.",Round.NAMES[r.note])
		&"answer":
			return words("Eco %d de 4"%(r.response.size()+1),"Responda no seu tempo. Use o apoio para a pausa.",make)
		&"compare":
			var text:="Até a pausa foi a mesma." if r.matched==4 else "Nossos ecos se encontraram em %d tempos."%r.matched
			if r.matched==0:text="A gente acabou cantando duas frases diferentes."
			if r.matched==1:text="Em um tempo, a gente bateu junto."
			return words("%d de 4 iguais"%r.matched,text,"A frase de cima foi a minha. Agora me ensine a sua.")
		&"rest":return words("Sua cantoria","Onde você quer que a roda respire?",hint("Escolha o tempo da pausa na fita.","deixar a pausa"))
		&"move_rest":return words("Trocar a pausa","A pausa troca de lugar com uma nota.","Escolha o tempo novo na fita.")
		&"compose":return words("Seu tempo %d"%(r.picked+1),"Que laje você quer ouvir aqui?",make)
		&"select":return words("Sua frase","Altere um tempo na fita, se quiser.","Toque na pausa para mudá-la de lugar.")
	return words("Sua cantoria","Agora eu sei chamar você de volta.","A lasca vai guardar essa frase. Ouça no álbum.")

func _choices() -> Array:
	match r.phase:
		&"welcome":return [["start","Escutar Mara"],["practice","Testar lajes"],["back","Voltar"]]
		&"practice":return [["start","Escutar Mara"]]
		&"answer":
			var a:=[["listen","Reouvir"],["guide","Ocultar sinais" if r.guide else "Ver sinais"]]
			if r.response.size():a.append(["undo","Desfazer"])
			return a
		&"compare":return [["compose","Minha cantoria"],["start","Repetir eco"]]
		&"rest",&"move_rest":return [["back","Voltar"]]
		&"compose":return [["slot","Escolher tempo"]]
		&"select":
			if -1 in r.composition:return [["compose","Limpar fita"]]
			return [["confirm","Mara responde"],["compose","Limpar fita"]]
		&"review":return [["finish","Guardar frase"],["mine","Reouvir"],["edit","Editar"]]
	return []

func _object_labels() -> Array:
	match r.phase:
		&"answer",&"practice":return ["Laje funda","Laje clara","Laje fendida","Pausa"]
		&"compose":return ["Laje funda","Laje clara","Laje fendida"]
		&"rest",&"select",&"move_rest":
			var a:=[]
			for i in 4:
				var n:=r.composition[i]
				a.append("Tempo %d, %s"%[i+1,Round.NAMES[n] if n>=0 else "vazio"])
			return a
	return []

func _object_description(_ix:int) -> String:
	if r.phase==&"answer" and r.guide:
		return "Chamada no tempo atual, "+Round.NAMES[r.prompt[r.response.size()]]
	return ""

func _suggestion() -> int:
	match r.phase:
		&"rest",&"move_rest":return maxi(r.composition.find(0),0)
		&"answer",&"practice":return r.last
		&"compose":return mini(r.last,2)
		&"select":
			if -1 in r.composition:return r.composition.find(-1)
	return ACTION


func needs_musical_space() -> bool:
	return r != null and r.phase not in [&"welcome", &"review"]
