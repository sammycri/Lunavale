"""Explicit reduced SE3 hypothesis; preserves all five AI originals and rejection."""
from copy import deepcopy
import hashlib
import json
from pathlib import Path
from PIL import Image, ImageDraw

HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/"project.godot").is_file())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
inventory=ROOT/"assets/art/motion_v5/stop_diagonals/source_inventory01/sources.json"
states=json.loads(inventory.read_text())["directions"]["down_right"]["states"]
entry=deepcopy(states["run"]["clip"]["frames"][3])
idle=deepcopy(states["idle"]["clip"]["frames"][0])
frames=[entry]
for i in [1,4]:
    f=deepcopy(idle)
    f["path"]="res://"+(HERE/"raw01"/f"frame_{i:02d}.png").relative_to(ROOT).as_posix()
    frames.append(f)
frames.append(idle)
keys=["R3","AI1","AI4","Idle"]
holds=[40,45,45,75]
folder=HERE/"selection01"
folder.mkdir(exist_ok=False)
candidate={"schema_version":1,"dataset_id":"hero_southeast_R3_AI1_AI4_settle_selection01",
           "direction":"down_right","source_frame":3,"duration_seconds":sum(holds)/1000,
           "review_status":"pending_independent_source_and_temporal_review",
           "clip":{"fps":30,"frames":frames,"phase_starts":[sum(holds[:i])/sum(holds) for i in range(4)],
                   "transition_from":{"state":"run","frames":[3]}},
           "selection":{"route":keys,"holds_ms":holds,"full_generated_sequence_retained":True,
                        "excluded_generated_indices":[2,3],"new_approval_inherited":False,
                        "reason":"AI2/3 reabrem passo e viram a face mais frontal; esta hipótese mantém apenas recepção1 e vizinho final4 antes do idle literal.",
                        "open_visual_gate":"AI1 deve recolher sem propulsão ou giro facial excessivo; AI1→AI4 não pode trocar a perna de apoio instantaneamente. AI4→idle deve preservar volume/roupa e o mesmo chão. Fonte continua sem aceite até revisão independente.",
                        "new_jobs":0,"new_game_pixel_edits":0,"registration_changes":0}}
(folder/"candidate.json").write_text(json.dumps(candidate,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
pins={}
sheet=Image.new("RGB",(len(frames)*88,112),"#1b3029");draw=ImageDraw.Draw(sheet)
for i,(f,key,hold) in enumerate(zip(frames,keys,holds)):
    p=ROOT/f["path"].removeprefix("res://");pins[p.relative_to(ROOT).as_posix()]=sha(p)
    with Image.open(p) as source:im=source.convert("RGBA")
    reg=f.get("registration_offset",[0,0]);pivot=f["pivot"]
    at=[i*88+44-pivot[0]+reg[0],102-pivot[1]+reg[1]]
    assert all(float(v).is_integer() for v in at)
    sheet.paste(im,tuple(int(v) for v in at),im)
    draw.text((i*88+2,2),key,fill="#ead7a8");draw.text((i*88+2,15),f"{hold}ms",fill="#b9c9ad")
    draw.line((i*88+2,102,i*88+85,102),fill="#426049")
sheet.save(folder/"keys_native1x.png")
sheet.resize((sheet.width*3,sheet.height*3),Image.Resampling.NEAREST).save(folder/"keys_native3x.png")
(folder/"provenance.json").write_text(json.dumps({"job_id":"b5dd5f11-7493-476c-81de-5d76401fb91b","all_raw_originals_preserved":True,"source_hashes":pins,"normal_catalog_changed":False,"engine_executed":False,"full_sequence_accepted":False,"selection_accepted":False},indent=2)+"\n",encoding="utf-8")
print(json.dumps({"candidate":"SE3 selection01","pins":len(pins),"normal_changes":False,"engine_calls":0}))
