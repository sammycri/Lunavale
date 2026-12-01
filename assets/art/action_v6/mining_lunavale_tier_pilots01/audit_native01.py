"""Audit downloaded originals and produce labeled analytical boards only."""
from hashlib import sha256
import json
from pathlib import Path
from collections import deque
import numpy as np
from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
ROOT = next(parent for parent in HERE.parents if (parent / "project.godot").exists())
OUT = HERE / "evidence02"
OUT.mkdir(exist_ok=False)
checks = []

def check(name, condition, **details):
    checks.append({"name": name, "passed": bool(condition), **details})

def sha(path):
    return sha256(Path(path).read_bytes()).hexdigest()

def load(path):
    return json.loads(Path(path).read_text(encoding="utf-8-sig"))

def rgba(color):
    return tuple(bytes.fromhex(color.removeprefix("#"))) + (255,)

def components(mask):
    remaining = set(map(tuple, np.argwhere(mask)))
    count = 0
    while remaining:
        count += 1
        queue = deque([remaining.pop()])
        while queue:
            y,x = queue.popleft()
            for dy in (-1,0,1):
                for dx in (-1,0,1):
                    point = (y+dy,x+dx)
                    if point in remaining:
                        remaining.remove(point)
                        queue.append(point)
    return count

downloads = load(HERE / "download_receipt01.json")
for item in downloads["downloads"]:
    check("download byte pin " + item["path"], sha(HERE / item["path"]) == item["sha256"])
guard = load(HERE / "source_guard02.json")
for path,pin in guard["source_hashes_before_after"].items():
    check("prior source unchanged " + path, sha(ROOT / path.removeprefix("res://")) == pin)

