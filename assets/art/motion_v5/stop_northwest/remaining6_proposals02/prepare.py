"""Six own-source NW settling candidates; only source metadata and review boards."""
from copy import deepcopy
import hashlib
import importlib.util
import json
import math
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = next(p for p in HERE.parents if (p / "project.godot").is_file())
HELPER = ROOT / "assets/art/motion_v5/stop_northeast/remaining4_proposals02/prepare.py"
spec = importlib.util.spec_from_file_location("literal_stop_boards",HELPER)
boards = importlib.util.module_from_spec(spec)
spec.loader.exec_module(boards)
boards.DATA = boards.OBSERVED["directions"]["up_left"]
frame, board = boards.frame, boards.board
sha = lambda p: hashlib.sha256(p.read_bytes()).hexdigest()

PLANS = [
    (0,["R0","W0","Idle"],[40,65,75],
     "R0 já recebe a perna da primeira metade. W0 fecha o braço avançado e recolhe a perna livre; idle termina a base própria NW.",
     "Conferir a mudança de inclinação R0→W0 e o apoio final, sem herdar N ou NE."),
    (1,["R1","W1","W0","Idle"],[35,40,55,75],
     "R1 conserva a perna livre estendida. W1 recebe essa metade da passada e W0 a recolhe antes do idle; não voltar à corrida R0 para simular frenagem.",
     "W1→W0 deve ler como recolha, não passo de volta. Não aceitar pela coincidência de limites inferiores."),
    (2,["R2","R3","W0","Idle"],[35,40,65,75],
     "R2 está no término da extensão. R3 recolhe a passada já iniciada antes de W0 receber e idle assentar; não atravessar R4 e reabrir o apoio oposto.",
     "Conferir se R2→R3 continua a passada sem novo impulso. O aceite de NW3 não aprova este prefixo."),
    (4,["R4","W4","Idle"],[40,65,75],
     "R4 é a recepção da segunda metade. W4 mantém a perna baixa enquanto recolhe os braços; idle encerra sem inserir a extensão R5.",
     "Conferir torso/bolsa e passagem de apoio W4→idle, sem usar duração para ocultar um corte."),
    (5,["R5","W5","W4","Idle"],[35,40,55,75],
     "R5 conserva a passada da segunda metade; W5 a recebe, W4 recolhe a perna livre e idle assenta. R6/R7 não são inseridos para produzir outra propulsão.",
     "Conferir que W5→W4 não arrasta a bota ou devolve o peso para trás; a alça/bolsa devem continuar presas ao torso."),
    (6,["R6","R7","W4","Idle"],[35,40,65,75],
     "R6 ainda tem extensão da passada; R7 a recolhe antes de W4 e idle. A rota respeita essa metade, em vez de voltar à primeira aterrissagem.",
     "Conferir R6→R7 como recolha e não salto adicional. NW7 aceito não aprova automaticamente a entrada NW6."),
]


def main():
    pins={HELPER.relative_to(ROOT).as_posix():sha(HELPER),boards.INVENTORY.relative_to(ROOT).as_posix():sha(boards.INVENTORY)}
    for number,keys,holds,reason,risk in PLANS:
        folder=HERE/f"source{number}"
        folder.mkdir(exist_ok=False)
        total=sum(holds); starts=[sum(holds[:i])/total for i in range(len(keys))]
        candidate={"schema_version":1,"dataset_id":f"hero_northwest_source{number}_literal_settle02",
                   "direction":"up_left","source_frame":number,"duration_seconds":total/1000,
                   "clip":{"fps":30,"frames":[frame(k) for k in keys],"phase_starts":starts,
                           "transition_from":{"state":"run","frames":[number]}},
                   "selection":{"route":keys,"holds_ms":holds,"reason":reason,"open_visual_gate":risk,
                                "scope":"Own-source candidate; no engine or temporal acceptance",
                                "new_game_pixels":0,"new_jobs":0,"registration_changes":0,"approval_inherited":False}}
        (folder/"candidate.json").write_text(json.dumps(candidate,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
        sources=[]
        for key in keys:
            f=frame(key); p=ROOT/f["path"].removeprefix("res://"); digest=sha(p)
            assert digest==boards.OBSERVED["sources_before_after"][p.relative_to(ROOT).as_posix()]
            pins[p.relative_to(ROOT).as_posix()]=digest
            sources.append({"key":key,"metadata":f,"sha256":digest})
        (folder/"provenance.json").write_text(json.dumps({"inventory":boards.INVENTORY.relative_to(ROOT).as_posix(),"sources":sources},indent=2)+"\n",encoding="utf-8")
        board(keys,[f"{h}ms" for h in holds],folder/"keys_1x")
        neighbors=[f"R{(number-1)%8}",f"R{number}",f"R{(number+1)%8}"]+keys[1:]
        board(neighbors,["comparison"]*len(neighbors),folder/"neighbors_1x")
        samples=[]
        for i in range(math.ceil(total/1000*30)+3):
            t=i/30; index=max(j for j,start in enumerate(starts) if start<=min(t/(total/1000),1))
            samples.append({"time_seconds":t,"key":keys[index],"after_clip_end":t>=total/1000})
        board([s["key"] for s in samples],[f"{s['time_seconds']*1000:.1f}ms"+(" end" if s["after_clip_end"] else "") for s in samples],folder/"CPU30_1x")
        (folder/"timeline.json").write_text(json.dumps({"terminal_hold_is_diagnostic_only":True,"samples":samples},indent=2)+"\n",encoding="utf-8")
    assert all(sha(ROOT/path)==digest for path,digest in pins.items())
    (HERE/"input_pins01.json").write_text(json.dumps({"sources":pins,"current_art_sources_exact":True,"game_pixels_changed":0,"engine_calls":0,"normal_catalog_changed":False,"approved_entries_added":0},indent=2)+"\n",encoding="utf-8")
    print(json.dumps({"candidates":len(PLANS),"literal_sources":len(pins),"new_game_pixels":0,"engine_calls":0}))


if __name__=="__main__":main()
