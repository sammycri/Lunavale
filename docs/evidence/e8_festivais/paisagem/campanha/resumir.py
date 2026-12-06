"""Archive selected evidence from successful, isolated release playthroughs."""
import argparse
from collections import Counter
import hashlib
import json
from pathlib import Path
import shutil
from validar import CASES

STORIES = ["campanha", "campanha_alternativa", "campanha_abismo", "controle_aventura", "toque_aventura"]
IMAGES = [
    "01_o_computador", "13_inicio_sem_ferramentas", "10_oferta_de_celia", "11_recompensa_dos_nabos",
    "02_iara_no_lago", "04_rony_no_brejo", "08_escadaria_na_parede_norte",
    "09_confirmar_retorno", "campanha_piso_04_vitoria", "campanha_07_lume",
    "campanha_08_pedra_clara", "campanha_10_clovis_desperto", "campanha_12_memoria", "campanha_14_pacto",
    "05_raiz_mae_escuta", "06_pergunta_de_celia", "credito_rony", "08_abismo_aberto",
    "abismo_04_arena", "abismo_08_arena", "abismo_12_arena", "abismo_16_arena", "abismo_20_arena", "abismo_24_arena", "abismo_24_vitoria", "abismo_24_retorno",
]

def read(path):
    return json.loads(path.read_text("utf8"))

def write(path, item):
    path.write_text(json.dumps(item,ensure_ascii=False,indent=2)+"\n",encoding="utf8")

def combat_receipts(story):
    return [item for item in story["receipts"] if item.startswith("combat:")]

def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def inspect(where, deep=False):
    data = read(where / "historia.json")
    history = read(where / "movimentos.json")
    assert data["passed"] and data["chapter"] == 18 and not data["failures"], where
    if deep:
        assert all("abismo_%02d_vitoria"%n in data["samples"] for n in range(4,25,4)), where
        assert data["region"] == "stone", where
    spans = [event["region"] for event in history if event["event"]=="region_changed"]
    data.update(transitions=len(spans), regions=sorted(set(spans)),
                interactions=dict(Counter(t["event"] for t in history)),
                history_sha256=digest(where/"movimentos.json"))
    return data

def free_days(where):
    days=[]
    previous=None
    offset_inputs=offset_steps=0
    for d in range(1,21):
        info=read(where / ("dia-%02d.json"%d))
        morning, bed, nextday=[info[key] for key in ("inicio","antes_da_cama","manha_seguinte")]
        assert morning["dia"]==d and bed["dia"]==d and nextday["dia"]==d+1
        assert info["save_sha256"]==digest(where/("manha-%02d.save"%(d+1)))
        if previous:
            for key in ("capitulo","ouro","inventario"):
                assert morning[key]==previous[key], (d,key)
            # Reload restores dictionary keys in wire order. Receipt identities are unordered.
            assert sorted(morning["recibos"])==sorted(previous["recibos"]), (d,"recibos")
            if morning["entradas"]<previous["entradas"]:
                offset_inputs+=previous["entradas"]
                offset_steps+=previous["quadros"]
        previous=nextday
        travels=[e["region"] for e in info["percurso"] if e["event"]=="region_changed"]
        wildlife=[{k:e[k] for k in ("hora","especie","estado","region","tela")} for e in info["percurso"] if e["event"]=="fauna_no_enquadramento"]
        days.append({"day":d, "activity":info["atividade"], "weather":bed["clima"], 
                     "chapter_before":morning.get("capitulo"),"chapter_after":nextday["capitulo"],
                     "bed":bed["hora"],"next":nextday["hora"],"coins":nextday["ouro"],
                     "receipts":nextday["recibos"],"visited":travels, "wildlife":wildlife, "inventory":nextday["inventario"],"inputs":nextday["entradas"]+offset_inputs,
                     "steps":nextday["quadros"]+offset_steps,"save_sha256":info["save_sha256"]})
    assert len(set(i["save_sha256"] for i in days))==20
    return days

def main():
    parser=argparse.ArgumentParser()
    for name in ("batch","view","stations","dest"):
        parser.add_argument(name,type=Path)
    opt=parser.parse_args()
    suite={name:read(opt.batch/name/"ensaio.json") for name in CASES}
    for name, result in suite.items():
        assert result["pass"] and result["args"]==CASES[name], name
        assert result["log_sha256"] == digest(opt.batch/name/"Godot.log"), name
    games={k:inspect(opt.batch/k,"--deep-postgame" in CASES[k]) for k in STORIES}
    games["captura"]=inspect(opt.view, True)
    for name,family in [("controle_aventura","InputEventJoypad"),("toque_aventura","InputEventScreen")]:
        classes=games[name]["input_classes"]
        assert any(t.startswith(family) for t in classes), classes
        assert all(t.startswith((family,"emulated:","derived:")) for t in classes), classes
    shots={}
    for name in IMAGES:
        ext=name+".webp"
        shots[ext]={"sha256":digest(opt.view/ext),**games["captura"]["samples"][name]}
    stations=read(opt.stations/"postos.json")
    assert not stations["errors"] and stations["stations"]
    days=free_days(opt.batch/"vinte_dias")
    opt.dest.mkdir(parents=True,exist_ok=True)
    write(opt.dest/"jornadas.json",suite)
    write(opt.dest/"historias.json",games)
    write(opt.dest/"postos.json",stations)
    write(opt.dest/"vinte_dias.json",days)
    write(opt.dest/"cenas.json",shots)
    images=opt.dest/"cenas"
    images.mkdir(exist_ok=True)
    for filename in shots:
        shutil.copy2(opt.view/filename,images/filename)
    print(len(games),"percursos completos,",len(days),"dias,",len(suite),"ensaios,",len(shots),"cenas.")
if __name__=="__main__":
    main()
