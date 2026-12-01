"""Metadata proposal and audits only; never writes or transforms raster assets."""
from pathlib import Path
import json, copy, hashlib, math
from PIL import Image

ROOT=Path(__file__).resolve().parents[4]
B=Path(__file__).resolve().parent
D=ROOT/'docs/evidence/e1_tile_alignment_20261022'
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def ref(p): return 'res://'+p.relative_to(ROOT).as_posix()
def write(p,obj):
    assert not p.exists(),str(p)
    p.write_text(json.dumps(obj,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
def pixel_sha(im):
    rgba=bytearray(im.tobytes())
    for i in range(0,len(rgba),4):
        if not rgba[i+3]: rgba[i:i+3]=b'\0\0\0'
    return hashlib.sha256(rgba).hexdigest()
P=ROOT/'assets/art/action_v6/mining_nw_contact01/integration01/profile_pending01.json'
assert sha(P)=='6f953cdabc391405d3570c3866f8e145038761a5b7bff860a54aadb6a2bb47a6'
base=json.loads(P.read_text(encoding='utf-8')); old=base['directions']['up']['clip']
atlas_path=B/'atlas01/body_full.png'; atlas=Image.open(atlas_path).convert('RGBA')
atlas_ref=ref(atlas_path)
DATASET='BL01105_north_body_pilot01'
specs=[([41,14],'north_long',-12,True),([41,15],'north_long',12,True),([36,34],'north_long',0,False),([36,35],'north_short',-60,False),([43,42],'north_short',-90,True)]
frames={}; poses=[]; counts=[]
for i,(primary,view,degrees,visible_palm) in enumerate(specs):
    raw_path=B/'raw01'/f'{i:02}.png';raw=Image.open(raw_path).convert('RGBA')
    assert atlas.crop((64*i,0,64*(i+1),64)).tobytes()==raw.tobytes()
    rgba='#'+bytes(raw.getpixel(tuple(primary))).hex() if visible_palm else None
    if i in [0,1]: assert rgba=='#f39050ff'
    if i==4: assert rgba=='#fdb77dff'
    tool=dict(view_id='up_'+view,visible=True,origin=primary,rotation=math.radians(degrees),depth=-10)
    hidden_note='Occluded authored projection behind the torso, derived from the arm direction; native location samples cloth/hair, not certified skin. No target or actor fitting.'
    palm_note='Observed actual skin pixel in the downloaded original PNG.' if visible_palm else hidden_note
    primary_witness=dict(role='primary',native=primary,actual_rgba=rgba,visible=visible_palm,active=True,note=palm_note)
    secondary_witness=dict(role='secondary',native=[20,43] if i==4 else None,actual_rgba='#'+bytes(raw.getpixel((20,43))).hex() if i==4 else None,visible=i==4,active=False,note='Visible free left hand, inactive; no forced two-handed grip.' if i==4 else 'Opposite palm occluded; inactive, no skin witness or forced two-handed grip.')
    layers=[dict(path=atlas_ref,rect=[64*i,0,64,64],depth=0)]
    frame=copy.deepcopy(old['frames'][i])
    frame['layers']=layers
    frame['sockets']=dict(primary_hand=primary,secondary_hand=[0,0],secondary_active=False)
    frame['tool']=tool
    frame['palm_provenance']=dict(primary=dict(pixel=primary,rgba=rgba,observed=visible_palm,note=palm_note),secondary=dict(pixel=None,rgba=None,active=False,note=secondary_witness['note']),hidden_primary=not visible_palm)
    assert set(frame)==set(old['frames'][i])
    assert all(frame[k]==v for k,v in old['frames'][i].items() if k not in ['layers','sockets','tool','palm_provenance'])
    frames[str(i)]=frame
    poses.append(dict(index=i,whole_source=ref(raw_path),whole_source_sha256=sha(raw_path),layers=layers,layer_sha256={atlas_ref:sha(atlas_path)},observed_actual_palms=[primary_witness,secondary_witness],frame_tool=tool))
    # Native visibility estimate only. We read tool/source RGBA and record points;
    # no PNG or other raster is made, and no target or actor enters this audit.
    tool_src=ROOT/f'assets/art/action_v5/equipment/pickaxe_short_tail01/{view}.png'
    im=Image.open(tool_src).convert('RGBA');g=[18,35] if view=='north_long' else [14,22]
    visible_points=[];metal_top15=[];shaft=[]
    c,s=math.cos(tool['rotation']),math.sin(tool['rotation'])
    for y in range(im.height):
        for x in range(im.width):
            if im.getpixel((x,y))[3]==0: continue
            dx,dy=x-g[0],y-g[1]
            xx,yy=round(primary[0]+dx*c-dy*s),round(primary[1]+dx*s+dy*c)
            if xx<0 or xx>=64 or yy<0 or yy>=64 or raw.getpixel((xx,yy))[3]==0:
                visible_points.append([xx,yy]);(metal_top15 if y<=15 else shaft).append([xx,yy])
    bbox=lambda p:[min(q[0] for q in p),min(q[1] for q in p),max(q[0] for q in p),max(q[1] for q in p)] if p else None
    counts.append(dict(index=i,view=view,primary=primary,rotation_degrees=degrees,depth=-10,visible_source_centres=len(visible_points),top15_centres=len(metal_top15),shaft_centres=len(shaft),top15_bbox=bbox(metal_top15),shaft_bbox=bbox(shaft),limits='Native pixel-centre estimate only. y<=15 is an approximate head region, not semantic metal. Actual47/56 Renderer is authority.'))
observations=dict(direction='up',dataset_id=DATASET,canvas=old['canvas'],pivot=old['pivot'],registration_offset=old['registration_offset'],scale_height=old['scale_height'],poses=poses,review_status='pending_source_layers_and_experimental_rig_QA',no_target_inputs=True)
write(B/'observations01.json',observations)
write(B/'rig_native_visibility_estimate02.json',dict(no_pixels_written=True,no_target_inputs=True,supersedes='rig_native_visibility_estimate01.json; K3 angle proposal changed from-45 to-60 before profile or actual render',cases=counts))
patch=dict(profile_source=dict(path=ref(P),sha256=sha(P)),dataset_id=DATASET,direction_patches=dict(up=dict(frames=frames,observations=dict(path=ref(B/'observations01.json'),sha256=sha(B/'observations01.json')))),source_hashes_added={atlas_ref:sha(atlas_path)},source_pixel_hashes_added={atlas_ref:pixel_sha(atlas)},review_status='pending_experimental_rig_QA',not_a_runtime_profile=True)
write(B/'clip_patch_handoff01.json',patch)
handoff=dict(profile_source=patch['profile_source'],clip_patch=dict(path=ref(B/'clip_patch_handoff01.json'),sha256=sha(B/'clip_patch_handoff01.json')),dataset_id=DATASET,scope='ONE new N five-pose body atlas and fixed behind-body tool composition proposal. No profile built, no runtime/pointer/publication change.',source_count_before=50,source_count_expected_after=49,source_manifest=dict(path=ref(B/'raw01_manifest.json'),sha256=sha(B/'raw01_manifest.json')),atlas_guards=dict(path=ref(B/'atlas01/guards01.json'),sha256=sha(B/'atlas01/guards01.json')),AI_cost_included=3,AI_cost_usd=0,native_free_operations=1,native_usd=0,source_layers_and_experimental_rig_approved=False,publication_approved=False,reason_single_body_layer='Raw source already contains complete anatomical occlusion of the behind-body shaft. No arbitrary cuff/torso split and no empty front layer.',limits=['K2/3 primary positions are explicitly occluded projections, never observed palms.','All tool.visible flags are true: post-stroke hiding is intended to follow actual body occlusion, not a visibility flag.','47/56 actual composition may retain tiny metal/shaft residue, especially K3/K4; this must be read and can retain the proposal.','Nlong K2 is a projection hypothesis based on the forward arm stroke, not a target-fit or contact approval.','No actual composed PNGs or Main cycle exist for this proposal.'])
write(B/'source_handoff01.json',handoff)
md='''# Piloto norte: proposta de composição com corpo completo\n\nO atlas `atlas01/body_full.png` foi unido em uma única operação Workbench gratuita, ID `be807c73-ff15-40f4-bcd7-f3353c5fdd1a`. Cada recorte64×64 é RGBA idêntico ao original. Nenhuma pintura, filtro, partição artificial ou camada frontal vazia. O formato já contém cabelo, mangas e mãos que ocluem a haste atrás do corpo. Custo separado:1 operação gratuita/0AI/US$0; geração corporal anterior3 incluídas/US$0, sem retry.\n\n| Chave | Primária nativa | Evidência | Projeção / giro | Intenção |\n|---|---|---|---|---|\n|0|41,14|pele real #f39050ff|Nlong/−12°|carga alta, cabeçote acima do cabelo|\n|1|41,15|pele real #f39050ff|Nlong/+12°|avanço alto, antebraço acompanha sem cabo no rosto|\n|2|36,34|projeção oculta; pixel é roupa|Nlong/0°|braços ao norte; cabeçote passa além da margem superior/direita do cabelo|\n|3|36,35|projeção oculta; pixel é roupa|Nshort/−60°|assentamento com projeção encurtada pelo giro em profundidade, atrás de cabeça/torso|\n|4|43,42|pele real #fdb77dff|Nshort/−90°|mão desce livre à lateral enquanto cabeçote recolhe por trás do tronco|\n\nTodas as peças têm depth−10, cauda−30 nos descritores originais e **visible=true**. A fonte, não uma flag, deve esconder a ferramenta nas últimas fases. K4 não traz de repente uma lâmina junto ao rosto/mão caída: o giro a recolhe atrás das costas, podendo restar pequena ponta de cabo junto à palma. A mão esquerda real de K4 está registrada como livre/inativa; nas outras poses não é certificada.\n\nNlong é a vista de carga e passagem frontal em profundidade, com o mesmo cabo curto e âncoras originais. Nshort representa a retirada orientada para longe da câmera; não se está alongando, pintando ou trocando a ferramenta por causa do minério. Middle não é necessário nesta proposta. Os giros são autoria fixa por chave e usam apenas corpo/equipamento, sem qualquer alvo, posição do ator ou mapa nos cálculos. Nenhum socket2/3 é pele observada.\n\nUma leitura geométrica nativa por centros de pixels, **sem gerar PNG**, sugere cabeçote visível em K2 e ocultação maior nas3/4. Isso não reproduz o Renderer: o limite47/56 e os resíduos visuais precisam de pranchas reais. Nenhum contato ou continuidade foi aceito por essa conta. Se K3 produzir fragmento solto ou K4 parecer teleporte, a proposta fica retida; não haverá ajuste pelo alvo.\n\nOs cinco frames completos em `clip_patch_handoff01.json` preservam starts, authored_key e todos campos não visuais do perfil6f953. O builder preparado pelo integrador só poderá materializar perfil após QA independente de atlas+rig. Dataset proposto `BL01105_north_body_pilot01`, oito descritores N existentes rebindados, índice50→49. As outras sete vistas, ferramentas, geometria,475/140, pivô32,60, registro0 e scale56 ficam literais. Sem motor, perfil ou publicação por esta frente.\n'''
(D/'design_north_body_rig_proposal01.md').write_text(md,encoding='utf-8')
write(D/'design_north_body_rig_proposal01.json',dict(status='proposal_for_actual_renderer_static_gate',source_handoff=dict(path=ref(B/'source_handoff01.json'),sha256=sha(B/'source_handoff01.json')),clip_patch_sha256=sha(B/'clip_patch_handoff01.json'),observations_sha256=sha(B/'observations01.json'),native_visibility_estimate02_sha256=sha(B/'rig_native_visibility_estimate02.json'),actual_compositions_viewed=False,accepted=False))
print(json.dumps(dict(handoff_sha256=sha(B/'source_handoff01.json'),patch_sha256=sha(B/'clip_patch_handoff01.json'),observations_sha256=sha(B/'observations01.json'),native_visibility_estimates=counts),indent=2))
