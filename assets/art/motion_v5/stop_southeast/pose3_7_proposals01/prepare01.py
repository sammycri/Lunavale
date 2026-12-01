"""Own SE3/SE7 metadata hypotheses; analytical boards, never game sprites."""
from pathlib import Path
from copy import deepcopy
from fractions import Fraction
from PIL import Image,ImageDraw
import json,hashlib

here=Path(__file__).resolve().parent
root=next(p for p in here.parents if (p/"project.godot").exists())
assert not (here/"readback01.json").exists(),"Preserve prior preparation"
ip="assets/art/motion_v5/stop_diagonals/source_inventory01/sources.json"
inventory=json.loads((root/ip).read_text(encoding="utf-8-sig"))
data=inventory["directions"]["down_right"]
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
watched={ip:sha(root/ip)};states={}
for path in inventory["catalog_order"]:
    watched[path]=sha(root/path)
    for state,views in json.loads((root/path).read_text(encoding="utf-8-sig")).get("actors",{}).get("hero",{}).get("states",{}).items():
        states.setdefault(state,{}).update(deepcopy(views))
for state in ("run","walk","idle"):
    assert states[state]["down_right"]==data["states"][state]["clip"]
for source in data["sources"]:
    assert sha(root/source["path"])==source["sha256"]
    watched[source["path"]]=source["sha256"]

def frame(key):
    state="idle" if key=="Idle" else "run" if key[0]=="R" else "walk"
    return deepcopy(states[state]["down_right"]["frames"][0 if key=="Idle" else int(key[1:])])

def pixels(key):
    f=frame(key);x,y,w,h=f["rect"]
    with Image.open(root/f["path"].removeprefix("res://")) as im:
        return im.convert("RGBA").crop((x,y,x+w,y+h))

