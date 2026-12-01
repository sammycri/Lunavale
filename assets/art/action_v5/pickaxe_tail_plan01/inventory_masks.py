"""Read literal PNGs; write inventories and labelled mask diagnostics, never game art."""
from pathlib import Path
import hashlib
import json
import math
import shutil
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[4]
OUT = Path(__file__).resolve().parent
EPS = 1e-9
SCALE = 47 / 56
CONFIGS = [
    dict(id="east", label="E atual / G0", source="assets/art/action_v5/pickaxe_east/static_01/pickaxe_starter_east.png", canvas=[40, 56], P=[14, 32], S=[14, 24], edge=[24, 9], authority="assets/art/action_v5/pickaxe_east/body_keyposes02/G0/revision01/static_fixture.json"),
    dict(id="north_long", label="N longa", source="assets/art/action_v5/pickaxe_north/projection_keyposes04/long/source_original.png", canvas=[40, 48], P=[18, 35], S=[20, 28], edge=[18, 10], authority="assets/art/action_v5/pickaxe_north/projection_keyposes04/long/contract.json"),
    dict(id="north_middle", label="N intermediaria", source="assets/art/action_v5/pickaxe_north/projection_keyposes04/middle/source_original.png", canvas=[40, 44], P=[17, 29], S=[20, 23], edge=[16, 11], authority="assets/art/action_v5/pickaxe_north/projection_keyposes04/middle/contract.json"),
    dict(id="north_short", label="N curta / N03", source="assets/art/action_v5/pickaxe_north/static_01/pickaxe_starter_north.png", canvas=[40, 40], P=[14, 22], S=[17, 18], edge=[13, 11], authority="assets/art/action_v5/pickaxe_north/static_01/tool_contract.json"),
]


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def write_json(path, value):
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def scanlines(points):
    rows = []
    for y in sorted({p[1] for p in points}):
        xs = sorted(p[0] for p in points if p[1] == y)
        runs = []
        for x in xs:
            if runs and x == runs[-1][1] + 1:
                runs[-1][1] = x
            else:
                runs.append([x, x])
        rows.append(dict(y=y, x_ranges_inclusive=runs))
    return rows


def observe(config):
    source = ROOT / config["source"]
    source_sha = sha(source)
    im = Image.open(source).convert("RGBA")
    assert list(im.size) == config["canvas"]
    P, S = config["P"], config["S"]
    authority = json.loads((ROOT/config["authority"]).read_text(encoding="utf-8"))
    if config["id"] == "east":
        authority = authority["equipment"]["pickaxe"]["starter"]["G0_low_split"]
    assert authority["grip_primary"] == P
    assert authority["grip_secondary"] == S
    assert authority["working_edge"] == config["edge"]
    length = math.dist(P, S)
    u = [(P[i] - S[i]) / length for i in range(2)]
    v = [-u[1], u[0]]
    opaque, tail, erase, cap, protected = [], [], [], [], []
    for y in range(im.height):
        for x in range(im.width):
            rgba = list(im.getpixel((x, y)))
            t = (x - P[0]) * u[0] + (y - P[1]) * u[1]
            a = (x - P[0]) * v[0] + (y - P[1]) * v[1]
            item = dict(x=x, y=y, rgba=rgba, longitudinal_native=t, transverse_native=a)
            if rgba[3]:
                opaque.append(item)
                if t > EPS:
                    tail.append(item)
                if t > 5 + EPS:
                    erase.append(item)
                elif t >= 4 - EPS:
                    cap.append(item)
                else:
                    protected.append([x, y])
            else:
                protected.append([x, y])
    allowed = {(p["x"], p["y"]) for p in erase + cap}
    assert {tuple(p["rgba"]) for p in opaque} == {(36,42,42,255),(89,59,41,255),(139,91,52,255),(189,138,78,255),(73,88,93,255),(120,140,143,255),(185,200,189,255)}
    for point in [P, S, config["edge"]]:
        assert im.getpixel(tuple(point))[3] == 255
        assert all((point[0]+dx, point[1]+dy) not in allowed for dx in [-1,0,1] for dy in [-1,0,1])
    assert len(protected) + len(erase) + len(cap) == im.width * im.height
    assert not any(im.getpixel((x,y))[3] == 0 for x,y in allowed)
    max_t = max(p["longitudinal_native"] for p in tail)
    end = [p for p in tail if abs(p["longitudinal_native"] - max_t) < EPS]
    retained_tail = [p for p in tail if p["longitudinal_native"] <= 5 + EPS]
    data = dict(
        **config, source_sha256=source_sha, source_bytes=source.stat().st_size,
        authority_sha256=sha(ROOT/config["authority"]), scale_height=56, scale_world=SCALE,
        source_alpha_bbox_exclusive=list(im.getbbox()), source_alpha_values=sorted(set(im.getchannel("A").get_flattened_data())),
        palette_rgba=sorted({tuple(p["rgba"]) for p in opaque}),
        axis_primary_away_from_secondary=u, transverse_axis=v,
        coordinate_contract="Integer native pixel coordinates and literal anchors; t=dot(q-P,normalize(P-S)). This is an authored 2D tail cut, not a 3D material calibration.",
        opaque_count=len(opaque), tail_halfplane_opaque_count=len(tail),
        old_tail_max_t_native=max_t, old_tail_max_t_world=max_t*SCALE,
        old_tail_farthest_projected_pixels=end,
        proposed_butt_center_native=[P[i] + 4.5*u[i] for i in range(2)],
        proposed_butt_longitudinal_interval_native=[4,5],
        proposed_remaining_max_pixel_center_t_native=max(p["longitudinal_native"] for p in retained_tail),
        raster_limit="Cutoff tests pixel-centre coordinates, not the entire square support. The outer pixel corner can extend by up to 0.707107 native beyond the 5px centre limit. Shaft width also means radial distance can exceed longitudinal distance.",
        planned_mask=dict(erase_only_count=len(erase), cap_existing_alpha_count=len(cap), total_allowed=len(allowed), protected_full_canvas=len(protected),
            erase_rule="Only set these original opaque pixels to RGBA(0,0,0,0). No displacement or replacement with material.",
            cap_rule="Only recolor or bevel-remove these existing opaque pixels with the original seven-color palette. Keep a connected real terminal in the 4..5 longitudinal band. No added alpha anywhere.",
            protected_rule="Every pixel outside the two explicit sets remains RGBA literal, including transparent RGB, head, P/S/edge and the complete working shaft.",
            erase_only_pixels=erase, cap_pixels=cap,
            erase_scanlines=scanlines([[p['x'],p['y']] for p in erase]),
            cap_scanlines=scanlines([[p['x'],p['y']] for p in cap]),
            protected_scanlines=scanlines(protected)),
        tail_halfplane_exact_alpha_scanlines=scanlines([[p['x'],p['y']] for p in tail]),
        immutable_metadata=dict(canvas=config["canvas"], grip_primary=P, grip_secondary=S, working_edge=config["edge"], scale_height=56, palette="same seven exact RGBA colors; no new colors"),
        approval="proposal only; no art edit or Workbench call authorized/executed by this package"
    )
    (OUT/"sources").mkdir(exist_ok=True)
    shutil.copyfile(source, OUT/"sources"/(config["id"]+"_literal.png"))
    write_json(OUT/(config["id"]+"_mask.json"), data)
    return im, data


