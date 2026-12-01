"""Continuous opaque-pixel-quad floor audit; reads assets, never edits images."""
from pathlib import Path
import hashlib
import json
import math
from PIL import Image

HERE = Path(__file__).resolve().parent
PICKAXE = HERE.parents[2]
TOOL = PICKAXE / "static_01/pickaxe_starter_east.png"
BODY = PICKAXE / "grip_revision_02/contact_body/contact_body.png"
GEOMETRY = PICKAXE / "grip_revision_02/geometry_analysis.json"
SCALE = 47/56
tool = Image.open(TOOL).convert("RGBA")
body = Image.open(BODY).convert("RGBA")
geometry = json.loads(GEOMETRY.read_text(encoding="utf-8"))
opaque = [(x, y) for y in range(tool.height) for x in range(tool.width) if tool.getpixel((x,y))[3]]
corners = sorted({(x+dx, y+dy) for x,y in opaque for dx,dy in ((0,0),(1,0),(0,1),(1,1))})
steel = {(73,88,93), (120,140,143), (185,200,189)}


def pose(u):
    a = math.radians(30+60*u)
    c = (32+(12+4*u)/SCALE, 60+(-33+6*u)/SCALE)
    p = (c[0]-10*math.cos(a)-23*math.sin(a), c[1]-10*math.sin(a)+23*math.cos(a))
    s = (p[0]+8*math.sin(a), p[1]-8*math.cos(a))
    return a,p,s


def chain(hand, side):
    shoulder = (34,31) if side == "LEFT" else (35,32)
    lengths = geometry["arm_chain_lengths_native"][side]
    a,b = lengths["upper"],lengths["forearm"]
    d = math.dist(shoulder,hand)
    reachable = abs(a-b) <= d <= a+b
    return {"reachable": reachable, "distance": d, "margin": a+b-d,
            "elbow_internal_degrees": math.degrees(math.acos(max(-1,min(1,(a*a+b*b-d*d)/(2*a*b))))) if reachable else None}


def y_relative_to_feet(q, angle):
    u = (angle-math.pi/6)/(math.pi/3)
    return -33+6*u+SCALE*((q[0]-24)*math.sin(angle)+(q[1]-9)*math.cos(angle))


extrema = []
for q in corners:
    ax,by = q[0]-24,q[1]-9
    radius = math.hypot(ax,by)
    lo,hi = math.pi/6,math.pi/2
    tests = [lo,hi]
    k = -6/(SCALE*(math.pi/3)*radius) if radius else 2
    if abs(k) <= 1:
        phi = math.atan2(by,ax)
        for sign in (-1,1):
            for cycle in range(-2,3):
                candidate = sign*math.acos(k)-phi+cycle*2*math.pi
                if lo <= candidate <= hi:
                    tests.append(candidate)
    for angle in tests:
        extrema.append({"corner":q,"phase":.2*(angle-lo)/(hi-lo),
                        "rotation_degrees":math.degrees(angle),
                        "y_relative_to_feet":y_relative_to_feet(q,angle)})
worst = max(extrema,key=lambda x:x["y_relative_to_feet"])
assert worst["y_relative_to_feet"]+.5 < 0

waypoints = [(0.,(43,38)),(.08,(41,28))]
for phase,off in ((.16,(2,2)),(.18,(1,0)),(.2,(0,0))):
    _,_,s = pose(phase/.2)
    waypoints.append((phase,(s[0]+off[0],s[1]+off[1])))
samples = []
for i in range(129):
    u = i/128
    a,p,s = pose(u)
    phase = .2*u
    for (ta,ha),(tb,hb) in zip(waypoints,waypoints[1:]):
        if ta <= phase <= tb:
            f = (phase-ta)/(tb-ta)
            h = tuple(ha[j]+f*(hb[j]-ha[j]) for j in (0,1))
            break
    samples.append({"phase":phase,"primary":p,"grip_secondary":s,"free_secondary":h,
                    "primary_chain":chain(p,"LEFT"),"free_secondary_chain":chain(h,"RIGHT")})
assert all(p[k]["reachable"] for p in samples for k in ("primary_chain","free_secondary_chain"))

occlusion = []
for phase in (0.,.08,.16,.18,.2):
    a,p,s = pose(phase/.2)
    visible = visible_steel = count_steel = 0
    bounds = []
    for x,y in opaque:
        xx = p[0]+(x+.5-14)*math.cos(a)-(y+.5-32)*math.sin(a)
        yy = p[1]+(x+.5-14)*math.sin(a)+(y+.5-32)*math.cos(a)
        hidden = 0 <= xx < 64 and 0 <= yy < 64 and body.getpixel((int(xx),int(yy)))[3] != 0
        visible += not hidden
        if tool.getpixel((x,y))[:3] in steel:
            count_steel += 1
            visible_steel += not hidden
            bounds.append((xx,yy))
    occlusion.append({"phase":phase,"primary":p,"secondary_grip":s,
        "primary_center_under_reference_body_alpha": body.getpixel((int(p[0]),int(p[1])))[3] != 0,
        "visible_opaque_source_centers_if_whole_tool_behind_reference":visible,
        "visible_steel_source_centers_if_whole_tool_behind_reference":visible_steel,
        "steel_source_centers":count_steel,
        "steel_native_center_bbox":[min(q[0] for q in bounds),min(q[1] for q in bounds),max(q[0] for q in bounds),max(q[1] for q in bounds)]})
result = {"status":"30deg_preparation_hypothesis_only_no_shared_profile_or_bitmap_modified",
    "source_opaque_pixels":len(opaque),"unique_opaque_quad_corners":len(corners),
    "analytic_extrema_evaluated":len(extrema),"worst_quad_vertex":worst,
    "worst_including_any_origin_rounding_plus_half_logical_pixel":worst["y_relative_to_feet"]+.5,
    "continuous_floor_clearance_proved":True,
    "proof":"Every nontransparent source pixel is represented by its complete unit quad. For every unique vertex evaluate both endpoints and every derivative zero of y(u)=-33+6u+s*(dx*sin(theta)+dy*cos(theta)), theta=30+60u. A rigid affine map attains each quad's maxY at a vertex. Origin rounding can add at most0.5logicalpx. No selected tail-only approximation.",
    "primary_minimum_elbow_degrees":min(p["primary_chain"]["elbow_internal_degrees"] for p in samples),
    "free_secondary_minimum_elbow_degrees":min(p["free_secondary_chain"]["elbow_internal_degrees"] for p in samples),
    "free_secondary_waypoints_native":[{"phase":t,"hand":h} for t,h in waypoints],
    "reference_occlusion_probe":occlusion,
    "probe_limit":"Counts of source-pixel centers against reference alpha at native density, not a GPU raster count or authored-hand proof. Body is fixed M25 reference; final poses do not exist.",
    "samples":samples,
    "sources":{str(p.relative_to(PICKAXE)).replace("\\","/"):hashlib.sha256(p.read_bytes()).hexdigest() for p in (TOOL,BODY,GEOMETRY)}}
(HERE/"result.json").write_text(json.dumps(result,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
print(json.dumps({k:result[k] for k in ("source_opaque_pixels","unique_opaque_quad_corners",
    "worst_quad_vertex","worst_including_any_origin_rounding_plus_half_logical_pixel",
    "primary_minimum_elbow_degrees","free_secondary_minimum_elbow_degrees")},ensure_ascii=False))
