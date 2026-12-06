"""Check the festival study's structured evidence, optionally with local originals."""
import argparse
from collections import Counter
from hashlib import sha256
import json
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent


def read_rows(table):
    return [
        json.loads(line)
        for line in (HERE / (table + ".jsonl")).read_text(encoding="utf8").splitlines()
        if line.strip()
    ]


def check(condition, description):
    if not condition:
        raise SystemExit("Falha em " + description)


def validate_original(archive, frame):
    name = frame["capture"]
    for kind in ("png", "json"):
        source = archive / f"{name}.{kind}"
        check(sha256(source.read_bytes()).hexdigest() == frame["sha256_" + kind], str(source))
    snapshot = json.loads((archive / f"{name}.json").read_text(encoding="utf8"))
    x, y, w, h = snapshot["box"]
    snapshot["tile"] = [int(x + w / 2) // 64, int(y + h / 2) // 64]
    snapshot["inventory"] = [i for i in snapshot["inventory"] if i]
    for key, val in frame.items():
        if key != "capture" and not key.startswith("sha256_"):
            check(snapshot[key] == val, f"{name}/{key}")


def run(archive):
    rows = read_rows("quadros")
    lookup = {frame["capture"]: frame for frame in rows}
    check(len(lookup) == len(rows), "identificadores de captura")
    if archive:
        for frame in rows:
            validate_original(archive, frame)

    def verify(name, **expected):
        for key, val in expected.items():
            check(lookup[name][key] == val, f"{name}/{key}")

    actors = {(n["festival"], n["actor"]) for n in read_rows("disposicao")}
    visits = read_rows("conversas")
    named = {(v["festival"], v["speaker"]) for v in visits}
    check(len(named) == len(visits), "falantes distintos")
    for row in visits:
        verify(row["capture"], key="Temp_evt", speaker=row["speaker"])
    check(named <= actors, "presença dos interlocutores")
    check(Counter(k for k, _ in named) == {"ovo": 27, "feira": 30}, "cobertura social")
    verify("ovo-antes", key="BusStop", time=640, menu="DialogueBox")
    verify("ovo4-chegada", key="Temp_evt", time=900)
    verify("ovo4-barraca", menu="ShopMenu", money=3500)
    verify("ovo4-cesta", money=1200)
    attempts = read_rows("tentativas")
    hunt = [r for r in attempts if r["activity"] == "caça"]
    check([r["score"] for r in hunt] == list(range(1, 13)), "sequência de doze ovos")
    check(hunt[-1]["timer"] > 0, "última coleta antes do fim")
    check(all(a["timer"] > b["timer"] for a, b in zip(hunt, hunt[1:])), "contagem regressiva")
    verify("ovo2-retorno", key="Farm", time=2200, score=1)
    verify("ovo4-retorno", key="Farm", time=2200, score=12)
    award = "Straw Hat 1"
    check(award not in lookup["ovo2-retorno"]["inventory"], "prêmio da rival")
    check({award, "Strawberry Seeds 3", "Plush Bunny 1"} <= set(lookup["ovo4-retorno"]["inventory"]), "prêmio e compras da caça")
    verify("ovo4-dia-seguinte", day=14, time=600, money=1200)
    verify("feira2-antes", key="BusStop", time=620, menu="DialogueBox")
    verify("feira2-chegada", key="Temp_evt", time=900)
    verify("feira2-forca-premio", score=1)
    verify("feira2-premio", score=51)
    check("Parsnip 1" not in lookup["feira2-exposicao-rua"]["inventory"], "produto em exposição")
    check("Parsnip 1" in lookup["feira2-recolheu"]["inventory"], "produto recolhido")
    verify("feira2-pesca-resultado-um", score=51)
    verify("feira3-pesca-retorno", score=24)
    verify("feira3-pesca2-janela-36", score=204)
    verify("feira3-alvos-placar-9", score=278)
    spins = [r for r in attempts if r["activity"] == "roda" and r["session"] == "feira2"]
    balance = 51
    for s in spins:
        check(s["before"] == balance and abs(s["score"] - balance) == s["bet"], "saldo da roda")
        balance = s["score"]
    check(len(spins) == 12 and balance == 808, "doze giros")
    verify("feira2-fichas-compra", score=808, money=3100)
    verify("feira2-fichas-comprou", score=811, money=2950)
    verify("feira2-fruta-cara", score=811, money=2950)
    verify("feira2-troca-espantalho", score=11)
    verify("feira2-saida-nao", key="Temp_evt", time=900, score=11)
    verify("feira2-retorno", key="Farm", time=2200, score=11)
    verify("feira2-dia-seguinte", day=17, time=600, score=0)
    check("Rarecrow 1" in lookup["feira2-dia-seguinte"]["inventory"], "espantalho após dormir")
    verify("feira2-instalado", key="Farm", day=17)
    verify("feira3-fruta", score=2000, menu="ShopMenu")
    verify("feira3-comprou-fruta", score=0)
    energy = read_rows("energia")
    check([(v["day"], v["energy"]) for v in energy] == [(16, 270), (17, 304)], "energia nos saves")
    if archive:
        for v in energy:
            original = (archive / v["id"]).read_bytes()
            check(sha256(original).hexdigest() == v["sha256"], v["id"])
            value = re.search(rb"<maxStamina>([0-9]+)", original)
            check(value and int(value[1]) == v["energy"], v["id"])
    print(f"{len(rows)} estados, {len(named)} conversas, vitória, derrota, economia e retorno verificados.")
    if archive:
        print(f"{len(rows) * 2 + len(energy)} originais conferidos. A inspeção visual dos quadros é separada.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--originais", type=Path, help="pasta local dos pares PNG e JSON")
    run(parser.parse_args().originais)

