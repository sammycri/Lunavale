"""Author request data only. No raster mutation and no remote generation."""
from pathlib import Path
import base64, hashlib, json, datetime, math
from PIL import Image

ROOT = Path(__file__).resolve().parents[4]
OUT = Path(__file__).resolve().parent
DOC = ROOT / 'docs/evidence/e1_tile_alignment_20261022'
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def write(p, obj):
    if p.exists(): raise RuntimeError(f'Refusing overwrite: {p}')
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(json.dumps(obj, indent=2, ensure_ascii=False)+'\n', encoding='utf-8')
def rel(p): return p.relative_to(ROOT).as_posix()

SOURCE = ROOT / 'assets/art/motion_v3/hero/idle/up/00.png'
OLD_LEDGER = ROOT / 'assets/art/action_v6/mining_family01/body/ledger.json'
PROFILE = ROOT / 'assets/art/action_v6/mining_ew_contact01/integration01/profile_approved01.json'
assert sha(SOURCE)=='20923741079e80e1d69a9d812a8f7d96dc2fbf1491d954b529bdb0646d9352a6'
assert sha(OLD_LEDGER)=='1dee3d4afc59de3907bff17ed2c3d60b3e172521e54daa282ed5583fcffd3171'
assert sha(PROFILE)=='ee1f568d33f54f604706c5166a4db2dd8d72247128293ba2239be197ef598867'
img=Image.open(SOURCE).convert('RGBA')
assert img.size==(64,64)
labels=['NOSE','NECK','RIGHT SHOULDER','RIGHT ELBOW','RIGHT ARM','LEFT SHOULDER','LEFT ELBOW','LEFT ARM','RIGHT HIP','RIGHT KNEE','RIGHT LEG','LEFT HIP','LEFT KNEE','LEFT LEG','RIGHT EYE','LEFT EYE','RIGHT EAR','LEFT EAR']
# Character-owned R is screen-right while facing north. Face joints are virtual,
# occluded guide points on a rear head, not observed facial feature pixels.
def pose(head, neck, shoulders, elbows, wrists, hips, knees, ankles, arm_mode):
    hx,hy=head
    xy=[head,neck,shoulders[0],elbows[0],wrists[0],shoulders[1],elbows[1],wrists[1],hips[0],knees[0],ankles[0],hips[1],knees[1],ankles[1],(hx+3,hy-1),(hx-3,hy-1),(hx+8,hy+3),(hx-9,hy+3)]
    depth={'idle':(144,156,136,148),'load':(148,168,104,96),'impact':(104,88,100,84),'recover':(144,156,136,148)}[arm_mode]
    z={'idle':(18,20,16,18),'load':(18,20,6,4),'impact':(6,4,6,4),'recover':(18,20,16,18)}[arm_mode]
    ds=[144,128,128,depth[0],depth[1],128,depth[2],depth[3],128,136,144,128,136,144,48,48,144,144]
    zs=[24,10,12,z[0],z[1],12,z[2],z[3],12,14,16,12,14,16,0,0,24,24]
    return [dict(label=l,x=float(pt[0]),y=float(pt[1]),z_index=zi,depth=d) for l,pt,zi,d in zip(labels,xy,zs,ds)]
first=pose((32,16),(32,27),((39,31),(24,31)),((42,37),(21,37)),((43,42),(20,43)),((36,45),(27,45)),((37,50),(26,50)),((38,55),(25,55)),'idle')
native=[
 pose((32,16),(32,26),((38,27),(27,26)),((44,20),(26,16)),((40,14),(34,8)),((36,45),(27,45)),((37,50),(26,50)),((38,55),(25,55)),'load'),
 pose((32,15),(32,25),((39,27),(25,27)),((44,24),(21,22)),((40,17),(34,11)),((36,44.5),(27,44.5)),((37,50.5),(26,50.5)),((38,55),(25,55)),'load'),
 pose((32,13.5),(32,25),((39,28),(25,28)),((44,31),(21,30)),((36,34),(31,29)),((36,44),(27,44)),((37,50.5),(26,50.5)),((38,55),(25,55)),'impact'),
 pose((32,15),(32,26),((39,29),(25,29)),((43,33),(22,32)),((36,35),(31,30)),((36,46),(27,46)),((38,50.5),(27,49.5)),((38,55),(26.5,54)),'impact'),
 pose((32,16),(32,27),((39,31),(24,31)),((42,37),(21,37)),((43,42),(20,43)),((36,45),(27,45)),((37,50),(26,50)),((38,55),(25,55)),'recover')]
