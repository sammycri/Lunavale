"""Author final B commands. Inspects own PNGs; never rasterizes or writes a PNG."""
from pathlib import Path
from copy import deepcopy
import hashlib
import json
from PIL import Image

HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').exists())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
assert not (HERE/'request03.json').exists()
prior=json.loads((HERE/'manual_recipe01.json').read_text(encoding='utf-8'))
request=deepcopy(json.loads((HERE/'request02.json').read_text(encoding='utf-8')))
recipe=json.loads(request['argv'][request['argv'].index('--recipe')+1])
oldrecipe=deepcopy(recipe)
palette=prior['palette']
rgba=lambda token:tuple(bytes.fromhex(palette[token][1:]))
source=ROOT/prior['source_refs'][0]['path']
images=[ROOT/r['path'] for r in prior['source_refs']]
for ref,path in zip(prior['source_refs'],images):assert sha(path)==ref['sha256']
assert sha(HERE/'candidate_original02.png')=='035d926bdf7c2ec8894e8a894d6009e6bd6104ab762a85c414951967985cf99e'
sourceim=Image.open(source).convert('RGBA')
sourcepalette=set(sourceim.get_flattened_data())
union=set()
for p in images:union.update(Image.open(p).convert('RGBA').get_flattened_data())
plan=json.loads((HERE.parent/'whole_body_revision_plan02/drawing_contract02.json').read_text(encoding='utf-8'))
allowed={(x,row['y']) for row in plan['inherited_mask']['allowed_scanlines'] for lo,hi in row['x_ranges_inclusive'] for x in range(lo,hi+1)}
protected={(x,y) for y in range(64) for x in range(64)}-allowed
assert len(allowed)==1130 and len(protected)==2966

# Head and lower support are authored commands from B02, not copied idle pixels.
head={}
for x,y,key in recipe['scene']['views']['west-b']['nodes']['body_core']['draw'][0]['pixels']:
    if y<25:head[x,y]=tuple(bytes.fromhex(recipe['scene']['palette'][key][1:]))
# Collar, open chest, diagonal leather, and oblique waist are a joint redraw.
# Strap travels down/right; the old near-vertical brown column is removed.
core_rows=[
    [25,26,'KlsalhdeK'],[26,25,'KlsalWGmdeK'],
    [27,24,'KtHsWgJomdeK'],[28,24,'KtHHGJooJmdeK'],
    [29,24,'KtHwgJozJmmdeK'],[30,24,'KmtWgJooJmmdeK'],
    [31,24,'KmttgJozJmmdeK'],[32,24,'KmJttJozJmdeK'],
    [33,24,'KmJJttJozmdeK'],[34,24,'KmJJJttJnmdeK'],
    [35,24,'KmJJJJttnmdeK'],[36,24,'KmmJJJJttmdeK'],
    [37,24,'KmmJJJmTtPdeK'],[38,24,'KKmJJmmTtPdeK'],
    [39,25,'KmmmmmTtPqdeK'],[40,25,'KttBPttPqqK'],
    [41,24,'KKtBPttPPqqK'],[42,24,'KtPPttPPPqqK'],
    [43,24,'KppPtqPPPqK'],[44,25,'KppqqKRRrrK'],
    [45,25,'KpppKFRRrrK'],[46,24,'KKppKFFRrrK']]
core_rows += [row for row in prior['core_rows_y_x0_symbols'] if row[0]>=47]
# Shoulder rolls forward; convex upper arm reaches the elbow, forearm returns
# inward, cuff follows that bend. This is not a shifted/compressed B02 strip.
arm_rows=[
    [26,33,'eK'],[27,33,'mJK'],[28,33,'JooeK'],
    [29,33,'JozJmK'],[30,34,'JozJmK'],[31,34,'JozJmK'],
    [32,35,'JozJmK'],[33,35,'JozJmK'],[34,35,'JozJmK'],
    [35,35,'JozJeK'],[36,34,'mJozJeK'],[37,34,'KmJoJeK'],
    [38,34,'KmoJjeK'],[39,34,'KmJJjeK'],[40,34,'KmgffeK'],
    [41,34,'KgGGGgK'],[42,34,'KGGGgK'],[43,34,'KWGGgK'],
    [44,35,'KwwwK'],[45,35,'KllsK'],[46,35,'KlsaK'],
    [47,35,'KlaK'],[48,35,'KK']]
def points(rows):
    result={}
    for y,x0,row in rows:
        for dx,key in enumerate(row):
            p=x0+dx,y
            if key=='_':
                assert p in protected and sourceim.getpixel(p)==(6,3,3,255)
                continue
            assert p in allowed,p
            assert p not in result,p
            result[p]=rgba(key)
    return result
core={**head,**points(core_rows)}
arm=points(arm_rows)
overlap_removed=sorted(set(core)&set(arm))
for p in arm:core.pop(p,None)
allpoints={**core,**arm}
assert not set(core)&set(arm)
assert all(p in allowed and p[1]<=58 for p in allpoints)
assert all(c in union for c in allpoints.values())
rois=deepcopy(prior['palette_union_guard_ROIs'])
rois.append({'surface':'new_front_sleeve_forearm_explicit_root_addendum03','rect_inclusive':[34,34,39,40]})
newcolors=[]
for (x,y),c in sorted(allpoints.items()):
    if c not in sourcepalette:
        surfaces=[r['surface'] for r in rois if r['rect_inclusive'][0]<=x<=r['rect_inclusive'][2] and r['rect_inclusive'][1]<=y<=r['rect_inclusive'][3]]
        assert surfaces,((x,y),c,'unapproved new-colour surface')
        newcolors.append({'xy':[x,y],'RGBA':'#'+bytes(c).hex(),'surfaces':surfaces})
