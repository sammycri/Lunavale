"""Measure new own source/support polygons; only JSON output, never paints raster."""
from pathlib import Path
from PIL import Image
import math,hashlib,json
R=Path(__file__).resolve().parent;P=R.parents[3];F=R/'stone_1x2/take02'
helpers=R/'measure_rectangular01.py';ns={'__file__':str(helpers)};exec(helpers.read_text(encoding='utf-8').split("for name in ['stone_2x1','stone_1x2']:")[0],ns)
inside=ns['inside'];centroid=ns['centroid'];closest=ns['closest'];boundary_contained=ns['boundary_contained']
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def res(p):return 'res://'+p.relative_to(P).as_posix()
def save(p,d):
 if p.exists():assert json.loads(p.read_text(encoding='utf-8'))==d,p
 else:p.write_text(json.dumps(d,indent=2)+'\n',encoding='utf-8')
im=Image.open(F/'source.png').convert('RGBA');freeze=json.loads((F/'source_freeze02.json').read_text(encoding='utf-8'));assert sha(F/'source.png')==freeze['files']['source.png']['sha256']
support=[[11,20],[23,18],[30,25],[33,36],[32,43],[34,51],[30,61],[27,68],[16,70],[9,62],[6,54],[8,45],[7,36],[9,29]]
face=[[12,17],[22,16],[26,23],[31,28],[31,34],[28,40],[30,47],[28,54],[24,55],[15,56],[12,53],[9,47],[10,41],[9,36],[11,28]]
ground=centroid(support);sort=[20,68];impact=[20,33];sx,sy=34/40,67/80;height=(ground[1]-impact[1])*sy;bbox=list(im.getbbox());witness=[]
for role,points in [('support',support),('face',face),('ground',[ground]),('sort',[sort]),('impact',[impact])]:
 for point in points:
  pixel=[math.floor(point[0]),math.floor(point[1])];rgba=im.getpixel(tuple(pixel));assert rgba[3]==255;witness.append({'role':role,'native_point':point,'containing_pixel':pixel,'RGBA':'#'+bytes(rgba).hex()})
assert inside(sort,support)and inside(impact,face)
projected=[[x,y+height/sy]for x,y in face];assert boundary_contained(projected,support)
samples=[]
for y in range(80):
 for x in range(40):
  if inside([x+.5,y+.5],face):assert im.getpixel((x,y))[3]==255;samples.append([x,y])
offsets=lambda v:[-.5,.5]if abs((v-math.floor(v))-.5)<=.0001 else[v-math.floor(v+.5)]
edges=[]
for dx in offsets(ground[0]*sx):
 for dy in offsets(ground[1]*sy):
  mapped=[(bbox[0]-ground[0])*sx+dx,(bbox[1]-ground[1])*sy+dy,(bbox[2]-ground[0])*sx+dx,(bbox[3]-ground[1])*sy+dy]
  assert mapped[0]>=-16 and mapped[1]>=-32 and mapped[2]<=16 and mapped[3]<=32;edges.append({'offset':[dx,dy],'alpha_edges_relative_world_exclusive':mapped,'inside32x64':True})
conservative=[]
for dx,dy in [(-.5,-.5),(-.5,.5),(.5,-.5),(.5,.5)]:
 mapped=[(bbox[0]-ground[0])*sx+dx,(bbox[1]-ground[1])*sy+dy,(bbox[2]-ground[0])*sx+dx,(bbox[3]-ground[1])*sy+dy];assert mapped[0]>=-16 and mapped[1]>=-32 and mapped[2]<=16 and mapped[3]<=32;conservative.append({'offset':[dx,dy],'edges':mapped,'inside32x64':True})
cells=[]
for cy in [0,1]:
 center=[0,cy*32-16];point=[ground[0],ground[1]+(center[1]-height)/sy];clamped,edge=closest(point,face);cells.append({'cell':[0,cy],'projected_native':point,'clamped_native':clamped,'clamped_edge':edge,'relative_world_without_common_rounding':[(clamped[0]-ground[0])*sx,(clamped[1]-ground[1])*sy],'not_actor_or_tool_fit':True})
variant={'schema_version':'1.0.0','variant_id':'stone_1x2_large01_take02','kind':'stone','tile_size':[1,2],'profile_id':'lv47-pixel-camera1','path':res(F/'source.png'),'source_sha256':sha(F/'source.png'),'native_canvas':[40,80],'ground_anchor_native':ground,'support_polygon_native':support,'face_polygon_native':face,'sort_anchor_native':sort,'impact_anchor_native':impact,'face_height_world':height,'review_status':'pending','fixture':False,'authorship':'Own newly authored broad unequal ground shoulders, blunt ends, open broken top planes and low short southfront. Exact free Workbench d7829a2e-f561-47f0-9309-81e50b9a4877,0AI/0USD. No copied/resized/rotated/mirrored/repeated earlier pixels.','scope':'Source and new measured own geometry only; pending nativeQA/context and actual compiler/Main per-cell contact/sort/spark. Not published.','height_intent':'Own shallow elevation from authored impacty33 to new measured support centroid, using rasterY67/80. Not transported height10.05 or ground20,45 from retained take01; not actor/tool fitting or recovered3D depth.'}
save(F/'variant_pending02.json',variant)
guard={'source_sha256':sha(F/'source.png'),'variant_sha256':sha(F/'variant_pending02.json'),'source_RGBA_sha256':freeze['source_RGBA_sha256'],'native_canvas':[40,80],'draw_size':[34,67],'raster_scale':[sx,sy],'actual_alpha_bounds_native_exclusive':bbox,'alpha_span_world':[(bbox[2]-bbox[0])*sx,(bbox[3]-bbox[1])*sy],'opaque_pixels':freeze['opaque_pixels'],'components_4way':freeze['components_4way'],'NPZ_allRGBA_exact':True,'new_support_centroid':ground,'ground_exactly_new_support_centroid':True,'support_convex':ns['convex'](support),'new_face_all_opaque_samples':len(samples),'all_anchors_polygon_vertices_opaque_cells':witness,'face_projection_inside_nonconvex_support':True,'projection_method':'Read-only polygon interval containment after splitting every projected face boundary edge at all support intersections; native compiler remains a separate root gate.','face_height_world':height,'actual_rounding_edge_combinations':edges,'conservative_four_rounding_edges':conservative,'cell_feedback':cells,'take01_pixels_or_geometry_not_reused_blindly':True,'source_pixels_changed':0,'native_QA_approved':False,'Godot_compile_run':False,'Main_approved':False,'AI':0,'usd':0}
save(F/'geometry_guards02.json',guard);print(json.dumps({'variant_sha256':sha(F/'variant_pending02.json'),'guards_sha256':sha(F/'geometry_guards02.json'),'ground':ground,'height':height,'face_samples':len(samples),'alpha_span':guard['alpha_span_world']}))
