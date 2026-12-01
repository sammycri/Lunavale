"""Exact edit-permission PROPOSAL and diagnostic overlays; never paints a sprite."""
from pathlib import Path
import json,hashlib,shutil
from PIL import Image,ImageDraw,ImageFont
HERE=Path(__file__).resolve().parent;ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
assert not (HERE/'mask_contract.json').exists(),'Preserve proposed mask iterations'
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
dump=lambda name,data:(HERE/name).write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
sources={'W0':'assets/art/motion_v3/hero/walk/left/00.png','idle':'assets/art/motion_v3/hero/idle/left/00.png','W4_comparison_only':'assets/art/motion_v3/hero/walk/left/04.png'}
before={name:sha(ROOT/p) for name,p in sources.items()}
refs=HERE/'references';refs.mkdir(exist_ok=True)
for name,p in sources.items():shutil.copyfile(ROOT/p,refs/(name+'.png'))
source=Image.open(ROOT/sources['W0']).convert('RGBA');idle=Image.open(ROOT/sources['idle']).convert('RGBA')
# Manual, inclusive scanlines. Not rectangle authorization, RGB inference or
# automatic alpha dilation. Empty permitted pixels only allow future silhouette.
head={4:[29,34],5:[27,36],6:[24,38],7:[22,39],8:[21,40],9:[19,41],10:[19,42],11:[19,42],12:[19,42],13:[19,42],14:[19,42],15:[20,42],16:[20,42],17:[20,42],18:[20,41],19:[20,41],20:[21,40],21:[22,39],22:[23,38],23:[24,37],24:[25,36]}
neck={25:[26,37],26:[27,38],27:[27,39],28:[26,39],29:[26,39]}
upper={30:[26,39],31:[26,40],32:[26,40],33:[32,39],34:[32,39],35:[32,39]}
chest={y:[32,35] for y in range(36,41)}
parts={'head_hair_face_ear':head,'neck_collar_shoulder_insertion':neck,'upper_chest_strap_upper_sleeve':upper,'central_chest_seam_only':chest}
colors={'head_hair_face_ear':'#df8449','neck_collar_shoulder_insertion':'#d4b035','upper_chest_strap_upper_sleeve':'#579c63','central_chest_seam_only':'#328d9a'}
partsets={k:{(x,y) for y,(a,b) in spans.items() for x in range(a,b+1)} for k,spans in parts.items()}
allowed=set().union(*partsets.values());allpixels={(x,y) for y in range(64) for x in range(64)};protected=allpixels-allowed
assert sum(map(len,partsets.values()))==len(allowed)
protected_named={
 'front_skin_cuff_and_uncertain_lower_strip':{(x,y) for y in range(33,41) for x in range(26,32)},
 'lower_near_forearm_connection':{(x,y) for y in range(36,41) for x in range(36,40)},
 'all_y41_to63_hands_cuffs_hip_legs_boots_and_empty_exterior':{(x,y) for y in range(41,64) for x in range(64)},
 'top_margin_y0_to3':{(x,y) for y in range(4) for x in range(64)}}
assert all(not (p&allowed) for p in protected_named.values())
def spans_for(points):
    out=[]
    for y in range(64):
        xs=sorted(x for x,yy in points if yy==y)
        if not xs:continue
        a=b=xs[0]
        for x in xs[1:]:
            if x==b+1:b=x
            else:out.append({'y':y,'x_inclusive':[a,b]});a=b=x
        out.append({'y':y,'x_inclusive':[a,b]})
    return out
palette=sorted(set(source.get_flattened_data())|set(idle.get_flattened_data()))
contract={'status':'EXACT MASK PROPOSAL ONLY — NO PAINTING AUTHORIZED','scope':'One W0 partial profile→3/4 bridge, not W4, other entries, controller, cadence or normal idle',
    'source':{'path':sources['W0'],'sha256':before['W0'],'canvas':[64,64],'rect':[0,0,64,64],'pivot':[32,60],'registration_offset':[0,1],'scale_height':56,'reference_copy':'references/W0.png'},
    'reference_idle':{'path':sources['idle'],'sha256':before['idle'],'registration_offset':[0,0],'read_only':True,'reference_copy':'references/idle.png'},
    'comparison_W4':{'path':sources['W4_comparison_only'],'sha256':before['W4_comparison_only'],'registration_offset':[0,2],'read_only':True,'not_a_shared_base':True},
    'coordinate_convention':'Native W0 x,y integer pixel positions; all ranges inclusive. Registration is metadata and is never baked, removed or adjusted.',
    'allowed_regions':[{'id':k,'diagnostic_color':colors[k],'scanlines':spans_for(v),'pixels':len(v)} for k,v in partsets.items()],
    'allowed_pixels':[[x,y] for x,y in sorted(allowed,key=lambda p:(p[1],p[0]))],
    'allowed_pixel_count':len(allowed),'allowed_currently_opaque':sum(source.getpixel(p)[3]>0 for p in allowed),
    'allowed_currently_transparent':sum(source.getpixel(p)[3]==0 for p in allowed),
    'protected_scanlines_exact_complement':spans_for(protected),'protected_pixel_count':len(protected),
    'protected_named_regions':[{'id':k,'scanlines':spans_for(v),'pixels':len(v)} for k,v in protected_named.items()],
    'protected_current_RGBA_sha256':hashlib.sha256(bytes(v for p in sorted(protected,key=lambda p:(p[1],p[0])) for v in source.getpixel(p))).hexdigest(),
    'palette_reference_RGBA_union_W0_idle':palette,'future_rule':'If painting is later authorized: only allowed pixels may change RGBA, including alpha. All complement bytes exact, even RGB under transparent alpha. No output is authored now.',
    'hand_metadata_is_not_measured_palm':True,'protected_limb_feature_caveat':'Front skin/cuff strip aroundx28,y34..37 is protected by manual pixel location; do not infer every brown pixel is strap or use default hand24,42 as measured palm.',
    'normal_source_idle_metadata_runtime_or_approved_packet_edits':False,'new_game_pixels':0,'jobs':0,'included_cost':0,'USD':0,'Workbench_Godot_GPU':False}
