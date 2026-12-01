"""Measure own original rectangular PNGs; metadata only, no raster or engine writes."""
from pathlib import Path
from PIL import Image
import json,hashlib,math
ROOT=Path(__file__).resolve().parent;PROJECT=ROOT.parents[3]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def res(p):return 'res://'+p.relative_to(PROJECT).as_posix()
def save(p,v):
 if p.exists():assert json.loads(p.read_text(encoding='utf-8'))==v,p
 else:p.write_text(json.dumps(v,indent=2)+'\n',encoding='utf-8')
def inside(p,poly):
 x,y=p;hit=False
 for a,b in zip(poly,poly[1:]+poly[:1]):
  cross=(b[0]-a[0])*(y-a[1])-(b[1]-a[1])*(x-a[0])
  if abs(cross)<1e-8 and min(a[0],b[0])-1e-8<=x<=max(a[0],b[0])+1e-8 and min(a[1],b[1])-1e-8<=y<=max(a[1],b[1])+1e-8:return True
  if(a[1]>y)!=(b[1]>y)and x<(b[0]-a[0])*(y-a[1])/(b[1]-a[1])+a[0]:hit=not hit
 return hit
def centroid(poly):
 area=sx=sy=0
 for a,b in zip(poly,poly[1:]+poly[:1]):
  c=a[0]*b[1]-b[0]*a[1];area+=c;sx+=(a[0]+b[0])*c;sy+=(a[1]+b[1])*c
 return[sx/(3*area),sy/(3*area)]
def convex(poly):
 signs=[]
 for a,b,c in zip(poly,poly[1:]+poly[:1],poly[2:]+poly[:2]):
  d=(b[0]-a[0])*(c[1]-b[1])-(b[1]-a[1])*(c[0]-b[0])
  if abs(d)>1e-9:signs.append(d>0)
 return all(signs)or not any(signs)
def closest(p,poly):
 if inside(p,poly):return p,None
 best=None;distance=float('inf');edge=None
 for i,(a,b)in enumerate(zip(poly,poly[1:]+poly[:1])):
  vx,vy=b[0]-a[0],b[1]-a[1];t=max(0,min(1,((p[0]-a[0])*vx+(p[1]-a[1])*vy)/(vx*vx+vy*vy)));q=[a[0]+vx*t,a[1]+vy*t];d=math.dist(q,p)
  if d<distance:best=q;distance=d;edge=i
 return best,edge
def boundary_contained(poly,container):
 # Split every projected edge at all intersections with the simple support.
 # Midpoints of the resulting open intervals must remain inside, even when
 # support has shallow authored concavities; do not pretend it is convex.
 cross=lambda a,b:a[0]*b[1]-a[1]*b[0]
 for a,b in zip(poly,poly[1:]+poly[:1]):
  v=[b[0]-a[0],b[1]-a[1]];ts=[0.,1.]
  for c,d in zip(container,container[1:]+container[:1]):
   w=[d[0]-c[0],d[1]-c[1]];q=[c[0]-a[0],c[1]-a[1]];den=cross(v,w)
   if abs(den)>1e-10:
    t=cross(q,w)/den;u=cross(q,v)/den
    if -1e-9<=t<=1+1e-9 and -1e-9<=u<=1+1e-9:ts.append(max(0,min(1,t)))
   elif abs(cross(q,v))<=1e-10:
    vv=v[0]*v[0]+v[1]*v[1]
    for p in [c,d]:ts.append(max(0,min(1,((p[0]-a[0])*v[0]+(p[1]-a[1])*v[1])/vv)))
  ts=sorted(set(ts))
  for lo,hi in zip(ts,ts[1:]):
   t=(lo+hi)/2
   if not inside([a[0]+v[0]*t,a[1]+v[1]*t],container):return False
 return all(inside(p,container)for p in poly)
