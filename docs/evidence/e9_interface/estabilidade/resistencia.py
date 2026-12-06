"""Repetir o percurso do lago com janela isolada no Windows e perfil novo.

Execute na raiz do projeto. Saída nova a cada execução. Requer pywin32.
"""
import argparse
from collections import Counter
import hashlib
import json
from pathlib import Path
import subprocess
import sys


BASE = Path("docs/evidence/e8_festivais/base/capturar_windows.py")
SCENE = "docs/evidence/e9_interface/estabilidade/caminhada.gd"
FILES = ["scripts/landscape/streaming/approach.gd", "scripts/landscape/terrain/pigments.gd",
         "scripts/landscape/streaming/routes.gd", SCENE]
EXPECTED = [("retomada", "sora_observatory"), ("chegada", "lake"), ("chegada", "town"),
            ("chegada", "lake"), ("chegada", "sora_observatory"), ("volta", "sora_observatory")]


def digest(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def run(engine, output, laps=100, report=None):
    if not 1 <= laps <= 1000:
        raise ValueError("Use de 1 a 1000 voltas.")
    if output.exists():
        raise ValueError("A pasta de saída já existe. Escolha uma pasta nova.")
    hashes = {file: digest(file) for file in FILES}
    command = [sys.executable, "-X", "utf8", str(BASE), "--timeout", str(120 + 60 * laps),
               str(engine.resolve()), "res://" + SCENE, str(output.resolve()),
               f"--laps={laps}", "--cadence"]
    subprocess.run(command, check=True)
    raw = output / "caminhada.json"
    measurements = json.loads(raw.read_text(encoding="utf8"))
    visits = measurements.pop("visits")
    timeline = [(entry["event"], entry["area"]) for entry in visits]
    if (timeline != EXPECTED * laps + [("fim", "sora_observatory")]
            or measurements["source"] != "preparada" or measurements["requests"] <= 0
            or measurements["done"] != laps or measurements["prefetch_errors"] != 0
            or not measurements["released"] or measurements["errors"]
            or not measurements["cadence"] or measurements["max_bytes"] > 10*1024*1024
            or hashes != {f: digest(f) for f in FILES}):
        raise ValueError("O resultado não satisfez os critérios do percurso.")
    measurements.pop("cpu_100us")
    stops = [v for v in visits if v["event"] == "volta"]
    summary = {
        "hashes": hashes,
        "raw_sha256": digest(raw),
        "milestones": dict(Counter(item["event"] for item in visits)),
        "arrivals": dict(Counter(item["area"] for item in visits if item["event"] == "chegada")),
        "textures_after_restoring": [v["textures"] for v in stops],
        "result": measurements,
    }
    contents = json.dumps(summary, indent=2, ensure_ascii=False) + "\n"
    (output / "resumo.json").write_text(contents, encoding="utf8")
    if report:
        with Path(report).open("x", encoding="utf8") as written:
            written.write(contents)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("engine", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--laps", type=int, default=100)
    parser.add_argument("--report", type=Path)
    run(**vars(parser.parse_args()))
