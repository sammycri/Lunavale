"""Register the animated cel artwork to the original 1672 x 941 painted background."""
from pathlib import Path
import json

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "assets/art/opening/title_layers"
art = np.asarray(Image.open(OUT.parent / "valley_title.png").convert("RGB"))
h, w = art.shape[:2]
assert (w, h) == (1672, 941)
r, g, b = art.astype(np.int16).transpose(2, 0, 1)
plate = art.copy()
taken = np.zeros((h, w), bool)
cels = []


def region(points):
    # Guides were drawn on the 950 px storyboard proof of the painting.
    guide = Image.new("1", (w, h))
    vertices = [(round(x * w / 950), round(y * h / 535)) for x, y in points]
    ImageDraw.Draw(guide).polygon(vertices, fill=1)
    return np.array(guide)


def add(name, mask, kind, phase=0.0, interior=None):
    mask = mask & ~taken
    ys, xs = np.nonzero(mask)
    x0, y0, x1, y1 = xs.min(), ys.min(), xs.max()+1, ys.max()+1
    local = mask[y0:y1, x0:x1]
    pixels = art[y0:y1, x0:x1]
    cel = np.zeros((*local.shape, 4), np.uint8)
    cel[local, :3] = pixels[local]
    cel[local, 3] = 255
    cels.append((dict(name=name, kind=kind, phase=phase, x=int(x0), y=int(y0)), Image.fromarray(cel)))
    if interior is not None:
        plate[mask] = interior[mask]
    else:
        # Continue nearby ground / leaves under the extracted shapes. A short
        # band preserves the native paint at the edge; the deep fill is softer.
        pad = 25
        xa, ya = max(x0-pad, 0), max(y0-pad, 0)
        xb, yb = min(x1+pad, w), min(y1+pad, h)
        local_mask = mask[ya:yb, xa:xb]
        canvas = plate[ya:yb, xa:xb]
        dist, nearest = nd.distance_transform_edt(local_mask, return_indices=True)
        extended = canvas[tuple(nearest)]
        soft = nd.gaussian_filter(extended.astype(np.float32), sigma=(2.0,2.0,0))
        fraction = np.minimum(dist / 6, 1)[..., None]
        filled = np.uint8(np.rint(extended*(1-fraction) + soft*fraction))
        canvas[local_mask] = filled[local_mask]
    taken[mask] = True


def cloud(name, points, phase):
    area = region(points)
    # Repaint the clear sky under each bank with the vertical atmospheric
    # gradient sampled above/below that bank in the same painted column.
    ys, xs = np.nonzero(area)
    sky = art.copy()
    extent = np.arange(xs.min(), xs.max()+1)
    top = np.zeros((len(extent), 3))
    bottom = np.zeros_like(top)
    bounds = []
    for i,x in enumerate(extent):
        row = np.flatnonzero(area[:,x])
        y0,y1 = row[[0,-1]]
        bounds.append((y0,y1))
        top[i] = np.median(art[max(0,y0-11):y0-4,x],axis=0)
        bottom[i] = np.median(art[y1+3:y1+12,x],axis=0)
    # Suppress stray coral pixels at a border; their colours would otherwise
    # be dragged vertically across blue sky as a straight, conspicuous stripe.
    top = nd.gaussian_filter1d(nd.median_filter(top,size=(37,1)),8,axis=0)
    bottom = nd.gaussian_filter1d(nd.median_filter(bottom,size=(37,1)),8,axis=0)
    for i,x in enumerate(extent):
        y0,y1 = bounds[i]
        mix = np.linspace(0,1,y1-y0+1)[:,None]
        sky[y0:y1+1,x] = np.rint((1-mix)*top[i]+mix*bottom[i])
    delta = np.max(np.abs(art.astype(np.int16)-sky.astype(np.int16)), axis=2)
    mask = area & (delta > 7)
    mask = nd.binary_closing(mask, iterations=2) & area
    add(name, mask, "cloud", phase, sky)


cloud("nuvem-pessego", [(165,94),(186,83),(203,83),(218,87),(232,77),(249,78),(257,84),(266,93),(279,98),(292,99),(310,107),(327,93),(345,94),(356,101),(361,107),(373,104),(386,111),(405,116),(423,122),(421,131),(360,130),(313,128),(276,124),(236,120),(207,118),(175,117),(164,113)], 0.0)
cloud("nuvens-distantes", [(236,138),(278,137),(304,134),(320,136),(341,138),(365,129),(386,130),(402,137),(417,134),(428,137),(439,130),(448,125),(468,125),(480,131),(492,138),(516,143),(538,146),(537,153),(489,154),(450,150),(418,152),(379,151),(339,149),(303,148),(270,148),(238,145)], 1.4)
cloud("nuvem-do-sol", [(700,132),(737,124),(762,122),(773,116),(786,112),(800,111),(811,103),(821,103),(830,109),(834,121),(821,127),(796,132),(764,135),(724,137),(702,136)], 2.5)

