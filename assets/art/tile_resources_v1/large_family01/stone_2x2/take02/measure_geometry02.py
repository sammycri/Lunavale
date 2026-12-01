"""Read actual source/NPZ and write pending geometry; never raster-edit or run Godot."""
from pathlib import Path
from PIL import Image
import hashlib,json,math,numpy as np
HERE=Path(__file__).resolve().parent
ROOT=HERE.parent
PROJECT=HERE.parents[5]
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def save(p,v):
    text=json.dumps(v,indent=2)+'\n'
    if p.exists(): assert json.loads(p.read_text(encoding='utf-8'))==v,p
    else:p.write_text(text,encoding='utf-8')
def inside(p,poly):
    x,y=p;hit=False
    for a,b in zip(poly,poly[1:]+poly[:1]):
        cross=(b[0]-a[0])*(y-a[1])-(b[1]-a[1])*(x-a[0])
        if abs(cross)<1e-8 and min(a[0],b[0])-1e-8<=x<=max(a[0],b[0])+1e-8 and min(a[1],b[1])-1e-8<=y<=max(a[1],b[1])+1e-8:return True
        if (a[1]>y)!=(b[1]>y) and x<(b[0]-a[0])*(y-a[1])/(b[1]-a[1])+a[0]:hit=not hit
    return hit
def centroid(poly):
    area=sx=sy=0
    for a,b in zip(poly,poly[1:]+poly[:1]):
        c=a[0]*b[1]-b[0]*a[1];area+=c;sx+=(a[0]+b[0])*c;sy+=(a[1]+b[1])*c
    return [sx/(3*area),sy/(3*area)]
def convex(poly):
    signs=[]
    for a,b,c in zip(poly,poly[1:]+poly[:1],poly[2:]+poly[:2]):
        d=(b[0]-a[0])*(c[1]-b[1])-(b[1]-a[1])*(c[0]-b[0])
        if abs(d)>1e-9:signs.append(d>0)
    return all(signs)or not any(signs)
im=Image.open(HERE/'source.png').convert('RGBA');rgba=np.asarray(im)
design=json.loads((HERE/'geometry_design02.json').read_text(encoding='utf-8'))
measured=json.loads((HERE/'measured02.json').read_text(encoding='utf-8'))

def closest(p,poly):
    if inside(p,poly):return p,None
    best=None;distance=float('inf');edge=None
    for i,(a,b)in enumerate(zip(poly,poly[1:]+poly[:1])):
        vx,vy=b[0]-a[0],b[1]-a[1];t=max(0,min(1,((p[0]-a[0])*vx+(p[1]-a[1])*vy)/(vx*vx+vy*vy)))
        q=[a[0]+vx*t,a[1]+vy*t];d=(q[0]-p[0])**2+(q[1]-p[1])**2
        if d<distance:best=q;distance=d;edge=i
    return best,edge
scale=67/80;planned=[]
for cx,cy in [(0,0),(1,0),(0,1),(1,1)]:
    center=[cx*32-16,cy*32-16]
    projected=[40+center[0]/scale,45+(center[1]-design['face_height_world'])/scale]
    clamped,edge=closest(projected,design['face_polygon_native'])
    d=math.dist(projected,clamped)
    planned.append({'local_cell':[cx,cy],'cell_center_relative_world':center,'projected_native':projected,'clamped_native':clamped,'clamped_edge':edge,'clamp_distance_native':d,'clamp_distance_world':d*scale,'feedback_relative_world_without_common_rounding':[(clamped[0]-40)*scale,(clamped[1]-45)*scale]})
design['cell_feedback_planned']=planned

support=design['support_polygon_native'];face=design['face_polygon_native']
ground=design['ground_anchor_native'];height=design['face_height_world'];scale=67/80
assert convex(support),'projection proof relies on convex support'
assert centroid(support)==ground
points=support+face+[ground,design['sort_anchor_native'],design['impact_anchor_native']]
assert all(im.getpixel(tuple(p))[3]==255 for p in points)
assert inside(design['sort_anchor_native'],support)and inside(design['impact_anchor_native'],face)
assert all(inside([x,y+height/scale],support)for x,y in face)
face_samples=[]
for y in range(80):
    for x in range(80):
        if inside([x+.5,y+.5],face):
            assert im.getpixel((x,y))[3]==255,('transparent face',x,y)
            face_samples.append([x,y,'#'+bytes(im.getpixel((x,y))).hex()])
