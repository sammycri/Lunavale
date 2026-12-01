"""Audit literal edited PNGs and draw labelled CPU comparisons only, never tool art."""
from pathlib import Path
import hashlib,json,math,shutil
from PIL import Image,ImageDraw,ImageFont
import numpy as np

HERE=Path(__file__).resolve().parent;ROOT=HERE.parents[3]
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
dump=lambda p,x:p.write_text(json.dumps(x,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
IDS=['east','north_long','north_middle','north_short']
FONT=ImageFont.truetype('C:/Windows/Fonts/arial.ttf',12)
BG=(37,43,49,255)

def sample_command(target,source,scale,feet,pivot,registration,origin=None,rotation=0,anchor=None,rect=None):
    """Reference inverse nearest sample. Fractional calibration is identical for A/B."""
    src=np.array(source.convert('RGBA'));h,w=target.shape[:2]
    yy,xx=np.mgrid[0:h,0:w]
    nx=(xx+.5-feet[0])/scale+pivot[0]-registration[0]
    ny=(yy+.5-feet[1])/scale+pivot[1]-registration[1]
    if origin is not None:
        dx=nx-origin[0];dy=ny-origin[1];c=math.cos(rotation);s=math.sin(rotation)
        nx=c*dx+s*dy+anchor[0];ny=-s*dx+c*dy+anchor[1]
    sx=np.floor(nx).astype(int);sy=np.floor(ny).astype(int)
    r=rect or [0,0,source.width,source.height]
    good=(sx>=r[0])&(sy>=r[1])&(sx<r[0]+r[2])&(sy<r[1]+r[3])
    sampled=np.zeros_like(target);sampled[good]=src[sy[good],sx[good]]
    alpha=sampled[:,:,3:4].astype(float)/255
    target[:,:,:3]=np.rint(sampled[:,:,:3]*alpha+target[:,:,:3]*(1-alpha)).astype(np.uint8)
    target[:,:,3]=255

def tool_board(images):
    board=Image.new('RGBA',(560,224),BG);d=ImageDraw.Draw(board)
    d.text((8,3),'FONTES 1x - ANTES / DEPOIS; sem transformacao de sprite',font=FONT,fill='white')
    for i,(id,pair) in enumerate(images.items()):
        d.text((i*140+8,24),id,font=FONT,fill='white')
        meta=json.loads((HERE/id/'approved_mask_literal.json').read_text(encoding='utf-8'))
        for row,im in enumerate(pair):
            x=i*140+54-meta['P'][0];y=65+row*82-meta['P'][1]
            board.alpha_composite(im,(x,y))
            d.text((i*140+8,48+row*82),'antes' if row==0 else 'depois',font=FONT,fill=(220,220,220))
    board.save(HERE/'four_tools_before_after_native_1x.png')
    board.resize((board.width*4,board.height*4),Image.Resampling.NEAREST).save(HERE/'four_tools_before_after_native_4x.png')

def context_g0(images):
    folder=HERE/'G0_context';folder.mkdir(exist_ok=True)
    fixture_path=ROOT/'assets/art/action_v5/pickaxe_east/body_keyposes02/G0/revision01/static_fixture.json'
    fixture=json.loads(fixture_path.read_text(encoding='utf-8'))
    shutil.copyfile(fixture_path,folder/'fixture_reference_literal.json')
    clip=fixture['actors']['hero']['families']['pickaxe']['directions']['right']
    frame=clip['frames'][0];equipment=fixture['equipment']['pickaxe']['starter'][frame['tool']['view_id']]
    sources=[];commands=[]
    for i,layer in enumerate(frame['layers']):
        original=ROOT/layer['path'].removeprefix('res://');local=folder/('body_layer_'+str(i)+'_'+original.name)
        shutil.copyfile(original,local);sources.append(dict(original=layer['path'],local=local.name,sha256=sha(original),depth=layer['depth'],rect=layer['rect']))
        commands.append(dict(kind='body',depth=layer['depth'],source=Image.open(original).convert('RGBA'),rect=layer['rect']))
    for segment in equipment['segments']:
        commands.append(dict(kind='tool',depth=frame['tool']['depth']+segment['depth_offset'],rect=segment['rect']))
    commands.sort(key=lambda x:x['depth'])
    fixed=dict(scope='CPU reference comparison only; not Main/Godot. Same literal G0 body/parts/palms/metadata in both columns; only the tool PNG differs.',fixture_original=str(fixture_path.relative_to(ROOT)).replace('\\','/'),fixture_sha256=sha(fixture_path),dataset_id=clip['dataset_id'],canvas=clip['canvas'],pivot=clip['pivot'],registration_offset=clip['registration_offset'],scale_height=clip['scale_height'],sockets=frame['sockets'],tool_transform=frame['tool'],equipment_except_source={k:v for k,v in equipment.items() if k!='path'},body_sources=sources,native_calibration=dict(scale=1,feet=[72.25,100.25],cell=[144,116]),CPU47_calibration=dict(scale=47/56,feet=[72.25,100.25],cell=[144,116]),sampling='Inverse nearest pixel-centre reference: body native=(output+.5-feet)/scale+pivot-registration; tool=R^-1(body_native-origin)+P. Region checked per literal segment. No subpixel/rounding equivalence to Godot claimed.',commands=[dict(kind=c['kind'],depth=c['depth'],rect=c['rect']) for c in commands],tool_before_sha256=sha(HERE/'east/source_literal.png'),tool_after_sha256=sha(HERE/'east/revision_original.png'))
    dump(folder/'fixed_transform_and_sockets.json',fixed)
    for name,scale in [('native',1),('CPU47',47/56)]:
        board=Image.new('RGBA',(304,160),BG);d=ImageDraw.Draw(board)
        d.text((8,3),'G0 mesmo corpo, palmas e transform',font=FONT,fill='white')
        d.text((8,20),'CPU nativa 1x' if name=='native' else 'CPU47 diagnostico - nao e Main',font=FONT,fill=(220,220,220))
        for i,tool in enumerate(images['east']):
            target=np.empty((116,144,4),dtype=np.uint8);target[:]=BG
            for cmd in commands:
                if cmd['kind']=='body':sample_command(target,cmd['source'],scale,[72.25,100.25],clip['pivot'],clip['registration_offset'],rect=cmd['rect'])
                else:sample_command(target,tool,scale,[72.25,100.25],clip['pivot'],clip['registration_offset'],origin=frame['tool']['origin'],rotation=frame['tool']['rotation'],anchor=equipment['grip_primary'],rect=cmd['rect'])
            panel=Image.fromarray(target)
            board.alpha_composite(panel,(8+i*152,42))
            d.text((20+i*152,39),'ANTES' if i==0 else 'CAUDA CURTA',font=FONT,fill='white')
        board.save(folder/('G0_before_after_'+name+'_1x.png'))
        board.resize((board.width*4,board.height*4),Image.Resampling.NEAREST).save(folder/('G0_before_after_'+name+'_4x.png'))
    return fixed

def main():
    images={};audits=[]
    for id in IDS:
        folder=HERE/id;mask=json.loads((folder/'approved_mask_literal.json').read_text(encoding='utf-8'))
        old=Image.open(folder/'source_literal.png').convert('RGBA');new=Image.open(folder/'revision_original.png').convert('RGBA')
        assert old.size==new.size==tuple(mask['canvas'])
        assert sha(folder/'source_literal.png')==mask['source_sha256']==sha(ROOT/mask['source'])
        assert sha(folder/'revision_original.png')==sha(folder/'frames_original.png')
        a=np.array(old);b=np.array(new);changed=np.any(a!=b,axis=2)
        erases={(p['x'],p['y']) for p in mask['planned_mask']['erase_only_pixels']};caps={(p['x'],p['y']) for p in mask['planned_mask']['cap_pixels']};allowed=erases|caps
        deltas=[];outside=[]
        for y,x in np.argwhere(changed):
            q=(int(x),int(y));deltas.append(dict(x=q[0],y=q[1],old_rgba=a[y,x].tolist(),new_rgba=b[y,x].tolist(),zone='mandatory_erase' if q in erases else 'cap' if q in caps else 'outside'))
            if q not in allowed:outside.append(q)
        assert not outside
        assert all(tuple(new.getpixel(q))==(0,0,0,0) for q in erases)
        assert not np.any((a[:,:,3]==0)&(b[:,:,3]>0))
        assert {tuple(x) for x in b.reshape(-1,4) if x[3]}=={tuple(x) for x in a.reshape(-1,4) if x[3]}
        for point in [mask['P'],mask['S'],mask['edge']]:assert old.getpixel(tuple(point))==new.getpixel(tuple(point))
        ops=json.loads((folder/'changes.json').read_text(encoding='utf-8'));expected={(p[0],p[1]):p for op in ops for p in op['pixels']}
        assert set(expected)=={(p['x'],p['y']) for p in deltas}
        for (x,y),pixel in expected.items():assert '#'+''.join(f'{c:02x}' for c in new.getpixel((x,y)))==pixel[3]
        u=mask['axis_primary_away_from_secondary'];P=mask['P'];tmax=max((x-P[0])*u[0]+(y-P[1])*u[1] for y,x in np.argwhere(b[:,:,3]>0))
        assert 4-1e-9<=tmax<=5+1e-9
        removed=int(np.sum((a[:,:,3]>0)&(b[:,:,3]==0)));recolored=int(np.sum(changed&(a[:,:,3]>0)&(b[:,:,3]>0)))
        audit=dict(id=id,result_image_id=json.loads((folder/'request.json').read_text(encoding='utf-8'))['result_image_id'],source_sha256=sha(folder/'source_literal.png'),revision_sha256=sha(folder/'revision_original.png'),changed=len(deltas),mandatory_erases=len(erases),additional_cap_alpha_removals=removed-len(erases),removed_alpha=removed,recolors=recolored,alpha_added=0,outside_mask=0,protected_RGBA_exact=mask['planned_mask']['protected_full_canvas'],anchors_RGBA_exact=True,canvas_unchanged=True,palette_exact=True,last_opaque_center_t_native=tmax,source_unchanged=True,not_certified=['body/cycle/physical matrix/normal integration','quality judged independently of counts'])
        dump(folder/'delta.json',deltas);dump(folder/'audit.json',audit);audits.append(audit);images[id]=(old,new)
    tool_board(images);fixed=context_g0(images)
    dump(HERE/'audit_summary.json',dict(views=audits,total_changed=sum(x['changed'] for x in audits),removed_alpha=sum(x['removed_alpha'] for x in audits),recolored=sum(x['recolors'] for x in audits),alpha_added=0,outside_mask=0,protected_RGBA_exact=sum(x['protected_RGBA_exact'] for x in audits),G0_fixed_context='G0_context/fixed_transform_and_sockets.json',scope='Source/delta and CPU static comparison only; no engine or gameplay test.'))
    print(json.dumps([dict(id=x['id'],changed=x['changed'],removed=x['removed_alpha'],recolors=x['recolors'],last_t=x['last_opaque_center_t_native'],outside=0) for x in audits],indent=2))

if __name__=='__main__':main()
