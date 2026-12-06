"""Conferência independente da jornada de dois anos produzida pela Godot."""

from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
DAYS = {
    "post": (4, 600, 960), "return_fair": (7, 570, 780),
    "linen": (13, 540, 900), "boats": (19, 780, 1080),
    "light_night": (23, 1020, 1320), "stones": (33, 900, 1200),
    "marsh_vigil": (39, 960, 1260), "broth": (46, 960, 1260),
    "root_celebration": (55, 540, 810),
}
CRAFTS = {"post", "linen", "boats", "stones", "broth"}
CURATED = [
    "01-broth-agenda.png",
    "04-post-mapa-aberto.png",
    "20-boats-jantar.png",
    "60-post-largada.png",
    "69-linen-recibo-3.png",
    "75-boats-recibo-3.png",
    "79-light_night-ato.png",
    "89-stones-recibo-3.png",
    "95-marsh_vigil-ato.png",
    "102-broth-recibo-3.png",
    "111-root_celebration-ato.png",
    "112-root_celebration-obras.png",
]


def verify(source: Path, published: bool) -> dict:
    j = json.loads(source.read_text(encoding="utf-8"))

    def need(pred: bool, message: str) -> None:
        if not pred:
            raise SystemExit(message)

    need(not j["failures"], str(j["failures"]))
    if published:
        need(CRAFTS == set(j["published"]), "Esperava as cinco datas no jogo normal.")
        need(not any(x.startswith("--try") for x in j["flags"]), "O calendário tem datas de ensaio.")
    seen = j["locations"]
    need(len(j["dates"]) == 18, "Faltam datas.")
    need(j["nights"] == len(j["bed"]) == 111 and j["day"] == 112, "A contagem de noites difere.")
    last = 0
    for n, step in enumerate(j["bed"], 1):
        need(step["from"] == n and step["to"] == n+1, f"Irregularidade na noite {n}.")
        need(step["saved"] and last <= step["inputs_before"] < step["inputs_after"], f"Falta confirmação na noite {n}.")
        last = step["inputs_after"]
    need(j["actions"] >= last, "A contagem final de entradas diminuiu.")
    expected = []
    for offset in (0, 56):
        for id_, (date, opens, closes) in DAYS.items():
            date += offset
            visit = j["dates"][len(expected)]
            need((visit["event"], visit["day"]) == (id_, date), f"Visita fora de ordem {date}.")
            daily = {p["step"]: p for p in seen if p["day"] == date and p["event"] == id_}
            for k in ("partida", "largada", "mapa-aberto"):
                need(k in daily, f"Falta {k} no dia {date}.")
            need(daily["partida"]["minute"] < opens <= daily["largada"]["minute"] < closes, f"Fora do horário {date}.")
            need(daily["mapa-aberto"]["view"] == "vale_map", f"Falta ficha do mapa {date}.")
            need(any(p["step"] == "agenda" and p["day"] == 1 + offset and p["event"] == id_ for p in seen), f"Falta agenda de {id_}.")
            if offset:
                need("fechado" in daily and daily["fechado"]["minute"] >= closes, f"Sem encerramento {date}.")
            pay = 0
            if id_ in CRAFTS:
                need({"banca", "lanche", "na-mochila", "na-festa", "obras"} <= daily.keys(), f"Prova incompleta da obra {date}.")
                need(len(visit["guests"]) >= 3 and len(set(visit["guests"])) == len(visit["guests"]), f"Elenco insuficiente no dia {date}.")
                need(any(p["step"] == "convite" and p["day"] == date-1 and p["event"] == id_ for p in seen), f"Falta convite do dia {date}.")
                need(any(p["step"] == "eco" and p["day"] == date+1 and p["event"] == id_ for p in seen), f"Falta eco do dia {date}.")
                pay = -24 if offset else -72
            else:
                need("ato" in daily, f"Falta atividade {date}.")
                receipt = (f"story:e3:return_fair:{date}" if id_ == "return_fair"
                           else f"story:e3:festival:{id_}:{date}")
                need(receipt in j["traditional"], f"Falta prêmio do dia {date}.")
                pay = {"light_night": 45, "marsh_vigil": 20}.get(id_, 0)
            need(visit["after"] == visit["before"] + pay + (140 if date == 19 else 0), f"Saldo incorreto em {date}.")
            expected.append(date)
    need(set(j["works"]) == CRAFTS and all(len(v) == 2 for v in j["works"].values()), "Estante incompleta.")
    need(len(j["traditional"]) == 8, "Prêmios incorretos.")
    need((j["initial_purse"], j["fish_sales"], j["side_pay"], j["earnings"], j["spending"], j["final_purse"]) ==
         (140, 120, 140, 390, 480, 50), "A conta do percurso diverge.")
    need(any(x["step"] == "pedido" and x["day"] == 1 for x in seen) and any(x["step"] == "jantar" and x["day"] == 20 for x in seen),
         "Falta aceitação ou entrega do jantar.")
    print(f"112 dias, 111 noites, 18 visitas, {j['checks']} verificações no jogo, {len(seen)} marcos, {j['actions']} entradas.")
    return j


def main() -> None:
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("diario", nargs="?", type=Path, default=HERE/"dois_anos.json")
    p.add_argument("--publicado", action="store_true")
    p.add_argument("--arquivar", action="store_true")
    args = p.parse_args()
    journal = verify(args.diario, args.publicado)
    files = [args.diario]
    if "--photos" in journal["flags"]:
        for name in CURATED:
            photo = args.diario.with_name(name)
            if not photo.is_file():
                raise SystemExit(f"Falta a captura {name}.")
            files.append(photo)
    lines = []
    for src in files:
        content = src.read_bytes()
        if args.arquivar:
            (HERE/src.name).write_bytes(content)
        lines.append(hashlib.sha256(content).hexdigest() + "  " + src.name)
    manifest = HERE/"sha256.txt"
    if args.arquivar:
        manifest.write_bytes(("\n".join(lines)+"\n").encode("utf-8"))
    elif args.diario.resolve().parent == HERE and manifest.read_text().splitlines() != lines:
        raise SystemExit("O diário ou uma das imagens foi modificado.")


if __name__ == "__main__":
    main()
