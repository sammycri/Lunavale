"""Measure returned own sources and prepare pending variants. No PNG writes."""
from pathlib import Path
from PIL import Image
import hashlib
import json
HERE=Path(__file__).resolve().parent
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def save(p,v):
    text=json.dumps(v,indent=2)+'\n'
    if p.exists(): assert json.loads(p.read_text(encoding='utf-8'))==v,p
    else: p.write_text(text,encoding='utf-8')
def inside(p,poly):
    signs=[]
    for a,b in zip(poly,poly[1:]+poly[:1]):
        v=(b[0]-a[0])*(p[1]-a[1])-(b[1]-a[1])*(p[0]-a[0])
        if abs(v)>1e-9: signs.append(v>0)
    return not signs or all(signs)or not any(signs)
def centroid(poly):
    a=sx=sy=0
    for p,q in zip(poly,poly[1:]+poly[:1]):
        v=p[0]*q[1]-q[0]*p[1];a+=v;sx+=(p[0]+q[0])*v;sy+=(p[1]+q[1])*v
    return [sx/(3*a),sy/(3*a)]
rows=[]
for kind in ['copper','iron']:
    folder=HERE/kind/'take01';im=Image.open(folder/'source.png').convert('RGBA')
    design=json.loads((HERE/kind/'geometry_design01.json').read_text(encoding='utf-8'))
    measured=json.loads((folder/'measured01.json').read_text(encoding='utf-8'))
    support=[p.copy()for p in design['support_polygon_native']]
    correction=None
    if kind=='iron':
        support[2]=[31,24];support[6]=[9,28]
        correction={'from':[[33,24],[7,28]],'to':[[31,24],[9,28]],'intermediate_rejected_transparent_point':[8,28],'reason':'ReturnedPNG7,28 and8,28 are transparent. Actual symmetric source-opaque points9,28(242a2cff)/31,24(333e3dff) preserve exact support centroid20,26. No raster/origin/face/tool change.'}
    ground=design['ground_anchor_native'];face=design['face_polygon_native'];height=design['face_height_world'];scale=.85
    if kind=='iron':
        correction['face_from']=face
        face=[[15,11],[21,10],[26,13],[27,15],[22,17],[15,16],[13,14]]
        correction['face_to']=face
        correction['face_reason']='Planned polygon enclosed transparent source pixel12,11. Inset upper-face vertices are real opaque rocky/metal planes; all interior pixel centers checked opaque. Height13, impact20,13, PNG and ground20,26 unchanged.'
    assert centroid(support)==ground
    assert all(im.getpixel(tuple(p))[3]==255 for p in support+face+[design['impact_anchor_native'],design['sort_anchor_native'],ground])
    assert all(inside([x,y+height/scale],support)for x,y in face)
    actual_bbox=list(im.getbbox());edges=[]
    for dx,dy in [(-.5,-.5),(-.5,.5),(.5,-.5),(.5,.5)]:
        r=[(actual_bbox[0]-ground[0])*scale+dx,(actual_bbox[1]-ground[1])*scale+dy,(actual_bbox[2]-ground[0])*scale+dx,(actual_bbox[3]-ground[1])*scale+dy]
        assert r[0]>=-16 and r[1]>=-16 and r[2]<=16 and r[3]<=16
        edges.append({'rounding_offset_world':[dx,dy],'alpha_world_edges':r,'inside_1tile':True})
    samples=[]
    for y in range(40):
        for x in range(40):
            if inside([x+.5,y+.5],face):
                assert im.getpixel((x,y))[3]==255,(kind,x,y)
                samples.append([x,y,'#'+bytes(im.getpixel((x,y))).hex()])
    variant={'schema_version':'1.0.0','variant_id':kind+'_1x1_small02_take01','kind':kind,'tile_size':[1,1],'profile_id':'lv47-pixel-camera1','path':'res://'+(folder/'source.png').relative_to(HERE.parents[3]).as_posix(),'source_sha256':sha(folder/'source.png'),'native_canvas':[40,40],'ground_anchor_native':ground,'support_polygon_native':support,'face_polygon_native':face,'sort_anchor_native':design['sort_anchor_native'],'impact_anchor_native':design['impact_anchor_native'],'face_height_world':height,'review_status':'pending','fixture':False,'authorship':'Original native deterministic free PixelLabWorkbench '+measured['drawing_id']+';0includedAI/0USD; no external pixel input, recolor clone or raster scaling.','scope':'Small source/material candidate only; own authored height, real opaque surface witnesses and source alpha checked. Main contact/spark, native family visual QA and publication remain pending.'}
    if kind=='crystal': variant['scope']+=' Planned host-face coordinates are actually covered by visible crystal planes. Current8.5face/impact21 remains explicitly provisional, not a measured isolated host or an accepted metal/spark contact.'
    save(folder/'variant_pending01.json',variant)
    guard={'kind':kind,'source_sha256':sha(folder/'source.png'),'source_pixel_sha256':measured['source_pixel_sha256'],'variant_sha256':sha(folder/'variant_pending01.json'),'actual_alpha_bounds_exclusive':actual_bbox,'actual_palette_rgba_including_transparent':measured['palette_rgba_count_including_transparent'],'alpha_only0_255':measured['alpha_values']==[0,255],'support_centroid':centroid(support),'ground':ground,'support_point_rgba':[{'point':p,'rgba':'#'+bytes(im.getpixel(tuple(p))).hex()}for p in support],'geometry_correction_from_unrendered_design':correction,'face_interior_opaque_samples':len(samples),'face_pixel_witnesses':samples,'face_projection_inside_support':True,'four_rounding_edge_combinations':edges,'Main_metal_and_spark_contact_not_proven':True,'visual_acceptance':False,'known_crystal_risk':'Actual face points are prism surfaces, so the initial isolated-hostface explanation is not accepted. Check strike/effectplane and pillar/host reading before promoting metadata.'if kind=='crystal'else None,'included_AI_generations':0,'usd':0}
    save(folder/'geometry_guards01.json',guard)
    rows.append({'kind':kind,'source_sha256':sha(folder/'source.png'),'variant_sha256':sha(folder/'variant_pending01.json'),'actual_alpha_bounds':actual_bbox,'face_samples':len(samples),'support_corrected':correction is not None,'height_authored_not_RGBA_depth_measurement':height})
save(HERE/'technical_bundle01.json',{'kind':'nonruntime_resource_family_handoff','review_status':'pending native1x material/art and actualMain contact/spark','order':['stone','copper','iron','crystal'],'stone_source_immutable':'res://assets/art/tile_resources_v1/pilot_stone01/source.png','stone_variant_immutable':'res://assets/art/tile_resources_v1/pilot_stone01/variant_pending01.json','variants':['res://assets/art/tile_resources_v1/pilot_stone01/variant_pending01.json']+['res://'+(HERE/k/'take01/variant_pending01.json').relative_to(HERE.parents[3]).as_posix()for k in ['copper','iron']],'new_source_count':2,'retained_source':'crystal/take01; source retained by nativeQA, no Main experiment approval','rows':rows,'AI':0,'usd':0,'not_a_normal_catalog_or_autoapproved_profile':True})
print(json.dumps(rows))
