"""Read real native artifacts; write a bytes witness, never pixels or an approval gate.

Requires a real download receipt in the prior production format. Missing files fail
before an output is opened. The 109 frozen preparation refs are never rewritten.
"""
import argparse
from collections import deque
from hashlib import sha256
import json
from pathlib import Path
import numpy as np
from PIL import Image

HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/"project.godot").exists())
HANDOFF_SHA="d675555affc5fc03bcfed63ebbb23df6bacc964dc51895f8c54d77203cc2a656"

def load(p):return json.loads(Path(p).read_text(encoding="utf-8-sig"))
def digest(p):return sha256(Path(p).read_bytes()).hexdigest()
def local(p):return ROOT/str(p).removeprefix("res://")
def color(s):return tuple(bytes.fromhex(s.removeprefix("#")))+(255,)
def pixels(p):
    with Image.open(p)as image:return np.array(image.convert("RGBA"))
def same(a,b):return np.array_equal(a,b)
def components(mask):
    remain=set(map(tuple,np.argwhere(mask)));count=0
    while remain:
        count+=1;todo=deque([remain.pop()])
        while todo:
            y,x=todo.popleft()
            for dy in(-1,0,1):
                for dx in(-1,0,1):
                    q=(y+dy,x+dx)
                    if q in remain:remain.remove(q);todo.append(q)
    return count
