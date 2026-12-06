"""Publica os recortes e relatórios de uma execução validada do ensaio privado."""
from pathlib import Path
from hashlib import sha256
import argparse
import json
import shutil
from PIL import Image

HERE = Path(__file__).parent
TASKS = ("pessoas", "percurso", "variacoes", "molduras", "movimento")
STILLS = (
    "pessoas", "alvo_teo", "gestos", "convite", "saudade",
    "revisao_coffee", "compacta_carta", "compacta_acucar", "terceira",
)
RELEASE = "res://scripts/release_campaign.gd"


def video(target, frames, hz):
    images = [Image.open(path).convert("RGB") for path in sorted(frames.glob("*.png"))]
    frame_time = 1000 / hz
    durations = [round((i+1)*frame_time)-round(i*frame_time) for i in range(len(images))]
    if frames.name == "tinta":
        durations[0] += 400
        durations[-1] += 400
    images[0].save(target, format="WEBP", save_all=True, append_images=images[1:],
                   duration=durations, loop=0, method=4, lossless=True)
    with Image.open(target) as film:
        if film.n_frames < 15:
            raise ValueError(f"Animação incompleta em {target.name}")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("source", type=Path)
    args = parser.parse_args()
    out = HERE / "prova"
    records = []
    for name in TASKS:
        json_file = args.source / (name+".json")
        data = json.loads(json_file.read_text(encoding="utf-8"))
        log = (args.source / (name+".log")).read_text(encoding="utf-8")
        if not data["screen"] or data["errors"] or data["failures"] or "ERROR:" in log:
            raise ValueError(f"Resultado pendente em {name}")
        if data["scene"] != RELEASE:
            raise ValueError(f"{name} usa outra campanha")
        records.append(data)
    if len(set(d["scene"] for d in records)) != 1:
        raise ValueError("Os percursos não compartilham a mesma campanha")
    out.mkdir(exist_ok=True)
    (out / ".gdignore").touch()
    for name in TASKS:
        shutil.copyfile(args.source / (name+".json"), out / (name+".json"))
    for image in STILLS:
        shutil.copyfile(args.source / (image+".png"), out / (image+".png"))
    video(out/"tinta.webp",args.source/"tinta",18.0)
    video(out/"cafe.webp",args.source/"cafe",12.0)
    source = HERE.parents[4]
    checks = {name:len(data["checks"]) for name,data in zip(TASKS,records)}
    scripts = ["conversations","residents","letter_ink","letter_sheet","letter_picture","letter_story","letter_view","letters"]
    hashes = {key:sha256((source/"scripts"/"festivals"/(key+".gd")).read_bytes()).hexdigest() for key in scripts}
    report = {
        "campaign": records[0]["scene"], "normal_game":records[0]["scene"]==RELEASE,
        "engine":records[0]["engine"], "checks":checks, "total":sum(checks.values()), "errors":0,
        "layouts":sum(row["cases"] for row in records[3]["pages"]),
        "keyboard_events":sum(row["input_events"] for row in records),
        "motion":records[4]["pages"], "sha256":hashes,
    }
    (out/"resumo.json").write_text(json.dumps(report,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    print(report["total"],"verificações •",report["layouts"],"molduras •",report["campaign"])


if __name__ == "__main__":
    main()
