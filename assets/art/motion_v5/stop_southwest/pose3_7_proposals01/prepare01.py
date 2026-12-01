"""SW3 hypothesis and retained SW7 body-bridge plan; no game pixel edits."""
from pathlib import Path
from copy import deepcopy
from fractions import Fraction
from PIL import Image,ImageDraw
import json,hashlib
here=Path(__file__).resolve().parent
root=next(p for p in here.parents if (p/"project.godot").exists())
assert not (here/"readback01.json").exists(),"Preserve previous preparation"
ip="assets/art/motion_v5/stop_diagonals/source_inventory01/sources.json"
inventory=json.loads((root/ip).read_text());data=inventory["directions"]["down_left"]
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
watched={ip:sha(root/ip)};states={}
for path in inventory["catalog_order"]:
    watched[path]=sha(root/path)
    for state,views in json.loads((root/path).read_text()).get("actors",{}).get("hero",{}).get("states",{}).items():states.setdefault(state,{}).update(deepcopy(views))
for state in ("run","walk","idle"):assert states[state]["down_left"]==data["states"][state]["clip"]
for record in data["sources"]:
    assert sha(root/record["path"])==record["sha256"]
    watched[record["path"]]=record["sha256"]
def frame(key):
    state="idle" if key=="Idle" else "run" if key[0]=="R" else "walk"
    return deepcopy(states[state]["down_left"]["frames"][0 if key=="Idle" else int(key[1:])])
def pixels(key):
    f=frame(key);x,y,w,h=f["rect"]
    with Image.open(root/f["path"].removeprefix("res://")) as im:return im.convert("RGBA").crop((x,y,x+w,y+h))
