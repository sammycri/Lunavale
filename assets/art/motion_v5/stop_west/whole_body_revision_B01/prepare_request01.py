"""Own B drawing command preparation; no local rasterization or native calls."""
from pathlib import Path
import base64
import hashlib
import json
from PIL import Image

HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').exists())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
assert not (HERE/'request01.json').exists()
A=HERE.parent/'whole_body_revision_A02'
source=ROOT/'assets/art/motion_v3/hero/walk/left/00.png'
idle=ROOT/'assets/art/motion_v3/hero/idle/left/00.png'
assert sha(source)=='eb110ff7f3d6d0840431f346a0151c8b86b79611bfc185e017121462b081bc76'
assert sha(idle)=='9ee1831dc84a72e2b516f56bd5394abed034eb805e9075646a754f0673681b1e'
assert sha(A/'candidate_original04.png')=='dd3dd383c5c3da8dc6855e3b262f315de323a1481c1aad971f644de7d776455e'
source_im=Image.open(source).convert('RGBA')
own_images=[source,A/'candidate_original04.png',idle]
union=set()
for path in own_images:
    union.update(Image.open(path).convert('RGBA').get_flattened_data())
source_palette=set(source_im.get_flattened_data())
prior=json.loads((A/'recipe_native04.json').read_text(encoding='utf-8'))
plan_path=HERE.parent/'whole_body_revision_plan02/drawing_contract02.json'
plan=json.loads(plan_path.read_text(encoding='utf-8'))
allowed={(x,row['y']) for row in plan['inherited_mask']['allowed_scanlines'] for lo,hi in row['x_ranges_inclusive'] for x in range(lo,hi+1)}
protected={(x,y) for y in range(64) for x in range(64)}-allowed
assert len(allowed)==1130 and len(protected)==2966
pins=plan['literal_nearsole_patch']
assert all(source_im.getpixel((p['x'],p['y']))==tuple(p['RGBA']) for p in pins)

palette=json.loads((A/'manual_recipe01.json').read_text(encoding='utf-8'))['palette']
palette.update({'X':'#99532fff','j':'#1e5151ff','J':'#255650ff','o':'#305b4eff',
    'z':'#46614cff','n':'#2e4f40ff','H':'#fae9c6ff'})
assert all(tuple(bytes.fromhex(c[1:])) in union for c in palette.values())
head={}
for x,y,key in prior['scene']['views']['west-a']['nodes']['body_core']['draw'][0]['pixels']:
    if y<25:head[x,y]=tuple(bytes.fromhex(prior['scene']['palette'][key][1:]))
head_rows=[
    [4,29,'KKKKK'],[5,29,'KtTtK'],[6,29,'tPtT'],
    [12,20,'Kt'],[13,19,'KhP'],[14,19,'Kht'],[15,20,'Kht'],[16,21,'Kh'],
    [17,22,'Khl'],[18,22,'Ksl'],[19,22,'Ksl'],[20,22,'Ksl'],
    [21,22,'Ksl'],[22,22,'Ksl'],[23,23,'Ksl'],[24,24,'Ksa']]
core_rows=[
    [25,26,'KlsalhdeK'],[26,25,'KlsalWGmdeK'],
    [27,24,'KtHsWgJomdeK'],[28,24,'KtHHGJooJmdeK'],
    [29,24,'KtHwgJozJmdeK'],[30,24,'KmtWgJooJmdeK'],
    [31,24,'KmtwTJozJmdeK'],[32,24,'KmJtTJozJmdeK'],
    [33,24,'KmJtTJoomdeK'],
    [34,24,'KmJJtJonmdeK'],[35,24,'KmJJtJonmdeK'],
    [36,24,'KmJJTtnmdeK'],[37,24,'KmmJTtPdeK'],[38,24,'KKmJttPqdeK'],
    [39,25,'KmtPtPqdeK'],[40,25,'KttBPttqqK'],
    [41,24,'KKtBPttPqqK'],[42,24,'KtPPttPPqqK'],[43,24,'KppPtqPPqK'],
    [44,25,'KppqqKRRrK'],[45,25,'KpppKFRRrrK'],[46,24,'KKppKFFRrrK'],
    [47,23,'KKpppKFRRrK'],[48,22,'KBPppKFRRrK'],
    [49,21,'KBBvppKFRRrK'],[50,22,'KBvppKKFRrK'],[51,23,'KKppqKKRrpK'],
    [52,25,'KKPppppK'],[53,26,'KqPpqpK'],[54,25,'KKBPppqK'],
    [55,24,'KBBvPPpqK'],[56,24,'KvBvPppqK'],[57,25,'KPPppqKK'],[58,25,'KK_____KK']]