for name in ['stone_2x1','stone_1x2']:
 F=ROOT/name/'take01';im=Image.open(F/'source.png').convert('RGBA');freeze=json.loads((F/'source_freeze01.json').read_text(encoding='utf-8'));assert sha(F/'source.png')==freeze['files']['source.png']['sha256']
 original=json.loads((ROOT/name/'geometry_design01.json').read_text(encoding='utf-8'));design=json.loads(json.dumps(original));correction=None
 if name=='stone_2x1':
  design['face_polygon_native']=[[18,14],[30,11],[42,11],[51,14],[58,13],[66,16],[68,18],[61,21],[44,22],[25,20],[13,17]]
  correction={'reason':'Unrendered design had2 face vertices and15 pixel-center interior samples outside actual crown. Metadata follows real opaque planes; source untouched.','unrendered_face_polygon_native':original['face_polygon_native'],'measured_opaque_face_polygon_native':design['face_polygon_native'],'source_pixels_changed':0}
 support=design['support_polygon_native'];face=design['face_polygon_native'];ground=design['ground_anchor_native'];sx,sy=design['raster_scale'];height=design['face_height_world'];tiles=design['tile_size'];bbox=list(im.getbbox())
 assert centroid(support)==ground
 witnesses=[]
 for role,points in [('support',support),('face',face),('ground',[ground]),('sort',[design['sort_anchor_native']]),('impact',[design['impact_anchor_native']])]:
  for p in points:
   assert im.getpixel(tuple(p))[3]==255,(name,role,p);witnesses.append({'role':role,'native':p,'rgba':'#'+bytes(im.getpixel(tuple(p))).hex()})
 assert inside(design['sort_anchor_native'],support)and inside(design['impact_anchor_native'],face)
 assert all(inside([x,y+height/sy],support)for x,y in face)
 assert boundary_contained([[x,y+height/sy]for x,y in face],support)
 face_samples=[]
 for y in range(im.height):
  for x in range(im.width):
   if inside([x+.5,y+.5],face):
    assert im.getpixel((x,y))[3]==255,(name,'face interior transparent',x,y);face_samples.append([x,y])
 exact_offsets=lambda x:[-.5,.5]if abs((x-math.floor(x))-.5)<=.0001 else[x-math.floor(x+.5)]
 exact=[]
 for dx in exact_offsets(ground[0]*sx):
  for dy in exact_offsets(ground[1]*sy):
   b=[(bbox[0]-ground[0])*sx+dx,(bbox[1]-ground[1])*sy+dy,(bbox[2]-ground[0])*sx+dx,(bbox[3]-ground[1])*sy+dy]
   assert b[0]>=-16*tiles[0]and b[1]>=-16*tiles[1]and b[2]<=16*tiles[0]and b[3]<=16*tiles[1]
   exact.append({'common_rounding_offset_world':[dx,dy],'alpha_edges_world_relative_to_reservation_center_exclusive':b,'inside':True})
 conservative=[]
 for dx,dy in [(-.5,-.5),(-.5,.5),(.5,-.5),(.5,.5)]:
  b=[(bbox[0]-ground[0])*sx+dx,(bbox[1]-ground[1])*sy+dy,(bbox[2]-ground[0])*sx+dx,(bbox[3]-ground[1])*sy+dy];assert b[0]>=-16*tiles[0]and b[1]>=-16*tiles[1]and b[2]<=16*tiles[0]and b[3]<=16*tiles[1];conservative.append({'offset':[dx,dy],'edges':b,'inside':True})
 cells=[]
 for cy in range(tiles[1]):
  for cx in range(tiles[0]):
   center=[cx*32+16-16*tiles[0],cy*32+16-16*tiles[1]];p=[ground[0]+center[0]/sx,ground[1]+(center[1]-height)/sy];q,e=closest(p,face)
   cells.append({'local_cell':[cx,cy],'cell_center_relative_world':center,'projected_native':p,'clamped_native':q,'clamped_edge':e,'feedback_relative_world_without_common_rounding':[(q[0]-ground[0])*sx,(q[1]-ground[1])*sy],'diagnostic_not_actor_or_tool_fitting':True})
 variant={k:design[k]for k in ['profile_id','kind','tile_size','native_canvas','ground_anchor_native','support_polygon_native','face_polygon_native','sort_anchor_native','impact_anchor_native','face_height_world']}
 variant.update({'schema_version':'1.0.0','variant_id':name+'_large01_take01','path':res(F/'source.png'),'source_sha256':sha(F/'source.png'),'review_status':'pending','fixture':False,'authorship':'Original single connected rectangular native mass; free exact Workbench '+freeze['drawing_id']+'. Own contour and open planes, no sourcepixel inputs, mirrored/rotated/resized/repeated prior source, AI or paid fallback.','scope':'Native rectangular source and measured geometry candidate only. Pending independent nativeQA, root Godot compiler and Main per-cell contact/sort/spark. Not published.','height_intent':'Own authored shallow face elevation from impact-to-ground vertical relation in the common raster; not global12, actor/tool fitting or recovered3D depth from flat PNG.'})
 save(F/'variant_pending01.json',variant)
 measured={'source_sha256':sha(F/'source.png'),'variant_sha256':sha(F/'variant_pending01.json'),'source_RGBA_sha256':freeze['source_RGBA_sha256'],'canvas':list(im.size),'draw_size':design['planned_draw_size'],'raster_scale':[sx,sy],'alpha_bounds_native_exclusive':bbox,'alpha_span_world':[(bbox[2]-bbox[0])*sx,(bbox[3]-bbox[1])*sy],'source_components':freeze['components_4way'],'NPZ_allRGBA_exact':True,'ground_support_centroid':centroid(support),'support_convex':convex(support),'all_anchor_polygon_vertices_opaque':witnesses,'face_interior_opaque_samples':len(face_samples),'face_projection_inside_support':True,'face_height_world':height,'height_authored_not_recovered3D':True,'source_pixels_changed':0,'geometry_correction_from_unrendered_design':correction,'actual_compiler_rounding_edge_combinations':exact,'four_conservative_rounding_edges':conservative,'feedback_per_cell':cells,'native_art_QA':False,'Godot_compile_run':False,'Main_contact_sort_spark_approved':False,'AI':0,'usd':0}
 save(F/'geometry_guards01.json',measured)
 print(json.dumps({'resource':name,'variant_sha256':sha(F/'variant_pending01.json'),'guards_sha256':sha(F/'geometry_guards01.json'),'source_unchanged':True,'face_samples':len(face_samples),'rounding_cases':len(exact),'geometry_corrected':correction is not None}))