# Isolate water surfaces along the actual shoreline. Reflections are peeled
# from the water first so their exposed pixels contain water coloured paint.
lake = region([(548,247),(560,245),(588,244),(611,245),(631,245),(653,244),(675,245),(695,244),(694,256),(686,256),(682,259),(669,260),(659,263),(652,265),(644,264),(639,268),(634,266),(627,266),(621,265),(616,267),(610,266),(603,262),(597,261),(591,260),(584,261),(576,259),(574,257),(564,257),(563,255),(558,255),(555,253),(545,253)])
river = region([(554,251),(546,255),(529,256),(513,259),(500,261),(486,265),(486,267),(493,269),(511,272),(522,274),(535,276),(531,279),(521,280),(518,284),(514,282),(515,279),(504,277),(496,278),(489,281),(481,280),(490,276),(481,274),(471,271),(462,270),(462,267),(467,264),(478,261),(490,258),(508,256),(525,254),(543,252)])
bend = region([(482,282),(490,282),(481,287),(465,290),(450,293),(439,297),(435,300),(431,305),(439,306),(437,309),(423,311),(419,314),(422,320),(418,322),(411,319),(411,316),(405,315),(406,310),(416,305),(403,307),(406,302),(418,299),(427,296),(433,293),(449,290),(467,286)])
water = (lake|river|bend) & ((r-g>3) | ((b>g+1) & (r>107))) & (r>91)
water = nd.binary_closing(water, iterations=1) & (lake|river|bend)
glow = water & (r>224) & (g>139) & (r+b>405)
add("reflexos-do-amanhecer", glow, "reflection")
# Save full water body including the underpainting of the extracted reflections.
water_under = plate.copy()
taken[glow] = False
add("lago-e-rio", water, "water")
info, img = cels[-1]
pixels = np.asarray(img).copy()
cut = water_under[info["y"]:info["y"]+img.height, info["x"]:info["x"]+img.width]
pixels[..., :3] = np.where(pixels[..., 3:] > 0, cut, 0)
cels[-1] = (info, Image.fromarray(pixels))
cels[-1], cels[-2] = cels[-2], cels[-1]

# Fixed masonry is outside these three silhouettes.
for name, points, threshold, phase in [
    ("fumaca-da-colina", [(809,190),(811,182),(815,178),(812,173),(814,164),(817,158),(814,155),(806,153),(802,146),(801,138),(806,129),(813,125),(822,124),(829,125),(821,130),(816,135),(815,139),(821,144),(828,146),(835,153),(839,159),(839,164),(835,168),(828,172),(824,176),(820,182),(821,190)], 150, 0.0),
    ("fumaca-do-pomar", [(314,312),(313,304),(315,299),(320,296),(322,292),(322,289),(327,285),(336,284),(339,288),(336,292),(328,294),(327,301),(321,304),(320,313)], 96, 2.1),
    ("fumaca-do-vilarejo", [(525,335),(526,329),(527,323),(530,320),(535,317),(535,313),(537,309),(544,305),(550,306),(551,312),(547,318),(542,320),(538,322),(536,327),(533,329),(533,335)], 110, 4.2),
]:
    area = region(points)
    mask = area & (r>threshold) & (r>g) & (g>b*0.88) & (g > threshold*0.69)
    clean = None
    if name == "fumaca-da-colina":
        wide = region([(798,126),(827,126),(838,140),(843,156),(841,176),(827,191),(808,191),(808,171),(797,154)])
        # The chimney sits in front of both sky and a mountain. Reconstruct
        # each scanline across the plume; vertical fill would smear the ridge.
        mask = wide & (r>167) & (g>151) & (g>b*0.96)
        mask = nd.binary_dilation(mask,iterations=2) & wide
        clean = plate.copy()
        yr,xr = np.nonzero(mask)
        for y in range(yr.min(),yr.max()+1):
            xx = np.flatnonzero(mask[y])
            if len(xx)==0:
                continue
            a,z = xx[[0,-1]]
            left = np.median(plate[y,a-10:a-4],axis=0)
            right = np.median(plate[y,z+5:z+11],axis=0)
            fade = (xx-a)[:,None]/max(z-a,1)
            clean[y,xx] = np.rint((1-fade)*left + fade*right)
    add(name, mask, "smoke", phase, clean)

