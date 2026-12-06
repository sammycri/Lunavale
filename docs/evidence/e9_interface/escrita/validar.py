"""Replay the reading suite on private Win32 desktops and record the actual frames."""
from __future__ import annotations

import argparse
from datetime import datetime, timezone
import gzip
import hashlib
import json
import math
from pathlib import Path
import statistics
import subprocess
import sys
from PIL import Image

HERE = Path(__file__).resolve().parent
PROJECT = HERE.parents[3]
LAUNCH = HERE.parents[1] / "e8_festivais" / "base" / "capturar_windows.py"
ART = PROJECT / "assets/art/interface/escrita"
SOURCES = PROJECT / "scripts/interface/escrita"
CASES = {
    "leitura": ("abrir", "leitura"),
    "gestos": ("gestos", "gestos"),
    "reencontro": ("reencontro", "reencontro"),
    "horta": ("pedido", "piloto"),
    "amizade": ("amizade", "piloto"),
    "amizade-compacta": ("amizade", "piloto"),
    "encomenda": ("encomenda", "piloto"),
    "encomenda-compacta": ("encomenda", "piloto"),
    "custo": ("custo", "custo"),
}
GALLERY = {
    "leitura": ["normal-capitulo-09", "estreita-capitulo-09", "normal-folha-1",
                "normal-pedidos-vazios", "normal-mural", "normal-pronto-s01",
                "normal-vizinhos", "normal-pessoal-kept", "normal-reserva",
                "normal-data-1-09", "normal-data-3-13"],
    "reencontro": ["bento-960", "fala-longa-640", "fala-longa-rolada-640"],
    "horta": ["10_oferta_de_celia", "11_recompensa_dos_nabos", "12_historico_das_missoes",
              "16_diario_depois_da_rega", "24_horta_madura"],
    "amizade": ["01-calendario", "02-perfil", "03-diario", "08-presente", "09-resposta",
                "10-escolha", "11-lembranca", "12-releitura"],
    "amizade-compacta": ["01-calendario","08-presente"],
    "encomenda": ["01-caixa", "02-em-maos", "03-deposito", "04-recibo", "05-pedido"],
}


def now() -> str:
    return datetime.now(timezone.utc).isoformat(timespec="seconds")


def write(file: Path, value) -> None:
    file.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def revision() -> dict:
    paths = sorted(SOURCES.glob("*.gd")) + sorted(HERE.glob("*.gd")) + sorted(ART.glob("*.png"))
    paths += [PROJECT / "scripts/e3_resident_campaign.gd", PROJECT / "scripts/story_orders.gd", PROJECT / "scripts/story_margins.gd"]
    return {p.relative_to(PROJECT).as_posix(): hashlib.sha256(p.read_bytes()).hexdigest() for p in paths}


def check(folder: Path, key: str) -> dict:
    d = json.loads((folder / (CASES[key][1] + ".json")).read_text(encoding="utf-8"))
    txt = (folder / "godot.log").read_text(encoding="utf-8")
    if any(bad in txt for bad in ("SCRIPT ERROR", "ERROR:", "FAIL")) or "PASS" not in txt:
        raise ValueError(f"Releia o log de {key}")
    if not d.get("ok", True) or d.get("issues") or d.get("failures"):
        raise ValueError(f"Falha em {key}")
    if key == "gestos" and (d["distinct_busts"] != 24 or len(d["sequences"]) != 29):
        raise ValueError("Confira a cobertura dos gestos")
    if key == "leitura" and (len(d["presets"]) != 7 or d["pages"] < 1200):
        raise ValueError("Confira a cobertura das páginas")
    return d


