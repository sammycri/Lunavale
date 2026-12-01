"""Own NW3/NW7 source proposals and registered analytical boards; no game pixel edits."""
from copy import deepcopy
from fractions import Fraction
from pathlib import Path
import hashlib
import json
from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
ROOT = next(p for p in HERE.parents if (p / "project.godot").exists())
assert not (HERE / "readback01.json").exists(), "Preserve an earlier preparation."
sha = lambda p: hashlib.sha256(p.read_bytes()).hexdigest()
inventory_path = "assets/art/motion_v5/stop_diagonals/source_inventory01/sources.json"
inventory = json.loads((ROOT / inventory_path).read_text(encoding="utf-8-sig"))
data = inventory["directions"]["up_left"]
watched = {inventory_path: sha(ROOT / inventory_path)}
states = {}
for path in inventory["catalog_order"]:
    watched[path] = sha(ROOT / path)
    for state, directions in json.loads((ROOT / path).read_text(encoding="utf-8-sig")).get("actors", {}).get("hero", {}).get("states", {}).items():
        states.setdefault(state, {}).update(deepcopy(directions))
for state in ("run", "walk", "idle"):
    assert states[state]["up_left"] == data["states"][state]["clip"], state
for source in data["sources"]:
    assert sha(ROOT / source["path"]) == source["sha256"], source["path"]
    watched[source["path"]] = source["sha256"]

def frame(key):
    state = "idle" if key == "Idle" else {"R":"run", "W":"walk"}[key[0]]
    return deepcopy(states[state]["up_left"]["frames"][0 if state == "idle" else int(key[1:])])

def write(path, value):
    assert not path.exists(), path
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

def source_image(key):
    f = frame(key)
    rect = f["rect"]
    return Image.open(ROOT / f["path"].removeprefix("res://")).convert("RGBA").crop((rect[0],rect[1],rect[0]+rect[2],rect[1]+rect[3]))

def board(keys, labels, target):
    cols = min(8, len(keys))
    rows = (len(keys)+cols-1)//cols
    image = Image.new("RGB", (cols*88, rows*112), "#1b3029")
    draw = ImageDraw.Draw(image)
    for n,(key,label) in enumerate(zip(keys,labels)):
        f = frame(key)
        x,y = n%cols*88,n//cols*112
        feet = x+44,y+102
        reg,pivot = f.get("registration_offset",[0,0]),f["pivot"]
        place = feet[0]-pivot[0]+reg[0],feet[1]-pivot[1]+reg[1]
        assert all(float(v).is_integer() for v in place)
        actual = source_image(key)
        image.paste(actual,tuple(int(v) for v in place),actual)
        draw.line((x+2,feet[1],x+85,feet[1]),fill="#426049")
        draw.text((x+2,y+2),key,fill="#ead7a8")
        draw.text((x+2,y+15),label,fill="#b9c9ad")
    image.save(target.with_name(target.name+"_1x.png"))
    image.resize((image.width*3,image.height*3),Image.Resampling.NEAREST).save(target.with_name(target.name+"_3x.png"))