def distance2(alpha):
    h,w=alpha.shape;result=np.zeros_like(alpha)
    for dy in range(-2,3):
        for dx in range(-2,3):
            if dx*dx+dy*dy>4:continue
            y0=max(0,-dy);y1=min(h,h-dy);x0=max(0,-dx);x1=min(w,w-dx)
            result[y0+dy:y1+dy,x0+dx:x1+dx]|=alpha[y0:y1,x0:x1]
    return result

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--receipt",required=True,type=Path,help="Real verbatim download_receipt JSON; paths relative to revision02")
    parser.add_argument("--output",required=True,type=Path,help="New witness JSON, exclusive create; never a QA gate")
    args=parser.parse_args()
    if args.output.exists():raise ValueError("Refusing to overwrite witness")
    handoff=HERE/"source_handoff01.json"
    if digest(handoff)!=HANDOFF_SHA:raise ValueError("Frozen preparation handoff changed")
    preparation=load(handoff);receipt=load(args.receipt)
    for ref in preparation["refs"]:
        if digest(local(ref["path"]))!=ref["sha256"]:raise ValueError("Frozen input changed: "+ref["path"])
    downloaded={}
    for entry in receipt["downloads"]:
        path=HERE/entry["path"]
        if path in downloaded or not path.is_file()or digest(path)!=entry["sha256"]:
            raise ValueError("Missing/duplicate/changed real download: "+str(path))
        if not entry.get("saved_verbatim")or entry.get("HTTP_status")!=200:
            raise ValueError("No successful verbatim download receipt: "+str(path))
        downloaded[path]=entry
    jobs=[]
    # Complete existence/pin/schema checks precede raster audit and output writing.
    for job in preparation["jobs"]:
        folder=HERE/job["folder"];contract=load(folder/"contract01.json");request=load(folder/"request01.json")
        required=[folder/"recipe_native01.json"]
        for view in contract["views"]:
            required +=[folder/"native_sources01"/view/name for name in("full.png","layers.npz","animation.gif")]
        if any(p not in downloaded for p in required):raise ValueError("Incomplete real job outputs: "+job["folder"])
        jobs.append((folder,contract,request))
    checks=[];views=[]
    def check(name,test,**detail):checks.append({"name":name,"passed":bool(test),**detail})
    for folder,contract,request in jobs:
        fixture=load(local(contract["fixture"]));check(folder.name+" fixture pin",digest(local(contract["fixture"]))==contract["fixture_sha256"])
        check(folder.name+" native scene literal",load(folder/"recipe_native01.json")["scene"]==request["scene"])
        width,height=contract["slot"]
        for view in contract["views"]:
            keys=[k for k in contract["keys"]if k["native_view_id"]==view]
            if len(keys)!=5 or [k["key"]for k in keys]!=list(range(5)):raise ValueError("Invalid five-key contract")
            tier=keys[0]["tier"];directory=folder/"native_sources01"/view;png=directory/"full.png";sheet=pixels(png)
            if sheet.shape!=(height,width*5,4):raise ValueError("Invalid native atlas dimensions: "+view)
            allowed={color(request["scene"]["palette"][n])for n in("ink","wood_dark","wood_mid","wood_light",tier+"_steel_dark",tier+"_steel_mid",tier+"_steel_light",tier+"_collar")}
            check(view+" controlled opaque palette",set(map(tuple,sheet[sheet[:,:,3]>0]))<=allowed)
            check(view+" hard alpha",set(np.unique(sheet[:,:,3]))<={0,255})
            with np.load(directory/"layers.npz",allow_pickle=False)as archive:
                if set(archive.files)!={"tool","collar"}:raise ValueError("Unexpected layer partition: "+view)
                tool=archive["tool"];collar=archive["collar"]
            if tool.shape!=collar.shape or tool.shape!=(5,height,width,4)or tool.dtype!=np.uint8 or collar.dtype!=np.uint8:
                raise ValueError("Invalid native RGBA8 layer arrays: "+view)
            frames=[]
            for k in keys:
                key=k["key"];prefix=view+" K"+str(key);eq=k["starter_equipment_literal"]
                original=fixture["equipment"][fixture["clip"]["frames"][key]["tool"]["view_id"]]
                check(prefix+" body frame literal",k["body_frame_literal"]==fixture["clip"]["frames"][key])
                for field in("rect","grip_primary","grip_secondary","working_edge","scale_height"):
                    check(prefix+" descriptor "+field,eq[field]==original[field])
                check(prefix+" segments literal including absence",eq["segments_present"]==("segments"in original)and eq["segments_literal"]==original.get("segments"))
                x,y,w,h=eq["rect"];src=pixels(local(eq["source"]))[y:y+h,x:x+w];pix=sheet[:,key*width:(key+1)*width]
                if src.shape!=pix.shape:raise ValueError("Crop incompatible with frozen descriptor")
                alpha=src[:,:,3]>0;actual=pix[:,:,3]>0;layer=collar[key];mask=layer[:,:,3]>0;extra=actual&~alpha
                check(prefix+" collar hard alpha",set(np.unique(layer[:,:,3]))<={0,255})
                composite=tool[key].copy();composite[mask]=layer[mask]
                check(prefix+" NPZ exact RGBA recomposition",same(composite,pix))
                core=src.copy();old_recipe=load(local({"E":"assets/art/action_v6/mining_east_projection01/tool01/recipe_native01.json","S":"assets/art/action_v6/mining_south_projection01/tool01/recipe_native01.json","N":"assets/art/action_v6/mining_north_human_pilot02/tool_lunavale01/recipe_native01.json"}[contract["direction_name"]]))
                for label in("steel_dark","steel_mid","steel_light"):
                    core[np.all(src==color(old_recipe["scene"]["palette"][label]),axis=2)]=color(request["scene"]["palette"][tier+"_"+label])
                check(prefix+" vector core exact material mapping",same(tool[key],core))
                roi=k["guard"]["proposed_new_alpha_envelope_local_exclusive"];envelope=np.zeros_like(alpha)
                if roi:envelope[roi[1]:roi[3],roi[0]:roi[2]]=True
                check(prefix+" collar within approved local envelope",not np.any(mask&~envelope))
                check(prefix+" no source alpha removed",np.all(actual[alpha]))
                check(prefix+" new alpha within2 Euclidean pixels",not np.any(extra&~distance2(alpha)))
                check(prefix+" alpha delta solely authored collar",same(extra,mask&~alpha))
                if k["guard"]["N_contact_settle_no_alpha_expansion"]:
                    check(prefix+" N contact no alpha expansion",same(actual,alpha)and not mask.any())
                wood=np.any(np.stack([np.all(src==color(request["scene"]["palette"][n]),axis=2)for n in("wood_dark","wood_mid","wood_light")]),axis=0)
                check(prefix+" wood exact and collar clear",same(src[wood],pix[wood])and not np.any(mask&wood))
                check(prefix+" tail rows after hand remain2",np.where(actual)[0].max()-eq["grip_primary"][1]==2)
                my,mx=np.where(mask)
                for name,radius in(("grip_primary",2),("grip_secondary",2),("working_edge",1)):
                    px,py=eq[name];check(prefix+" "+name+" actual opaque originalRGBA",pix[py,px,3]==255 and same(pix[py,px],src[py,px]))
                    check(prefix+" collar clear "+name,not np.any((abs(mx-px)<=radius)&(abs(my-py)<=radius)))
                px,py=eq["grip_primary"];ex,ey=eq["working_edge"];vx,vy=ex-px,ey-py;sy,sx=np.where(alpha);ny,nx=np.where(extra)
                check(prefix+" no advance of P to edge reach",not np.any((nx-px)*vx+(ny-py)*vy>np.max((sx-px)*vx+(sy-py)*vy)))
                if eq["segments_present"]:
                    coverage=np.zeros_like(alpha)
                    for segment in eq["segments_literal"]:
                        sx,sy,sw,sh=segment["rect"];coverage[sy:sy+sh,sx:sx+sw]=True
                    check(prefix+" new alpha inside literal segments",not np.any(extra&~coverage))
                check(prefix+" clear crop border",not np.any(pix[0,:,3])and not np.any(pix[-1,:,3])and not np.any(pix[:,0,3])and not np.any(pix[:,-1,3]))
                check(prefix+" no new orphan component",components(actual)==components(alpha))
                if key==3:check(prefix+" contact settle same raster",same(pix,sheet[:,2*width:3*width]))
                frames.append({"key":key,"view_id":eq["view_id"],"rect":eq["rect"],"grip_primary":eq["grip_primary"],"grip_secondary":eq["grip_secondary"],"working_edge":eq["working_edge"],"segments_present":eq["segments_present"],"crop_RGBA_sha256":sha256(pix.tobytes()).hexdigest(),"new_alpha_pixels":int(extra.sum()),"collar_pixels":int(mask.sum()),"components":components(actual),"anchor_neighborhood_RGBA_not_claimed_equal":True})
            views.append({"view":view,"tier":tier,"revision":2,"direction":contract["direction"],"material_dataset_id":keys[0]["material_dataset_id"],"PNG_path":"res://"+png.relative_to(ROOT).as_posix(),"PNG_sha256":digest(png),"NPZ_path":"res://"+(directory/"layers.npz").relative_to(ROOT).as_posix(),"NPZ_sha256":digest(directory/"layers.npz"),"frames":frames})
    for ref in preparation["refs"]:check("frozen ref after "+ref["path"],digest(local(ref["path"]))==ref["sha256"])
    for p,entry in downloaded.items():check("download unchanged after "+str(p.relative_to(HERE)),digest(p)==entry["sha256"])
    result={"scope":"Actual native byte witness only; not independent QA, material identity or publication approval","auditor_sha256":digest(__file__),"source_preparation_handoff_sha256":HANDOFF_SHA,"download_receipt_sha256":digest(args.receipt),"checks":checks,"passed":sum(c["passed"]for c in checks),"failed":sum(not c["passed"]for c in checks),"views":views,"source_PNGs_modified":False,"engine_calls":0,"material_identity_final":False,"tier_expansion":False,"publication":False}
    with args.output.open("x",encoding="utf-8",newline="\n")as file:file.write(json.dumps(result,indent=2)+"\n")
    print(json.dumps({"witness_sha256":digest(args.output),"passed":result["passed"],"failed":result["failed"],"failed_checks":[c for c in checks if not c["passed"]]},indent=2))
    return 1 if result["failed"]else 0

if __name__=="__main__":raise SystemExit(main())
