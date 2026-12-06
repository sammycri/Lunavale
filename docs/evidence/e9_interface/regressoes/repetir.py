"""Repete a seleção exata dos 65 percursos da E8 na versão corrente."""
from argparse import ArgumentParser
import json
from pathlib import Path
import subprocess
import sys

E8 = Path("docs/evidence/e8_festivais/entrega")
RECORD = E8 / "regressoes/final.json"
RUNNER = E8 / "campanha.py"
SLOTS = "test_e7_playtest_slots"


def read(path):
    return json.loads(path.read_text(encoding="utf-8"))


def source(name):
    if name.startswith(SLOTS + "-"):
        return SLOTS + ".gd"
    return name


def roster():
    names = {item["name"]:item for item in read(RECORD)["results"]}
    if len(names) != 65 or sum(n.startswith(SLOTS + "-") for n in names) != 12:
        raise ValueError("A lista de referência da E8 mudou.")
    return names


def main():
    p = ArgumentParser(description=__doc__)
    p.add_argument("engine", type=Path)
    p.add_argument("destino", type=Path)
    p.add_argument("--rever", type=Path, help="Repete somente os percursos reprovados em um relatório.")
    a = p.parse_args()
    if not RUNNER.is_file() or not Path("project.godot").is_file():
        p.error("Rode na raiz do projeto.")
    output = a.destino.resolve()
    if output.exists() or output.is_relative_to(Path.cwd()):
        p.error("Escolha uma pasta nova fora do projeto.")
    expected = roster()
    names = set(expected)
    if a.rever:
        report = read(a.rever)
        rows = report.get("results", report.get("resultados", []))
        if not rows:
            p.error("Relatório vazio ou não reconhecido.")
        names = {item["name"] for item in rows
                 if item["exit"] or item["issues"] or item["warnings"]}
        if not names:
            print("Nenhum caso pendente.")
            return 0
        if not names <= expected.keys():
            p.error("O relatório contém casos de outra bateria.")
        if any(source(n)==SLOTS+".gd" for n in names):
            names.update(n for n in expected if source(n)==SLOTS+".gd")
    files = sorted({source(n) for n in names})
    missing = [t for t in files if not (Path("tests")/t).is_file()]
    if missing:
        p.error("Roteiros ausentes " + ", ".join(missing))
    result = subprocess.run([sys.executable, "-X", "utf8", str(RUNNER),
                             str(a.engine.resolve()), str(output), *files])
    jobs = read(output/"campanha.json")["results"]
    if set(row["name"] for row in jobs)!=names or len(jobs)!=len(names):
        raise ValueError("Lote incompleto. Examine o relatório e os registros.")
    return result.returncode or int(any(j["warnings"] for j in jobs))


if __name__ == "__main__":
    raise SystemExit(main())