def write(path,data):
    assert not path.exists(),path
    path.write_text(json.dumps(data,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
def board(keys,labels,path):
    cols=min(8,len(keys));rows=(len(keys)+cols-1)//cols
    im=Image.new("RGBA",(cols*88,rows*112),"#1b3029");draw=ImageDraw.Draw(im)
    for i,(key,label) in enumerate(zip(keys,labels)):
        f=frame(key);x,y=i%cols*88,i//cols*112;feet=(x+44,y+102)
        p,r=f["pivot"],f["registration_offset"];origin=(feet[0]-p[0]+r[0],feet[1]-p[1]+r[1])
        assert all(float(v).is_integer() for v in origin)
        im.alpha_composite(pixels(key),tuple(int(v) for v in origin))
        draw.text((x+2,y+2),key,fill="#ead7a8");draw.text((x+2,y+15),label,fill="#b9c9ad")
        draw.line((x+2,feet[1],x+85,feet[1]),fill="#426049")
    a,b=path.with_name(path.name+"_1x.png"),path.with_name(path.name+"_3x.png")
    assert not a.exists() and not b.exists()
    im.convert("RGB").save(a);im.convert("RGB").resize((im.width*3,im.height*3),Image.Resampling.NEAREST).save(b)
def provenance(keys):
    result=[]
    for key in keys:
        f=frame(key);box=pixels(key).getbbox();p,r=f["pivot"],f["registration_offset"]
        result.append({"key":key,"metadata":f,"sha256":sha(root/f["path"].removeprefix("res://")),"alpha_bbox_exclusive":box,"registered_bbox_relative_to_feet":[box[0]-p[0]+r[0],box[1]-p[1]+r[1],box[2]-p[0]+r[0],box[3]-p[1]+r[1]],"bbox_is_not_ground_or_anatomy_measurement":True})
    return result
folder=here/"source3";folder.mkdir()
keys,holds=["R3","W3","Idle"],[40,70,75]
total=sum(holds);starts=[sum(holds[:i]) for i in range(3)]
candidate={"schema_version":1,"dataset_id":"hero_southwest_source3_CPU_proposal01","direction":"down_left","source_frame":3,"duration_seconds":total/1000,
 "clip":{"fps":30,"frames":[frame(k) for k in keys],"phase_starts":[v/total for v in starts],"transition_from":{"state":"run","frames":[3]}},
 "selection":{"route":keys,"holds_ms":holds,"reason":"R3 SW já recebe apoio baixo e recolhe a perna livre com braços em contraposição. W3 SW abaixa os braços e abre uma postura de recepção própria sem a extensão da próxima corridaR4; idle encerra a extensão do tronco. W4/W0 inseridas depois podem acrescentar transferência de apoio, e não foram impostas por analogia aSE/NW.","open_visual_gate":"Topo de alpha−50→−53→−55px com apoio0px nas três fontes; extensão de5px e mudança de olhos/franja exigem leitura de volume/identidade. Ver se W3 recebe o joelho sem trocar de perna ou iniciar outro passo. Se parecer crescimento e não extensão, reter para ponte própria, sem offset ou hold maior.","scope":"Own SW3 hypothesis only, no self-approval/controller or SE/NE/NW acceptance transfer.","clock_authored_not_reference_measured":True,"new_game_pixels":0,"new_jobs":0,"registration_changes":0,"approval_inherited":False}}
assert candidate["clip"]["frames"][0]==states["run"]["down_left"]["frames"][3]
assert candidate["clip"]["frames"][-1]==states["idle"]["down_left"]["frames"][0]
write(folder/"candidate.json",candidate)
write(folder/"provenance.json",{"inventory":ip,"inventory_sha256":sha(root/ip),"sources":provenance(keys),"body_registration_literal":True,"other_direction_sources_or_acceptance_used":False})
board(keys,[str(v)+"ms" for v in holds],folder/"keys")
board(["R2","R3","R4","W3","W4","Idle"],["neighbor","release","neighbor","own landing?","alternative","endpoint"],folder/"neighbors")
timelines={}
for hz in (30,60,144):
    rows=[]
    for tick in range((total*hz+999)//1000+2):
        t=Fraction(tick*1000,hz);i=max(i for i,start in enumerate(starts) if t>=start)
        rows.append({"tick":tick,"time_ms_fraction":[t.numerator,t.denominator],"time_ms":float(t),"key":keys[i],"after_clip_end":t>=total})
    assert {row["key"] for row in rows if not row["after_clip_end"]}==set(keys)
    timelines[str(hz)]=rows
    board([row["key"] for row in rows],[f"{row['time_ms']:.1f}ms"+(" end" if row["after_clip_end"] else "") for row in rows],folder/f"CPU_{hz}hz")
write(folder/"timeline.json",{"scope":"Rational CPU source selection only, no Main/physical/temporal acceptance. Terminal samples are diagnostic holds.","duration_ms":total,"starts_ms":starts,"samples_at_update_hz":timelines})
held=here/"source7";held.mkdir()
write(held/"retained_plan01.json",{"schema":"author_SW7_retained_source_plan01","direction":"down_left","source_frame":7,"status":"RETAINED_BEFORE_CONTROLLER","approved_for_controller":False,"publication":False,
 "diagnostic_route":["R7","W7","Idle"],"sources":provenance(["R7","W7","W4","W0","Idle"]),
 "concrete_author_concern":"W7→idle concentra extensão de3px no topo enquanto muda ombro/face e a abertura das botas. A largura de alpha24→29px acompanha essa leitura, mas não é prova isolada de volume. W4/W0 alternativas acrescentam transferência de apoio/torção em vez de uma ponte convincente. Não entrego uma candidata executável para mascarar isso por tempo.",
 "new_body_bridge_plan":{"target":"Receber o apoio deR7, abaixar contrabraços e girar ombro/cabeça ao idleSW progressivamente, conservando o pé já plantado e a identidade.","existing_intermediate":"W7 é referência corporal e de registro, não ponte aprovada.","needed_art":"Uma pose corporal SW própria entre recepção e idle, eventualmente duas se uma só não resolver torso/cabeça. Primeiro e último quadros originais continuam literais.","canvas":[64,64],"pivot":[32,60],"registration_policy":"Registro da nova pose será autoria explícita após desenho, sem alinhar porbbox, reescalar, espelhar outra vista ou deslocar o ator.","must_review":"Cabeça/olhos/franja, ombro/pelve, duas botas e bolsa na escala47px, depois sequência própria antes decontroller.","new_art_started":False},
 "new_game_pixels":0,"new_jobs":0,"engine_calls":0,"other_direction_approval_used":False})
board(["R6","R7","R0","W7","W4","Idle"],["neighbor","release","relaunch","retained tail","alternative","endpoint"],held/"neighbors_retained")
board(["R7","W7","Idle"],["literal entry","retained bridge","literal endpoint"],held/"keys_retained")
assert all(sha(root/path)==value for path,value in watched.items())
outputs=sorted(p for p in here.rglob("*") if p.is_file() and p.suffix in (".png",".json") and p.name!="readback01.json")
write(here/"readback01.json",{"scope":"Own SW3 source hypothesis plus author-retained SW7 bridge plan; not independent approval.","catalog_order":inventory["catalog_order"],"source_inputs_before_after":watched,"sources_stable":True,"SW_literal_inventory_current":True,
 "proposed_source3":{"route":keys,"holds_ms":holds,"candidate_sha256":sha(folder/"candidate.json")},"retained_source7_plan_sha256":sha(held/"retained_plan01.json"),"source7_executable_candidate_exists":False,
 "new_game_pixels":0,"new_jobs":0,"engine_calls":0,"AI_included":0,"USD":0,"approval_inherited":False,"accepted_stop_coverage":"unchanged; coordination owns live count",
 "outputs":[{"path":p.relative_to(root).as_posix(),"sha256":sha(p)} for p in outputs]})
print(json.dumps({"inputs":len(watched),"outputs":len(outputs),"source3":"proposed","source7":"retained","new_game_pixels":0,"engine_calls":0}))
