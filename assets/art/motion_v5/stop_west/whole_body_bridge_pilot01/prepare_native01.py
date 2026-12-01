"""Compile an own pixel-authorship recipe; Workbench alone rasterizes the asset.

Pillow is used only to READ the frozen source and its palette. This script
does not create, resize, transform or save a sprite/image.
"""
from pathlib import Path
from PIL import Image
import base64,hashlib,json
HERE=Path(__file__).resolve().parent
PROJECT=next(p for p in HERE.parents if (p/'project.godot').is_file())
PLAN=HERE.parent/'whole_body_bridge_plan01'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def res(p):return 'res://'+p.relative_to(PROJECT).as_posix()
def save(p,v):
    t=json.dumps(v,indent=2,ensure_ascii=False)+'\n'
    if p.exists():assert p.read_text(encoding='utf-8')==t,p
    else:p.write_text(t,encoding='utf-8')
def runs(points):
    out=[]
    for y in sorted({p[1]for p in points}):
        xs=sorted(x for x,py in points if py==y);start=last=xs[0]
        for x in xs[1:]:
            if x>last+1:out.append([start,y,last,y]);start=x
            last=x
        out.append([start,y,last,y])
    return out
pre=json.loads((HERE/'source_preflight01.json').read_text(encoding='utf-8'))
for path,h in pre['source_and_plan_references'].items():assert sha(PROJECT/path)==h,path
proposal=json.loads((PLAN/'proposal.json').read_text(encoding='utf-8'))
allowed={(x,r['y'])for r in proposal['mask']['allowed_scanlines']for lo,hi in r['x_ranges_inclusive']for x in range(lo,hi+1)}
protected={(x,y)for y in range(64)for x in range(64)}-allowed
assert len(allowed)==1130 and len(protected)==2966
source=PROJECT/proposal['source']['path'];im=Image.open(source).convert('RGBA')
source_palette=set(im.get_flattened_data())
desired={p:im.getpixel(p)for p in allowed}
face_ref=HERE.parent/'bridge_w0_revision01/manual_recipe.json'
oldface=json.loads(face_ref.read_text(encoding='utf-8'))
# Reuse the own documented angular facial CLUSTER decisions as references,
# redrawn on literal W0. No image/head blit from retained or idle is used.
head_assignments=[]
for group in oldface['groups'][:3]:
    for x,y,key in group['pixels']:
        assert (x,y)in allowed
        color=tuple(bytes.fromhex(oldface['palette'][key][1:]));assert color in source_palette
        desired[x,y]=color
        head_assignments.append({'native':[x,y],'rgba':'#'+bytes(color).hex(),'cluster':group['id']})

# Own intermediate whole-body planes. Dots erase the previous allowed contour;
# underscores are protected literal sole pins, never an editable assignment.
# Rows are native pixel decisions, not a stretched/copied/rotated image.
palette={
    'K':'#060303ff','s':'#fac891ff','l':'#fdb77dff','a':'#e37a40ff',
    'W':'#fcf9f4ff','w':'#f9ecd5ff','G':'#d5b363ff','g':'#b9994cff',
    'C':'#127076ff','c':'#0a5459ff','m':'#1c4949ff','d':'#06414eff',
    'e':'#143337ff','f':'#1b3e3eff','t':'#5a2e20ff','T':'#331b15ff',
    'h':'#3d1e17ff','p':'#3d1e17ff','P':'#6c3620ff','q':'#25110dff',
    'B':'#844424ff','v':'#7c3c20ff','u':'#8f4824ff','r':'#533623ff',
    'R':'#624127ff','F':'#7e572eff'}