def run(engine: Path, root: Path, study: bool, resume: bool) -> None:
    stamp = root / "run.json"
    expected = revision()
    if resume:
        state = json.loads(stamp.read_text(encoding="utf-8"))
        if state["study"] != study or state["scope"] != expected:
            raise ValueError("Abra uma nova pasta para o escopo atualizado.")
    else:
        root.mkdir(parents=True, exist_ok=False)
        state = dict(start=now(), scope=expected, study=study, ready=[], ran={})
        write(stamp, state)
    for key, (id_, _) in CASES.items():
        folder = root / key
        if key in state["ready"]:
            check(folder,key)
            continue
        script = "res://" + (HERE / (id_ + ".gd")).relative_to(PROJECT).as_posix()
        opts = ["--study"] if study else []
        if key.endswith("-compacta"):
            opts += ["--compact"]
        began = now()
        print(began, key, flush=True)
        subprocess.run([sys.executable, "-X", "utf8", str(LAUNCH), "--timeout", "600",
                        str(engine), script, str(folder), *opts], check=True, cwd=PROJECT)
        check(folder, key)
        state["ready"].append(key)
        state["ran"][key] = [began, now()]
        write(stamp,state)
    if revision() != expected:
        raise ValueError("Houve uma alteração no escopo durante as sessões.")
    state["end"] = now()
    write(stamp, state)


def dist(values, scale=1) -> dict:
    seq = sorted(v / scale for v in values)
    return dict(n=len(seq), med=statistics.median(seq), p95=seq[math.ceil(len(seq)*.95)-1], max=seq[-1])


def metrics(data) -> dict:
    out = {"cpu":data["cpu"],"gpu":data["gpu"],"memory":data["memory"]}
    for title, mode in [("earlier", False),("crafted",True)]:
        section = {"first_bust_ms": dist([r["cpu"] for r in data["first_bust"] if r["crafted"] == mode],1000)}
        for key, stream in data["views"].items():
            cases = [r for r in stream if r["pass"] and r["crafted"] == mode]
            section[key] = {stat+"_ms":dist([r[stat] for r in cases],1000) for stat in ("open","close","to_4_frames")}
            section[key]["draw_calls"]=dist([r["draw_calls"] for r in cases])
        out[title]=section
    return out


def archive(root: Path, result: Path) -> None:
    state = json.loads((root / "run.json").read_text(encoding="utf-8"))
    if "end" not in state or revision()!=state["scope"]:
        raise ValueError("É necessária uma série completa e com o mesmo escopo.")
    all_data={k:check(root / k,k) for k in CASES}
    result.mkdir(parents=True,exist_ok=True)
    raw={}
    for k in CASES:
        raw[k]={p.stem:json.loads(p.read_text(encoding="utf-8")) for p in sorted((root/k).glob("*.json"))}
        raw[k]["log"]=(root/k/"godot.log").read_text(encoding="utf-8")
    (result/"dados.json.gz").write_bytes(gzip.compress(json.dumps(raw,ensure_ascii=False).encode("utf-8"),mtime=0))
    gallery = result / "galeria"
    gallery.mkdir(exist_ok=True)
    for case,keys in GALLERY.items():
        for key in keys:
            file = gallery / f"{case}-{key}.webp"
            with Image.open(root/case/(key+".png")) as picture:
                rgb=picture.convert("RGB")
                rgb.save(file,lossless=True,method=2)
                with Image.open(file) as saved:
                    if saved.convert("RGB").tobytes()!=rgb.tobytes():
                        raise ValueError(file)
    state["cost"]=metrics(all_data["custo"])
    state["art"]={}
    for p in ART.glob("*.png"):
        with Image.open(p) as art:
            state["art"][p.name] = {"size_px":art.size,"pixels":art.width*art.height,"bytes":p.stat().st_size}
    state["inputs"]=sum(d.get("inputs",0) for d in all_data.values())
    state["sessions"]={}
    for key, d in all_data.items():
        if key=="custo":
            continue
        state["sessions"][key]={k:v for k,v in d.items() if k not in ("open_usec", "sequences")}
    write(result/"resumo.json",state)


if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("engine",type=Path)
    parser.add_argument("root",type=Path)
    parser.add_argument("--study",action="store_true")
    parser.add_argument("--resume",action="store_true")
    parser.add_argument("--archive",type=Path)
    a=parser.parse_args()
    run(a.engine.resolve(),a.root.resolve(),a.study,a.resume)
    if a.archive:
        archive(a.root.resolve(),a.archive.resolve())
