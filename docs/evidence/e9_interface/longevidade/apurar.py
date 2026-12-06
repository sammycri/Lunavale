"""Cross-check whole campaigns, preserve raw evidence and economic outcomes."""
import gzip, json, statistics, argparse, hashlib, collections
from pathlib import Path

def quant(series,q):
    a=sorted(series)
    return a[round((len(a)-1)*q)]
def costs(series,div=1):
    return {'n':len(series),'median':round(statistics.median(series)/div,3),
            'p95':round(quant(series,.95)/div,3),'max':round(max(series)/div,3)}
def signature(db):
    payload={k:db[k] for k in ('day','nights','initial_purse','final_purse','earnings','spending','works','traditional')}
    payload["dates"]=[{k:v for k,v in date.items() if k!="inputs"} for date in db['dates']]
    return hashlib.sha256(json.dumps(payload,ensure_ascii=True,sort_keys=True).encode()).hexdigest()
def count_day(menus):
    groups=collections.defaultdict(list)
    for m in menus["entries"]:
        groups[m["date"]].append(m)
    for day,rows in groups.items():
        count=collections.Counter(m["goal"] for m in rows)
        assert all(count[key]==1 for key in ["inventory","journal","map","settings","controls","accessibility","pause","return_"]), (day,count)
        assert count["return_pause"]==4 and count["return_settings"]==2
        assert len({r["clock"] for r in rows[:-1]})==1,day
    assert sorted(groups)==list(range(2,113)),sorted(groups)
def compare_years(ms):
    # Sample the last menu close on the same date in both years. This controls
    # for season and avoids mixing the loaded resources of different pages.
    mornings = {v['date']:v for v in ms['entries'] if v['goal']=='return_'}
    pairs=[(mornings[d],mornings[d+56]) for d in range(2,57)]
    return {
        'paired':len(pairs),
        'world_nodes_year_1':costs([a['node_count'] for a,b in pairs]),
        'world_nodes_year_2':costs([b['node_count'] for a,b in pairs]),
        'node_delta':costs([b['node_count']-a['node_count'] for a,b in pairs]),
        'same_node_count':sum(a['node_count']==b['node_count'] for a,b in pairs),
        'texture_delta_mib':costs([b['texture']-a['texture'] for a,b in pairs],2**20),
        'steady_texture_delta_mib':costs([b['texture']-a['texture'] for a,b in pairs if a['date']>14],2**20)
    }

def scan(src,dest=None):
    def get(key):
        data=(src/(key+'.json')).read_bytes()
        if dest: (dest/(key+'.json.gz')).write_bytes(gzip.compress(data,mtime=0))
        return json.loads(data)
    db,ms,frames=get('dois_anos'),get('menus'),get('quadros')
    assert db['day']==112 and db['nights']==111 and not db['failures'] and len(db['dates'])==18
    assert ms['passes']==111,ms['passes']
    count_day(ms)
    log=(src/"godot.log").read_text(encoding='utf8')
    assert not any(flag in log for flag in ('ERROR:', 'WARNING:', 'CrashHandler')), 'godot.log'
    raw=frames['steps_100us']
    timed={}
    for category,events in raw.items():
        vals=[]
        for scale,n in events.items():vals.extend([int(scale)]*n)
        timed[category]=costs(vals,10)
    pages=collections.Counter(t['screen'] for t in ms['entries'])
    latencies={}
    for key in pages:
        latencies[key]=costs([s['span_us'] for s in ms['entries'] if s['screen']==key],1000)
    views=collections.Counter(s['viewport'] for s in ms['entries'])
    inputs=collections.Counter(s.get('method','teclado') for s in ms['entries'] if s['goal']=='pause')
    final=ms['entries'][-1]
    return {'nights':db['nights'],'inputs':db['actions'],'checks':db['checks'],'signature':signature(db),'days':db['day'],
        'calendar_entries':len(db['dates']),'initial':db['initial_purse'],'final':db['final_purse'],'passing':not db['failures'],
        'yearly_return':compare_years(ms),'visits':ms['passes'],'transitions':len(ms['entries']),'views':dict(views),'methods_by_day':dict(inputs),'screens':dict(pages),
        'additional_controller_presses':final.get('pad',0),'additional_touch_taps':final.get('touch',0),
        'whole_action_time_ms':latencies,'positions':len(frames['areas'])-1,'regions':len(set(frames['areas'])),
        'elapsed_s':frames['elapsed_sec'],'frames':frames['frame_count'],'cadence':frames['cadence'],'steps_ms':timed,
        'observed_texture_mib':costs([t['texture'] for t in frames['measurements']],2**20),
        'observed_static_mib':costs([t['static'] for t in frames['measurements']],2**20),
        'sample_max_orphans':max(t['orphans'] for t in frames['measurements']),
        'source':frames['project'],'log_sha256':hashlib.sha256(log.encode()).hexdigest()}
def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('dest',type=Path)
    ap.add_argument('series',nargs='+')
    opt=ap.parse_args()
    reports={}
    for pair in opt.series:
        key,source=pair.split('=',1)
        path=opt.dest/key
        path.mkdir(exist_ok=True,parents=True)
        reports[key]=scan(Path(source),path)
        print(key,reports[key]['checks'],reports[key]['visits'],reports[key]['methods_by_day'])
    assert len(set(r['signature'] for r in reports.values()))==1
    (opt.dest/'resumo.json').write_text(json.dumps(reports,ensure_ascii=False,indent=2)+'\n',encoding='utf8')
if __name__=="__main__":main()