plans = [
    (3,["R3","W0","Idle"],[40,70,75],
     "R3 NW já fecha a extensão da metade inicial: braço próximo baixa e a perna livre recolhe. W0 NW oferece a aterrissagem com braços junto ao corpo, mantendo costas/alça/pelve da vista NW; idle NW termina a extensão sem girar para perfil oeste. R2 conserva uma passada mais aberta; R4 reabre o contrabraço e o apoio oposto, por isso não entram por adjacência.",
     "A passagem R3→W0 concentra a descida/fechamento da perna livre. Verificar que não troca joelho nem encurta membro instantaneamente. W0→idle muda compressão e sobreposição das botas; deve ler extensão da plantada, não novo impulso ou arrasto."),
    (7,["R7","W4","Idle"],[45,70,75],
     "R7 NW recolhe a segunda metade com ambos contrabraços ainda abertos. W4 NW baixa o braço próximo e recebe a perna livre antes do idle NW. Essa W4 tem registro(0,2), próprio de NW, e não usa a compressão/pegadas de NE. R6 mantém extensão e R0 reinicia a metade seguinte, então não são retornos úteis para uma parada iniciada emR7.",
     "R7→W4 fecha braços e botas em poucos desenhos; verificar continuidade do lado de apoio e da alça sem encolher o braço. W4→idle estreita as pernas e eleva o tronco: se houver troca de pé, arrasto ou salto dominante, reter e autorar uma ponte, sem alterar registro ou alongar o hold.")
]
results = []
for n,keys,holds,reason,risk in plans:
    folder = HERE / f"source{n}"
    folder.mkdir(exist_ok=True)
    total = sum(holds)
    starts = [sum(holds[:i]) for i in range(len(keys))]
    candidate = {"schema_version":1,"dataset_id":f"hero_northwest_source{n}_CPU_proposal01",
        "direction":"up_left","source_frame":n,"duration_seconds":total/1000,
        "clip":{"fps":30,"frames":[frame(k) for k in keys],"phase_starts":[v/total for v in starts],
                "transition_from":{"state":"run","frames":[n]}},
        "selection":{"route":keys,"holds_ms":holds,"reason":reason,"open_visual_gate":risk,
          "scope":"Own NW source-specific hypothesis; no controller/artistic acceptance, no NE approval transfer",
          "clock_authored_not_reference_measured":True,"new_game_pixels":0,"new_jobs":0,"registration_changes":0,"approval_inherited":False}}
    assert candidate["clip"]["frames"][0] == states["run"]["up_left"]["frames"][n]
    assert candidate["clip"]["frames"][-1] == states["idle"]["up_left"]["frames"][0]
    write(folder/"candidate.json",candidate)
    sources=[]
    for key in keys:
        f=frame(key)
        box=source_image(key).getbbox()
        p,r=f["pivot"],f.get("registration_offset",[0,0])
        sources.append({"key":key,"metadata":f,"sha256":sha(ROOT/f["path"].removeprefix("res://")),
            "alpha_bbox_exclusive":box,
            "registered_bbox_relative_to_feet":[box[0]-p[0]+r[0],box[1]-p[1]+r[1],box[2]-p[0]+r[0],box[3]-p[1]+r[1]],
            "bbox_is_not_ground_or_anatomy_measurement":True})
    write(folder/"provenance.json",{"inventory":inventory_path,"inventory_sha256":sha(ROOT/inventory_path),
        "sources":sources,"body_registration_literal":True,"NE_sources_or_acceptance_used":False})
    board(keys,[f"{t}ms" for t in holds],folder/"keys")
    neighbors=[f"R{(n-1)%8}",f"R{n}",f"R{(n+1)%8}",keys[1],"Idle"]
    board(neighbors,["neighbor","release","neighbor","landing?","endpoint"],folder/"neighbors")
    all_samples={}
    for hz in (30,60,144):
        samples=[]
        for tick in range((total*hz+999)//1000+2):
            t=Fraction(tick*1000,hz)
            index=max(i for i,start in enumerate(starts) if Fraction(start)<=t)
            samples.append({"tick":tick,"time_ms_fraction":[t.numerator,t.denominator],
                "time_ms":float(t),"key":keys[index],"after_clip_end":t>=total})
        assert {s["key"] for s in samples if not s["after_clip_end"]}==set(keys),(n,hz)
        all_samples[str(hz)]=samples
        board([s["key"] for s in samples],[f'{s["time_ms"]:.1f}ms'+(" end" if s["after_clip_end"] else "") for s in samples],folder/f"CPU_{hz}hz")
    write(folder/"timeline.json",{"scope":"Registered native CPU selection at rational times, not Main raster, physical support or controller acceptance. Terminal samples are diagnostic holds only.",
        "duration_ms":total,"starts_ms":starts,"samples_at_update_hz":all_samples})
    results.append({"source_frame":n,"candidate_sha256":sha(folder/"candidate.json"),
        "route":keys,"holds_ms":holds,"duration_ms":total,"open_risk":risk})
assert all(sha(ROOT/path)==digest for path,digest in watched.items())
outputs=sorted(p for p in HERE.rglob("*") if p.is_file() and p.suffix in (".png",".json") and p.name!="readback01.json")
write(HERE/"readback01.json",{"scope":"Two own NW source-only hypotheses with registered diagnostic boards. No sprites edited or engine run.",
    "catalog_order":inventory["catalog_order"],"source_inputs_before_after":watched,"sources_stable":True,
    "NW_literal_inventory_current":True,"proposals":results,"new_game_pixels":0,"new_jobs":0,
    "engine_calls":0,"AI_included":0,"USD":0,"approval_inherited":False,"accepted_stop_coverage":"26/64 unchanged",
    "outputs":[{"path":p.relative_to(ROOT).as_posix(),"sha256":sha(p)} for p in outputs]})
print(json.dumps({"proposals":2,"source_inputs":len(watched),"diagnostic_outputs":len(outputs),
    "sources_stable":True,"engine_calls":0,"new_game_pixels":0}))
