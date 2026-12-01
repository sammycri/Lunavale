"""Independent CPU pixel readback of the one released four-tool tail delivery."""
from pathlib import Path
from PIL import Image
import hashlib,json,math,sys

assert sys.argv[1:]==['--released-by-coordination'], 'Do not evaluate until the closed delivery is explicitly released.'
ROOT=Path.cwd();B=Path(__file__).resolve().parent
PLAN=ROOT/'assets/art/action_v5/pickaxe_tail_plan01'
DELIVERY=ROOT/'assets/art/action_v5/pickaxe_tail_revision01'
OUT=B/'readback.json'
assert not OUT.exists(), 'Preserve every assessment; no overwrite.'
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
read=lambda p:json.loads(p.read_text(encoding='utf-8'))
closed=[];watched={}
for folder,expected in [(PLAN,'811e032f'),(DELIVERY,'b6c6731f6b775b6d473077d5ab440e4def71b7933e6528786e754d55a63bcfca')]:
    index=read(folder/'index.json');digest=sha(folder/'index.json')
    assert digest==expected if len(expected)==64 else digest.startswith(expected)
    for row in index['files']:
        assert sha(folder/row['path'])==row['sha256']
        watched[(folder/row['path']).relative_to(ROOT).as_posix()]=row['sha256']
    watched[(folder/'index.json').relative_to(ROOT).as_posix()]=digest
    closed.append({'folder':folder.relative_to(ROOT).as_posix(),'index_sha256':digest,'files_verified':len(index['files'])})

def components(points,diagonal):
    rest=set(points);groups=[]
    while rest:
        group={rest.pop()};stack=list(group)
        while stack:
            x,y=stack.pop()
            for dx,dy in [(-1,0),(1,0),(0,-1),(0,1)]+([(-1,-1),(-1,1),(1,-1),(1,1)] if diagonal else []):
                q=(x+dx,y+dy)
                if q in rest:rest.remove(q);group.add(q);stack.append(q)
        groups.append(group)
    return groups

rows=[]
for name in ['east','north_long','north_middle','north_short']:
    mask=read(PLAN/f'{name}_mask.json');folder=DELIVERY/name
    assert sha(folder/'approved_mask_literal.json')==sha(PLAN/f'{name}_mask.json')
    source=ROOT/mask['source'];authority=ROOT/mask['authority']
    assert sha(source)==sha(folder/'source_literal.png')==mask['source_sha256']
    assert sha(authority)==mask['authority_sha256']
    watched[source.relative_to(ROOT).as_posix()]=sha(source);watched[authority.relative_to(ROOT).as_posix()]=sha(authority)
    original_file=Image.open(source);new_file=Image.open(folder/'revision_original.png')
    assert original_file.format==new_file.format=='PNG' and getattr(new_file,'n_frames',1)==1
    assert list(original_file.size)==list(new_file.size)==mask['canvas']
    old=original_file.convert('RGBA');new=new_file.convert('RGBA')
    erase={(p['x'],p['y']) for p in mask['planned_mask']['erase_only_pixels']}
    cap={(p['x'],p['y']) for p in mask['planned_mask']['cap_pixels']}
    full={(x,y) for y in range(old.height) for x in range(old.width)};protected=full-erase-cap
    assert not erase&cap and len(protected)==mask['planned_mask']['protected_full_canvas']
    assert all(new.getpixel(p)==old.getpixel(p) for p in protected)
    assert all(new.getpixel(p)==(0,0,0,0) for p in erase)
    assert all(new.getpixel(p)[3] in [0,255] for p in full)
    assert all(not (old.getpixel(p)[3]==0 and new.getpixel(p)[3]) for p in full)
    palette={tuple(c) for c in mask['palette_rgba']}
    assert all(new.getpixel(p) in palette for p in full if new.getpixel(p)[3])
    neighborhoods=[]
    for label in ['P','S','edge']:
        a=mask[label];assert all(float(v).is_integer() for v in a)
        points={(int(a[0])+dx,int(a[1])+dy) for dx in [-1,0,1] for dy in [-1,0,1]}
        assert points<=protected and all(new.getpixel(p)==old.getpixel(p) for p in points)
        neighborhoods.append({'anchor':label,'coordinate':a,'RGBA':new.getpixel(tuple(a)),'3x3_RGBA_exact':True})
    P,S=mask['P'],mask['S'];dx,dy=[int(P[i]-S[i]) for i in [0,1]];norm2=dx*dx+dy*dy
    dot=lambda q:(q[0]-P[0])*dx+(q[1]-P[1])*dy
    opaque={p for p in full if new.getpixel(p)[3]}
    tail=[p for p in opaque if dot(p)>0]
    # Exact integer comparison: t<=5 iff dot^2<=25*|P-S|^2. No epsilon,
    # radial bound, pixel-corner reinterpretation or new acceptance volume.
    assert all(dot(p)*dot(p)<=25*norm2 for p in tail)
    retained_terminal={p for p in cap if new.getpixel(p)[3] and 16*norm2<=dot(p)*dot(p)<=25*norm2}
    assert retained_terminal, 'Keep a real terminal in the authorized4..5 band.'
    groups8=components(opaque,True);primary_group=next(g for g in groups8 if tuple(P) in g)
    assert retained_terminal<=primary_group, 'The cap must be connected to the actual primary grip.'
    working={p for p in full if dot(p)<=0}
    assert all(new.getpixel(p)==old.getpixel(p) for p in working)
    delta={p for p in full if new.getpixel(p)!=old.getpixel(p)}
    removed={p for p in delta if old.getpixel(p)[3] and not new.getpixel(p)[3]}
    recolored={p for p in delta if old.getpixel(p)[3] and new.getpixel(p)[3]}
    rows.append({'view':name,'source_sha256':sha(source),'revision_sha256':sha(folder/'revision_original.png'),'canvas':mask['canvas'],'erase_required':len(erase),'cap_allowed':len(cap),'protected_RGBA_exact':len(protected),'changed':len(delta),'alpha_removed':len(removed),'cap_alpha_removed':len(removed&cap),'opaque_recolored':len(recolored),'unchanged_cap_pixels':len(cap-delta),'new_alpha':0,'outside_mask_changes':0,'palette_subset_original':True,'anchors':neighborhoods,'P_to_edge_native_length_unchanged':math.dist(P,mask['edge']),'working_halfplane_RGBA_exact':len(working),'tail_max_t_native':max(dot(p)/math.sqrt(norm2) for p in tail),'tail_bound_exact_integer_squared':True,'cap_connected_to_P_8adj':True,'component_sizes_4adj':sorted(map(len,components(opaque,False)),reverse=True),'component_sizes_8adj':sorted(map(len,groups8),reverse=True)})

