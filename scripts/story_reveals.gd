extends RefCounted

const BlueChamber := preload("res://scripts/aurora_blue_chamber.gd")
const SHRINE_CONTEXT := {
	"leaves": "A pedra tem sulcos de água e um desenho de raízes. O mecanismo repousa, sem responder ao toque.",
	"water": "As marcas junto ao arco acompanham a altura da água. A comporta permanece imóvel.",
	"echoes": "O vento devolve um eco curto entre as pedras. O mecanismo ainda não responde.",
}
const SHRINE_MECHANISMS := {"leaves": "os canais e a cisterna", "water": "as marcas do nível", "echoes": "as pedras de escuta"}

static func clovis_known(game: Node) -> bool:
	return game.clovis or BlueChamber.phase(game.flags) >= BlueChamber.Phase.IDENTIFIED

static func shrine_hint(game: Node, kind: String) -> String:
	if clovis_known(game):
		return "Clóvis poderá interpretar %s quando despertar." % SHRINE_MECHANISMS[kind]
	return SHRINE_CONTEXT[kind]

static func abyss_hint(game: Node) -> String:
	if game.flag("restored"):
		return "Registre o reencontro com Célia no Diário antes de seguir pelos trilhos."
	return "A passagem está selada. Trilhos antigos somem na escuridão."
