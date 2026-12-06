"""Registra os ensaios repetidos com a interface da campanha normal."""
from argparse import ArgumentParser
from hashlib import sha256
import json
from pathlib import Path
from medir import audit
from percursos import SOURCES

FILES = {
    "gestos": "gestos.json", "oficina": "medidas.json",
    "pulso": "pulso.json", "cais": "filme.json", "toque": "filme.json",
}
HISTORICOS = {
    "test_e2_vale_interface": "vertical_slice_main.gd",
    "test_e5_controls": "e3_resident_campaign.gd"
}


def read(path):
    return json.loads(path.read_text(encoding="utf-8"))


def review(folder):
    log = (folder/"godot.log").read_text(encoding="utf-8")
    if "ERROR:" in log or "leaked" in log:
        raise ValueError(f"Há erros em {folder}")


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("antes", type=Path)
    parser.add_argument("estudo", type=Path)
    parser.add_argument("compatibilidade", type=Path)
    parser.add_argument("saida", type=Path)
    args = parser.parse_args()
    checks = read(args.compatibilidade/"percursos.json")
    if checks.keys() != SOURCES.keys():
        raise ValueError("Faltam percursos de compatibilidade.")
    for name, proof in checks.items():
        if proof.get("status") != 0:
            raise ValueError(f"Reveja o percurso {name}.")
        review(args.compatibilidade/name)
        proof["cena"] = HISTORICOS.get(name, "release.tscn")
    review(args.estudo/"vistas")
    paired = audit(args.antes, args.estudo/"vistas")
    if len(paired["pares"]) != 72:
        raise ValueError("Faltam pares da HUD.")
    report = {"versao":"normal", "percursos":checks,
              "imagem":{"pares":72, "medianas":paired["medianas"]}}
    for folder, filename in FILES.items():
        review(args.estudo/folder)
        result = read(args.estudo/folder/filename)
        if result.get("falhas") or result.get("failures"):
            raise ValueError(f"Reveja o ensaio {folder}.")
        report[folder] = result
    world = Path("scripts/interface/hud")
    art = Path("assets/art/interface/hud")
    files = [*sorted(world.glob("*.gd")), *sorted(art.glob("*.res"))]
    if not files:
        raise ValueError("Rode na pasta do projeto.")
    report["componentes"] = {f.as_posix():sha256(f.read_bytes()).hexdigest() for f in files}
    args.saida.parent.mkdir(parents=True,exist_ok=True)
    args.saida.write_text(json.dumps(report,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")


if __name__ == "__main__":
    main()
