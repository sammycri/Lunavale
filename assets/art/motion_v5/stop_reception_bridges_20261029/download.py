"""Recover literal originals from already-submitted own-support jobs. No generation."""
import hashlib
import json
from pathlib import Path
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from PIL import Image,ImageDraw

ROOT=next(p for p in Path(__file__).resolve().parents if (p/"project.godot").is_file())
PLANS={
    "SE7":("a260a23c-fbc7-48dc-a3a9-c585f1496092","stop_southeast/settle_bridge_run7_source01"),
    "SW3":("c8d2e1ea-1d3f-4b1a-a3af-3b4150e9ffc1","stop_southwest/settle_bridge_run3_source01"),
    "SW7":("24387c43-6fb2-44e9-b5b2-4a807b18717a","stop_southwest/settle_bridge_run7_source01"),
}
sha=lambda data:hashlib.sha256(data).hexdigest()


def recover(name):
    job,relative=PLANS[name]
    folder=ROOT/"assets/art/motion_v5"/relative
    raw=folder/"raw01";raw.mkdir(exist_ok=True)
    def one(index):
        destination=raw/f"frame_{index:02d}.png"
        url=f"https://api.pixellab.ai/mcp/images/{job}/download?index={index}"
        if not destination.exists():
            temporary=destination.with_suffix(".download-partial")
            if temporary.exists():
                raise RuntimeError(f"Previous transport fragment retained: {temporary}; review it before retry")
            result=subprocess.run(["curl.exe","-4","-L","--fail","--max-time","45","--silent","--show-error",url,"--output",str(temporary)],capture_output=True,text=True,timeout=50)
            if result.returncode:
                raise RuntimeError(f"{name} frame{index}: {result.returncode}: {result.stderr.strip()}")
            with Image.open(temporary) as image:
                assert image.size==(64,64)
                image.verify()
            temporary.rename(destination)
        data=destination.read_bytes()
        with Image.open(destination) as source: image=source.convert("RGBA")
        assert image.size==(64,64)
        alpha=image.getchannel("A")
        return {"index":index,"path":destination.relative_to(ROOT).as_posix(),"url":url,
                "sha256":sha(data),"RGBA_sha256":sha(image.tobytes()),"size":[64,64],
                "bbox":image.getbbox(),"floor_y":image.getbbox()[3]-1,
                "alpha_values":sorted(set(alpha.get_flattened_data()))}
    failures=[];rows=[]
    with ThreadPoolExecutor(max_workers=3) as pool:
        futures=[pool.submit(one,index) for index in range(5)]
        for i,future in enumerate(futures):
            try:rows.append(future.result())
            except Exception as exc:failures.append({"index":i,"error":str(exc)})
    if failures:
        path=folder/"download_transport_failure01.json"
        assert not path.exists()
        path.write_text(json.dumps({"job_id":job,"originals_recovered":rows,"failures":failures,"new_generation_submitted":False},indent=2)+"\n")
        raise RuntimeError(f"{name}: retained partial transport; no generation repeated")
    first=Image.open(raw/"frame_00.png").convert("RGBA")
    registered=Image.open(folder/"first_registered.png").convert("RGBA")
    assert first.tobytes()==registered.tobytes()
    contract=json.loads((folder/"source_contract01.json").read_text())
    idle=ROOT/contract["idle_metadata"]["path"].removeprefix("res://")
    sheet=Image.new("RGB",(6*88,112),"#1b3029");draw=ImageDraw.Draw(sheet)
    for index,path in enumerate([raw/f"frame_{i:02d}.png" for i in range(5)]+[idle]):
        with Image.open(path) as source:im=source.convert("RGBA")
        sheet.paste(im,(index*88+12,42),im)
        draw.text((index*88+3,3),str(index) if index<5 else "Idle literal",fill="#ead7a8")
        draw.line((index*88+2,101,index*88+85,101),fill="#426049")
    sheet.save(folder/"all5_plus_idle_native1x.png")
    sheet.resize((sheet.width*3,sheet.height*3),Image.Resampling.NEAREST).save(folder/"all5_plus_idle_native3x.png")
    report={"schema":"own_support_bridge_original_download01","name":name,"job_id":job,
            "all_five_originals":rows,"input_RGBA_exact":True,"normal_sources_changed":False,
            "generation_repeated":False,"source_selection_accepted":False,"controller_executed":False}
    path=folder/"download01.json"
    assert not path.exists()
    path.write_text(json.dumps(report,indent=2)+"\n")
    return {"name":name,"originals":5,"input_RGBA_exact":True,"source_accepted":False}


if __name__=="__main__":
    names=sys.argv[1:]
    assert names and all(n in PLANS for n in names) and len(names)==len(set(names))
    for name in names:print(json.dumps(recover(name)),flush=True)