arm_rows=[
    [26,33,'eK'],[27,33,'mJK'],[28,33,'JooeK'],[29,33,'JozdeK'],
    [30,33,'JozmdeK'],[31,34,'JozdeK'],[32,34,'JozmdK'],
    [33,34,'moJmdK'],[34,34,'mcCmdK'],[35,34,'KmcdeK'],
    [36,34,'KmcdeK'],[37,34,'KmcdeK'],[38,33,'KmcdK'],[39,33,'KmcdK'],
    [40,33,'KmcdeK'],[41,33,'KGGgK'],[42,33,'KGwgK'],[43,33,'KwwgK'],
    [44,33,'KllsK'],[45,33,'KlsaK'],[46,33,'KlsaK'],[47,33,'KlaK'],[48,34,'KK']]

def commands(rows):
    result={}
    for y,x0,row in rows:
        for dx,key in enumerate(row):
            p=x0+dx,y
            if key=='_':
                assert p in protected and source_im.getpixel(p)==(6,3,3,255)
                continue
            assert p in allowed,p
            result[p]=tuple(bytes.fromhex(palette[key][1:]))
    return result
head_changes=commands(head_rows)
head.update(head_changes)
core={**head,**commands(core_rows)}
arm=commands(arm_rows)
overlap_removed=sorted(set(core)&set(arm))
for p in arm:core.pop(p,None)
assert not set(core)&set(arm)
all_points={**core,**arm}
assert all(p in allowed for p in all_points)
assert all(y<=58 for x,y in all_points)
assert all(c in union for c in all_points.values())
new_color_ROIs=[{'surface':'new_front_collar_chest','rect_inclusive':[24,26,33,39]},
                {'surface':'new_front_shoulder_cap','rect_inclusive':[33,26,39,33]}]
new_colors=[]
for (x,y),color in all_points.items():
    if color not in source_palette:
        rois=[r['surface'] for r in new_color_ROIs if r['rect_inclusive'][0]<=x<=r['rect_inclusive'][2] and r['rect_inclusive'][1]<=y<=r['rect_inclusive'][3]]
        assert rois,((x,y),color,'new own idle colour outside planned surface')
        new_colors.append({'xy':[x,y],'RGBA':'#'+bytes(color).hex(),'surfaces':rois})
colors=set(all_points.values());names={c:'c_'+bytes(c).hex()[:6] for c in colors}
regions=[]
for y in sorted({p[1] for p in protected}):
    xs=sorted(x for x,py in protected if py==y);start=last=xs[0]
    for x in xs[1:]:
        if x>last+1:regions.append([start,y,last,y]);start=x
        last=x
    regions.append([start,y,last,y])
nodes={
    'literal_protected':{'layer':'body_core','at':[0,0],'draw':[{'op':'copy','part':'protected','method':'nearest'}]},
    'body_core':{'layer':'body_core','at':[0,0],'draw':[{'op':'pixels','pixels':[[x,y,names[c]] for (x,y),c in sorted(core.items())]}]},
    'near_arm':{'layer':'near_arm','at':[0,0],'draw':[{'op':'pixels','pixels':[[x,y,names[c]] for (x,y),c in sorted(arm.items())]}]}}
recipe={'job':{'canvas':[64,64],'frame_count':1,'durations_ms':[100],
    'views':[{'id':'west-b','offset':[0,0]}],'source_bookends_exact':False,'body_palette_exact':False,
    'body_prefix':'Body','require_clear_border':True,'overview_scale':6},
    'scene':{'palette':{name:'#'+bytes(c).hex() for c,name in names.items()},
        'layers':[{'id':'body_core','name':'Body - core'},{'id':'near_arm','name':'Body - near arm'}],
        'views':{'west-b':{'selections':{'protected':{'regions':regions}},'nodes':nodes}}}}
