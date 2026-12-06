"""Summarize the matched trials, retaining every interval and route fingerprint."""
from pathlib import Path
from statistics import median
import sys,gzip,json
import numpy as np

src=Path(sys.argv[1])
out=Path(__file__).parent/'intervalos'
out.mkdir(exist_ok=True)
def archive(n,item):
    p=src/n/(item+'.json')
    purpose=json.loads(p.read_text(encoding='utf8'))
    (out/(n+'.json.gz')).write_bytes(gzip.compress(p.read_bytes(),mtime=0))
    return purpose
def dist(v):
    return {k:round(float(x),3) for k,x in zip(['p50','p90','p95','p99','max'],np.percentile(np.array(v)/1000,[50,90,95,99,100]))}
stats={}
for name in ['curvaPublica','curvaSerial']+sys.argv[2:]:
    j=archive(name,'voltas')
    assert len(j['trials'])>=64 and not j['errors']
    allways=sorted(set(t['route'] for t in j['trials']))
    agg={}
    for route in allways+['all']:
        rows=[t for t in j['trials'] if route=='all' or t['route']==route]
        if route!='all':assert len({t['steps'] for t in rows})==1
        agg[route]={}
        for i,label in enumerate(['anterior','preparada']):
            cases=[t for t in rows if t['stream']==bool(i)]
            assert len(cases)>=4
            frames=[x for row in cases for x in row['samples']]
            tx=[x for x in frames if x[2]]
            assert len(tx)==len(cases)
            before=[x[1] for x in frames if not x[2]]
            measured={'frames':len(frames),'cross_count':len(cases),
                      'cross_cpu':dist([x[0] for x in tx]),'cross_total':dist([x[1] for x in tx]),
                      'running':dist(before),'over_budget':sum(x>16667 for x in before),
                      'hints_bytes':max(x[3] for x in frames),'actors_bytes':max(x[6] for x in frames)}
            assert measured['hints_bytes']<=10*2**20 and measured['actors_bytes']<=24*2**20
            agg[route][label]=measured
    stats[name]=agg
for key in ['mempre111','memlazy','memstream']:
    d=archive(key,'uso')
    stats[key]={k:{key:cell[key] for key in ('static','texture','rgba')} for k,cell in d.items()}
for tag,func in [('diagext','tempos'),('jperf2','tempos'),('jperf3','tempos'),('jrotas0','voltas'),('jrotas1','voltas')]:
    archive(tag,func)
stats['samples']=archive('seedspeed','sementes')
p=out/'dados.json'
p.write_text(json.dumps(stats,ensure_ascii=False,indent=2)+'\n',encoding='utf8')
for n in ['curvaPublica','curvaSerial']:
    print(n)
    for label,log in stats[n]['all'].items():print(label,log)
