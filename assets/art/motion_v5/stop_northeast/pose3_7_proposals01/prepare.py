"""Two source-specific CPU proposals; no raster authorship or engine calls."""
from pathlib import Path
from copy import deepcopy
import hashlib
import json
import math
from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
ROOT = next(p for p in HERE.parents if (p / "project.godot").is_file())
inventory = ROOT / "assets/art/motion_v5/stop_diagonals/source_inventory01/sources.json"
observed = json.loads(inventory.read_text(encoding="utf-8"))
data = observed["directions"]["up_right"]
sha = lambda p: hashlib.sha256(p.read_bytes()).hexdigest()
assert all(sha(ROOT / path) == digest for path, digest in observed["sources_before_after"].items())

def frame(key):
    state = "idle" if key == "Idle" else {"R": "run", "W": "walk"}[key[0]]
    index = 0 if state == "idle" else int(key[1:])
    return deepcopy(data["states"][state]["clip"]["frames"][index])

def board(keys, labels, path):
    columns = min(7, len(keys))
    image = Image.new("RGB", (columns * 88, math.ceil(len(keys) / columns) * 112), "#1b3029")
    draw = ImageDraw.Draw(image)
    for i, (key, label) in enumerate(zip(keys, labels)):
        f = frame(key)
        rect, pivot = f["rect"], f["pivot"]
        reg = f.get("registration_offset", [0, 0])
        source = Image.open(ROOT / f["path"].removeprefix("res://")).convert("RGBA").crop((rect[0], rect[1], rect[0] + rect[2], rect[1] + rect[3]))
        x, y = i % columns * 88, i // columns * 112
        feet = x + 44, y + 102
        position = feet[0] - pivot[0] + reg[0], feet[1] - pivot[1] + reg[1]
        assert all(float(v).is_integer() for v in position)
        image.paste(source, tuple(int(v) for v in position), source)
        draw.text((x + 2, y + 2), key, fill="#ead7a8")
        draw.text((x + 2, y + 15), label, fill="#b9c9ad")
        draw.line((x + 2, feet[1], x + 85, feet[1]), fill="#426049")
    image.save(path.with_name(path.name + "_1x.png"))
    image.resize((image.width * 3, image.height * 3), Image.Resampling.NEAREST).save(path.with_name(path.name + "_3x.png"))

plans = [
    (3, ["R3", "W0", "Idle"], [40, 65, 75],
     "R3 recolhe o contrabraço e a perna livre. W0 baixa a perna sem reabrir os braços; o idle encerra o apoio e assenta a cabeça. R2 conserva a extensão e R4 abre o apoio oposto; não foram inseridos por adjacência.",
     "A passagem R3→W0 muda a dobra do joelho; a pequena elevação/abertura de cabeça W0→idle precisa leitura temporal. Não há prova de peso pelo alpha inferior."),
    (7, ["R7", "W4", "Idle"], [45, 65, 75],
     "R7 já recolhe o braço elevado e a passada da segunda metade. W4 aproxima a perna livre enquanto mantém o lado de apoio dessa imagem; idle termina a descida. R6 alonga a passada e R0 reinicia propulsão; foram comparados, sem entrar automaticamente.",
     "W4→idle reduz a separação das botas e troca sobreposição da calça. Se parecer arrasto/troca instantânea, é preciso uma pose própria, sem offsets ou alongar o hold para esconder o corte.")
]
for n, keys, holds, reason, risk in plans:
    folder = HERE / f"source{n}"
    folder.mkdir(exist_ok=True)
    assert not (folder / "candidate.json").exists()
    total = sum(holds)
    starts = [sum(holds[:i]) / total for i in range(len(keys))]
    candidate = {"schema_version": 1, "dataset_id": f"hero_northeast_source{n}_CPU_proposal01",
                 "direction": "up_right", "source_frame": n, "duration_seconds": total / 1000,
                 "clip": {"fps": 30, "frames": [frame(k) for k in keys], "phase_starts": starts,
                          "transition_from": {"state": "run", "frames": [n]}},
                 "selection": {"route": keys, "holds_ms": holds, "reason": reason,
                               "open_visual_gate": risk, "scope": "CPU proposal only; no controller or artistic acceptance",
                               "new_game_pixels": 0, "new_jobs": 0, "registration_changes": 0,
                               "approval_inherited": False}}
    (folder / "candidate.json").write_text(json.dumps(candidate, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    provenance = {"inventory": inventory.relative_to(ROOT).as_posix(), "inventory_sha256": sha(inventory),
                  "sources": [{"metadata": frame(k), "sha256": sha(ROOT / frame(k)["path"].removeprefix("res://"))} for k in keys]}
    (folder / "provenance.json").write_text(json.dumps(provenance, indent=2) + "\n", encoding="utf-8")
    board(keys, [f"{h}ms" for h in holds], folder / "keys")
    neighbors = [f"R{(n - 1) % 8}", f"R{n}", f"R{(n + 1) % 8}"] + keys[1:]
    board(neighbors, ["compare"] * len(neighbors), folder / "neighbors")
    samples = []
    for i in range(math.ceil(total / 1000 * 30) + 3):
        t = i / 30
        index = max(j for j, start in enumerate(starts) if start <= min(t / (total / 1000), 1))
        samples.append({"time_seconds": t, "key": keys[index], "after_clip_end": t >= total / 1000})
    board([s["key"] for s in samples], [f"{s['time_seconds']*1000:.1f}ms" + (" end" if s["after_clip_end"] else "") for s in samples], folder / "CPU_30hz")
    (folder / "timeline.json").write_text(json.dumps({"scope": "CPU selection; terminal diagnostic hold adds no clip duration", "samples": samples}, indent=2) + "\n", encoding="utf-8")
assert all(sha(ROOT / path) == digest for path, digest in observed["sources_before_after"].items())
print(json.dumps({"proposals": 2, "new_game_pixels": 0, "engine_calls": 0, "sources_stable": True}))
