"""Cinco para a praça. Durations and source positions in frames at 30 Hz."""
from typing import NamedTuple


class Cut(NamedTuple):
    period: str
    shot: str
    start: int
    length: int
    plate: str = ""
    format: str = "inteira"
    join: str = ""


OLD, NEW = "antes", "depois"
old = lambda *a: Cut(OLD, *a)
new = lambda *a: Cut(NEW, *a)
# Text belongs to the frame around the film. Dialogue belongs to the game.
PLATES = {
    "": ("", ""),
    "casa": ("I  /  VOLTAR", "No baú de casa, a enxada da família."),
    "praca": ("II  /  RECONHECER", "Ao lado do poço, dois canteiros vazios."),
    "mapa": ("II  /  RECONHECER", "Do vale inteiro ao mural da praça."),
    "vizinha": ("II  /  RECONHECER", "Célia ainda se lembra da porta que emperra."),
    "convite": ("III  /  ACEITAR", "Oito sementes e um regador para a primeira colheita."),
    "pedido": ("III  /  ACEITAR", "No mural, outro pedido. Cinco nabos para reabrir a horta."),
    "mochila": ("III  /  ACEITAR", "Enxada, sementes, regador. Já dá para voltar à fazenda."),
    "gesto": ("IV  /  CULTIVAR", "O primeiro dos cinco."),
    "descanso": ("IV  /  CULTIVAR", "Até amanhã, a terra já tem o que precisa."),
    "nabo": ("IV  /  CULTIVAR", "Terceira manhã. Cinco nabos no ponto."),
    "entrega": ("V  /  PARTILHAR", "De mão em mão, da fazenda para a praça."),
    "obrigada": ("V  /  PARTILHAR", "Célia tem algo para mostrar junto ao poço."),
    "um": ("V  /  PARTILHAR", "Na chegada, os canteiros vazios."),
    "tres": ("V  /  PARTILHAR", "No dia da entrega, os primeiros brotos."),
    "cinco": ("V  /  PARTILHAR", "Duas manhãs depois, a praça tem sua própria colheita."),
}

# Clean cuts leave rhythms of movement intact. In the comparisons only,
# a brief wipe replaces one interface with the other at a common landmark.
STORY = (
    new("vazia",0,69,"","titulo"),
    new("vazia_parada",0,72,"","titulo"),
    old("bau",10,72,"casa"),
    new("bau",3,96,"casa","inteira","revelar"),
    new("pegar",0,51,"casa"),
    old("vazia",0,45,"praca"),
    new("vazia",45,24,"praca","inteira","revelar"),
    new("vazia_parada",0,48,"praca"),
    new("pausa",0,85,"praca"),
    old("mapa",45,66,"mapa"),
    new("mapa",45,89,"mapa","inteira","revelar"),
    new("arredores",0,85,"mapa"),
    new("trajeto",0,83,"mapa"),
    old("vizinha",0,71,"vizinha"),
    new("vizinha",8,105,"vizinha","inteira","revelar"),
    new("conversa",0,125,"vizinha"),
    new("convite",0,135,"convite"),
    new("sementes",0,78,"convite"),
    new("mural",0,115,"pedido"),
    new("encomenda",0,78,"pedido"),
    old("mochila",0,56,"mochila"),
    new("mochila",14,160,"mochila","inteira","revelar"),
    new("arar",4,39,"gesto","gesto"),
    new("semear",4,39,"gesto","gesto"),
    new("regar",4,40,"gesto","gesto"),
    new("diario",0,107,"descanso"),
    new("noite",0,96,"descanso"),
    new("acordar",0,44,"descanso"),
    new("colheita",0,157,"nabo","canteiro"),
    new("entrega",0,102,"entrega"),
    new("recibo",0,135,"entrega"),
    new("obrigada",0,127,"obrigada"),
    new("vazia_parada",8,63,"um","canteiro"),
    new("brotos_parada",8,69,"tres","canteiro"),
    new("madura_parada",2,93,"cinco","canteiro"),
)

# A selection of audio cues and on-screen words complements the burned-in
# narration for people watching with captions. The words are never revoiced.
DETAILS = {
    (NEW,"titulo"): "[Passos e música.] Cinco para a praça. Um pedido de Célia em Lunavale.",
    (OLD,"bau"): "A enxada no baú da família, em duas versões do jogo.",
    (OLD,"vazia"): "[Passos no calçamento.] Junto ao poço, dois canteiros vazios.",
    (NEW,"pausa"): "Uma pausa para procurar Célia.",
    (OLD,"mapa"): "A carta do vale, antes e agora.",
    (NEW,"arredores"): "Na carta dos arredores, um caminho traçado até o mural.",
    (OLD,"vizinha"): "“Você voltou. A porta continua emperrando no mesmo lugar?”",
    (NEW,"conversa"): "“Se emperrar, levante um pouco pelo puxador. Seu pai fazia assim.”",
    (NEW,"convite"): "Célia propõe plantar três nabos na fazenda.",
    (NEW,"sementes"): "Ela entrega sementes e um regador.",
    (NEW,"mural"): "No mural, um pedido de cinco nabos para a horta.",
    (NEW,"encomenda"): "Pedido aceito. Canteiro de lembranças.",
    (OLD,"mochila"): "A mochila, antes e agora. Oito sementes. Dois dias de rega.",
    (NEW,"arar"): "[Golpe da enxada. Semeadura. Água.]",
    (NEW,"diario"): "O diário avisa que a terra já foi regada.",
    (NEW,"noite"): "Descansar até amanhã.",
    (NEW,"colheita"): "Na terceira manhã, cinco nabos no ponto.",
    (NEW,"entrega"): "Entregar a Célia. Cinco de cinco.",
    (NEW,"recibo"): "Pedido concluído. Cem ouros e 25 pontos de cultivo.",
    (NEW,"obrigada"): "“Reabri a horta a leste do poço com a ajuda dos seus nabos.”",
    (NEW,"um"): "Na chegada, terra nua.",
    (NEW,"tres"): "No dia da entrega, brotos.",
    (NEW,"cinco"): "Duas manhãs depois, a horta da praça cresceu.",
}
