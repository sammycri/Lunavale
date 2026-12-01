"""Read-only profile math. No Godot/Workbench/solver/profile installation.
Writes only this analysis directory. No per-target trajectory is selected.
"""
from __future__ import annotations
from pathlib import Path
from hashlib import sha256
import csv
import json
import math

EPS = 1e-10
SCALE = 47.0 / 56.0
BODY = (9.0, 5.0)
HEAD = (2.0, 3.0)  # half along, half transverse: full rectangle4x6
STOP_GAP = 0.25
HERE = Path(__file__).resolve().parent
GEO = HERE.parent
INPUTS = {"crystal03b": HERE / "inputs/crystal03b.json"}

DIRECTIONS = [(name, (math.cos(i*math.pi/4), math.sin(i*math.pi/4)))
              for i, name in enumerate(("E", "SE", "S", "SW", "W", "NW", "N", "NE"))]

def add(a,b): return (a[0]+b[0],a[1]+b[1])
def sub(a,b): return (a[0]-b[0],a[1]-b[1])
def mul(a,k): return (a[0]*k,a[1]*k)
def dot(a,b): return a[0]*b[0]+a[1]*b[1]
def cross(a,b): return a[0]*b[1]-a[1]*b[0]
def area(poly): return sum(cross(a,b) for a,b in zip(poly,poly[1:]+poly[:1]))/2
def centroid(poly):
    twice=sum(cross(a,b) for a,b in zip(poly,poly[1:]+poly[:1]))
    return tuple(sum((a[k]+b[k])*cross(a,b) for a,b in zip(poly,poly[1:]+poly[:1]))/(3*twice) for k in (0,1))

def on_segment(p,a,b):
    return abs(cross(sub(p,a),sub(b,a))) < EPS and dot(sub(p,a),sub(p,b)) <= EPS

def inside(p,poly):
    result=False
    for a,b in zip(poly,poly[1:]+poly[:1]):
        if on_segment(p,a,b): return True
        if (a[1]>p[1]) != (b[1]>p[1]):
            if p[0] < (b[0]-a[0])*(p[1]-a[1])/(b[1]-a[1])+a[0]: result=not result
    return result

def segments_intersect(a,b,c,d):
    x,y,z,w=(cross(sub(b,a),sub(c,a)),cross(sub(b,a),sub(d,a)),
             cross(sub(d,c),sub(a,c)),cross(sub(d,c),sub(b,c)))
    return ((x*y < -EPS and z*w < -EPS) or on_segment(a,c,d) or on_segment(b,c,d)
            or on_segment(c,a,b) or on_segment(d,a,b))

CORNERS=[(-BODY[0],-BODY[1]),(BODY[0],-BODY[1]),BODY,(-BODY[0],BODY[1])]
def body_collision(origin,base):
    rect=[add(origin,p) for p in CORNERS]
    if any(inside(p,base) for p in rect) or any(inside(p,rect) for p in base): return True
    return any(segments_intersect(a,b,c,d) for a,b in zip(rect,rect[1:]+rect[:1])
               for c,d in zip(base,base[1:]+base[:1]))

def line_segment_parameters(p,d,a,b):
    edge=sub(b,a); offset=sub(a,p); den=cross(d,edge)
    if abs(den)>EPS:
        t=cross(offset,edge)/den
        u=cross(offset,d)/den
        return [t] if -EPS<=u<=1+EPS else []
    if abs(cross(offset,d))<EPS:
        return [dot(sub(q,p),d)/dot(d,d) for q in (a,b)]
    return []

def stopped_origin(base,ray_center,h):
    # Exact first vertex/edge contact of a translating AABB, no convex-hull enlargement.
    d=mul(h,-1); events=[]
    for corner in CORNERS:
        for a,b in zip(base,base[1:]+base[:1]):
            events+=line_segment_parameters(add(ray_center,corner),d,a,b)
    for vertex in base:
        for a,b in zip(CORNERS,CORNERS[1:]+CORNERS[:1]):
            events+=line_segment_parameters(ray_center,d,sub(vertex,a),sub(vertex,b))
    events=[t for t in events if t>=0]
    if not events: raise ValueError("No base/body contact on this ray")
    boundary=max(events)
    origin=add(ray_center,mul(d,boundary+STOP_GAP))
    touch=add(ray_center,mul(d,boundary))
    assert not body_collision(origin,base), ("Stopped origin collided",origin)
    assert body_collision(touch,base), ("Boundary not touching",touch)
    return origin,boundary