# Moving leaf crowns are separate from the rigid bark of the ipê. Keep both
# the warm blossoms and the brown-green underside that gives the crown weight.
crown = region([(385,78),(408,57),(424,53),(434,39),(409,26),(413,4),(428,0),(949,0),(949,92),(935,91),(931,77),(913,73),(903,57),(876,53),(866,41),(852,42),(838,33),(826,39),(806,31),(798,11),(761,12),(754,48),(735,58),(747,70),(727,78),(698,69),(681,58),(666,60),(646,55),(625,54),(611,63),(580,66),(560,82),(536,93),(524,113),(505,126),(481,130),(480,117),(487,100),(499,93),(500,83),(474,85),(466,93),(450,91),(433,108),(413,111),(413,100),(423,87),(407,85),(390,91)])
crown |= region([(622,93),(639,83),(654,80),(664,82),(675,96),(677,105),(668,117),(653,121),(636,128),(623,118)])
leaf_colors = ((r>g*1.06) & (g>b*1.8) & (r>101)) | ((g>b*1.65) & (r>g*0.85) & (g>55))
leaves = nd.binary_closing(crown & leaf_colors, iterations=1)
add("flores-e-folhagem-do-ipe", leaves, "crown")
# Flowering shrubs and wind-exposed tufts on separate middle / near planes.
for name, points, kind, phase, palette in [
    ("jardim-da-varanda", [(654,306),(660,296),(668,289),(674,285),(674,278),(684,273),(701,277),(709,265),(720,261),(731,269),(735,283),(728,295),(718,303),(701,309),(683,311),(662,317)], "shrub", 2.2, "pink"),
    ("pomar-em-flor", [(390,386),(394,377),(401,373),(405,367),(419,362),(431,366),(441,374),(449,373),(458,379),(459,389),(444,399),(430,397),(424,406),(406,400),(397,402)], "shrub", 3.5, "pink"),
    ("capim-na-sombra", [(21,534),(33,459),(92,457),(110,488),(158,478),(189,480),(199,452),(230,445),(252,458),(268,436),(287,437),(294,453),(291,494),(272,510),(217,517),(206,534)], "grass", 1.0, "green"),
    ("capim-na-cerca", [(337,472),(342,452),(359,450),(364,435),(383,434),(390,448),(405,439),(420,440),(419,452),(393,461),(372,469),(352,476)], "grass", 2.4, "green"),
    ("flores-no-caminho", [(503,534),(513,498),(539,478),(561,469),(580,481),(603,476),(615,465),(636,465),(649,480),(631,495),(609,506),(630,519),(626,534)], "grass", 3.6, "meadow"),
    ("samambaia-das-pedras", [(853,534),(852,516),(859,503),(881,496),(899,507),(905,486),(912,476),(928,470),(941,476),(949,489),(949,534)], "grass", 5.1, "green"),
    ("capim-na-trilha", [(728,472),(744,441),(759,424),(772,421),(776,414),(790,411),(799,400),(808,391),(824,386),(831,402),(820,427),(812,451),(804,462),(784,470),(758,481)], "grass", 6.3, "meadow"),
]:
    area = region(points)
    if palette=="pink":
        color = (r > g*1.3) & (b > g*0.82) & (r>87)
    elif palette=="green":
        color = (g>b*1.06) & (g>r*0.84) & (g>49)
    else:
        color = (g>b*1.3) & (r<g*1.55) & (g>54)
    add(name, nd.binary_closing(area & color, iterations=1), kind, phase)

OUT.mkdir(parents=True, exist_ok=True)
Image.fromarray(plate).save(OUT/"vale-fundo.png", optimize=True)
# Single atlas reduces texture switches and preserves fully transparent gutters.
width, cursor, row_y, row_h = 2048, 2, 2, 0
for info, image in cels:
    if cursor+image.width+2 > width:
        cursor, row_y, row_h = 2, row_y+row_h+4, 0
    info.update(u=cursor, v=row_y, w=image.width, h=image.height)
    row_h=max(row_h, image.height)
    cursor += image.width+4
atlas = Image.new("RGBA", (width, row_y+row_h+2))
restored = Image.fromarray(plate).convert("RGBA")
for info, image in cels:
    atlas.paste(image, (info["u"], info["v"]))
    restored.alpha_composite(image, (info["x"], info["y"]))
assert np.array_equal(np.asarray(restored)[..., :3], art), "Layer reconstruction changed the source composition."
atlas.save(OUT/"vale-planos.png", optimize=True)
# Godot ResourceLoader embeds this registration in desktop, web and mobile packs.
header = 'extends RefCounted\n## Generated by tools/art/separate_title_landscape.py; positions in native art pixels.\nconst CELS := [\n'
manifest = ''.join('\t'+json.dumps(info,ensure_ascii=False)+',\n' for info, image in cels)
(OUT/"registration.gd").write_text(header+manifest+']\n', encoding="utf-8")
print(f"{len(cels)} registered cels, atlas {atlas.size}, {int(taken.sum())} active painted pixels. Lossless registered pose.")
