"""Check the reports against the production catalogue and archive selected captures."""
import argparse,hashlib,json,math,re,statistics,zipfile
from pathlib import Path
from PIL import Image
ap=argparse.ArgumentParser(description=__doc__)
ap.add_argument('build',type=Path)
ap.add_argument('tag',help='Results stored next to build as windows-TAG, linux-TAG, web-TAG and android-TAG')
ap.add_argument('archive',type=Path)
ap.add_argument('--pair',type=Path)
ap.add_argument('--before',type=Path,help='Optional original native run that exposed letter damage and application exit')
ap.add_argument('--natural',type=Path,help='Optional output of a separate clean OS-input pass against the same APK')
args=ap.parse_args()
dest=args.archive.resolve()
dest.mkdir(parents=True)
build=args.build.resolve()
targets=('windows','linux','web','android')
pages=('pause','inventory','story_journal','vale_map','settings','market')
photos=(set('instrucoes campo pausa mapa mochila diario opcoes toque acesso celia balcao compra recibo'.split()),
       set('retorno compacta itens tarefa caminho'.split()))
def read(p):
    return json.loads(p.read_text(encoding='utf8'))
def save(filename,data,compact=False):
    (dest/filename).write_text(json.dumps(data,indent=None if compact else 2,ensure_ascii=False)+'\n',encoding='utf8')
def hash_(data):
    return hashlib.sha256(data).hexdigest()
def quantile(xs,p):
    return sorted(xs)[math.ceil(p*len(xs))-1]
def dist(x):
    return dict(count=len(x),median=round(statistics.median(x)/1000,2),p95=round(quantile(x,.95)/1000,2),max=round(max(x)/1000,2))
def collect(rows):
    return dict(build=dist([a[0] for a in rows]),to_draw=dist([a[1] for a in rows]))
def timings(series):
    result={p:collect(rows) for p,rows in series.items()}
    result['all']=collect(sum(series.values(),[]))
    return result
assets=read(build/'inventory.json')
art=assets['art']
packs=read(build/'exports.json')
assert assets['production_equals_probe']
licenses={r:d['sha256'] for r,d in art.items() if r.endswith('OFL.txt')}
assert len(licenses)==2
with zipfile.ZipFile(build/'android/Lunavale.apk') as apk:
    names=apk.namelist()
    for rel,info in art.items():
        key='assets/assets/'+rel
        entries=[key+ext for ext in ('','.remap','.import') if key+ext in names]
        assert entries,rel
        if rel in licenses:
            assert names.count(key)==1 and hash_(apk.read(key))==licenses[rel],rel
        for entry in entries[:]:
            if entry.endswith(('.import','.remap')):
                data=apk.read(entry)
                paths=re.findall(rb'path(?:\.\w+)?="res://(\.godot/[^"]+)"',data)
                assert paths,(rel,data[:96])
                entries.extend('assets/'+t.decode('utf8') for t in paths)
        pieces=[]
        for entry in sorted(set(entries)):
            assert names.count(entry)==1,entry
            item=apk.getinfo(entry)
            pieces.append(dict(path=entry,size=item.file_size,compressed=item.compress_size,
                               sha256=hash_(apk.read(entry))))
        info['apk']=pieces
