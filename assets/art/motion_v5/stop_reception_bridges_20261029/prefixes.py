"""Own direction/support prefixes. No copied approval, engine or normal edits."""
from copy import deepcopy
import hashlib
import json
from pathlib import Path
import sys
from PIL import Image,ImageDraw

ROOT=next(p for p in Path(__file__).resolve().parents if (p/"project.godot").is_file())
INVENTORY=ROOT/"assets/art/motion_v5/stop_diagonals/source_inventory01/sources.json"
INVENTORY_DATA=json.loads(INVENTORY.read_text(encoding="utf-8"))
PLANS={"SE":("down_right","stop_southeast"),"SW":("down_left","stop_southwest")}
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()


def prepare(name):
    direction,relative=PLANS[name]
    states=INVENTORY_DATA["directions"][direction]["states"]
    base=ROOT/"assets/art/motion_v5"/relative
    destination=base/"remaining6_prefixes01"
    destination.mkdir(exist_ok=False)
    (destination/".gdignore").write_text("\n")
    templates={n:json.loads((base/f"run{n}_controller_pack01/candidate.json").read_text(encoding="utf-8")) for n in [3,7]}
    pins={INVENTORY.relative_to(ROOT).as_posix():sha(INVENTORY)}
    for n in [3,7]:
        path=base/f"run{n}_controller_pack01/candidate.json"
        pins[path.relative_to(ROOT).as_posix()]=sha(path)
    # Only one reception pose may follow a running entry. We never play a
    # chain R1/R2/R3 or R5/R6/R7 to manufacture the missing stop.
    rows=[(0,3,None),(1,3,3),(2,3,3),(4,7,None),(5,7,None),(6,7,7)]
    for number,support,reception in rows:
        folder=destination/f"source{number}";folder.mkdir()
        keys=[f"R{number}"]
        frames=[deepcopy(states["run"]["clip"]["frames"][number])]
        holds=[45 if reception is None else 35]
        if reception is not None:
            keys.append(f"R{reception}-reception")
            frames.append(deepcopy(states["run"]["clip"]["frames"][reception]))
            holds.append(35)
        bridge=templates[support]
        assert bridge["direction"]==direction and bridge["source_frame"]==support
        frames.extend(deepcopy(bridge["clip"]["frames"][1:]))
        keys.extend([f"{name}{support}-AI1",f"{name}{support}-AI4","Idle"])
        holds.extend([45,45,75]);total=sum(holds)
        risk="Conferir a recolha inicial sem corte dos braços/volume ou troca instantânea da perna de apoio. A ponte desta metade não aprova o prefixo."
        if number==1:risk+=" A passagem diretaR1→R3 omite a extensãoR2 para não continuar a corrida; se faltar recepção, precisa desenho próprio, não mais quadros de corrida."
        if number==5:risk+=" R5→AI1 encurta a perna livre da passada mais aberta; rejeitar se telescopar ou parecer outro impulso."
        candidate={"schema_version":1,"dataset_id":f"hero_{direction}_source{number}_own_reception_prefix01",
                   "direction":direction,"source_frame":number,"duration_seconds":total/1000,
                   "review_status":"pending_independent_prefix_review",
                   "clip":{"fps":30,"frames":frames,"phase_starts":[sum(holds[:i])/total for i in range(len(holds))],
                           "transition_from":{"state":"run","frames":[number]}},
                   "selection":{"route":keys,"holds_ms":holds,"direction_own":direction,"support_bridge":f"{name}{support}",
                                "normal_reception_frames_after_entry":0 if reception is None else 1,
                                "approval_inherited":False,"opposite_support_or_mirrored_source":False,
                                "reason":"Usar a recepção própria da mesma metade sem a caminhada cujo plano facial foi retido. O comando de parada não reproduz uma sequência de corrida.",
                                "open_visual_gate":risk,"new_jobs":0,"game_pixel_edits":0,"registration_changes":0}}
        path=folder/"candidate.json";path.write_text(json.dumps(candidate,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
        sheet=Image.new("RGB",(len(keys)*88,112),"#1b3029");draw=ImageDraw.Draw(sheet)
        inputs=[]
        for i,(key,f,hold) in enumerate(zip(keys,frames,holds)):
            source=ROOT/f["path"].removeprefix("res://");digest=sha(source);pins[source.relative_to(ROOT).as_posix()]=digest
            if source.as_posix().find("/motion_v3/")>=0:
                assert digest==INVENTORY_DATA["sources_before_after"][source.relative_to(ROOT).as_posix()]
            with Image.open(source) as image:rgba=image.convert("RGBA")
            pivot=f["pivot"];reg=f.get("registration_offset",[0,0]);at=[i*88+44-pivot[0]+reg[0],102-pivot[1]+reg[1]]
            assert all(float(v).is_integer() for v in at)
            sheet.paste(rgba,tuple(int(v) for v in at),rgba)
            draw.text((i*88+2,2),key,fill="#ead7a8");draw.text((i*88+2,15),f"{hold}ms",fill="#b9c9ad")
            draw.line((i*88+2,102,i*88+85,102),fill="#426049")
            inputs.append({"key":key,"metadata":f,"sha256":digest})
        sheet.save(folder/"keys_native1x.png")
        sheet.resize((sheet.width*3,sheet.height*3),Image.Resampling.NEAREST).save(folder/"keys_native3x.png")
        (folder/"provenance.json").write_text(json.dumps({"sources":inputs,"support_template":f"res://assets/art/motion_v5/{relative}/run{support}_controller_pack01/candidate.json","template_acceptance_not_inherited":True,"normal_catalog_changed":False,"engine_executed":False,"coverage_increase":0},indent=2)+"\n")
    assert all(sha(ROOT/path)==digest for path,digest in pins.items())
    (destination/"input_pins01.json").write_text(json.dumps({"sources":pins,"all_sources_stable":True,"new_generations":0,"new_pixels":0,"engine_calls":0,"new_accepted_entries":0},indent=2)+"\n")
    print(json.dumps({"direction":name,"candidates":6,"pins":len(pins),"engine_calls":0,"accepted":False}))


if __name__=="__main__":
    assert sys.argv[1:] and all(name in PLANS for name in sys.argv[1:])
    for name in sys.argv[1:]:prepare(name)
