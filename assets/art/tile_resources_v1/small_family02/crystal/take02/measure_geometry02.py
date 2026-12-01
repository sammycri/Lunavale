"""Observed crystal02 facet/support registration; no PNG writes or engine."""
from pathlib import Path
from PIL import Image
import hashlib,json
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[1]
PROJECT=HERE.parents[5]
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def res(p): return 'res://'+p.relative_to(PROJECT).as_posix()
def save(p,v):
    if p.exists(): assert json.loads(p.read_text(encoding='utf-8'))==v,p
    else: p.write_text(json.dumps(v,indent=2)+'\n',encoding='utf-8')
def inside(p,poly):
    vs=[(b[0]-a[0])*(p[1]-a[1])-(b[1]-a[1])*(p[0]-a[0])for a,b in zip(poly,poly[1:]+poly[:1])]
    return all(v>=-1e-9 for v in vs)or all(v<=1e-9 for v in vs)
def centroid(poly):
    a=sx=sy=0
    for p,q in zip(poly,poly[1:]+poly[:1]):
        v=p[0]*q[1]-q[0]*p[1];a+=v;sx+=(p[0]+q[0])*v;sy+=(p[1]+q[1])*v
    return [sx/(3*a),sy/(3*a)]
im=Image.open(HERE/'source.png').convert('RGBA');assert im.size==(40,40)
ground=[20,27]
support=[[12,20],[28,20],[34,24],[33,30],[28,34],[12,34],[6,30],[7,24]]
face=[[23,13],[25,15],[24,19],[21,22],[20,21],[21,17]]
impact=[22,17];sort=[20,33];visible_root=[20,27]
height=(visible_root[1]-impact[1])*.85
assert height==8.5 and centroid(support)==ground and inside(impact,face)
assert all(im.getpixel(tuple(p))[3]==255 for p in support+face+[impact,sort,ground])
assert all(inside([x,y+height/.85],support)for x,y in face)
witness=[]
for y in range(40):
    for x in range(40):
        if inside([x+.5,y+.5],face):
            c=im.getpixel((x,y));assert c[3]==255
            witness.append([x,y,'#'+bytes(c).hex()])
alpha=list(im.getbbox());rounding=[]
for dx,dy in [(-.5,-.5),(-.5,.5),(.5,-.5),(.5,.5)]:
    edges=[(alpha[0]-20)*.85+dx,(alpha[1]-27)*.85+dy,(alpha[2]-20)*.85+dx,(alpha[3]-27)*.85+dy]
    assert edges[0]>=-16 and edges[1]>=-16 and edges[2]<=16 and edges[3]<=16
    rounding.append({'offset_world':[dx,dy],'actual_alpha_world_edges':edges,'inside_1tile':True})
variant={'schema_version':'1.0.0','variant_id':'crystal_1x1_small02_take02','kind':'crystal','tile_size':[1,1],'profile_id':'lv47-pixel-camera1','path':res(HERE/'source.png'),'source_sha256':sha(HERE/'source.png'),'native_canvas':[40,40],'ground_anchor_native':ground,'support_polygon_native':support,'face_polygon_native':face,'sort_anchor_native':sort,'impact_anchor_native':impact,'face_height_world':height,'review_status':'pending','fixture':False,'authorship':'Original deterministic free PixelLabWorkbench f47caedd-e5e0-4aa1-a21f-1fcbd7857f79. New tilt/depth/root topology after QAretained take01;0includedAI/0USD; no imported pixels or scaled source.','scope':'Own observed upper oblique facet of the main prism, not the hidden hostface from take01. Fixed authored registration, source alpha and opaque facet witnesses checked; nativeQA/Main metal+spark/contact/cycle/publication remain pending.'}
save(HERE/'variant_pending02.json',variant)
guard={'source_sha256':sha(HERE/'source.png'),'variant_sha256':sha(HERE/'variant_pending02.json'),'actual_alpha_bounds_exclusive':alpha,'support_centroid':centroid(support),'ground':ground,'face':'Upper oblique blue plane of the right-leaning main prism; independent of lower host-front plane. Tile damage does not use this small facet.','facet_vertices_RGBA':[{'point':p,'rgba':'#'+bytes(im.getpixel(tuple(p))).hex()}for p in face],'facet_interior_witnesses':witness,'interior_opaque_samples':len(witness),'impact_RGBA':{'point':impact,'rgba':'#'+bytes(im.getpixel(tuple(impact))).hex()},'visible_prism_root_RGBA':{'point':visible_root,'rgba':'#'+bytes(im.getpixel(tuple(visible_root))).hex()},'authored_vertical_plane_sample_native':visible_root[1]-impact[1],'authored_face_height_world':height,'height_role':'Own image-plane authoring convention from this visible facet/root relationship, not 3D depth inferred from alpha or chosen by runtime target/actor fitting.','impact_relative_to_ground47':[1.7,-8.5],'face_projection_inside_support':True,'all_four_rounding_edges_inside':rounding,'root_copper_iron_and_stone_unchanged':True,'native_QA_status':'pending','Main_strike_spark_or_contact_accepted':False,'included_AI_generations':0,'usd':0}
save(HERE/'geometry_guards02.json',guard)
print(json.dumps({'variant':res(HERE/'variant_pending02.json'),'sha256':sha(HERE/'variant_pending02.json'),'source_sha256':sha(HERE/'source.png'),'face_samples':len(witness),'height':height,'impact':impact,'alpha':alpha}))
