"""Fetch the E8 studio notes and the bass recorder used by Luzes acesas."""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import argparse
import json
import sys

STUDIO = Path(__file__).resolve().parents[2] / "e8_festivais" / "som"
sys.path.insert(0, str(STUDIO))
from preparar_notas import get

def prepare(folder: Path):
    seasons = json.loads((STUDIO / "origens_estacoes.json").read_text(encoding="utf8"))
    first = json.loads((STUDIO / "origens.json").read_text(encoding="utf8"))
    vcsl = seasons["libraries"]["VCSL"]
    if first["commit"] != vcsl["commit"] or first["repo"] != vcsl["repo"]:
        raise ValueError("As duas referências Versilian divergem.")
    notes = seasons["notes"] + [
        dict(note, lib="VCSL") for note in first["notes"] if note["inst"] == "brecorder"
    ]
    folder.mkdir(exist_ok=True, parents=True)
    with ThreadPoolExecutor(max_workers=4) as pool:
        list(pool.map(lambda note: get(note, seasons["libraries"][note["lib"]], folder), notes))
    data = dict(libraries=seasons["libraries"], notes=notes)
    (folder / "notes.json").write_text(json.dumps(data, indent=2) + "\n", encoding="utf8")

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("folder", type=Path)
    prepare(parser.parse_args().folder)