assets['art_bytes']=sum(v['bytes'] for v in art.values())
assets['apk_compressed_bytes']=sum(p['compressed'] for v in art.values() for p in v['apk'])
assets['apk_uncompressed_bytes']=sum(p['size'] for v in art.values() for p in v['apk'])
save('recursos.json',assets)
log_patterns={'web':('navegador.log',),'android':('android.log',),'windows':('game0.log','game1.log'),'linux':('phase0.log','phase1.log')}
runs={}
sums={}
for platform in targets:
    folder=build.parent/(platform+'-'+args.tag)
    sums[platform]={}
    for log in log_patterns[platform]:
        text=(folder/log).read_text(encoding='utf8',errors='replace')
        errors=re.findall(r'^.*(?:SCRIPT ERROR:|Parse Error:|FATAL EXCEPTION|(?<!\w)(?:^| I godot\s*: |")ERROR: ).*',text,re.M)
        assert not errors, errors[:2]
    phases=[read(folder/f'phase{n}.json') for n in (0,1)]
    for n,phase in enumerate(phases):
        assert phase['stage']==n and phase['status']=='ready' and not phase['failures'],phase['failures']
        assert set(phase['photos'])>=photos[n],(n,set(phase['photos']))
        for key,pic in phase['photos'].items():
            path=folder/(key+'.png')
            assert path.stat().st_size==pic['bytes']
            with Image.open(path) as frame:
                assert frame.format=='PNG' and tuple(pic['size'])==frame.size
                frame.load()
                rms=[max_-min_ for (min_,max_) in frame.convert('RGB').getextrema()]
                assert all(v>90 for v in rms),key
                pic['sha256']=hash_(path.read_bytes())
    assert phases[0]['profile']==phases[1]['profile']
    assert phases[0]['profile']['shortcut']=='copper'
    stats=phases[1]['assets']
    assert stats['catalogue_size']==assets['count'] and stats['catalogue_sha256']==assets['sha256']
    assert not stats['absent'] and stats['license_hashes']==licenses
    assert stats['dynamic_sheets']==sum(1 for r in art if '/vistas/' in r)
    series=phases[1]['repeat_us']
    assert set(series)==set(pages) and all(len(series[p])==20 for p in pages)
    save(platform+'.json',phases,True)
    u=sums[platform]
    u['checks']=sum(r['checks'] for r in phases)
    u['frames']=sum(len(r['photos']) for r in phases)
    u['events']={kind:sum(phase['events'][kind] for phase in phases) for kind in ('key','touch','pointer','pad')}
    assert all(u['events'].values())
    u['adapter']=phases[0]['adapter']
    u['view']=[phases[0]['photos']['campo']['size'],phases[1]['photos']['itens']['size']]
    u['timing_ms']=timings(series)
    cycle=phases[1]['cycle_state']
    u['delta_objects']={k:cycle['after'][k]-cycle['before'][k] for k in cycle['after']}
    runs[platform]=folder