for color in palette.values():assert tuple(bytes.fromhex(color[1:]))in source_palette,color
body_rows=[
    [25,27,'KllsaheK'],
    [26,27,'KlsalWcdeK'],
    [27,27,'KWwlWeCcmdeK'],
    [28,26,'KtWwGmCCCmdeK'],
    [29,26,'KtWgmCCCmmCdeK'],
    [30,26,'KttgmCCmmCCdeK'],
    [31,26,'KttcmCCemCCdeK'],
    [32,26,'KTtcmCCemCCdeK'],
    [33,26,'KTtmcmdemCCdeK'],
    [34,26,'KqtmcmedmCCdeK'],
    [35,26,'KqtTcmddmCCdeK'],
    [36,26,'KalTcmKdmCCdeK'],
    [37,26,'KllTKmKemCCdeK'],
    [38,26,'KllTKcKemCCdeK'],
    [39,26,'KaltTtKefmCdeK'],
    [40,26,'KKttPtKefmmdeK'],
    [41,27,'KtBPttKGGGgK'],
    [42,27,'KtPPttKGGGgK'],
    [43,27,'KtpPtqKwwGgK'],
    [44,27,'KqtqqKKlllK'],
    [45,27,'KpPpqKslssK'],
    [46,26,'KKpppKslalK'],
    [47,24,'KKpppKRRrKllK'],
    [48,23,'KPpppKFRRrKKK'],
    [49,23,'KBvppKKFRRrK'],
    [50,24,'KuvppKKFRRrK'],
    [51,25,'KKqqKKRrppK'],
    [52,27,'KKPppppK'],
    [53,27,'KqPpqpK'],
    [54,26,'KKBPppqK'],
    [55,25,'KBBvPPpqK'],
    [56,25,'KvBvPppqK'],
    [57,26,'KPPppqKK'],
    [58,26,'K_____K'],
]
for p in allowed:
    if p[1]>=25:desired[p]=(0,0,0,0)
row_assignments=[]
for y,x0,row in body_rows:
    for offset,key in enumerate(row):
        p=x0+offset,y
        if key=='_':
            assert p in protected and im.getpixel(p)==(6,3,3,255)
            continue
        assert p in allowed,(p,'outside literal1130 envelope')
        color=(0,0,0,0)if key=='.'else tuple(bytes.fromhex(palette[key][1:]))
        desired[p]=color;row_assignments.append({'native':list(p),'rgba':'#'+bytes(color).hex()})
assert all(y<=58 for (x,y),c in desired.items()if c[3])
changed=[{'native':list(p),'before':'#'+bytes(im.getpixel(p)).hex(),'after':'#'+bytes(c).hex()}
    for p,c in sorted(desired.items())if c!=im.getpixel(p)]
assert changed and all(tuple(d['native'])in allowed for d in changed)
colors={c for c in desired.values()if c[3]}
color_names={c:'c_'+bytes(c).hex()[:6]for c in colors}
scene_palette={name:'#'+bytes(c).hex()for c,name in color_names.items()}
pixels=[[x,y,color_names[c]]for (x,y),c in sorted(desired.items())if c[3]]
recipe={'job':{'canvas':[64,64],'frame_count':1,'durations_ms':[100],
    'views':[{'id':'south','offset':[0,0]}],'source_bookends_exact':False,
    'body_palette_exact':True,'require_clear_border':True,'overview_scale':6},
    'scene':{'palette':scene_palette,'layers':[
        {'id':'protected','name':'Literal protected complement2966 and five source sole pixels'},
        {'id':'authored','name':'Own whole-body angular bridge inside exact1130 envelope'}],
    'views':{'south':{'selections':{'protected':{'regions':runs(protected)},'editable':{'regions':runs(allowed)}},
        'nodes':{'literal_protected':{'layer':'protected','at':[0,0],'draw':[{'op':'copy','part':'protected','method':'nearest'}]},
                 'whole_body_bridge':{'layer':'authored','at':[0,0],'draw':[{'op':'pixels','pixels':pixels}]}}}}}}
