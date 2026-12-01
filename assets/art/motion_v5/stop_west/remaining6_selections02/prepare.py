"""Six west hypotheses with own support routes; no regeneration or publication."""
from copy import deepcopy
import hashlib
import json
from pathlib import Path
from PIL import Image,ImageDraw

HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/"project.godot").is_file())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
resolved=ROOT/"assets/art/motion_v5/stop_west/diagnostic01/resolved.json"
data=json.loads(resolved.read_text(encoding="utf-8"))["states"]
w0=ROOT/"assets/art/motion_v5/stop_west/whole_body_interpolation_candidate01/candidate.json"
w0_frames=json.loads(w0.read_text(encoding="utf-8"))["clip"]["frames"]
w4_root=ROOT/"assets/art/motion_v5/stop_west/run7_walk4_interpolation_source01"
w4_receipt=json.loads((w4_root/"download_receipt01.json").read_text(encoding="utf-8"))
for row in w4_receipt["verbatim_downloads"]:
    assert sha(ROOT/row["path"])==row["sha256"]


def frame(key):
    if key=="Idle":return deepcopy(data["idle"]["frames"][0])
    if key.startswith("A0"):
        return deepcopy(w0_frames[2 if key=="A01" else 3])
    if key.startswith("A4"):
        f=deepcopy(data["idle"]["frames"][0])
        f["path"]="res://"+(w4_root/"raw_frames01"/f"{int(key[-1]):02d}.png").relative_to(ROOT).as_posix()
        return f
    return deepcopy(data[{"R":"run","W":"walk"}[key[0]]]["frames"][int(key[1:])])


PLANS=[
    (0,["R0","W7","W4","A41","A44","Idle"],[40,40,35,40,30,60],
     "R0 conserva a perna posterior baixa; W7 recolhe a livre e W4 assenta a segunda base. A ponteW4 própria faz o giro final; não se empresta a baseW0.",
     "R0→W7→W4 deve recolher sem trocar pernas/impulso. A ponteW4 selecionada ainda precisa de primeiro aceite; não herda W3/W2."),
    (1,["R1","W1","W0","A01","A04","Idle"],[35,40,35,40,30,60],
     "R1 desce a bota dianteira; W1 recebe essa base e W0 recolhe a livre. Usa os mesmos insumos próprios da ponteW0 já revistos, mas o prefixoR1 é novo.",
     "W1→W0 pode parecer arrasto. O aceite do terminal em outra entrada não aprova esse prefixo ou a sua temporização."),
    (4,["R4","W5","W4","A41","A44","Idle"],[40,40,35,40,30,60],
     "R4 mantém a perna posterior baixa. W5 recolhe o contrabraço e a perna livre, W4 recebe a base antes da própria ponteW4.",
     "A recolhaW5→W4 é concentrada; conferir apoio/joelho e giro do torso antes do idle. Não alongar hold para esconder corte."),
    (5,["R5","W5","W4","A41","A44","Idle"],[35,40,35,40,30,60],
     "R5 tem extensão posterior ampla; W5 reduz a perna livre sem voltarR4 ou atravessarR6 para outra propulsão. W4 e sua ponte encerram a base correspondente.",
     "R5→W5 é o prefixo de maior risco: pode telescopar a perna ou recuperar volume instantaneamente. Rejeitar se isso aparecer."),
    (6,["R6","R7","W4","A41","A44","Idle"],[35,40,35,40,30,60],
     "R7 recolhe a passada lançadaR6; W4 recebe a mesma metade antes de sua ponte. R0 reiniciaria corrida e não entra.",
     "R6→R7 não deve criar salto adicional, eR7→W4 precisa recolha humana. O trabalho antigo Run7 completo continua retido."),
    (7,["R7","W4","A41","A44","Idle"],[40,35,40,30,60],
     "R7 já recolhe a segunda metade; W4 recebe e sua própria seleção1/4 faz o giro até o idle literal. Não usar a ponteW0 da outra base.",
     "Primeiro piloto do terminalW4: corpo/cabeça não podem girar mais frontal e voltar, nem trocar a perna de apoio. Seleção1→4 deve ter movimento suficiente.")
]


def main():
    pins={resolved.relative_to(ROOT).as_posix():sha(resolved),w0.relative_to(ROOT).as_posix():sha(w0),
          (w4_root/"download_receipt01.json").relative_to(ROOT).as_posix():sha(w4_root/"download_receipt01.json")}
    for n,keys,holds,reason,risk in PLANS:
        folder=HERE/f"source{n}";folder.mkdir(exist_ok=False)
        total=sum(holds);frames=[frame(key) for key in keys]
        candidate={"schema_version":1,"dataset_id":f"hero_west_source{n}_own_support_selection02",
                   "direction":"left","source_frame":n,"review_status":"pending_independent_source_and_prefix_review",
                   "duration_seconds":total/1000,
                   "clip":{"fps":30,"frames":frames,"phase_starts":[sum(holds[:i])/total for i in range(len(holds))],
                           "transition_from":{"state":"run","frames":[n]}},
                   "selection":{"route":keys,"holds_ms":holds,"reason":reason,"open_visual_gate":risk,
                                "new_jobs":0,"new_game_pixel_edits":0,"registration_changes":0,
                                "approval_inherited":False,"full_W4_AI_sequence_retained":True,
                                "W4_AI_selected_indices":[1,4] if n!=1 else [],"W4_AI_excluded_indices":[2,3] if n!=1 else [],
                                "scope":"Explicit own-source hypothesis; no temporal acceptance or coverage increase"}}
        (folder/"candidate.json").write_text(json.dumps(candidate,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
        sheet=Image.new("RGB",(len(keys)*88,112),"#1b3029");draw=ImageDraw.Draw(sheet)
        sources=[]
        for i,(key,hold,f) in enumerate(zip(keys,holds,frames)):
            p=ROOT/f["path"].removeprefix("res://");digest=sha(p);pins[p.relative_to(ROOT).as_posix()]=digest
            sources.append({"key":key,"metadata":f,"sha256":digest})
            with Image.open(p) as src:im=src.convert("RGBA")
            pivot=f["pivot"];reg=f.get("registration_offset",[0,0]);at=[i*88+44-pivot[0]+reg[0],102-pivot[1]+reg[1]]
            assert all(float(v).is_integer() for v in at)
            sheet.paste(im,tuple(int(v) for v in at),im)
            draw.text((i*88+2,2),key,fill="#ead7a8");draw.text((i*88+2,15),f"{hold}ms",fill="#b9c9ad")
            draw.line((i*88+2,102,i*88+85,102),fill="#426049")
        sheet.save(folder/"keys_native1x.png")
        sheet.resize((sheet.width*3,sheet.height*3),Image.Resampling.NEAREST).save(folder/"keys_native3x.png")
        (folder/"provenance.json").write_text(json.dumps({"sources":sources,"normal_catalog_changed":False,"controller_executed":False,"source_selection_accepted":False,"complete_W4_AI_retained":True},indent=2)+"\n",encoding="utf-8")
    assert all(sha(ROOT/path)==digest for path,digest in pins.items())
    (HERE/"input_pins01.json").write_text(json.dumps({"source_hashes":pins,"all_sources_stable":True,"new_generation_jobs":0,"new_game_pixels":0,"controller_runs":0,"coverage_increase":0},indent=2)+"\n",encoding="utf-8")
    print(json.dumps({"candidates":len(PLANS),"source_pins":len(pins),"generation_jobs":0,"engine_calls":0}))


if __name__=="__main__":main()