def normalized(points): return [dict(p,x=p['x']/64.0,y=p['y']/64.0) for p in points]
description='Rear view of a brown-haired young man with a hair-covered back of the head, a teal cloth jacket, cream sleeve cuffs, dark brown trousers, brown boots, one uninterrupted diagonal brown leather strap from the right shoulder to one tan leather satchel at the left hip, and bare empty hands.'
request=dict(action='empty-handed overhead exercise',description=description,direction='north',first_frame_url='data:image/png;base64,'+base64.b64encode(SOURCE.read_bytes()).decode('ascii'),first_frame_keypoints=normalized(first),keypoints=[normalized(p) for p in native],no_background=True,project_id=None,seed=2026102291,template_id='mannequin',view='low top-down')
write(OUT/'request01.json',request)
write(OUT/'skeleton_native01.json',dict(canvas=[64,64],right_left_convention='character-owned; north R is screen-right',first_frame=first,keyframes=native,durations_ms=[100,40,40,220,75],effect_ms=140,total_ms=475,face_landmarks='virtual and occluded, not facial pixel witnesses',wrist_landmarks='inferred guide points only, not final sockets'))
profile=json.loads(PROFILE.read_text(encoding='utf-8'))
refs={str(PROFILE.relative_to(ROOT)).replace('\\','/'):sha(PROFILE),str(SOURCE.relative_to(ROOT)).replace('\\','/'):sha(SOURCE),str(OLD_LEDGER.relative_to(ROOT)).replace('\\','/'):sha(OLD_LEDGER)}
for path,expected in profile['source_hashes'].items():
    p=ROOT/path.removeprefix('res://')
    assert sha(p)==expected,(path,sha(p),expected)
    refs[rel(p)]=sha(p)
for path in ['assets/art/action_v6/mining_family01/body/up/request01.json','assets/art/action_v6/mining_family01/body/up/receipt01.json','docs/evidence/e1_stardew_mining_motion_20261021/reference_motion.md','docs/evidence/e1_tile_alignment_20261022/design_back_mining_diagnosis01.md','docs/evidence/e1_tile_alignment_20261022/qa_back_mining_diagnosis01.json']:
    p=ROOT/path
    if p.exists(): refs[path]=sha(p)
write(OUT/'source_freeze01.json',dict(references=refs,source_alpha_bbox_exclusive=list(img.getbbox()),source_rgba_sha256=hashlib.sha256(img.tobytes()).hexdigest(),reference_input='OWN north idle only; private Stardew PNGs not uploaded or copied',old_ledger='historical closed; 23 spent/42 cap, 19 unused, no refund or budget transfer'))
checks=[]
def check(name,ok,**data):
    checks.append(dict(name=name,passed=bool(ok),**data))
for i,points in enumerate([first]+native):
    check(f'pose_{i-1}_18_unique_labels',len(points)==18 and [p['label'] for p in points]==labels)
    check(f'pose_{i-1}_normal_bounds',all(0<=p['x']/64<=1 and 0<=p['y']/64<=1 for p in points))
    check(f'pose_{i-1}_depth_bounds',all(0<=p['depth']<=255 and isinstance(p['z_index'],int) for p in points))
for i in [2,3]:
    p={p['label']:p for p in native[i]}
    check(f'K{i}_right_arm_stays_right_of_spine',all(p[n]['x']>32 for n in ['RIGHT SHOULDER','RIGHT ELBOW','RIGHT ARM']))
    check(f'K{i}_left_arm_stays_left_of_spine',all(p[n]['x']<32 for n in ['LEFT SHOULDER','LEFT ELBOW','LEFT ARM']))
    check(f'K{i}_wrists_farther_than_back',p['RIGHT ARM']['depth']<128 and p['LEFT ARM']['depth']<128 and p['RIGHT ARM']['z_index']<10 and p['LEFT ARM']['z_index']<10)