def boards(observations):
    # Literal sprites on a labelled board, unchanged; diagrams use diagnostic colors.
    font = ImageFont.truetype("C:/Windows/Fonts/arial.ttf", 12)
    source_board = Image.new("RGBA", (640, 112), (41,46,52,255))
    draw = ImageDraw.Draw(source_board)
    draw.text((8,3), "FONTES LITERAIS 1x - sem corte aplicado / sem Main", font=font, fill="white")
    diag = Image.new("RGB", (1000, 356), (25,29,34))
    dd = ImageDraw.Draw(diag)
    dd.text((8,3), "DIAGNOSTICO DE MASCARAS 4x - nenhuma nova arte de jogo", font=font, fill="white")
    dd.text((8,22), "Cinza: protegido | vermelho: apagar | amarelo: tampa 4..5px | verde: P | azul: S | rosa: aresta", font=font, fill=(225,225,225))
    for i,(im,data) in enumerate(observations):
        x0=i*160
        draw.text((x0+8,25),data["label"],font=font,fill="white")
        source_board.alpha_composite(im,(x0+56,49))
        x1=i*250+12
        dd.text((x1,45),data["label"],font=font,fill="white")
        # Do not write a shortened texture: each original opaque pixel is coded by role.
        m = Image.new("RGB", im.size,(48,53,59))
        md = ImageDraw.Draw(m)
        for y in range(im.height):
            for x in range(im.width):
                if im.getpixel((x,y))[3]:
                    md.point((x,y),fill=(115,123,132))
        for item in data["planned_mask"]["erase_only_pixels"]:
            md.point((item["x"],item["y"]),fill=(239,83,80))
        for item in data["planned_mask"]["cap_pixels"]:
            md.point((item["x"],item["y"]),fill=(255,209,82))
        diag.paste(m.resize((im.width*4,im.height*4),Image.Resampling.NEAREST),(x1,68))
        for label,point,col in [("P",data["P"],(106,239,153)),("S",data["S"],(91,180,255)),("edge",data["edge"],(255,105,210))]:
            px=x1+point[0]*4+2;py=68+point[1]*4+2
            dd.ellipse((px-3,py-3,px+3,py+3),outline=col,width=1)
            dd.text((px+5,py-6),label,font=font,fill=col)
        mask=data["planned_mask"]
        dd.text((x1,300),f"apagar {mask['erase_only_count']} | tampa {mask['cap_existing_alpha_count']}",font=font,fill="white")
        dd.text((x1,320),f"protegidos {mask['protected_full_canvas']} RGBA",font=font,fill="white")
    source_board.save(OUT/"sources_literal_1x.png")
    source_board.resize((1280,224),Image.Resampling.NEAREST).save(OUT/"sources_literal_2x.png")
    diag.save(OUT/"masks_diagnostic_4x.png")


def main():
    observations=[observe(config) for config in CONFIGS]
    boards(observations)
    summary=[]
    for im,data in observations:
        summary.append({k:data[k] for k in ["id","source","source_sha256","canvas","P","S","edge","old_tail_max_t_native","proposed_butt_center_native","proposed_remaining_max_pixel_center_t_native"]}|dict(erase=data["planned_mask"]["erase_only_count"],cap=data["planned_mask"]["cap_existing_alpha_count"],protected=data["planned_mask"]["protected_full_canvas"]))
    write_json(OUT/"summary.json",dict(status="tail-mask proposal only; originals unedited",views=summary,cost=dict(service_calls=0,included=0,usd=0)))
    print(json.dumps(summary,indent=2))


if __name__ == "__main__":
    main()
