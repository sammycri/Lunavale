"""Read actual catalog overlays and annotate literal source views, not joints/masks/art."""
from pathlib import Path
from copy import deepcopy
import hashlib,json,shutil
import numpy as np
from PIL import Image,ImageDraw,ImageFont

HERE=Path(__file__).resolve().parent;ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
dump=lambda name,data:(HERE/name).write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
paths=['assets/art/motion_v3/catalog.json','assets/art/motion_v3/actions.json','assets/art/motion_v4/catalog.json','assets/art/motion_v5/catalog.json']
watch=paths+['scripts/actor_motion_catalog.gd','assets/art/motion_v5/directions/west/candidate_controller.json']
before={p:sha(ROOT/p) for p in watch};actors={};owners={}
for path in paths:
    for id,addition in json.loads((ROOT/path).read_text(encoding='utf-8-sig')).get('actors',{}).items():
        if id not in actors:actors[id]=deepcopy(addition)
        for state,views in addition.get('states',{}).items():
            for direction,clip in views.items():
                actors[id].setdefault('states',{}).setdefault(state,{})[direction]=deepcopy(clip)
                owners[(id,state,direction)]=path
hero=actors['hero'];records=[];images={};clips=[]
selections=[('idle','left'),('walk','left'),('run','left'),('dash','left'),('idle','down_left')]
contact=Image.new('RGBA',(768,640),(34,41,45,255));draw=ImageDraw.Draw(contact)
for row,(state,direction) in enumerate(selections):
    clip=hero['states'][state][direction]
    clips.append(dict(state=state,direction=direction,owner=owners[('hero',state,direction)],clip=clip))
    for i,frame in enumerate(clip['frames']):
        path=frame.get('path',clip.get('path'));source=ROOT/path.removeprefix('res://');r=frame.get('rect',[0,0,64,64]);full=Image.open(source).convert('RGBA')
        assert r[0]>=0 and r[1]>=0 and r[0]+r[2]<=full.width and r[1]+r[3]<=full.height
        image=full.crop((r[0],r[1],r[0]+r[2],r[1]+r[3]));reg=frame.get('registration_offset',[0,0]);pivot=frame.get('pivot',hero['pivot'])
        key=(state,direction,i);images[key]=image
        record=dict(state=state,direction=direction,index=i,owner=owners[('hero',state,direction)],path=path.removeprefix('res://'),sha256=sha(source),source_canvas=list(full.size),rect=r,registration=reg,pivot=pivot,frame_literal=frame)
        records.append(record)
        x=i*96;y=row*128;contact.alpha_composite(image,(int(x+48-pivot[0]+reg[0]),int(y+112-pivot[1]+reg[1])))
        draw.text((x+2,y+2),f'{state} {direction} {i}',fill='white');draw.text((x+2,y+16),f'reg{reg}',fill=(200,210,210))
contact.save(HERE/'sources_normal_native_1x.png');contact.resize((2304,1920),Image.Resampling.NEAREST).save(HERE/'sources_normal_native_3x.png')
dump('source_records.json',records)