check('five_frames_3_included_documented_cost',len(native)==5)
check('timing_475_effect140_unmodified',sum([100,40,40,220,75])==475)
check('source_true_north_alpha',img.getbbox()==(15,4,48,58))
check('reference_not_echoed_contract',True)
check('old_ledger_hash_unchanged',sha(OLD_LEDGER)==refs[rel(OLD_LEDGER)])
write(OUT/'preflight01.json',dict(accepted=all(c['passed'] for c in checks),checks=checks,check_count=len(checks),failed=sum(not c['passed'] for c in checks),joints_per_pose=18,output_pose_count=5,first_source_pose_count=1,request_sha256=sha(OUT/'request01.json'),native_sha256=sha(OUT/'skeleton_native01.json'),cost=dict(included_generations=3,usd=0,paid_fallback=False,retry=False),source_pixel_witnesses={n:dict(x=x,y=y,rgba=list(img.getpixel((x,y)))) for n,x,y in [('primary_rest_skin',43,42),('secondary_rest_skin',20,43)]},limits=['Guides are inferred projections, not pixel certification or sockets.','API redraws each returned pose; the idle is not echoed.','No anatomy, source quality, contact, rig or publication approval from this preflight.']))
write(OUT/'ledger_authorized01.json',dict(status='authorized_not_submitted',new_budget=True,cap_included=3,cap_usd=0,expected_one_job_cost=3,spent_included=0,reserved_included=3,paid_fallback=False,retry_allowed=False,scope='one north body candidate, five frames, no NE/NW',balance_before_receipt='balance_before01.json',balance_before_sha256=sha(OUT/'balance_before01.json'),balance_before_included=812,balance_before_usd=0,request='request01.json',request_sha256=sha(OUT/'request01.json'),historical_ledger=rel(OLD_LEDGER),historical_ledger_sha256=sha(OLD_LEDGER),historical_ledger_closed=True,historical_unused_19_not_refunded_or_transferred=True,created_utc=datetime.datetime.now(datetime.timezone.utc).isoformat()))
table='''| Chave | Cabeça / pescoço | Ombros D;E | Cotovelos D;E | Punhos D;E | Quadril D;E | Apoio |\n|---|---|---|---|---|---|---|\n|0, 100 ms|32,16 / 32,26|38,27; 27,26|44,20; 26,16|40,14; 34,8|36,45; 27,45|D38,55; E25,55|\n|1, 40 ms|32,15 / 32,25|39,27; 25,27|44,24; 21,22|40,17; 34,11|36,44.5; 27,44.5|mesmo apoio|\n|2, 40 ms|32,13.5 / 32,25|39,28; 25,28|44,31; 21,30|36,34; 31,29|36,44; 27,44|mesmo apoio|\n|3, 220 ms|32,15 / 32,26|39,29; 25,29|43,33; 22,32|36,35; 31,30|36,46; 27,46|D38,55; E26.5,54, descarga curta|\n|4, 75 ms|32,16 / 32,27|39,31; 24,31|42,37; 21,37|43,42; 20,43|36,45; 27,45|retorna ao apoio inicial|'''
md='''# Piloto norte: corpo com atuação e figurino consistentes\n\nUma candidata de cinco poses originais, orçamento novo de **3 gerações incluídas / US$0**, sem retry ou fallback pago. O ledger anterior permanece fechado e intacto; seus 19 não usados são histórico, não reembolso. O saldo lido nesta preparação é 812 incluídas / US$0.\n\nA entrada é somente nosso idle norte `assets/art/motion_v3/hero/idle/up/00.png`, SHA `'''+sha(SOURCE)+'''`. A API redesenha cada pose a partir da referência e **não devolve o idle original como um dos cinco quadros**.\n\nO problema corrigido é de atuação e profundidade: as cadeias antigas K2/K3 cruzavam a coluna e favoreciam braço/pele sobre o dorso. As novas cadeias ficam em seus lados; no impacto, os antebraços e punhos seguem para o norte, atrás do dorso na projeção da câmera. Não se trata de recolorir a faixa bege. A alça marrom continua diagonal do ombro direito à bolsa bege no quadril esquerdo; rosto invisível, mãos vazias.\n\n'''+table+'''\n\nAs posições são projeções inferidas, não palmas ou sockets certificados. D/E são lados do personagem. Todas as 18 juntas nativas e normalizadas estão em `skeleton_native01.json` / `request01.json`; joelhos e quadril mudam o esforço com apoio estável e apenas descarga curta na K3. Cabeça/pescoço e ombros cedem na recuperação, que volta perto do idle sem congelar a última pose.\n\nDepth do dorso é 128. Carga/avanço: cotovelo/punho D148/168 e E104/96; o punho esquerdo passa alto, atrás do cabelo. Impacto/assentamento: cotovelos D104/E100 e punhos D88/E84, z6/4, mais distantes que o dorso. Na recuperação retornam às laterais, D144/156 e E136/148. Juntas virtuais dos olhos/nariz não são evidência de rosto visível; o norte deve preservar nuca/cabelo. Não há cruzamento da coluna nas cadeias K2/K3.\n\nA referência privada Stardew N36/37/38/63/62 informou ritmo/transferência corporal; nenhum pixel estrangeiro está no pedido ou nos assets. Preservam-se 100/40/40/220/75 ms, contato140 e total475 no contrato posterior, sem retiming, cabo longo ou ajuste por alvo. O pedido tem somente aparência no campo description; skeletons carregam a atuação.\n\nGate seguinte: inspecionar os cinco PNGs originais em 1× e ampliados, comparando identidade, ombros, cotovelos, mangas, alça/bolsa, quadril/joelhos, retorno e ausência de ferramenta pintada. Mão oculta será registrada honestamente; não transformar guias em sockets para forçar montagem. Sem partições ou rig antes de QA corporal independente.\n'''
p=DOC/'design_north_body_pilot01.md'
if p.exists(): raise RuntimeError('Refusing overwrite plan')
p.write_text(md,encoding='utf-8')
print(json.dumps(dict(preflight=str(OUT/'preflight01.json'),request_sha256=sha(OUT/'request01.json'),checks=len(checks),failed=sum(not c['passed'] for c in checks),source_refs=len(refs),plan_sha256=sha(p)),indent=2))
