"""Guarda um conjunto pequeno de provas depois de conferir a campanha inteira."""
from argparse import ArgumentParser
from hashlib import sha256
import json
from pathlib import Path
import shutil
import struct

SAMPLES = {
    "anterior": ("base", "estradas-960-normal"),
    "vale": ("vistas", "estradas-960-normal"),
    "compacta": ("vistas", "pedreira-480-normal"),
    "destino": ("vistas", "pedreira-960-normal"),
    "festa": ("vistas", "feira-960-normal"),
    "festa-praca": ("arredores", "feira-960-normal"),
    "pedreira": ("arredores", "stone-960-normal"),
    "rony": ("arredores", "stone-640-amplo"),
    "piso-anterior": ("base", "guardiao-640-amplo"),
    "guardiao": ("vistas", "guardiao-640-amplo"),
    "abismo": ("vistas", "abismo-640-normal"),
    "poco": ("vistas", "poço-960-normal"),
    "retorno": ("jornada", "escada"),
}
ASSETS = Path("assets/art/interface/cartografia")
HERE = Path(__file__).resolve().parent
SCRIPTS = Path("scripts/interface/cartografia")


def manifest(files):
    return {path.name: sha256(path.read_bytes()).hexdigest() for path in sorted(files)}


def read_image(file):
    bits = file.read_bytes()
    if bits[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError(f"Captura ausente ou inválida em {file}")
    width, height = struct.unpack(">II", bits[16:24])
    return {"px": [width, height], "sha256": sha256(bits).hexdigest()}


def fotos(path):
    return {p.stem: read_image(p) for p in sorted(path.glob("*.png"))}


def load(path):
    return json.loads(path.read_text(encoding="utf-8"))


def write(path, data):
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("base", type=Path)
    parser.add_argument("ensaio", type=Path)
    parser.add_argument("destino", type=Path)
    parser.add_argument("--normal", action="store_true")
    parser.add_argument("--piloto", type=Path, help="Compara as tomadas com as da candidata. Requer Pillow.")
    args = parser.parse_args()
    dirs = {"base": args.base}
    for key in ["validar", "jornada", "escala", "trilhas", "abismo", "vistas", "arredores"]:
        dirs[key] = args.ensaio / key
    for name, folder in dirs.items():
        log = (folder / "godot.log").read_text(encoding="utf-8")
        if "ERROR:" in log or "0 falhas." not in log or "leaked" in log:
            raise ValueError(f"Resultado gráfico inconclusivo em {name}.")
    old, new, local = fotos(args.base), fotos(dirs["vistas"]), fotos(dirs["arredores"])
    if old.keys() != new.keys() or len(new) != 72 or len(local) != 64:
        raise ValueError("Conjunto incompleto de tomadas.")
    pairs = {}
    for name, info in new.items():
        if info["px"] != old[name]["px"] or info["sha256"] == old[name]["sha256"]:
            raise ValueError(f"Par incompatível em {name}.")
        pairs[name] = {"px": info["px"], "antes": old[name]["sha256"], "agora": info["sha256"]}
    trials = {}
    for name, filename in [("validar", "itinerarios"), ("escala", "escala"), ("jornada", "jornada"), ("trilhas", "trilhas"), ("abismo", "abismo")]:
        rec = load(dirs[name] / (filename + ".json"))
        if rec["falhas"]:
            raise ValueError(f"Casos reprovados em {name}.")
        trials[filename] = rec
    resources = manifest(ASSETS.glob("*.res"))
    if len(resources) != 10:
        raise ValueError("Rode este registro na pasta do projeto.")
    sheets = {
        "versao": "normal" if args.normal else "candidata",
        "arquivos": resources,
        "implementacao": manifest(SCRIPTS.glob("*.gd")),
        "testes": manifest(HERE.glob("*.gd")),
        "matrizes": manifest(p for p in (HERE / "atelier").iterdir() if p.suffix in {".png",".txt",".gd"}),
        "pares": pairs,
        "folhas_locais": local,
    }
    if args.piloto:
        from PIL import Image, ImageChops
        checks = 0
        changes = {}
        for group in ("vistas", "arredores"):
            for sample in sorted(dirs[group].glob("*.png")):
                candidate = args.piloto / group / sample.name
                checks += 1
                if candidate.read_bytes() != sample.read_bytes():
                    with Image.open(candidate) as first, Image.open(sample) as last:
                        diff = ImageChops.difference(first.convert("RGB"), last.convert("RGB"))
                        r, g, b = diff.split()
                        pixel = ImageChops.lighter(ImageChops.lighter(r, g), b)
                        count = sum(pixel.histogram()[1:])
                        if count:
                            changes[f"{group}/{sample.name}"] = {"pixels": count, "area": pixel.getbbox()}
        sheets["piloto"] = {"tomadas": checks, "identicas": checks-len(changes), "diferencas": changes}
    out = args.destino
    out.mkdir(parents=True, exist_ok=True)
    write(out / "folhas.json", sheets)
    for name, report in trials.items():
        write(out / (name + ".json"), report)
    for name, (group, filename) in SAMPLES.items():
        shutil.copyfile(dirs[group] / (filename + ".png"), out / (name + ".png"))
    print(f"{len(pairs)} pares, {len(local)} folhas, {sum(a['verificacoes'] for a in trials.values())} verificações.")


if __name__ == "__main__":
    main()
