"""Four own-source NE settling candidates. No game-image edits or engine calls."""
from copy import deepcopy
import hashlib
import json
import math
from pathlib import Path
from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
ROOT = next(p for p in HERE.parents if (p / "project.godot").is_file())
INVENTORY = ROOT / "assets/art/motion_v5/stop_diagonals/source_inventory01/sources.json"
OBSERVED = json.loads(INVENTORY.read_text(encoding="utf-8"))
DATA = OBSERVED["directions"]["up_right"]
sha = lambda p: hashlib.sha256(p.read_bytes()).hexdigest()


def frame(key):
    state = "idle" if key == "Idle" else {"R": "run", "W": "walk"}[key[0]]
    return deepcopy(DATA["states"][state]["clip"]["frames"][0 if state == "idle" else int(key[1:])])


def board(keys, labels, destination):
    columns = min(8, len(keys))
    sheet = Image.new("RGB", (columns * 88, math.ceil(len(keys) / columns) * 112), "#1b3029")
    draw = ImageDraw.Draw(sheet)
    for i, (key, label) in enumerate(zip(keys, labels)):
        f = frame(key)
        x, y = i % columns * 88, i // columns * 112
        feet = (x + 44, y + 102)
        reg, pivot, rect = f.get("registration_offset", [0, 0]), f["pivot"], f["rect"]
        p = ROOT / f["path"].removeprefix("res://")
        assert sha(p) == OBSERVED["sources_before_after"][p.relative_to(ROOT).as_posix()]
        with Image.open(p) as source:
            rgba = source.convert("RGBA").crop((rect[0], rect[1], rect[0]+rect[2], rect[1]+rect[3]))
        position = [feet[j]-pivot[j]+reg[j] for j in range(2)]
        assert all(float(v).is_integer() for v in position)
        sheet.paste(rgba, tuple(int(v) for v in position), rgba)
        draw.text((x+2,y+2),key,fill="#ead7a8")
        draw.text((x+2,y+15),label,fill="#b9c9ad")
        draw.line((x+2,feet[1],x+85,feet[1]),fill="#426049")
    sheet.save(destination.with_suffix(".png"))
    sheet.resize((sheet.width*3,sheet.height*3),Image.Resampling.NEAREST).save(destination.with_name(destination.name+"_3x.png"))


PLANS = [
    (0,["R0","W0","Idle"],[40,65,75],
     "R0 já planta a perna baixa da primeira metade. W0 recolhe o contrabraço e a perna livre sem atravessar a passada oposta; idle conclui a dupla plantada.",
     "Conferir se R0→W0 recolhe o braço sem corte ou troca de apoio e se W0→idle assenta o tronco sem salto. Não herda NE3."),
    (1,["R1","W1","W0","Idle"],[35,40,55,75],
     "R1 ainda conserva abertura dos braços. W1 recebe a mesma metade da passada; W0 fecha essa base antes do idle. Não voltar a R0 ou atravessar R2 para reiniciar impulso.",
     "Conferir W1→W0: deve recolher a perna livre, sem passo reverso ou arrasto. O assentamento deve ser lido em tempo, não por bbox."),
    (4,["R4","W4","Idle"],[40,65,75],
     "R4 é a aterrissagem da segunda metade. W4 mantém essa orientação de apoio enquanto abaixa o braço; idle encerra o assentamento. R5 reabre a passada e não é acrescentado.",
     "Conferir a troca de sobreposição entre botas em W4→idle; rejeitar se parecer troca instantânea de peso. Não herda NE7."),
    (5,["R5","W5","W4","Idle"],[35,40,55,75],
     "R5 conserva extensão da perna livre da segunda metade. W5 a recolhe, W4 reduz a base e idle termina; não passar por R6/R7 para montar uma nova corrida.",
     "Conferir se W5→W4 é recolha e não passo de volta. Braço, alça e bolsa precisam continuar presos ao torso durante o assentamento."),
]


def main():
    inputs = {INVENTORY.relative_to(ROOT).as_posix(): sha(INVENTORY)}
    for number, keys, holds, reason, risk in PLANS:
        folder = HERE / f"source{number}"
        folder.mkdir(exist_ok=False)
        total = sum(holds)
        starts = [sum(holds[:i])/total for i in range(len(keys))]
        candidate = {
            "schema_version":1,"dataset_id":f"hero_northeast_source{number}_literal_settle02",
            "direction":"up_right","source_frame":number,"duration_seconds":total/1000,
            "clip":{"fps":30,"frames":[frame(k) for k in keys],"phase_starts":starts,
                    "transition_from":{"state":"run","frames":[number]}},
            "selection":{"route":keys,"holds_ms":holds,"reason":reason,"open_visual_gate":risk,
                         "scope":"Candidate for own source review; no engine or temporal acceptance",
                         "new_game_pixels":0,"new_jobs":0,"registration_changes":0,"approval_inherited":False}}
        (folder/"candidate.json").write_text(json.dumps(candidate,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
        sources=[]
        for key in keys:
            f=frame(key); p=ROOT/f["path"].removeprefix("res://")
            digest=sha(p)
            assert digest==OBSERVED["sources_before_after"][p.relative_to(ROOT).as_posix()]
            inputs[p.relative_to(ROOT).as_posix()]=digest
            sources.append({"key":key,"metadata":f,"sha256":digest})
        (folder/"provenance.json").write_text(json.dumps({"inventory":INVENTORY.relative_to(ROOT).as_posix(),"sources":sources},indent=2)+"\n",encoding="utf-8")
        board(keys,[f"{h}ms" for h in holds],folder/"keys_1x")
        neighbors=[f"R{(number-1)%8}",f"R{number}",f"R{(number+1)%8}"]+keys[1:]
        board(neighbors,["comparison"]*len(neighbors),folder/"neighbors_1x")
        samples=[]
        for i in range(math.ceil(total/1000*30)+3):
            t=i/30
            index=max(j for j,start in enumerate(starts) if start<=min(t/(total/1000),1))
            samples.append({"time_seconds":t,"key":keys[index],"after_clip_end":t>=total/1000})
        board([s["key"] for s in samples],[f"{s['time_seconds']*1000:.1f}ms"+(" end" if s["after_clip_end"] else "") for s in samples],folder/"CPU30_1x")
        (folder/"timeline.json").write_text(json.dumps({"terminal_hold_is_diagnostic_only":True,"samples":samples},indent=2)+"\n",encoding="utf-8")
    assert all(sha(ROOT/path)==digest for path,digest in inputs.items())
    (HERE/"input_pins01.json").write_text(json.dumps({"sources":inputs,"current_art_sources_exact":True,"game_pixels_changed":0,"engine_calls":0,"normal_catalog_changed":False,"approved_entries_added":0},indent=2)+"\n",encoding="utf-8")
    print(json.dumps({"candidates":len(PLANS),"literal_sources":len(inputs),"engine_calls":0,"new_game_pixels":0}))


if __name__=="__main__": main()