def point_in_triangle(p,a,b,c):
    return all(v>=-EPS for v in (cross(sub(b,a),sub(p,a)),
        cross(sub(c,b),sub(p,b)),cross(sub(a,c),sub(p,c))))

def triangles(poly):
    vertices=list(poly if area(poly)>0 else reversed(poly)); result=[]
    while len(vertices)>3:
        found=False
        for i,b in enumerate(vertices):
            a=vertices[i-1]; c=vertices[(i+1)%len(vertices)]
            if cross(sub(b,a),sub(c,b))<=EPS: continue
            if any(point_in_triangle(p,a,b,c) for j,p in enumerate(vertices)
                   if j not in ((i-1)%len(vertices),i,(i+1)%len(vertices))): continue
            result.append([a,b,c]); del vertices[i]; found=True; break
        if not found:
            for i,b in enumerate(vertices):
                a=vertices[i-1]; c=vertices[(i+1)%len(vertices)]
                if abs(cross(sub(b,a),sub(c,b)))<EPS:
                    del vertices[i]; found=True; break
        if not found: raise ValueError("Cannot triangulate simple face")
    result.append(vertices)
    assert abs(sum(abs(area(t)) for t in result)-abs(area(poly)))<1e-7
    return result

def clip_y(poly,edge,keep_greater):
    if not poly: return []
    output=[]
    for a,b in zip(poly,poly[1:]+poly[:1]):
        a_in=a[1]>=edge-EPS if keep_greater else a[1]<=edge+EPS
        b_in=b[1]>=edge-EPS if keep_greater else b[1]<=edge+EPS
        if a_in: output.append(a)
        if a_in!=b_in:
            k=(edge-a[1])/(b[1]-a[1])
            output.append((a[0]+k*(b[0]-a[0]),edge))
    return output

def merge(intervals):
    result=[]
    for lo,hi in sorted(intervals):
        if not result or lo>result[-1][1]+EPS: result.append([lo,hi])
        else: result[-1][1]=max(result[-1][1],hi)
    return result

def reach_windows(face_ground,origin,h):
    n=(-h[1],h[0])
    local=[(dot(sub(p,origin),h),dot(sub(p,origin),n)) for p in face_ground]
    windows=[]; clipped_points=[]
    for tri in triangles(local):
        clipped=clip_y(clip_y(tri,-HEAD[1],True),HEAD[1],False)
        if len(clipped)<3 or abs(area(clipped))<=EPS: continue
        clipped_points+=clipped
        lo=min(p[0] for p in clipped)-HEAD[0]
        hi=max(p[0] for p in clipped)+HEAD[0]
        if hi>0 and hi>lo+EPS: windows.append([max(0,lo),hi])
    return {
        "face_longitudinal_extent":[min(p[0] for p in local),max(p[0] for p in local)],
        "face_transverse_extent":[min(p[1] for p in local),max(p[1] for p in local)],
        "head_center_reach_windows":merge(windows),
        "transversely_aligned":bool(windows),
        "face_longitudinal_extent_inside_transverse_band":
            [min(p[0] for p in clipped_points),max(p[0] for p in clipped_points)] if clipped_points else None,
    }

def sanity():
    base=[(-10,-4),(10,-4),(10,0),(-10,0)]
    origin,boundary=stopped_origin(base,(0,-2),(1,0))
    assert abs(boundary-19)<EPS and abs(origin[0]+19.25)<EPS
    face=[(10,-1),(14,-1),(14,1),(10,1)]
    w=reach_windows(face,(0,0),(1,0))
    assert w["head_center_reach_windows"]==[[8.0,16.0]]
    shifted=[add(p,(0,6)) for p in face]
    assert not reach_windows(shifted,(0,0),(1,0))["transversely_aligned"]
    return ["AABB/base exact rectangle approach19+0.25","Head2x3 reaches face10..14 at r8..16",
            "Face offset transversely6 has no centered straight contact"]

