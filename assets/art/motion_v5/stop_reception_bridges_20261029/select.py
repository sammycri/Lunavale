"""Own-support 1/4 hypotheses and byte-identical importable exports. No approval."""
from copy import deepcopy
import hashlib
import json
from pathlib import Path
import sys
from PIL import Image,ImageDraw

ROOT=next(p for p in Path(__file__).resolve().parents if (p/"project.godot").is_file())
PLANS={
    "SE7":("stop_southeast/settle_bridge_run7_source01","stop_southeast/run7_controller_pack01"),
    "SW3":("stop_southwest/settle_bridge_run3_source01","stop_southwest/run3_controller_pack01"),
    "SW7":("stop_southwest/settle_bridge_run7_source01","stop_southwest/run7_controller_pack01"),
}
sha=lambda data:hashlib.sha256(data).hexdigest()


def select(name):
    source_relative,export_relative=PLANS[name]
    folder=ROOT/"assets/art/motion_v5"/source_relative
    contract=json.loads((folder/"source_contract01.json").read_text())
    downloads=json.loads((folder/"download01.json").read_text())
    assert downloads["input_RGBA_exact"]
    for row in downloads["all_five_originals"]:
        assert sha((ROOT/row["path"]).read_bytes())==row["sha256"]
    entry=deepcopy(contract["entry_metadata"]);idle=deepcopy(contract["idle_metadata"])
    number=int(name[-1]);direction=entry["path"].split("/")[-2]
    frames=[entry]
    for i in [1,4]:
        f=deepcopy(idle)
        f["path"]="res://"+(folder/"raw01"/f"frame_{i:02d}.png").relative_to(ROOT).as_posix()
        frames.append(f)
    frames.append(idle)
    holds=[40,45,45,75];total=sum(holds)
    candidate={"schema_version":1,"dataset_id":f"hero_{direction}_R{number}_own_AI1_AI4_selection01",
               "direction":direction,"source_frame":number,"duration_seconds":total/1000,
               "review_status":"pending_independent_own_source_review",
               "clip":{"fps":30,"frames":frames,"phase_starts":[sum(holds[:i])/total for i in range(4)],
                       "transition_from":{"state":"run","frames":[number]}},
               "selection":{"route":[f"R{number}","AI1","AI4","Idle"],"holds_ms":holds,
                            "own_support":name,"full_generated_sequence_retained":True,
                            "excluded_generated_indices":[2,3],"approval_inherited":False,
                            "reason":"A sequência integral reabre passada nos gerados2/3; selecionar somente recepção1 e vizinho final4 é uma hipótese nova, não aceite da geração completa.",
                            "open_visual_gate":"Confirmar orientação da face/bolsa, apoio1→4 sem troca instantânea ou movimento ausente e volume4→idle. SW7 começa com chão opaco57 e deve concluir descida a59 sem novo impulso.",
                            "new_jobs":0,"game_pixel_edits":0,"registration_changes":0}}
    selection=folder/"selection01";selection.mkdir(exist_ok=False)
    path=selection/"candidate.json";path.write_text(json.dumps(candidate,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    board=Image.new("RGB",(4*88,112),"#1b3029");draw=ImageDraw.Draw(board)
    for i,(f,key,hold) in enumerate(zip(frames,candidate["selection"]["route"],holds)):
        with Image.open(ROOT/f["path"].removeprefix("res://")) as source:image=source.convert("RGBA")
        pivot=f["pivot"];reg=f.get("registration_offset",[0,0]);at=[i*88+44-pivot[0]+reg[0],102-pivot[1]+reg[1]]
        assert all(float(v).is_integer() for v in at)
        board.paste(image,tuple(int(v) for v in at),image)
        draw.text((i*88+2,2),key,fill="#ead7a8");draw.text((i*88+2,15),f"{hold}ms",fill="#b9c9ad")
        draw.line((i*88+2,102,i*88+85,102),fill="#426049")
    board.save(selection/"keys_native1x.png")
    board.resize((board.width*3,board.height*3),Image.Resampling.NEAREST).save(selection/"keys_native3x.png")
    exported=ROOT/"assets/art/motion_v5"/export_relative
    exported.mkdir(exist_ok=False)
    assert not any((p/".gdignore").exists() for p in [exported,*exported.parents])
    altered=deepcopy(candidate);rows=[]
    for index in [1,2]:
        original=ROOT/candidate["clip"]["frames"][index]["path"].removeprefix("res://")
        dest=exported/original.name;data=original.read_bytes();dest.write_bytes(data)
        original_rgba=Image.open(original).convert("RGBA");export_rgba=Image.open(dest).convert("RGBA")
        assert data==dest.read_bytes() and original_rgba.tobytes()==export_rgba.tobytes()
        altered["clip"]["frames"][index]["path"]="res://"+dest.relative_to(ROOT).as_posix()
        rows.append({"frame_index":index,"original":original.relative_to(ROOT).as_posix(),"export":dest.relative_to(ROOT).as_posix(),"source_sha256":sha(data),"export_sha256":sha(dest.read_bytes()),"bytes_equal":True,"RGBA_equal":True,"RGBA_sha256":sha(original_rgba.tobytes())})
    export_path=exported/"candidate.json"
    export_path.write_text(json.dumps(altered,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    restored=deepcopy(altered)
    for row in rows:restored["clip"]["frames"][row["frame_index"]]["path"]="res://"+row["original"]
    assert restored==candidate
    receipt={"schema":"own_reception_bridge_controller_export01","name":name,"job_id":downloads["job_id"],
             "source_candidate":path.relative_to(ROOT).as_posix(),"source_candidate_sha256":sha(path.read_bytes()),
             "export_candidate":export_path.relative_to(ROOT).as_posix(),"export_candidate_sha256":sha(export_path.read_bytes()),
             "all_other_metadata_equal":True,"only_two_paths_changed":True,"exports":rows,
             "full_generated_sequence_retained":True,"source_or_temporal_accepted":False,
             "normal_catalog_changed":False,"engine_executed":False,"importer_executed":False,"new_generation_submitted":False}
    (exported/"export_receipt01.json").write_text(json.dumps(receipt,indent=2)+"\n")
    (selection/"source_selection01.json").write_text(json.dumps(receipt,indent=2)+"\n")
    print(json.dumps({"name":name,"export":receipt["export_candidate"],"SHA":receipt["export_candidate_sha256"],"accepted":False}))


if __name__=="__main__":
    assert sys.argv[1:] and all(n in PLANS for n in sys.argv[1:])
    for name in sys.argv[1:]:select(name)