names={c:'c_'+bytes(c).hex()[:6] for c in sorted(set(allpoints.values()))}
recipe['scene']['palette']={name:'#'+bytes(c).hex() for c,name in names.items()}
for layer,pts in [('body_core',core),('near_arm',arm)]:
    recipe['scene']['views']['west-b']['nodes'][layer]['draw']=[{'op':'pixels','pixels':[[x,y,names[c]] for (x,y),c in sorted(pts.items())]}]
for key in ['job']:assert recipe[key]==oldrecipe[key]
v=recipe['scene']['views']['west-b'];oldv=oldrecipe['scene']['views']['west-b']
assert v['selections']==oldv['selections']
assert v['nodes']['literal_protected']==oldv['nodes']['literal_protected']
for p in prior['five_literal_soles']:
    xy=p['x'],p['y'];assert xy in protected and sourceim.getpixel(xy)==tuple(p['RGBA'])
oldpixels={}
for layer in ['body_core','near_arm']:
    for x,y,k in oldv['nodes'][layer]['draw'][0]['pixels']:oldpixels[x,y]=tuple(bytes.fromhex(oldrecipe['scene']['palette'][k][1:]))
changed=[list(p) for p in sorted(set(oldpixels)|set(allpoints)) if oldpixels.get(p,(0,0,0,0))!=allpoints.get(p,(0,0,0,0))]
assert all(25<=p[1]<=48 for p in changed)
assert all(allpoints.get((x,y))==oldpixels.get((x,y)) for y in range(25) for x in range(64))
request['argv'][request['argv'].index('--recipe')+1]=json.dumps(recipe,separators=(',',':'))
request['notes']='Final authorized B native render2/2, own 64px W0 source eb11 only, preserve exact1130editable/2966protected+five soles, pivot32,60 registration0,1. Redraw complete chest/diagonal strap/waist+forward rounded shoulder/elbow/curving forearm/slanted cuff/palm as one near-idle body plane. Head and lower support literal authored B02 commands, no idle PNG copy, translation, compression, global tint or local PNG drawing. body_palette_exactfalse EXPLICIT; exact own pinned W0/A04/idle opaque palette UNION checked independently; new idle front colours only original chest/cap ROIs plus root-authorized third sleeve front ROI inclusive[34,34,39,40]. Complete source ownership selection protected+editable covers4096 once. Two complementary Body layers. Prior B02 retained for geometry; this final revision needs new independent visual QA and must stop if insufficient. Static100ms transport not animation timing. FREE native0AI/USD0; no engine/controller/coverage/publication. Source B02 PNG035d926b remains frozen comparison provenance.'
manual={'scope':'Prepared final B03 command geometry; no rendered source or independent art acceptance',
    'source_refs':prior['source_refs']+[{'path':(HERE/'candidate_original02.png').relative_to(ROOT).as_posix(),'sha256':sha(HERE/'candidate_original02.png')}],
    'palette':palette,'head_commands_exact_B02':True,'core_rows_y_x0_symbols':core_rows,
    'near_arm_rows_y_x0_symbols':arm_rows,'palette_union_guard_ROIs':rois,
    'palette_addendum03':'Root explicitly authorized inclusive[34,34,39,40] only for newly revealed frontal sleeve/forearm material. No mask expansion or global tint.',
    'new_idle_colour_coordinates':newcolors,'core_removed_explicit_near_arm_coordinates':[list(p) for p in overlap_removed],
    'changed_B02_coordinates':changed,'source_union_palette_RGBA_opaque':prior['source_union_palette_RGBA_opaque'],
    'five_literal_soles':prior['five_literal_soles'],'canvas':[64,64],'pivot':[32,60],'registration_offset':[0,1],
    'allowed_count':1130,'protected_count':2966,'body_palette_exact':False,
    'independent_union_and_ROI_guard':True,'service_operations_this_preparation':0,
    'prior_B_successful_native_renders':1,'max_B_successful_native_renders':2,
    'game_PNGs_written':0,'AI_included':0,'USD':0,'publication':False}
for name,val in [('manual_recipe03.json',manual),('recipe_authored03.json',recipe),('request03.json',request)]:
    (HERE/name).write_text(json.dumps(val,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
receipt={'scope':'CPU inspection of command preparation only, not art acceptance',
    'request03_sha256':sha(HERE/'request03.json'),'recipe03_sha256':sha(HERE/'recipe_authored03.json'),
    'manual03_sha256':sha(HERE/'manual_recipe03.json'),'source_refs':manual['source_refs'],
    'allowed':1130,'protected':2966,'literal_sole_pixels':5,'complete_partition_unchanged':True,
    'head_commands_exact_B02':True,'support_y49_58_exact_B02':True,'core_arm_opaque_overlap':0,
    'core_opaque_commands':len(core),'near_arm_opaque_commands':len(arm),
    'B02_changed_command_RGBA_coordinates':len(changed),'all_changed_rows':[min(p[1] for p in changed),max(p[1] for p in changed)],
    'new_idle_colour_count':len(newcolors),'palette_union_exact':True,'new_front_ROI_count':3,
    'all_new_colours_within_authorized_ROIs':True,'body_palette_exact_false_explicit':True,
    'local_asset_PNGs_written':0,'native_operations':0,'engine_operations':0,
    'USD':0,'AI_included':0,'independent_QA_pending':True}
(HERE/'source_preflight03.json').write_text(json.dumps(receipt,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print(json.dumps(receipt,ensure_ascii=False))