dump('mask_contract.json',contract)
dump('allowed_source_RGBA.json',[{'xy':[x,y],'RGBA':source.getpixel((x,y))} for x,y in sorted(allowed,key=lambda p:(p[1],p[0]))])
# Whole source copies remain literal. Mask maps below are diagnostic documents,
# covered by .gdignore; not an edited pose or a texture to publish.
mask=Image.new('RGB',(64,64),'#27342e')
for name,points in partsets.items():
    rgb=tuple(int(colors[name][i:i+2],16) for i in (1,3,5))
    for p in points:mask.putpixel(p,rgb)
mask.resize((640,640),Image.Resampling.NEAREST).save(HERE/'permission_map_diagnostic_10x.png')
base=Image.new('RGBA',(64,64),'#e5deca');base.alpha_composite(source);overlay=Image.new('RGBA',(64,64),(0,0,0,0))
for name,points in partsets.items():
    rgb=tuple(int(colors[name][i:i+2],16) for i in (1,3,5))
    for p in points:overlay.putpixel(p,(*rgb,90))
base=Image.alpha_composite(base,overlay).convert('RGB').resize((640,640),Image.Resampling.NEAREST)
board=Image.new('RGB',(1040,720),'#f4f0df');board.paste(base,(20,52));draw=ImageDraw.Draw(board)
font=ImageFont.truetype('C:/Windows/Fonts/arial.ttf',16);small=ImageFont.truetype('C:/Windows/Fonts/arial.ttf',14)
draw.text((16,12),'DIAGNÓSTICO DE PERMISSÃO — NÃO É POSE EDITADA / NÃO AUTORIZA PINTURA',font=font,fill='#23302a')
for i,(name,points) in enumerate(partsets.items()):
    yy=85+i*80;draw.rectangle((690,yy,710,yy+20),fill=colors[name]);draw.text((720,yy),name.replace('_',' '),font=small,fill='#23302a');draw.text((720,yy+25),str(len(points))+' pixels permitidos propostos',font=small,fill='#23302a')
for j,line in enumerate(['W0 literal64×64; pivô32,60; registro0,1.', 'Tudo fora das scanlines permanece RGBA exato.', 'Protegidos: mãos/cuffs e faixa frontal33..40;', 'antebraço baixo36..40; todas as linhas41..63.', 'Transparência dentro da máscara é só envelope,', 'não permissão para preencher toda a região.', 'Nenhum Workbench, sprite ou controlador.']):draw.text((690,430+j*29),line,font=small,fill='#23302a')
board.save(HERE/'W0_permission_overlay_diagnostic.png')
# References positioned by original metadata, not recentered to face/feet.
refsboard=Image.new('RGB',(96*3,112),'#1b3029');draw=ImageDraw.Draw(refsboard)
for i,(name,reg) in enumerate([('W0',1),('idle',0),('W4_comparison_only',2)]):
    im=Image.open(refs/(name+'.png')).convert('RGBA');refsboard.paste(im,(i*96+48-32,101-60+reg),im)
    draw.text((i*96+2,2),['W0 reg0,1','idle reg0,0','W4 reg0,2'][i],fill='#ead7a8');draw.line((i*96+2,101,(i+1)*96-3,101),fill='#426049')
refsboard.save(HERE/'literal_registered_references_1x.png');refsboard.resize((refsboard.width*3,refsboard.height*3),Image.Resampling.NEAREST).save(HERE/'literal_registered_references_3x.png')
after={name:sha(ROOT/p) for name,p in sources.items()};assert before==after
dump('source_preservation.json',{'scope':'literal image-reference byte stability only; no runtime/import baseline','before':before,'after':after,'reference_copies_exact':all(sha(refs/(name+'.png'))==h for name,h in before.items()),'source_game_pixels_changed':False})
print(json.dumps({'allowed':len(allowed),'allowed_opaque':contract['allowed_currently_opaque'],'allowed_transparent':contract['allowed_currently_transparent'],'protected':len(protected),'new_game_pixels':0}))