context=DELIVERY/'G0_context';fixed=read(context/'fixed_transform_and_sockets.json')
fixture_path=ROOT/fixed['fixture_original'];fixture=read(fixture_path)
assert sha(fixture_path)==sha(context/'fixture_reference_literal.json')==fixed['fixture_sha256']
clip=fixture['actors']['hero']['families']['pickaxe']['directions']['right'];frame=clip['frames'][0]
equipment=fixture['equipment']['pickaxe']['starter'][frame['tool']['view_id']]
for key in ['dataset_id','canvas','pivot','registration_offset','scale_height']:assert fixed[key]==clip[key]
assert fixed['sockets']==frame['sockets'] and fixed['tool_transform']==frame['tool']
assert fixed['equipment_except_source']=={k:v for k,v in equipment.items() if k!='path'}
for declared,layer in zip(fixed['body_sources'],frame['layers']):
    original=ROOT/declared['original'].removeprefix('res://');local=context/declared['local']
    assert sha(original)==sha(local)==declared['sha256'] and declared['rect']==layer['rect'] and declared['depth']==layer['depth']
    watched[original.relative_to(ROOT).as_posix()]=sha(original)
assert fixed['tool_before_sha256']==rows[0]['source_sha256'] and fixed['tool_after_sha256']==rows[0]['revision_sha256']
watched[fixture_path.relative_to(ROOT).as_posix()]=sha(fixture_path)
watched['project.godot']=sha(ROOT/'project.godot')
assert watched['project.godot']=='5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06'
totals={key:sum(row[key] for row in rows) for key in ['erase_required','cap_allowed','protected_RGBA_exact','changed','alpha_removed','cap_alpha_removed','opaque_recolored','unchanged_cap_pixels','new_alpha','outside_mask_changes']}
assert totals['erase_required']==169 and totals['cap_allowed']==26 and totals['protected_RGBA_exact']==7325
assert all(sha(ROOT/path)==digest for path,digest in watched.items())
report={'scope':'Independent released static pixel/proportion evidence only. No Godot/import/GPU, source mutation, publication, body/cycle/rig or physical eligibility approval.','release':'Root explicitly released the closed85-file delivery before execution.','closed_packages':closed,'views':rows,'totals':totals,'G0_same_body_palms_transform_equipment_except_source':True,'G0_source_mode':'CPU diagnostic inverse nearest, not Godot raster','source_inputs':watched,'mechanical_contracts_passed':True,'art_verdict_separate':True}
OUT.write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'mechanical_contracts_passed':True,'totals':totals,'tail_maxima':{r['view']:r['tail_max_t_native'] for r in rows},'closed_packages':closed},ensure_ascii=False))
