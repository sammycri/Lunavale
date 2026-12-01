"""Define one proposed editing envelope and a labelled diagnostic; no sprite writer."""
from pathlib import Path
import json,hashlib
from PIL import Image,ImageDraw,ImageFont

HERE=Path(__file__).resolve().parent;ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
dump=lambda n,x:(HERE/n).write_text(json.dumps(x,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
old=HERE.parent/'bridge_mask_w0_plan01/mask_contract.json';old_data=json.loads(old.read_text(encoding='utf-8'))
old_set={tuple(p) for p in old_data['allowed_pixels']}
# Explicit bands are an editing envelope, not a suggested bitmap silhouette.
bands=[(4,10,19,42,'hair/crown'),(11,22,18,43,'face/hair/ear'),(23,29,23,40,'neck/collar/shoulders'),(30,40,23,42,'chest/strap/arms'),(41,46,23,41,'palms/pelvis/upperlegs'),(47,51,21,39,'farboot/knees'),(52,57,24,38,'nearboot/ankle'),(58,58,25,34,'sole outline at unchanged floor')]
pins={(x,58) for x in range(27,32)}
allowed=old_set|{(x,y) for y0,y1,x0,x1,_ in bands for y in range(y0,y1+1) for x in range(x0,x1+1)}
allowed-=pins
protected={(x,y) for y in range(64) for x in range(64)}-allowed
new=allowed-old_set
def rows(points):
    output=[]
    for y in sorted({p[1] for p in points}):
        ranges=[]
        for x in sorted(p[0] for p in points if p[1]==y):
            if ranges and x==ranges[-1][1]+1:ranges[-1][1]=x
            else:ranges.append([x,x])
        output.append(dict(y=y,x_ranges_inclusive=ranges))
    return output

refs=[('W0 source','assets/art/motion_v3/hero/walk/left/00.png',[0,1]),('head-only RETAINED','assets/art/motion_v5/stop_west/bridge_w0_revision01/revision_original.png',[0,1]),('idle O stays literal','assets/art/motion_v3/hero/idle/left/00.png',[0,0])]
sources=[];images=[]
for label,path,reg in refs:
    p=ROOT/path;im=Image.open(p).convert('RGBA');assert im.size==(64,64)
    images.append(im);sources.append(dict(label=label,path=path,sha256=sha(p),canvas=[64,64],pivot=[32,60],registration_offset=reg,scale_height=56,alpha_bbox_exclusive=list(im.getbbox())))
w0=images[0]
assert all(w0.getpixel(q)[3]==255 for q in pins)
assert not any(y>=59 for x,y in allowed)
outside_existing=[(x,y) for y in range(64) for x in range(64) if w0.getpixel((x,y))[3] and (x,y) not in allowed and (x,y) not in pins]
assert not outside_existing,outside_existing
dump('proposal.json',dict(status='documentary envelope only; no painting authorized/executed',decision='Option A: preserve idle west and dash. Head-only terminal retained.',source=sources[0],references=sources[1:],candidate_metadata=dict(canvas=[64,64],pivot=[32,60],registration_offset=[0,1],scale_height=56,duration='not proposed'),
    mask=dict(allowed_count=len(allowed),protected_RGBA_count=len(protected),newly_released_count=len(new),old558_retained=len(old_set&allowed),bands_inclusive=[dict(y=[y0,y1],x=[x0,x1],purpose=purpose) for y0,y1,x0,x1,purpose in bands],old_allowed_union_reference=dict(path=str(old.relative_to(ROOT)).replace('\\','/'),sha256=sha(old)),allowed_scanlines=rows(allowed),protected_scanlines=rows(protected),newly_released_scanlines=rows(new)),
    literal_nearsole_patch=[dict(x=x,y=y,RGBA=list(w0.getpixel((x,y))),native_plane_relative_to_pivot=[x-32,y+1-60]) for x,y in sorted(pins)],
    landmark_contract='Five actual opaque sole pixels and source alpha bounds are measured image facts. Choosing that patch as a no-slide design pin is an authoring constraint, not proof of3D load. Shoulder/elbow/hip/near-far interpretation is inferred; no socket/joint coordinates are certified.',
    palette='Use existing W0/idle palette family; do not alter originals.',stop_if='If anatomical rotation requires new ground pixels below y58, changing five sole pixels/registration, or leaving envelope, stop and report before broadening.',
    not_in_scope=['W4','entries0/4/5','timing','run_stop candidate','new sprite/Workbench/job/engine','idle/dash/catalog change']))

# Diagnostic colored overlay is never exported as a game texture.
font=ImageFont.truetype('C:/Windows/Fonts/arial.ttf',14)
board=Image.new('RGBA',(1200,540),(31,39,43,255));d=ImageDraw.Draw(board)
d.text((8,3),'PROPOSTA DE MASCARA / GIRO CORPORAL - nenhuma nova pose desenhada',font=font,fill='white')
d.text((8,24),f'Azul: antigas558 | laranja: {len(new)} novas | verde:5pixels de sola literais | exterior protegido',font=font,fill=(225,225,225))
for i,(im,source) in enumerate(zip(images,sources)):
    p=Image.new('RGBA',(64,68));p.alpha_composite(im,(0,source['registration_offset'][1]))
    if i==0:
        overlay=Image.new('RGBA',(64,68));od=ImageDraw.Draw(overlay)
        for x,y in allowed:od.point((x,y+1),fill=(82,165,255,65) if (x,y) in old_set else (255,158,65,75))
        for x,y in pins:od.point((x,y+1),fill=(90,255,135,230))
        p=Image.alpha_composite(p,overlay)
    x=i*400+8;d.text((x,52),source['label']+f' reg{source["registration_offset"]}',font=font,fill='white')
    board.alpha_composite(p.resize((384,408),Image.Resampling.NEAREST),(x,78))
    d.line((x+15,78+60*6,x+370,78+60*6),fill=(77,115,95),width=1)
d.text((8,496),'Envelope permite redesenhar bracos/cuffs/pelve/pernas; nao sao novos pixels corporais nem juntas medidas.',font=font,fill='white')
d.text((8,517),'Mesmo pivo/reg W0; nenhum alpha abaixo y58. Fonte idle e terminal dash permanecem intactos.',font=font,fill=(220,225,225))
board.save(HERE/'anatomy_mask_diagnostic.png')
print(json.dumps(dict(allowed=len(allowed),protected=len(protected),newly_released=len(new),sole_pixels=5,existing_opaque_outside=outside_existing),indent=2))
