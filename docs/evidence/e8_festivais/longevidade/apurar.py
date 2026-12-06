"""Summarize two calendar years in a frozen game. Keep wall time, simulated
time, input count and drawn frames separate. Raw samples retained in gzip.
No approximated GPU timings. The cap includes OS scheduling, capture and I/O.
"""
import argparse,json,gzip,math,statistics,hashlib,re
from collections import Counter,defaultdict
from pathlib import Path
from PIL import Image

DAYS=[4,7,13,19,23,33,39,46,55]
EVENTS=['post','return_fair','linen','boats','light_night','stones','marsh_vigil','broth','root_celebration']
MI=2**20

def get(path):
    return json.loads(path.read_text(encoding='utf8'))
def zipraw(dest,source):
    p=dest/source.name
    p.with_suffix(p.suffix+'.gz').write_bytes(gzip.compress(source.read_bytes(),compresslevel=7,mtime=0))
def hashset(records):
    blob=json.dumps(records,sort_keys=True,ensure_ascii=False,allow_nan=False,separators=(',',':')).encode()
    return hashlib.sha256(blob).hexdigest()
def structure(log):
    rows=[{k:v for k,v in d.items() if k!='inputs'} for d in log['dates']]
    # The same schedule, purchases, project outcomes, visitors and legacy
    # receipts. Ignore incidental travel path and simulation duration here.
    keys=['day','nights','earnings','initial_purse','spending','final_purse','fish_sales','side_pay','works','published','traditional']
    return dict(dates=rows,**{k:log[k] for k in keys})
def verify(log):
    assert not log['failures'],log['failures']
    assert log['nights']==len(log['bed'])==111 and log['day']==112
    assert len(log['published'])==5 and len(log['traditional'])==8
    assert log['earnings']+log['initial_purse']==log['spending']+log['final_purse']
    assert log['actions']>60000
    assert all(len(v)==2 for v in log['works'].values())
    assert [d['day'] for d in log['dates']]==DAYS+[d+56 for d in DAYS]
    assert [d['event'] for d in log['dates']]==EVENTS*2
    return structure(log)

def hist(rows):
    h=Counter()
    for row in rows.values():
        h.update({int(q):n for q,n in row.items()})
    size=sum(h.values())
    count=0
    sorted_h=sorted(h.items())
    out={'total':size}
    qs=[.5,.95,.99,.999]
    for tick,n in sorted_h:
        count+=n
        while qs and count>=math.ceil(size*qs[0]):
            out['q'+str(qs[0])]=tick*.1
            qs.pop(0)
    out['maximum']=sorted_h[-1][0]*.1
    out['over_50_ms']=sum(n for t,n in sorted_h if t>500)
    out['over_200_ms']=sum(n for t,n in sorted_h if t>2000)
    return out
def spread(vals):
    return [round(v,3) for v in (min(vals),statistics.median(vals),max(vals))]
def memory(rows):
    assert rows
    return {k:spread([row[k]/scale for row in rows]) for k,scale in [('static',MI),('texture',MI),('nodes',1),('resources',1),('orphans',1)]}
def stats(p,slug):
    log=get(p/'dois_anos.json')
    script=verify(log)
    samples=get(p/'quadros.json')
    errors=re.findall(r'^(?:SCRIPT ERROR|ERROR|WARNING):.*$',(p/'godot.log').read_text(encoding='utf8'),re.M)
    # Keep warnings from the historical baseline, require final ones clean.
    rows=samples['measurements']
    times=hist(samples['histogram_100us'])
    days=defaultdict(dict)
    for year in (0,1):
        for date in DAYS:
            values=[j for j in rows if j['day']==date+year*56 and not j['transition']]
            if not values:continue
            days[date][year]=memory(values)
    frame_count=samples['frame_count']
    assert frame_count-1==times['total'],[frame_count,times['total']]
    if samples['cadence']:
        assert frame_count>log['seconds']*29
        assert samples['elapsed_sec']>=log['seconds']*.99
    raw={'case':slug,'runtime':samples['project'],'adapter':samples['renderer'],'cadence':samples['cadence'],
         'seconds':samples['elapsed_sec'],'simulated':log['seconds'],'input':log['actions'],'checks':log['checks'],
         'effects':hashset(script),'locations':hashset(log['locations']),'entries':len(log['locations']),
         'areas':len(set(samples['areas'])),'changes':len(samples['areas'])-1,'frames':frame_count,'ms':times,
         'segments_ms':{k:hist({k:r}) for k,r in samples.get('steps_100us',{}).items()},
         'memory':memory(rows),'days':days,'issues':Counter(errors)}
    return raw,log
def photos(dest,source):
    dest.mkdir(parents=True,exist_ok=True)
    for n in [4,13,19,33,46,60,69,75,89,102]:
        e=EVENTS[DAYS.index(n if n<56 else n-56)]
        src=source/f'{n:02d}-{e}-largada.png'
        if not src.exists():raise ValueError(src)
        img=Image.open(src)
        img.save(dest/(src.stem+'.webp'),quality=91)
    for filename in ['05-post-eco','112-root_celebration-obras']:
        p=source/(filename+'.png')
        if p.is_file():Image.open(p).save(dest/(filename+'.webp'),quality=91)

if __name__=='__main__':
    a=argparse.ArgumentParser()
    a.add_argument('dest',type=Path)
    a.add_argument('case',nargs='+',help='name:pathToSample')
    args=a.parse_args()
    args.dest.mkdir(parents=True,exist_ok=True)
    summaries=[]
    logs={}
    for info in args.case:
        tag,path=info.split(':',1)
        p=Path(path)
        v,l=stats(p,tag)
        out=args.dest/tag
        out.mkdir(exist_ok=True,parents=True)
        for file in ['dois_anos.json','quadros.json','godot.log']:zipraw(out,p/file)
        if tag=='publica30':photos(args.dest/'calendario',p)
        print(tag,v['effects'],v['input'],v['ms']['q0.95'],v['issues'].most_common(1))
        summaries.append(v)
        logs[tag]=l
    sig=summaries[0]['effects']
    summary={'same_outcomes':all(j['effects']==sig for j in summaries),'series':summaries}
    (args.dest/'resumo.json').write_text(json.dumps(summary,ensure_ascii=False,indent=2),encoding='utf8')
    for j in summaries:
        if 'publica' in j['case']:assert not j['issues'],j['issues'].most_common(2)
    if len(summaries)>1 and not summary['same_outcomes']:
        reference=structure(logs[summaries[0]['case']])
        for tag,row in logs.items():
            now=structure(row)
            print(tag,'differs in',[k for k,v in now.items() if v!=reference[k]])
        raise SystemExit(1)
