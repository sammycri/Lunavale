"""Archive a small, verifiable selection from two successful private runs.

Usage: python documentar.py <journey output> <panel output>
The unmodified PNGs represent captures of Lunavale alone.
"""
import argparse
import hashlib
import json
import struct
from pathlib import Path

ROOT = Path(__file__).resolve().parent
JOURNEY = ["convite-cafe", "coreto", "estante", "celia-2"]
PANELS = ["01-convite", "03-banca", "06-outra-escolha", "07-biscoito-compacto",
          "08-postal", "09-escolha-compacto"]


def require(condition, text):
    if not condition:
        raise ValueError(text)


def read(folder, name):
    report = json.loads((folder / name).read_text(encoding="utf8"))
    require(report["checks"] > 0 and report["failures"] == [], "Run failed")
    log = (folder / "godot.log").read_text(encoding="utf8")
    require("ERROR:" not in log and "OpenGL" in log, "Missing successful renderer")
    return report


def write(name, report):
    (ROOT / name).write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf8")


def archive(journey, panels):
    story = read(journey, "jornada.json")
    views = read(panels, "percurso.json")
    steps = {step["tag"]: step for step in story["steps"]}
    require(steps["nova-historia"]["day"] == 1, "Start")
    require(steps["convite"]["day"] == 3, "Invitation")
    require(steps["preparo"]["minutes"] < 600 <= steps["abertura"]["minutes"], "Opening")
    require(steps["banca"]["money"] - steps["compra"]["money"] == 72, "Purchases")
    require(steps["postal-guardado"]["work"] == steps["estante"]["work"] == steps["resposta-salva"]["work"], "Work persists")
    require(steps["resposta-salva"]["private"]["echo_seen"] and steps["resposta-salva"]["day"] == 5, "Echo")
    require(len(views["frames"]) == 22, "Panels incomplete")
    require(all((journey / (s["tag"] + ".png")).is_file() for s in story["steps"]), "Route photos incomplete")
    require(all((panels / s["file"]).is_file() for s in views["frames"]), "Panel photos incomplete")
    dest = ROOT / "quadros"
    dest.mkdir(exist_ok=True)
    sources = []
    for src, stems, label in [(journey, JOURNEY, "jornada"), (panels, PANELS, "painéis")]:
        for stem in stems:
            name = stem + ".png"
            image = (src / name).read_bytes()
            require(image.startswith(b"\x89PNG\r\n\x1a\n"), f"Invalid PNG {name}")
            w, h = struct.unpack(">II", image[16:24])
            sources.append(dict(file=name, source=label, width=w, height=h, sha256=hashlib.sha256(image).hexdigest()))
            (dest / name).write_bytes(image)
    write("quadros.json", sources)
    write("jornada.json", story)
    write("paineis.json", views)
    print(f"{len(sources)} imagens arquivadas, {len(story['steps'])} momentos na jornada, {len(views['frames'])} provas de painel.")


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("journey", type=Path)
    p.add_argument("panels", type=Path)
    args = p.parse_args()
    archive(args.journey, args.panels)
