"""Fix source-accounting declarations only after an unrendered partition error."""
from pathlib import Path
import hashlib,json
ROOT=Path(__file__).resolve().parent;PROJECT=ROOT.parents[3];P=ROOT/'body/up_left/settle03/partitions01'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def res(p):return 'res://'+p.relative_to(PROJECT).as_posix()
def save(p,v):
    t=json.dumps(v,indent=2,ensure_ascii=False)+'\n'
    if p.exists():assert p.read_text(encoding='utf-8')==t,p
    else:p.write_text(t,encoding='utf-8')
ledger=json.loads((ROOT/'ledger.json').read_text(encoding='utf-8'))
failure={'kind':'free_exact_partition_rejected_before_render','part':'body_base',
    'request':res(P/'body_base_request01.json'),'request_sha256':sha(P/'body_base_request01.json'),
    'receipt':res(P/'body_base_receipt01.json'),'receipt_sha256':sha(P/'body_base_receipt01.json'),
    'drawing_id':None,'error':'Source partition leaves 84 visible pixels unassigned',
    'rendered':False,'counted_conservatively':True,'AI_included':0,'usd':0}
old=[o for o in ledger['operations']if o['kind']==failure['kind']]
if old:assert old==[failure]
else:ledger['operations'].append(failure)
masks=json.loads((P/'partition_masks01.json').read_text(encoding='utf-8'))
rows=[]
for part in ['body_base','hands_front']:
    recipe=json.loads((P/(part+'_recipe01.json')).read_text(encoding='utf-8'))
    recipe['scene']['views']['south']['selections']={
        'body_base':{'regions':masks['base_regions_xyxy_inclusive']},
        'hands_front':{'regions':masks['front_regions_xyxy_inclusive']}}
    request=json.loads((P/(part+'_request01.json')).read_text(encoding='utf-8'))
    request['argv'][request['argv'].index('--recipe')+1]=json.dumps(recipe,separators=(',',':'))
    request['notes']+=' Structural source-accounting correction only: both complete complementary selections are declared, while exactly one selected layer is rendered. No pixel selection, source, palette or geometry changed. Prior base01 was rejected before render/no drawingID and is preserved/counts1 operation.'
    save(P/(part+'_recipe02.json'),recipe);save(P/(part+'_request02.json'),request)
    rows.append({'part':part,'request':res(P/(part+'_request02.json')),'request_sha256':sha(P/(part+'_request02.json')),
        'recipe':res(P/(part+'_recipe02.json')),'recipe_sha256':sha(P/(part+'_recipe02.json'))})
save(ROOT/'partition_requests02.json',rows)
ledger['operations_used']=len(ledger['operations']);assert ledger['operations_used']==4
ledger['prepared_partitions02']=rows
ledger['stage']='unrendered_source_accounting_error_preserved_complete_declarations_prepared'
(ROOT/'ledger.json').write_text(json.dumps(ledger,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
print(json.dumps({'ops':ledger['operations_used'],'remaining':10-ledger['operations_used'],'requests':rows}))
