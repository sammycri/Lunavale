"""Download original cycle PNG bytes; measure only, never paint or resample."""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import hashlib
import json
import requests
from PIL import Image

HERE=Path(__file__).resolve().parent
JOBS={"south":"c287ea38-ffbb-4e07-b38f-14d80169810f","north":"212f1769-c5f6-4c39-adef-c595444a0bab"}

def recover(direction,job):
    folder=HERE/direction/"cycle_01"
    sources=folder/"source_frames"
    sources.mkdir(exist_ok=True)
    def fetch(index):
        path=sources/f"{index:02}.png"
        url=f"https://api.pixellab.ai/mcp/images/{job}/download?index={index}"
        if not path.exists():
            response=requests.get(url,timeout=(10,60))
            response.raise_for_status()
            path.write_bytes(response.content)
        image=Image.open(path).convert("RGBA")
        assert image.size==(96,112),(direction,index,image.size)
        return {"frame":index,"path":path.name,"url":url,"sha256":hashlib.sha256(path.read_bytes()).hexdigest(),"canvas":list(image.size),"alpha_bbox":image.getchannel("A").getbbox(),"alpha_values":sorted(set(image.getchannel("A").getdata()))}
    with ThreadPoolExecutor(max_workers=4) as executor:
        frames=list(executor.map(fetch,range(15)))
    report={"job_id":job,"pixel_operations":"none; response PNG bytes are intact, Pillow is read-only for measurements","frames":frames,"status":"source_recovered_not_artwork_approved"}
    (folder/"downloads.json").write_text(json.dumps(report,indent=2)+"\n",encoding="utf-8")
    return {"direction":direction,"frames":len(frames),"job_id":job}

if __name__=="__main__":
    for direction,job in JOBS.items():print(json.dumps(recover(direction,job)))
    ledger=HERE.parents[0]/"ledger.json"
    data=json.loads(ledger.read_text())
    for entry in data["jobs"]:
        if entry.get("job_id") in JOBS.values():
            entry.update(status="completed_source_review_pending",included_reserved=0,included_charged=4)
    data["totals"]["included_reserved"]=sum(entry.get("included_reserved") or 0 for entry in data["jobs"])
    data["totals"]["included_charged"]=sum(entry.get("included_charged") or 0 for entry in data["jobs"])
    data["remaining_authorized_after_reservation"]=data["authorization"]["included_generation_limit"]-data["totals"]["included_charged"]-data["totals"]["included_reserved"]
    ledger.write_text(json.dumps(data,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