bbox=list(im.getbbox());edges=[]
for dx,dy in [(-.5,-.5),(-.5,.5),(.5,-.5),(.5,.5)]:
    mapped=[(bbox[0]-ground[0])*scale+dx,(bbox[1]-ground[1])*scale+dy,(bbox[2]-ground[0])*scale+dx,(bbox[3]-ground[1])*scale+dy]
    assert mapped[0]>=-32 and mapped[1]>=-32 and mapped[2]<=32 and mapped[3]<=32
    edges.append({'common_rounding_offset_world':[dx,dy],'alpha_bounds_world_relative_to_reservation_center_exclusive':mapped,'inside_64x64_reservation':True})
opaque=set(map(tuple,np.argwhere(rgba[:,:,3]>0)));components=[]
while opaque:
    first=next(iter(opaque));opaque.remove(first);stack=[first];count=0
    while stack:
        y,x=stack.pop();count+=1
        for q in [(y-1,x),(y+1,x),(y,x-1),(y,x+1)]:
            if q in opaque:opaque.remove(q);stack.append(q)
    components.append(count)
assert components==[3565],components
with np.load(HERE/'layers.npz',allow_pickle=False)as data:
    arrays=[data[name][0]for name in data.files]
    composite=np.zeros_like(rgba)
    layerstats=[]
    for name,a in zip(data.files,arrays):
        assert set(np.unique(a[:,:,3])).issubset({0,255})
        composite[a[:,:,3]>0]=a[a[:,:,3]>0]
        layerstats.append({'id':name,'opaque_pixels':int(np.count_nonzero(a[:,:,3]))})
    assert np.array_equal(composite[rgba[:,:,3]>0],rgba[rgba[:,:,3]>0])
    assert np.array_equal(composite,rgba)
variant={'schema_version':'1.0.0','variant_id':design['variant_id'],'kind':'stone','tile_size':[2,2],'profile_id':design['profile_id'],'path':'res://'+(HERE/'source.png').relative_to(PROJECT).as_posix(),'source_sha256':sha(HERE/'source.png'),'native_canvas':[80,80],'ground_anchor_native':ground,'support_polygon_native':support,'face_polygon_native':face,'sort_anchor_native':design['sort_anchor_native'],'impact_anchor_native':design['impact_anchor_native'],'face_height_world':height,'review_status':'pending','fixture':False,'authorship':'Own connected native80 boulder, deterministic free PixelLab Workbench '+measured['drawing_id']+';0includedAI/0USD. Take02 newly authored contour/open planes after retained take01; no resized/mirrored/repeated small source or external art.','scope':'Material-specific stone2x2 pilot, released from accepted stone1x1 independently of other material gates. Actual source alpha/geometry measured; nativeQA and actual Main contact/spark/cell/depth gates remain required. Not published.','height_intent':design['height_intent']}
save(HERE/'variant_pending02.json',variant)
guards={'source_sha256':sha(HERE/'source.png'),'source_pixel_sha256':measured['source_pixel_sha256'],'variant_sha256':sha(HERE/'variant_pending02.json'),'actual_alpha_bounds_native_exclusive':bbox,'opaque_pixels':3565,'connected_components_4way':components,'npz_layer_order_and_opaque_counts':layerstats,'npz_composite_matches_all_original_RGBA':True,'alpha_only_0_255':True,'draw_size':[67,67],'raster_scale':[scale,scale],'support_centroid':centroid(support),'ground_anchor_native':ground,'support_convex':True,'anchors_and_polygon_vertices_actual_opaque':measured['planned_geometry_witnesses'],'face_interior_opaque_samples':len(face_samples),'face_pixel_witnesses':face_samples,'face_projection_inside_support':True,'face_height_world':height,'height_is_authored_not_depth_recovered_from_flat_png':True,'geometry_correction_from_unrendered_design':None,'four_rounding_edge_combinations':edges,'alpha_span_world':[(bbox[2]-bbox[0])*scale,(bbox[3]-bbox[1])*scale],'cell_feedback_authored_plan':design['cell_feedback_planned'],'logical_Godot_compile_not_run':True,'native_art_QA_not_yet_accepted':True,'Main_contact_spark_not_proven':True,'cost':{'AI_included':0,'usd':0}}
save(HERE/'geometry_guards02.json',guards)
print(json.dumps({'variant_path':str(HERE/'variant_pending02.json'),'variant_sha256':sha(HERE/'variant_pending02.json'),'guard_sha256':sha(HERE/'geometry_guards02.json'),'face_samples':len(face_samples),'components':components,'draw_size':[67,67],'alpha_span_world':guards['alpha_span_world']}))