def run():
    controls=sanity()
    sources={}; rows=[]
    for name,path in INPUTS.items():
        data=path.read_bytes(); raw=json.loads(data); sources[name]={"path":str(path),"sha256":sha256(data).hexdigest(),"revision":raw["geometry_revision"]}
        assert raw["face_height_world"]==12 and raw["pivot_native"]==[20,33]
        base=[mul(p,SCALE) for p in raw["footprint_polygon_native"]]
        face=[add(mul(p,SCALE),(0,12)) for p in raw["face_polygon_native"]]
        base_center=centroid(base); qsolo=centroid(face)
        for direction,h in DIRECTIONS:
            n=(-h[1],h[0])
            for lateral_offset in (0.0,-2.5,2.5):
                ray=add(base_center,mul(n,lateral_offset))
                origin,boundary=stopped_origin(base,ray,h)
                row={"material":name,"direction":direction,"heading":list(h),"lateral_ray_offset":lateral_offset,
                     "ray_center":list(ray),"base_area_centroid":list(base_center),"Qsolo":list(qsolo),
                     "actor_origin":list(origin),"distance_from_ray_center_to_first_body_contact":boundary,
                     "stop_gap_along_ray":STOP_GAP,"Qsolo_longitudinal":dot(sub(qsolo,origin),h),
                     "Qsolo_transverse":dot(sub(qsolo,origin),n)}
                row.update(reach_windows(face,origin,h))
                rows.append(row)
    for name,path in INPUTS.items(): assert sha256(path.read_bytes()).hexdigest()==sources[name]["sha256"]
    report={"scope":"Read-only exact profile geometry, no production solver/Godot/Workbench calls or per-target trajectory selection.",
            "assumptions":{"ray":"Base area centroid plus fixed0 or±2.5 transverse offset; heading stays fixed and never aims at Qsolo.",
                "Qsolo":"Area centroid of authored face projected by(0,12), local to resource.pos.",
                "actor":"Axis-aligned halfbody9x5, stopped0.25 logical pixels along ray before exact first base contact.",
                "head":"Halfextent2 along heading,3 transverse (full4x6); constant orientation/height; straight centerline r>=0.",
                "range":"Open touch limits for positive-area contact, rounded only in tables. Triangle clipping and interval union handle concave faces.",
                "no_alignment":"Empty interval means no centered straight longitudinal reach can hit that face from that origin with this transverse halfwidth.",
                "limits":"No World walls/neighbours/LOS/input/animation/human behavior;8 canonical rays plus16 fixed offset sensitivity cases are not all approaches."},
            "controls":controls,"sources":sources,"rows":rows}
    HERE.mkdir(parents=True,exist_ok=True)
    (HERE/"approach_ranges.json").write_text(json.dumps(report,indent=2)+"\n",encoding="utf-8")
    columns=["material","direction","lateral_ray_offset","Qsolo_longitudinal","Qsolo_transverse","face_longitudinal_extent","face_transverse_extent","head_center_reach_windows","transversely_aligned"]
    with (HERE/"approach_ranges.csv").open("w",newline="",encoding="utf-8-sig") as f:
        writer=csv.DictWriter(f,fieldnames=columns); writer.writeheader()
        for row in rows: writer.writerow({k:row[k] for k in columns})
    print(json.dumps({"read_profiles":len(INPUTS),"canonical_rows":8*len(INPUTS),"fixed_offset_rows":16*len(INPUTS),
        "canonical_no_alignment":[[r["material"],r["direction"]] for r in rows if r["lateral_ray_offset"]==0 and not r["transversely_aligned"]],
        "offset_no_alignment":[[r["material"],r["direction"],r["lateral_ray_offset"]] for r in rows if r["lateral_ray_offset"]!=0 and not r["transversely_aligned"]],
        "sources_stable":True,"controls":controls},indent=2))
if __name__=="__main__": run()