def write(path,value):
    assert not path.exists(),path
    path.write_text(json.dumps(value,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")

def board(keys,labels,path):
    cols=min(8,len(keys));rows=(len(keys)+cols-1)//cols
    image=Image.new("RGBA",(cols*88,rows*112),"#1b3029");draw=ImageDraw.Draw(image)
    for i,(key,label) in enumerate(zip(keys,labels)):
        f=frame(key);x,y=i%cols*88,i//cols*112;feet=(x+44,y+102)
        px,py=f["pivot"];rx,ry=f["registration_offset"]
        origin=(feet[0]-px+rx,feet[1]-py+ry)
        assert all(float(v).is_integer() for v in origin)
        image.alpha_composite(pixels(key),tuple(int(v) for v in origin))
        draw.text((x+2,y+2),key,fill="#ead7a8");draw.text((x+2,y+15),label,fill="#b9c9ad")
        draw.line((x+2,feet[1],x+85,feet[1]),fill="#426049")
    a=path.with_name(path.name+"_1x.png");b=path.with_name(path.name+"_3x.png")
    assert not a.exists() and not b.exists()
    image.convert("RGB").save(a)
    image.convert("RGB").resize((image.width*3,image.height*3),Image.Resampling.NEAREST).save(b)

plans=[
    (3,["R3","W3","Idle"],[40,65,75],
     "R3 SE já recolhe a extensão da primeira metade, com braços ainda em contraposição e botas próximas. W3 SE recebe a bota que desce e aproxima braços sem reabrir a passada. W3 tem registro(0,2) literal igual ao run e extensão intermediária antes do idle(0,0). A alternativa W0 é mais estendida e abre a outra bota; inseri-la depois de W3 pode acrescentar transferência de apoio em vez de encerrar. R4 relança braços/perna e não integra a cauda.",
     "Run3 possui alpha inferior−3px; W3/idle terminam0px. Cabeça sobe−52→−54→−55px no registro literal. A sequência precisa ler plantada seguida de extensão, sem crescer de tamanho, telescopar joelho ou relançar a perna. Olhos/franja mudam entre fontes e exigem leitura de identidade na escala do jogo. Bbox não prova chão ou anatomia."),
    (7,["R7","W7","Idle"],[45,65,75],
     "R7 SE encerra a outra metade com pé já baixo e contrabraços ainda afastados. W7 SE abaixa os braços e mantém a sobreposição das botas da própria vista antes de idle. Run7 e W7 usam registro(0,2); idle mantém o seu0,0. A alternativa W4 é mais estendida e muda a abertura do pé; não foi imposta por analogia a NW/NE. R0 reabre o ciclo e foi excluído.",
     "Run7/W7/idle têm alpha inferior0px e topo−52→−54→−55px. Ver se braços/torso estendem progressivamente sem salto, encolhimento de membro, tesoura ou arrasto. W7→idle precisa fechar apoio sem outra passada. A mudança de olhos/franja é risco explícito de identidade, sem promessa de corrigir por duração.")
]
results=[]
for source_frame,keys,holds,reason,risk in plans:
    folder=here/f"source{source_frame}";folder.mkdir()
    total=sum(holds);starts=[sum(holds[:i]) for i in range(len(keys))]
    candidate={"schema_version":1,"dataset_id":f"hero_southeast_source{source_frame}_CPU_proposal01","direction":"down_right","source_frame":source_frame,"duration_seconds":total/1000,
       "clip":{"fps":30,"frames":[frame(k) for k in keys],"phase_starts":[v/total for v in starts],"transition_from":{"state":"run","frames":[source_frame]}},
       "selection":{"route":keys,"holds_ms":holds,"reason":reason,"open_visual_gate":risk,"scope":"Own SE source-specific hypothesis only; no artistic/controller acceptance or NE/NW approval transfer.","clock_authored_not_reference_measured":True,"new_game_pixels":0,"new_jobs":0,"registration_changes":0,"approval_inherited":False}}
    assert candidate["clip"]["frames"][0]==states["run"]["down_right"]["frames"][source_frame]
    assert candidate["clip"]["frames"][-1]==states["idle"]["down_right"]["frames"][0]
    write(folder/"candidate.json",candidate)
    provenance=[]
    for key in keys:
        f=frame(key);bbox=pixels(key).getbbox();p,r=f["pivot"],f["registration_offset"]
        provenance.append({"key":key,"metadata":f,"sha256":sha(root/f["path"].removeprefix("res://")),"alpha_bbox_exclusive":bbox,"registered_bbox_relative_to_feet":[bbox[0]-p[0]+r[0],bbox[1]-p[1]+r[1],bbox[2]-p[0]+r[0],bbox[3]-p[1]+r[1]],"bbox_is_not_ground_or_anatomy_measurement":True})
    write(folder/"provenance.json",{"inventory":ip,"inventory_sha256":sha(root/ip),"sources":provenance,"body_registration_literal":True,"NE_NW_sources_or_acceptance_used":False})
    board(keys,[str(t)+"ms" for t in holds],folder/"keys")
    neighbors=[f"R{(source_frame-1)%8}",keys[0],f"R{(source_frame+1)%8}",keys[1],"W0" if source_frame==3 else "W4","Idle"]
    board(neighbors,["neighbor","release","neighbor","own landing?","alternative","endpoint"],folder/"neighbors")
    timelines={}
    for hz in (30,60,144):
        samples=[]
        for tick in range((total*hz+999)//1000+2):
            t=Fraction(tick*1000,hz);i=max(i for i,start in enumerate(starts) if t>=start)
            samples.append({"tick":tick,"time_ms_fraction":[t.numerator,t.denominator],"time_ms":float(t),"key":keys[i],"after_clip_end":t>=total})
        assert {s["key"] for s in samples if not s["after_clip_end"]}==set(keys)
        timelines[str(hz)]=samples
        board([s["key"] for s in samples],[f"{s['time_ms']:.1f}ms"+(" end" if s["after_clip_end"] else "") for s in samples],folder/f"CPU_{hz}hz")
    write(folder/"timeline.json",{"scope":"Rational registered CPU source selection; no Main raster, physical support or temporal acceptance. Terminal samples diagnostic only.","duration_ms":total,"starts_ms":starts,"samples_at_update_hz":timelines})
    results.append({"source_frame":source_frame,"route":keys,"holds_ms":holds,"duration_ms":total,"candidate_sha256":sha(folder/"candidate.json"),"open_visual_gate":risk})
assert all(sha(root/path)==value for path,value in watched.items())
outputs=sorted(p for p in here.rglob("*") if p.is_file() and p.suffix in (".json",".png") and p.name!="readback01.json")
write(here/"readback01.json",{"scope":"Two own SE source hypotheses, no self-approval.","catalog_order":inventory["catalog_order"],"source_inputs_before_after":watched,"sources_stable":True,"SE_literal_inventory_current":True,"proposals":results,"new_game_pixels":0,"new_jobs":0,"engine_calls":0,"AI_included":0,"USD":0,"approval_inherited":False,"accepted_stop_coverage":"30/64 unchanged by source proposal; coordination owns live count.","outputs":[{"path":p.relative_to(root).as_posix(),"sha256":sha(p)} for p in outputs]})
print(json.dumps({"proposals":2,"inputs":len(watched),"outputs":len(outputs),"engine_calls":0,"new_game_pixels":0}))
