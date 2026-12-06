"""Summarize paired route, interaction and GPU probes."""
import argparse
import json
import math
from pathlib import Path
from statistics import median
from laboratorio import verify


def read(f):
    return json.loads(f.read_text(encoding="utf8"))


def stats(data):
    series=sorted(data)
    return {f'p{q}':round(series[math.ceil(len(series)*q/100)-1]/1000,3)
            for q in (50,95,99,100)}


def routes(dir):
    rows=read(dir/'rotas.json')
    times=read(dir/'replay.json')['us']
    typical=[median(values) for values in zip(*times)]
    periods=rows['samples']
    otavio=[v for v,case in zip(typical, periods)
            if case['npc']=='otavio' and case['region']=='stone' and case['target']==[570,938]]
    return dict(passes=len(times), real_paths=len(periods), traces=len(rows['traces']),
                evaluated_steps=sum(s['steps'] for s in rows['traces']),
                request_ms=stats(typical),largest_ms=max(max(t) for t in times)/1000,
                first_pass_ms=stats(times[0]),
                otavio_worst_ms=max(otavio)/1000 if otavio else 0)


def reach(dir):
    data=read(dir/'alcance.json')
    high=max(data,key=lambda s:s['p95_us'])
    return dict(views=len(data),samples=sum(s['cases'] for s in data),
                worst_p95_ms=high['p95_us']/1000,at=high['view'])


def gpu(dir):
    passes=[read(f) for f in sorted(dir.glob('gpu-*/medicoes.json'))]
    if not passes:return {}
    first=passes[0]
    result={k:first[k] for k in ('engine','renderer','processor','day','weather','warmup','samples')}
    result['passes']=len(passes)
    result['views']={}
    for original in first['frames']:
        name=original['view']
        group=[next(s for s in g['frames'] if s['view']==name) for g in passes]
        result['views'][name]={}
        for field in ('frame_ms','update_ms','render_gpu_ms','draw_calls'):
            result['views'][name][field]={k:round(median(s[field][k] for s in group),3)
                                         for k in ('p50','p95','p99','max')}
        result['views'][name]['worst_ms']=max(s['frame_ms']['max'] for s in group)
        result['views'][name]['texture_mib']=round(median(s['texture_bytes'] for s in group)/2**20,2)
    return result


def table(data,second=None):
    from_ = data['anterior']['gpu']['views']
    to_ = data['proposta']['gpu']['views'] if not second else second['views']
    out=['| Cena | p95 anterior | p95 proposta | p99 anterior | p99 proposta | pico anterior | pico proposta |',
         '| --- | ---: | ---: | ---: | ---: | ---: | ---: |']
    for name,a in from_.items():
        b=to_[name]
        v=[s['frame_ms'][q] for q in ('p95','p99','max') for s in (a,b)]
        out.append('| '+name+' | '+' | '.join(f'{t:.2f}'.replace('.',',') for t in v)+' |')
    return '\n'.join(out)


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('source',type=Path)
    args=ap.parse_args()
    a,b=args.source/'anterior',args.source/'proposta'
    verify(a,b)
    data={p.name:dict(route=routes(p),reach=reach(p),gpu=gpu(p)) for p in (a,b)}
    data['coverage']=read(b/'diferencial.json')
    if data['anterior']['gpu'].get('passes')!=data['proposta']['gpu'].get('passes'):
        raise ValueError("Os pares de medições da GPU estão incompletos.")
    (args.source/'resumo.json').write_text(json.dumps(data,indent=2)+'\n',encoding='utf8')
    for k in (a.name,b.name):
        print(k,data[k]['route'],data[k]['reach'])
    if data['anterior']['gpu']:
        print(table(data))


if __name__=='__main__':
    main()