selected=[('idle','left',0),('walk','left',0),('walk','left',2),('run','left',0),('dash','left',5),('idle','down_left',0)]
marks={
    ('idle','left',0):dict(O=[34,29],P=[36,35],D=[26,31],C=[35,42],A=[27,34],F1=[29,57],F2=[24,49],far='occluded_not_a_measured_joint'),
    ('walk','left',0):dict(O=[34,29],P=[34,35],D=[28,31],C=[34,43],A=[28,33],F1=[29,57],F2=[24,49],far='occluded_not_a_measured_joint'),
    ('walk','left',2):dict(O=[34,29],P=[36,35],D=[27,31],C=[35,42],A=[27,34],F1=[28,55],F2=[39,51],far='partially_hidden_no_separate_palm_proven'),
    ('run','left',0):dict(O=[34,29],P=[39,33],D=[25,32],C=[42,35],A=[30,34],F1=[39,56],F2=[31,49],far='candidate_front_fist_cluster_depth_inferred_not_socket'),
    ('dash','left',5):dict(O=[34,29],P=[36,35],D=[26,31],C=[35,42],A=[27,34],F1=[29,57],F2=[24,49],far='same_visible_idle_pixels_far_chain_hidden'),
    ('idle','down_left',0):dict(O=[37,29],P=[40,36],D=[24,35],C=[42,41],A=[32,38],F1=[36,57],F2=[26,52],far='both_sleeve_wrist_regions_visible_depth_still_inferred')
}
colors=dict(O=(255,118,211),P=(90,219,255),D=(255,219,104),C=(126,239,152),A=(255,166,96),F1=(162,174,255),F2=(162,174,255))
labels=dict(O='O? ombro inferido',P='P? manga proxima',D='D? distante / oculto',C='C cuff visivel',A='A faixa/alca',F1='F1 bota',F2='F2 bota')
positions=dict(O=(8,74),P=(334,208),D=(8,132),C=(334,298),A=(8,244),F1=(8,480),F2=(334,478))
font=ImageFont.truetype('C:/Windows/Fonts/arial.ttf',14)
plain=Image.new('RGB',(1536,1160),(30,37,41));annotated=plain.copy();annotations=[]
for i,key in enumerate(selected):
    record=next(x for x in records if (x['state'],x['direction'],x['index'])==key);im=images[key];reg=record['registration']
    panel=Image.new('RGBA',(64,68));panel.alpha_composite(im,(int(reg[0]),int(reg[1])));scaled=panel.resize((512,544),Image.Resampling.NEAREST)
    x=(i%3)*512;y=(i//3)*580
    for board in [plain,annotated]:
        board.paste(scaled,(x,y+36),scaled);d=ImageDraw.Draw(board)
        d.text((x+8,y+3),f'{key[0]}/{key[1]} frame{key[2]} reg{reg}',font=font,fill='white')
        d.text((x+8,y+19),f'rect literal {record["rect"]}; escala 8x',font=font,fill=(195,205,210))
    d=ImageDraw.Draw(annotated);points=[]
    for label,position in marks[key].items():
        if label=='far':continue
        px=x+(position[0]+reg[0])*8+4;py=y+36+(position[1]+reg[1])*8+4
        tx=x+positions[label][0];ty=y+positions[label][1]
        d.line((tx+4,ty+15,px,py),fill=colors[label],width=1);d.ellipse((px-3,py-3,px+3,py+3),outline=colors[label],width=1);d.text((tx,ty),labels[label],font=font,fill=colors[label])
        points.append(dict(label=label,native_crop_xy=position,literal_rgba=list(im.getpixel(tuple(position))),interpretation=labels[label],not_a_joint_socket_or_edit_permission=True))
    annotations.append(dict(state=key[0],direction=key[1],index=key[2],rect_applied=record['rect'],far_arm_limit=marks[key]['far'],points=points))

old=HERE/'selected_literal_8x.png'
if old.exists() and not (HERE/'initial_selection_INVALID_dash_rect_omitted.png').exists():shutil.copyfile(old,HERE/'initial_selection_INVALID_dash_rect_omitted.png')
plain.save(HERE/'selected_literal_8x.png');annotated.save(HERE/'annotated_projection_8x.png')
dump('annotations.json',dict(scope='Diagnostic pointers only, not authoring masks. O/P/D depth and shoulders are anatomical inferences; C/A are visible region labels, not guaranteed joint centres. F labels opaque boot ends, not measured ground load. No anatomical left/right certainty from a single occluded cluster.',views=annotations,invalid_initial_diagram='initial_selection_INVALID_dash_rect_omitted.png omitted y10 crop on the84px-high dash source; corrected in final boards. Never used as final geometry.'))
idle=np.array(images[('idle','left',0)]);last=np.array(images[('dash','left',5)]);union=(idle[:,:,3]>0)|(last[:,:,3]>0);diff=np.any(idle!=last,axis=2)
result=dict(alpha_equal=bool(np.array_equal(idle[:,:,3],last[:,:,3])),visible_RGBA_difference=int((diff&union).sum()),transparent_RGB_difference=int((diff&~union).sum()),PNG_bytes_equal=False,dash_source=next(x for x in records if (x['state'],x['direction'],x['index'])==('dash','left',5)),idle_source=records[0],dependency='Normal dash west terminal source00 literal crop reproduces the current idle visible pixels. Replacing base idle requires deliberate bookend/recovery review; not just catalog repointing.')
assert result['alpha_equal'] and result['visible_RGBA_difference']==0
dump('dash_idle_dependency.json',result)
after={p:sha(ROOT/p) for p in watch};assert before==after
assert all(sha(ROOT/r['path'])==r['sha256'] for r in records)
dump('resolved_source_observation.json',dict(scope='CPU read only: real v3/actions/v4/v5 whole state/direction overlay resolution, no Godot or active runtime test.',actor={k:v for k,v in hero.items() if k!='states'},clips=clips,watched_before=before,watched_after=after,source_records=24,sources_exact_at_read_end=True))
print(json.dumps(dict(clips=[dict(state=x['state'],direction=x['direction'],owner=x['owner'],frames=len(x['clip']['frames'])) for x in clips],dash_idle_visible_equal=result['visible_RGBA_difference']==0,source_records=len(records)),indent=2))
