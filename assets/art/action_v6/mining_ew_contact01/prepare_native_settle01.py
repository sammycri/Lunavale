"""Own source-coordinate/palette authorship plan. No PNG writes, raster resizing or engine."""
from pathlib import Path
from PIL import Image
import base64,hashlib,json
ROOT=Path(__file__).resolve().parent;PROJECT=ROOT.parents[3]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def res(p):return 'res://'+p.relative_to(PROJECT).as_posix()
def save(p,v):
    p.parent.mkdir(parents=True,exist_ok=True)
    if p.exists():assert json.loads(p.read_text(encoding='utf-8'))==v,p
    else:p.write_text(json.dumps(v,indent=2)+'\n',encoding='utf-8')
def regions(points):
    result=[]
    for y in sorted({p[1]for p in points}):
        xs=sorted(p[0]for p in points if p[1]==y);start=last=xs[0]
        for x in xs[1:]:
            if x!=last+1:result.append([start,y,last,y]);start=x
            last=x
        result.append([start,y,last,y])
    return result
profile_path=PROJECT/'assets/art/action_v6/mining_tile_contact01/profile_pending02.json'
profile=json.loads(profile_path.read_text(encoding='utf-8'));assert sha(profile_path)=='a07158b4d2f99616b7927813706bf73de323761fd7fb76954c3c311a55594241'
entries=[]
for direction,rawpath,inspectid in [('right','assets/art/action_v6/mining_east_pilot01/raw02/03.png','60efe1aa-9f4e-46df-ba5a-344e665a1b81'),('left','assets/art/action_v6/mining_family01/body/left/raw01/03.png','a94ec720-e6f4-4b5a-8532-246db0a9897e')]:
    folder=ROOT/'body'/direction/'settle03';folder.mkdir(parents=True,exist_ok=True)
    raw=PROJECT/rawpath;im=Image.open(raw).convert('RGBA');assert im.size==(64,64)
    frame=profile['directions'][direction]['clip']['frames'][3]
    base=Image.open(PROJECT/frame['layers'][0]['path'][6:]).convert('RGBA')
    hand=Image.open(PROJECT/frame['layers'][1]['path'][6:]).convert('RGBA')
    visible={(x,y)for y in range(64)for x in range(64)if im.getpixel((x,y))[3]}
    orphan={(58,35)}if direction=='left'else set()
    current=visible-orphan
    # Read and reconcile the real current bodypartitions, not just the AIraw.
    for y in range(64):
        for x in range(64):
            b=base.getpixel((192+x,y));h=hand.getpixel((192+x,y));c=h if h[3]else b
            assert c==(im.getpixel((x,y))if(x,y)in current else(0,0,0,0))
    distal={(x,y)for x,y in current if hand.getpixel((192+x,y))[3]}
    head={(x,y)for x,y in current if y<=33}
    assert not head&distal
    bag=set()
    if direction=='left':
        for y,lo,hi in [(47,33,41),(48,33,40),(49,34,40),(50,35,39)]:bag.update((x,y)for x in range(lo,hi+1)if(x,y)in current)
    upper={(x,y)for x,y in current if 34<=y<=46 or(x,y)in bag}-distal
    fixed=current-distal-head-upper
    assert current==distal|head|upper|fixed
    # Forearms move one pixel farther than shoulders. Author a single palette
    # bridge from the actual proximal shoulder/cuff pixel, not added finger skin.
    joins=[]
    for x in sorted({p[0]for p in distal}):
        y=min(py for px,py in distal if px==x);above=(x,y-1)
        if above in head|upper:
            c=im.getpixel(above)
            joins.append({'destination':[x,y+1],'rgba':'#'+bytes(c).hex(),'source_proximal_pixel':list(above),'source_distal_first_pixel':[x,y],'purpose':'Onepixel proximal sleeve/elbowbridge reconnects upperarm+1 to actual cuff/palm+2; no repainted face/finger or hidden invented palm.'})
    palette={'c_'+bytes(c).hex()[:6]:'#'+bytes(c).hex()[:6]for c in set(im.get_flattened_data())if c[3]}
    selections={}
    if orphan:selections['historical_stray_omitted']={'regions':regions(orphan)}
    for name,points in [('forearms',distal),('head',head),('upper_body',upper),('fixed_lower_body',fixed)]:selections[name]={'regions':regions(points)}
    nodes={
        'head':{'layer':'upper','at':[0,1],'draw':[{'op':'copy','part':'head','method':'nearest'}]},
        'upper_body':{'layer':'upper','at':[0,1],'draw':[{'op':'copy','part':'upper_body','method':'nearest'}]},
        'fixed_lower_body':{'layer':'legs','at':[0,0],'draw':[{'op':'copy','part':'fixed_lower_body','method':'nearest'}]},
        'proximal_bridges':{'layer':'joins','at':[0,0],'draw':[{'op':'pixels','pixels':[[p['destination'][0],p['destination'][1],'c_'+p['rgba'][1:7]]for p in joins]}]},
        'forearms':{'layer':'forearms','at':[0,2],'draw':[{'op':'copy','part':'forearms','method':'nearest'}]}}
    recipe={'job':{'canvas':[64,64],'frame_count':1,'durations_ms':[100],'views':[{'id':'south','offset':[0,0],'protected_regions':[{'name':'literalGroundFeet','region':[0,54,63,63],'mode':'source_pixels'}]}],'source_bookends_exact':False,'body_palette_exact':True,'require_clear_border':True,'overview_scale':6},'scene':{'palette':palette,'layers':[{'id':'upper','name':'Body - head and upperbody settle onepixel'},{'id':'legs','name':'Body - literal existing lowerbody and exposedfeet'},{'id':'joins','name':'Body - authored proximal sleeve and elbowjoins'},{'id':'forearms','name':'Body - actual forearms cuffs and palms settle twopixels'}],'views':{'south':{'selections':selections,'nodes':nodes}}}}
    source_ref='data:image/png;base64,'+base64.b64encode(raw.read_bytes()).decode()
    req={'argv':['draw','--recipe',json.dumps(recipe,separators=(',',':')),'--sources',json.dumps({'south':source_ref},separators=(',',':'))],'mode':'low','notes':'Rootauthorized original newK3 '+direction+'settle,free exact0AI/$0. ExistingownoldK3actualbody: rigidhead/hair/face+1Y, wholeupperbody/shoulders+1Y, realforearms/cuffs/palms+2Y, literalfeet lowerbody. Nativeonepixelproximalbridges use actualownpalette and sourceadjacent cloth, keep chainconnected. Not wholebodytranslation, no bakedtool or targetfitting. Wpreviousapprovedorphan58,35 remainsomitted. Need independentnativeanatomyQA beforepartition/runtime.','authorization':'ROOT_QA_STATIC_EW01_FREE_ORIGINAL_NEW_K3','AI_included':0,'usd':0}
    contacts={'right':{'primary':[36,40],'secondary':[44,40]},'left':{'primary':[28,41],'secondary':[20,41]}}[direction]
    palms={role:{'native':[q[0],q[1]+2],'source_native':q,'source_rgba':'#'+bytes(im.getpixel(tuple(q))).hex(),'source_pixel_in_actual_forearm':tuple(q)in distal}for role,q in contacts.items()}
    assert all(p['source_pixel_in_actual_forearm']for p in palms.values())
    masks={'source':{'path':res(raw),'sha256':sha(raw),'current_body_layers':frame['layers'],'source_matches_current_body_except_previously_omitted_stray':True,'current_visible_pixels':len(current)},'direction':direction,'native_canvas':[64,64],'pivot':[32,60],'registration':[0,0],'profile_scale_height':56,'part_regions':selections,'parts':[{'name':name,'source_opaque_pixels':len(points),'native_delta':delta}for name,points,delta in [('head',head,[0,1]),('upper_body',upper,[0,1]),('fixed_lower_body',fixed,[0,0]),('forearms',distal,[0,2])]],'historical_excluded_pixels':list(map(list,orphan)),'whole_bag_lower_extension':list(map(list,sorted(bag))),'bag_note':'Wsatchel/brownback assembly moves withwholeupperbody throughoriginalrow50; fixedlegsrenderinfront when compressedonepixel, no detachedupperhook. Eviewhasnoextrasatchelmask.','new_proximal_palette_bridges':joins,'protected_face_hair':'Allvisible source pixels y<=33 copied rigid+1. No face/hair redraw or recolor.','protected_ground_feet_region_inclusive':[0,54,63,63],'new_palm_targets_provisional_until_actualPNG':palms,'wholebody_translation':False,'tool_pixels_present':False,'review_risks':['Inspect full shoulders/neck/waist, not merely sockets','Proximal onepixel sleeve/elbowbridges cannot become skinlumps or blackcuts','Wsatchel/legcompression may occlude its lowerborder naturally; inspect continuity and no hook','Actualfeet/sourcepivot fixed; natural overlap must not amputate arm','Need fivebodykeys distinct and currentK1->newK2->newK3->K4->idle afternativeQA'],'AI_included':0,'usd':0}
    save(folder/'recipe_authored01.json',recipe);save(folder/'executed_request01.json',req);save(folder/'anatomy_masks01.json',masks)
    save(folder/'inspect_source_request01.json',{'argv':['inspect',source_ref,'--region','0,0,63,63','--scale','8'],'mode':'low','read_only':True,'AI':0,'usd':0})
    entries.append({'direction':direction,'folder':res(folder),'source':res(raw),'source_sha256':sha(raw),'request':res(folder/'executed_request01.json'),'request_sha256':sha(folder/'executed_request01.json'),'recipe':res(folder/'recipe_authored01.json'),'recipe_sha256':sha(folder/'recipe_authored01.json'),'mask':res(folder/'anatomy_masks01.json'),'mask_sha256':sha(folder/'anatomy_masks01.json'),'forearm_pixels':len(distal),'proximal_bridge_pixels':len(joins),'head_pixels':len(head),'fixed_lower_pixels':len(fixed),'inspect_id':inspectid,'inspect_request':res(folder/'inspect_source_request01.json'),'inspect_receipt':res(folder/'inspect_source_receipt01.json'),'inspect_receipt_sha256':sha(folder/'inspect_source_receipt01.json')})
ledger={'scope':'Rootauthorized original newK3E/W only, after12staticcandidates independentQA; K2existingoldK3body E90/Wliteral metadata handledbyintegration. No oldsource/profile/tool/timing/tile/publicationchange.','stage':'exact_native_recipes_prepared_draws_not_sent','included_AI_limit':0,'included_AI_spent':0,'usd_limit':0,'usd_spent':0,'paid_fallback':False,'historical_profile':{'path':res(profile_path),'sha256':sha(profile_path)},'operations':[{'kind':'readonly_source_inspect','direction':e['direction'],'id':e['inspect_id'],'request':e['inspect_request'],'receipt':e['inspect_receipt'],'receipt_sha256':e['inspect_receipt_sha256'],'AI':0,'usd':0}for e in entries],'prepared_draws':entries,'native_anatomy_or_newpalms_not_yet_approved':True}
save(ROOT/'ledger.json',ledger)
print(json.dumps({'ledger_sha256':sha(ROOT/'ledger.json'),'prepared':entries,'submitted_draws':0,'AI':0,'usd':0}))
