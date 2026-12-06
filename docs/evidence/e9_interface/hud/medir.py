"""Mede a diferença entre a tomada com a HUD e a mesma cena limpa."""
from argparse import ArgumentParser
import json
from pathlib import Path
from statistics import median

import numpy as np
from PIL import Image


def load(filename):
    with Image.open(filename) as image:
        return np.asarray(image.convert("RGB"), dtype=np.int16)


def coverage(directory, label):
    picture = load(directory / (label + ".png"))
    ground = load(directory / (label + "-chao.png"))
    mask = np.max(np.abs(ground - picture), axis=2) >= 12
    h, w = mask.shape
    upper = mask[:h // 3, int(w * .42):int(w * .58)]
    return {
        "imagem_pct": round(100 * float(mask.mean()), 3),
        "alto_centro_pct": round(100 * float(upper.mean()), 3),
    }


def audit(base, study):
    def available(folder):
        report = json.loads((folder / "vistas.json").read_text(encoding="utf-8"))
        assert not report["errors"], report["errors"]
        return report["views"]
    originals, changed = available(base), available(study)
    assert originals.keys() == changed.keys()
    times = {}
    for name in sorted(changed):
        for field in ["place","local","weather","touch","view"]:
            assert originals[name][field] == changed[name][field], [name, field]
        mode = "toque" if changed[name]["touch"] else "mesa"
        times[name] = dict(
            uso=mode,
            antes=coverage(base, name),
            depois=coverage(study, name),
        )
    aggregate = {}
    for mode in ("toque", "mesa"):
        subset = [p for p in times.values() if p["uso"] == mode]
        aggregate[mode] = {
            moment: {
                k: round(median(v[moment][k] for v in subset), 3)
                for k in ("imagem_pct", "alto_centro_pct")
            }
            for moment in ("antes", "depois")
        }
    return dict(
        metodo="Diferença por canal de pelo menos 12/255. Cena limpa preserva o filtro climático. "
               "A região alta considera o terço superior, entre 42% e 58% da largura. "
               "Câmera e simulação ficam fixas, efeitos guiados pelo relógio gráfico podem variar.",
        medianas=aggregate, pares=times,
    )


if __name__ == "__main__":
    ap = ArgumentParser()
    ap.add_argument("before", type=Path)
    ap.add_argument("study", type=Path)
    ap.add_argument("out", type=Path)
    args = ap.parse_args()
    obs = audit(args.before, args.study)
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(obs, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(len(obs["pares"]), obs["medianas"])