save('tempos.json',sums)
def sheet(keys,target):
    inputs=[Image.open(runs[platform]/(key+'.png')).convert('RGB') for platform,key in keys]
    w=max(p.width for p in inputs)
    h=max(p.height for p in inputs)
    sheet=Image.new('RGB',(2*w+8,2*h+8),(30,25,25))
    for i,p in enumerate(inputs):
        x=(i%2)*(w+8)+(w-p.width)//2
        y=(i//2)*(h+8)+(h-p.height)//2
        sheet.paste(p,(x,y))
    sheet.save(dest/target,lossless=True,method=3)
sheet([('windows','compacta'),('linux','caminho'),('web','tarefa'),('android','itens')],'compactas.webp')
for target,key in [('android','campo'),('web','compra')]:
    Image.open(runs[target]/(key+'.png')).save(dest/(target+'-'+key+'.webp'),lossless=True,method=3)
if 'natural' in packs:
    folder=args.natural or runs['android']/'natural'
    native=read(folder/'toques.json')
    expected=next(f for f in packs['natural']['files'] if f['path']=='Lunavale.apk')
    assert expected['sha256']==native['apk_sha256']
    apk_path=build/'natural/Lunavale.apk'
    with zipfile.ZipFile(apk_path) as z:
        assert not any(re.search(r'e9_(probe|catalogue|list)\.gd',p) for p in z.namelist())
        # Check every imported and raw art member, not just presence in both builds.
        for item in art.values():
            for entry in item['apk']:
                assert hash_(z.read(entry['path']))==entry['sha256'],entry['path']
    native['art_equals_probe']=True
    assert native['status']=='ready' and native['save']['bytes']>0
    assert {s['tap'] for s in native['steps']} >= {'Nova história','Continuar','HudPause','Action_map','Action_settings','Action_inventory','Action_journal'}
    for step in native['steps']:
        png=folder/step['image']
        assert hash_(png.read_bytes())==step['sha256']
    picture=next(s['image'] for s in native['steps'] if s['screen']=='mapa')
    Image.open(folder/picture).save(dest/'android-carta.webp',lossless=True,method=3)
    assert native['system_back']['after']=='pausa'
    assert hash_((folder/native['system_back']['filename']).read_bytes())==native['system_back']['sha256']
    assert len([s for s in native['steps'] if s.get('system')=='KEYCODE_BACK'])>=4
    mobile=read(dest/'android.json')[0]
    assert mobile['native_back']==['binding','purchase']
    pic=mobile['photos']['mochila']
    assert pic['size']==pic['physical']
    if args.before:
        old=read(args.before/'toques.json')
        assert old['system_back']['after']=='outside'
        captures=[]
        for path,description in ((args.before,old),(folder,native)):
            step=next(s for s in description['steps'] if s['screen']=='mochila')
            f=path/step['image']
            assert hash_(f.read_bytes())==step['sha256']
            captures.append(Image.open(f).convert('RGB'))
        first,last=captures
        assert first.size==last.size
        comparison=Image.new('RGB',(first.width,first.height*2+8),(30,25,25))
        comparison.paste(first,(0,0))
        comparison.paste(last,(0,first.height+8))
        comparison.save(dest/'android-leitura.webp',lossless=True,method=3)
        native['earlier']={'apk_sha256':old['apk_sha256'],'system_back':old['system_back'],
                           'inventory':next(s for s in old['steps'] if s['screen']=='mochila')}
    area=native['surroundings']
    assert hash_((folder/area['filename']).read_bytes())==area['sha256']
    Image.open(folder/area['filename']).save(dest/'android-arredores.webp',lossless=True,method=3)
    save('nativo.json',native)
sources=read(build/'source.json')
record=dict(sources=sources,packages=packs)
if (build/'geometry.log').exists():
    line=next(x for x in (build/'geometry.log').read_text(encoding='utf8').splitlines() if x.startswith('E9_MOBILE '))
    assert line.endswith('0 erros'),line
    record['geometry']=line
if not sources['candidate']:
    check=read(build.parent/'conferencia.json')
    for key in ('app','resource_inputs','options','production_scene','probe'):
        assert check[key]==sources[key],key
    record['verified_after_tests']={k:v for k,v in check.items() if k!='imports_adjusted'}
process=Path(__file__).resolve().parent
record['drivers_sha256']={f.name:hash_(f.read_bytes()) for f in sorted(process.iterdir()) if f.suffix in ('.gd','.py','.sh')}
assert hash_((process/'visita.gd').read_bytes())==sources['probe'] or sources['candidate']
save('pacotes.json',record)
if args.pair:
    sessions=[read(args.pair/str(i)/'phase0.json') for i in range(4)]
    table={}
    for name,indices in (('former',[0,3]),('current',[1,2])):
        series={k:[] for k in pages}
        for i in indices:
            r=sessions[i]
            assert r['status']=='ready' and r['crafted']==(name=='current')
            for k,seq in series.items():
                seq.extend(r['repeat_us'][k])
        table[name]=timings(series)
    save('comparacao.json',dict(sources=read(args.pair/'pair.json'),timing_ms=table,
         sessions=[{k:r[k] for k in ('crafted','adapter','repeat_us','cycle_state')} for r in sessions]),True)
hashes=''.join(f'{hash_(p.read_bytes())}  {p.name}\n' for p in sorted(dest.iterdir()))
(dest/'arquivos.sha256').write_text(hashes,encoding='utf8')
print(assets['count'],sum(u['checks'] for u in sums.values()),sum(u['frames'] for u in sums.values()))