request={'argv':['draw','--recipe',json.dumps(recipe,separators=(',',':')),
    '--sources',json.dumps({'west-b':'data:image/png;base64,'+base64.b64encode(source.read_bytes()).decode()},separators=(',',':'))],
    'mode':'low','notes':'Root authorizes own W0 bridge poseB only after A04 source QA, max2 FREE native renders0AI/USD0. New real body turn: small head/front cheek/crown clusters, opening front collar/chest/diagonal leather, rounded shoulder/complete near arm aroundelbow36,35 andcuff35,42, opening waist/hips/boot projection. Own authored command geometry, no idle bitmap copy/transform. SourceW0eb11 literal protected2966+five soles, exact1130editable, canvas64/pivot32,60/registration0,1. Two complementary Body core/near_arm layers. body_palette_exactfalse EXPLICIT because new frontal surfaces use existing OWN idle olive colours absent W0side; strict independent guard uses pinnedW0/A04/idlepalette UNION and restricts every new colour to planned front collar/chest and shoulder cap ROIs. No globaltint/ arbitrarycolour/skinbootsrecolour, no source/current idle/run/dash change. Reject if looks like changing clothing rather than revealingfrontface.100ms statictransport, no timing/controller/coverage/publication approval.'}
all_source_points={p:source_im.getpixel(p) for p in allowed}
delta=[{'xy':list(p),'before_W0':'#'+bytes(all_source_points[p]).hex(),'after_planned':'#'+bytes(all_points.get(p,(0,0,0,0))).hex()}
    for p in sorted(allowed) if all_points.get(p,(0,0,0,0))!=all_source_points[p]]
source_refs=[{'path':p.relative_to(ROOT).as_posix(),'sha256':sha(p)} for p in own_images]
manual={'scope':'Prepared B own turn only, no source/artistic/timing/controller acceptance',
    'source_refs':source_refs,'head_inherited_from_own_A04_commands_then_explicit_cluster_edits':True,
    'head_rows_y_x0_symbols':head_rows,'core_rows_y_x0_symbols':core_rows,'near_arm_rows_y_x0_symbols':arm_rows,
    'palette':palette,'palette_union_guard_ROIs':new_color_ROIs,'new_idle_colour_coordinates':new_colors,
    'source_union_palette_RGBA_opaque':['#'+bytes(c).hex() for c in sorted(union) if c[3]],
    'core_removed_explicit_near_arm_coordinates':[list(p) for p in overlap_removed],
    'source_W0_planned_deltas':delta,'planned_changed_pixels':len(delta),
    'allowed_count':1130,'protected_count':2966,'five_literal_soles':pins,
    'canvas':[64,64],'pivot':[32,60],'registration_offset':[0,1],'scale_height':56,
    'new_colour_source_control':'Existing own idle front material colours only in explicitly listed surface ROIs. No global tint or palette bypass.',
    'service_body_palette_exact':False,'independent_union_palette_and_ROI_guard':True,
    'local_PNGs_written':0,'service_operations':0,'AI_included':0,'USD':0,
    'anatomy_approval':False,'timing_controller_approval':False,'publication':False}
for name,value in [('recipe_authored01.json',recipe),('request01.json',request),('manual_recipe01.json',manual)]:
    (HERE/name).write_text(json.dumps(value,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
assert all(sha(ROOT/r['path'])==r['sha256'] for r in source_refs)
preflight={'scope':'Only native command preparation, not actual rendered output or quality approval',
    'source_refs':source_refs,'request_sha256':sha(HERE/'request01.json'),'recipe_sha256':sha(HERE/'recipe_authored01.json'),
    'allowed':1130,'protected':2966,'sole_pins':5,'all_commands_in_mask':True,'core_arm_overlap':0,
    'all_opaque_colours_in_exact_pinned_own_union':True,'new_colour_ROI_count':len(new_colors),
    'all_new_colours_in_front_surface_ROIs':True,'planned_changed_pixels':len(delta),
    'core_opaque_commands':len(core),'near_arm_opaque_commands':len(arm),
    'native_render_count':0,'max_native_renders':2,'AI_included':0,'USD':0,'engine_calls':0,'game_PNGs_written':0}
(HERE/'source_preflight01.json').write_text(json.dumps(preflight,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print(json.dumps({k:preflight[k] for k in ['request_sha256','recipe_sha256','allowed','protected','sole_pins','core_arm_overlap','new_colour_ROI_count','all_new_colours_in_front_surface_ROIs','planned_changed_pixels','core_opaque_commands','near_arm_opaque_commands','native_render_count']}))