records, boards = [], []
for job, name in (("east01","E"),("south01","S"),("north01","N")):
    folder = HERE / job
    contract = load(folder / "contract01.json")
    request = load(folder / "request01.json")
    native_recipe = load(folder / "recipe_native01.json")
    # Backend may add transport/master metadata; scene itself must stay literal.
    check(job + " native scene literal", native_recipe["scene"] == request["scene"])
    source = np.array(Image.open(ROOT / contract["starter_PNG"].removeprefix("res://")).convert("RGBA"))
    source_recipe = load(ROOT / contract["starter_native_recipe"])
    old_palette = source_recipe["scene"]["palette"]
    steel = [rgba(old_palette[key]) for key in ("steel_dark","steel_mid","steel_light")]
    ink = rgba(old_palette["ink"])
    wood = [rgba(old_palette[key]) for key in ("wood_dark","wood_mid","wood_light")]
    width,height = contract["slot"]
    sheet = Image.new("RGBA",(max(240,width*5)+110,height*4+28*4),(32,38,42,255))
    draw = ImageDraw.Draw(sheet)
    draw.text((4,6),name+" · downloaded native originals, 1x",fill="white")
    sheet.alpha_composite(Image.fromarray(source),(100,28))
    draw.text((4,31),"starter",fill="white")
    for row,tier in enumerate(("copper","iron","lunar"),start=1):
        view = name.lower()+"-"+tier
        directory = folder / "native_sources01" / view
        png_path = directory / "full.png"
        image = Image.open(png_path).convert("RGBA")
        pixels = np.array(image)
        check(view + " canvas", image.size == tuple(contract["atlas_each_view"]))
        check(view + " hard alpha", set(np.unique(pixels[:,:,3])).issubset({0,255}))
        allowed_names = ["ink","wood_dark","wood_mid","wood_light"] + [tier+"_"+key for key in ("steel_dark","steel_mid","steel_light","hardware")]
        allowed = {rgba(request["scene"]["palette"][key]) for key in allowed_names}
        actual_colors = set(map(tuple,pixels[pixels[:,:,3]>0]))
        check(view + " own palette only", actual_colors <= allowed, used_colors=len(actual_colors))
        npz = np.load(directory / "layers.npz")
        check(view + " layer names", set(npz.files)=={"tool","hardware"})
        tool, hardware = npz["tool"], npz["hardware"]
        check(view + " layer shapes", tool.shape == hardware.shape == (5,height,width,4))
        frames = []
        for key in range(5):
            prefix = view+" K"+str(key)
            src = source[:,key*width:(key+1)*width,:]
            pix = pixels[:,key*width:(key+1)*width,:]
            alpha = src[:,:,3]>0
            src_ink = np.all(src==ink,axis=2)
            src_wood = np.any(np.stack([np.all(src==color,axis=2) for color in wood]),axis=0)
            src_metal = np.any(np.stack([np.all(src==color,axis=2) for color in steel]),axis=0)
            check(prefix+" alpha literal", np.array_equal(src[:,:,3],pix[:,:,3]))
            check(prefix+" all ink literal", np.array_equal(src[src_ink],pix[src_ink]))
            check(prefix+" all wood literal", np.array_equal(src[src_wood],pix[src_wood]))
            check(prefix+" clear border", not np.any(pix[0,:,3]) and not np.any(pix[-1,:,3]) and not np.any(pix[:,0,3]) and not np.any(pix[:,-1,3]))
            combined = tool[key].copy()
            hardware_mask = hardware[key,:,:,3]>0
            check(prefix+" hardware hard alpha", set(np.unique(hardware[key,:,:,3])).issubset({0,255}))
            combined[hardware_mask] = hardware[key][hardware_mask]
            check(prefix+" NPZ recomposition", np.array_equal(combined,pix))
            check(prefix+" hardware remains in original metal", np.all(src_metal[hardware_mask]))
            expected_core = src.copy()
            for color,key_name in zip(steel,("steel_dark","steel_mid","steel_light")):
                expected_core[np.all(src==color,axis=2)] = rgba(request["scene"]["palette"][tier+"_"+key_name])
            check(prefix+" vector core exact material mapping", np.array_equal(expected_core,tool[key]))
            key_contract = next(item for item in contract["keys"] if item["tier"]==tier and item["key"]==key)
            eq = key_contract["starter_equipment_literal"]
            declared = {tuple(point) for point in key_contract["hardware_coordinates_verified_on_original_metal"]}
            actual_mask_coords = {(int(x),int(y)) for y,x in np.argwhere(hardware_mask)}
            check(prefix+" hardware coordinate readback", declared==actual_mask_coords)
            for label in ("grip_primary","grip_secondary","working_edge"):
                x,y = eq[label]
                check(prefix+" "+label+" original RGBA", np.array_equal(pix[y,x],src[y,x]))
                check(prefix+" hardware clear of "+label, not any(max(abs(px-x),abs(py-y))<=1 for px,py in actual_mask_coords))
            count_before,count_after = components(alpha),components(pix[:,:,3]>0)
            check(prefix+" no added orphan component", count_before==count_after)
            check(prefix+" four poses K2/K3 literal" if key==3 else prefix+" crop has ink", np.array_equal(pix,pixels[:,2*width:3*width,:]) if key==3 else np.any(src_ink))
            frames.append({"key":key,"view_id":eq["view_id"],"rect":eq["rect"],
                "crop_RGBA_sha256":sha256(pix.tobytes()).hexdigest(),"hardware_pixels":int(hardware_mask.sum()),
                "base_metal_pixels":int(src_metal.sum()),"actual_nonbase_material_pattern_pixels":int(np.any(pix!=tool[key],axis=2).sum()),
                "grip_primary":eq["grip_primary"],"grip_secondary":eq["grip_secondary"],
                "working_edge":eq["working_edge"],"segments_present":eq["segments_present"],
                "components":count_after,"crop_alpha_bbox":Image.fromarray(pix).getbbox()})
        records.append({"job":job,"view":view,"tier":tier,"PNG_path":png_path.relative_to(ROOT).as_posix(),
            "PNG_sha256":sha(png_path),"NPZ_sha256":sha(directory/"layers.npz"),"GIF_sha256":sha(directory/"animation.gif"),
            "palette_used":sorted([[int(channel) for channel in color] for color in actual_colors]),"frames":frames})
        y=28+row*(height+28)
        sheet.alpha_composite(image,(100,y))
        draw.text((4,y+3),tier,fill="white")
    native_board = OUT/(name+"_materials_native1x.png")
    sheet.save(native_board)
    sheet.resize((sheet.width*4,sheet.height*4),Image.Resampling.NEAREST).save(OUT/(name+"_materials_native4x.png"))
    # CPU resampling preview of the approved equipment factor47/56, not a Main/renderer capture.
    factor=47/56
    cpu=sheet.resize((round(sheet.width*factor),round(sheet.height*factor)),Image.Resampling.NEAREST)
    cpu.save(OUT/(name+"_materials_CPU47_1x.png"))
    cpu.resize((cpu.width*4,cpu.height*4),Image.Resampling.NEAREST).save(OUT/(name+"_materials_CPU47_4x.png"))
    boards += [str(path.relative_to(ROOT)).replace("\\","/") for path in OUT.glob(name+"_materials_*.png")]

for item in downloads["downloads"]:
    check("download still unchanged " + item["path"], sha(HERE/item["path"])==item["sha256"])
for path,pin in guard["source_hashes_before_after"].items():
    check("previous source still unchanged "+path,sha(ROOT/path.removeprefix("res://"))==pin)
result = {"scope":"Native original integrity/ROI witness; analytical previews are not engine captures or independent artistic approval",
    "checks":checks,"passed":sum(item["passed"]for item in checks),"failed":sum(not item["passed"]for item in checks),
    "views":records,"boards":[{"path":path,"sha256":sha(ROOT/path)}for path in sorted(boards)],
    "production":{"native_operations_by_root":3,"AI_generations":0,"USD_actual":0},
    "engine_calls":0,"source_PNGs_modified":False,"independent_QA_pending":True,"publication":False}
with (HERE/"native_witness02.json").open("x",encoding="utf-8",newline="\n")as file:
    file.write(json.dumps(result,indent=2)+"\n")
print(json.dumps({"passed":result["passed"],"failed":result["failed"],
    "failed_checks":[item for item in checks if not item["passed"]],"witness_sha256":sha(HERE/"native_witness02.json")},indent=2))