manual={'scope':'Single own intermediate whole-body W0 turn, no timing. New shoulder/chest/arm/cuff/hip/knee/boots; no head pasted over a fixed core.',
    'source':proposal['source'],'reference_images_not_blitted':proposal['references'],
    'head_reference_manual_cluster_source':res(face_ref),'head_reference_manual_cluster_sha256':sha(face_ref),
    'head_pixel_assignments':head_assignments,'own_body_palette':palette,'own_body_rows_y_x0_symbols':body_rows,
    'body_row_opaque_assignments':row_assignments,'allowed_all_desired_RGBA':[
        {'native':list(p),'rgba':'#'+bytes(c).hex()}for p,c in sorted(desired.items())],
    'source_delta':changed,'changed_pixels':len(changed),'protected_changed':0,
    'identity_intention':'Original W0 crown/tufos retained; own prior facial angular cluster decisions redrawn. Current idle remains only target/reference, no copied idle geometry.',
    'anatomy_intention':{
        'neck_shoulders':'New connected neck and oblique collar; broaden chest/near shoulder toward current idle angle without stature change.',
        'arm_cuff':'Whole near sleeve turns toward right/front, continuous elbow to cuff41..43 and palm44..47. Far arm remains a narrow, shaded edge rather than an assumed socket.',
        'strap_satchel':'Oblique front strap meets a connected small leather hip mass, not detached from torso.',
        'hip_knees_boots':'Pelvis turns with chest; far boot opens left moderately and near ankle/toe contours rotate around the five literal ground pins; no source/global bitmap move.'},
    'protected_literal_pins':proposal['literal_nearsole_patch'],'canvas':[64,64],'pivot':[32,60],
    'registration_offset':[0,1],'scale_height':56,'duration':'not proposed;100ms in export is static transport only',
    'no_local_raster_asset_written':True,'native_anatomy_not_yet_approved':True,'AI_included':0,'USD':0}
save(HERE/'manual_recipe01.json',manual);save(HERE/'recipe_authored01.json',recipe)
request={'argv':['draw','--recipe',json.dumps(recipe,separators=(',',':')),
    '--sources',json.dumps({'south':'data:image/png;base64,'+base64.b64encode(source.read_bytes()).decode()},separators=(',',':'))],
    'mode':'low','notes':'User wants polished fluid eight-direction player motion. Root authorizes ONE whole-body W0 intermediate turning toward existing idle, FREE exact Workbench only0AI/US$0, max6ops/no art retry. Explicit original manual pixel clusters inside frozen1130mask: neck/shoulders/chest/strap, complete near arm/cuff/palm, pelvis/knee/boot orientation; original crown identity and five ground soles preserved. Copy all2966protected source RGBA unchanged including transparency, no opacity belowy58; canvas64/pivot32,60/registration0,1 is unchanged. Do not transform/scale/mirror bitmap, alter idle/dash or infer timing/W4/controller. Static100ms export is transport metadata only. Source/recipe manual decisions exact, independent native QA before integration.'}
save(HERE/'executed_request01.json',request)
ledger=json.loads((HERE/'ledger.json').read_text(encoding='utf-8'));assert ledger['operations_used']==0 and ledger['candidates_sent']==0
ledger['prepared_request']={'path':res(HERE/'executed_request01.json'),'sha256':sha(HERE/'executed_request01.json')}
ledger['manual_recipe']={'path':res(HERE/'manual_recipe01.json'),'sha256':sha(HERE/'manual_recipe01.json')}
ledger['recipe']={'path':res(HERE/'recipe_authored01.json'),'sha256':sha(HERE/'recipe_authored01.json')}
ledger['stage']='one_frozen_native_authoring_recipe_prepared_before_draw'
(HERE/'ledger.json').write_text(json.dumps(ledger,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
print(json.dumps({'manual_recipe_sha256':sha(HERE/'manual_recipe01.json'),'recipe_sha256':sha(HERE/'recipe_authored01.json'),
    'request_sha256':sha(HERE/'executed_request01.json'),'planned_changes':len(changed),'authored_allowed_opaque':len(pixels),
    'protected_RGBA':2966,'literal_soles':5,'candidate_sent':False,'new_operations':0,'AI':0,'USD':0}))
